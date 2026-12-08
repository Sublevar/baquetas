"""
Optimizacion topologica SIMP 3D en voxeles (hexaedros de 8 nodos).

Basado en el esquema clasico (Sigmund "top88", Liu & Tovar "top3d"):
  - material: E(x) = Emin + x^p (E0 - Emin), p = 3
  - objetivo: minimizar la flexibilidad (suma de u^T K u de cada caso de carga)
  - restriccion: fraccion de volumen sobre la zona de diseno
  - filtro de densidad (radio minimo = espesor minimo imprimible) + proyeccion
    Heaviside con continuacion de beta (bordes nitidos, sin grises)
  - actualizacion por criterio de optimalidad (OC)
  - elementos pasivos: zona fija (x = 1) y zona vacia / fuera del dominio (inactivos)
Solver: CG + multigrilla algebraica (pyamg, nivel grueso con splu). Opcional:
directo (SuperLU, una factorizacion por iteracion para todos los casos
de carga) hasta limite_directo grados de libertad (0 = nunca: en 3D es lento,
~36 s para 38 mil incognitas),
con los 6 modos de cuerpo rigido como espacio casi-nulo.

Unidades: mm, N, MPa. Supuestos del material: ver utils/aligerado.scad.
"""
import time

import numpy as np
import scipy.sparse as sp
from scipy import ndimage
from scipy.sparse.linalg import splu

try:
    import pyamg
except ImportError:  # sin pyamg: CG con Jacobi (mas lento)
    pyamg = None

# esquinas locales del hexaedro (orden fijo, lo usan KE y los grados de libertad)
_ESQ = np.array([[0, 0, 0], [1, 0, 0], [1, 1, 0], [0, 1, 0],
                 [0, 0, 1], [1, 0, 1], [1, 1, 1], [0, 1, 1]])


def rigidez_elemento(h, E=1.0, nu=0.3):
    """Matriz 24x24 del cubo de lado h (integracion de Gauss 2x2x2)."""
    lam = E * nu / ((1 + nu) * (1 - 2 * nu))
    mu = E / (2 * (1 + nu))
    C = np.zeros((6, 6))
    C[:3, :3] = lam
    C[np.arange(3), np.arange(3)] += 2 * mu
    C[np.arange(3, 6), np.arange(3, 6)] = mu
    xi_a = 2 * _ESQ - 1
    g = 1 / np.sqrt(3)
    KE = np.zeros((24, 24))
    for xi in (-g, g):
        for eta in (-g, g):
            for zeta in (-g, g):
                p = np.array([xi, eta, zeta])
                dN = np.zeros((8, 3))
                for a in range(8):
                    f = 1 + p * xi_a[a]
                    dN[a, 0] = xi_a[a, 0] * f[1] * f[2] / 8
                    dN[a, 1] = xi_a[a, 1] * f[0] * f[2] / 8
                    dN[a, 2] = xi_a[a, 2] * f[0] * f[1] / 8
                dN = dN * (2 / h)  # d/dx = d/dxi * 2/h
                B = np.zeros((6, 24))
                for a in range(8):
                    dx, dy, dz = dN[a]
                    c = 3 * a
                    B[0, c], B[1, c + 1], B[2, c + 2] = dx, dy, dz
                    B[3, c], B[3, c + 1] = dy, dx
                    B[4, c + 1], B[4, c + 2] = dz, dy
                    B[5, c], B[5, c + 2] = dz, dx
                KE += B.T @ C @ B * (h / 2) ** 3
    return KE


class Malla:
    """Grilla de nx*ny*nz voxeles de lado h con origen en 'origen' (esquina)."""

    def __init__(self, nx, ny, nz, h, origen=(0.0, 0.0, 0.0)):
        self.nx, self.ny, self.nz, self.h = nx, ny, nz, h
        self.origen = np.asarray(origen, float)
        self.nnod = (nx + 1) * (ny + 1) * (nz + 1)
        self.ndof = 3 * self.nnod
        ex, ey, ez = np.meshgrid(np.arange(nx), np.arange(ny), np.arange(nz), indexing="ij")
        ex, ey, ez = ex.ravel(), ey.ravel(), ez.ravel()
        nodos = np.stack([self.nodo(ex + c[0], ey + c[1], ez + c[2]) for c in _ESQ], axis=1)
        self.edof = (3 * nodos[:, :, None] + np.arange(3)).reshape(-1, 24)

    def nodo(self, i, j, k):
        return i + (self.nx + 1) * (j + (self.ny + 1) * k)

    def coords_nodos(self):
        i, j, k = np.meshgrid(np.arange(self.nx + 1), np.arange(self.ny + 1),
                              np.arange(self.nz + 1), indexing="ij")
        # ordenar segun nodo(i, j, k) = i + (nx+1)(j + (ny+1)k)
        idx = self.nodo(i.ravel(), j.ravel(), k.ravel())
        xyz = np.zeros((self.nnod, 3))
        xyz[idx] = np.stack([i.ravel(), j.ravel(), k.ravel()], 1) * self.h + self.origen
        return xyz

    def centros(self):
        i, j, k = np.meshgrid(np.arange(self.nx), np.arange(self.ny), np.arange(self.nz), indexing="ij")
        return (np.stack([i, j, k], -1) + 0.5) * self.h + self.origen


def _modos_rigidos(xyz):
    n = len(xyz)
    B = np.zeros((3 * n, 6))
    x, y, z = xyz[:, 0], xyz[:, 1], xyz[:, 2]
    for d in range(3):
        B[d::3, d] = 1
    B[0::3, 3], B[1::3, 3] = -y, x
    B[1::3, 4], B[2::3, 4] = -z, y
    B[0::3, 5], B[2::3, 5] = z, -x
    return B


def _nucleo_cono(rmin):
    r = int(np.ceil(rmin)) - 1
    rng = np.arange(-r, r + 1)
    X, Y, Z = np.meshgrid(rng, rng, rng, indexing="ij")
    w = np.maximum(0.0, rmin - np.sqrt(X ** 2 + Y ** 2 + Z ** 2))
    return w


def optimizar(malla, activo, fija, apoyos, cargas, volfrac, rmin_vox,
              E0=3500.0, nu=0.36, penal=3.0, iter_max=80, betas=(1, 2, 4, 8, 16),
              iter_por_beta=15, tol=0.005, limite_directo=0, informar=print):
    """
    activo : bool (nx,ny,nz) elementos que existen (dominio sin zona vacia)
    fija   : bool (nx,ny,nz) elementos con material obligatorio (subconjunto de activo)
    apoyos : array de indices de grados de libertad fijos
    cargas : lista de vectores de fuerza (ndof,), uno por caso de carga
    volfrac: fraccion de volumen sobre la zona de diseno (activo y no fija)
    Devuelve xPhys (nx,ny,nz) y un dict con la historia.
    """
    t0 = time.time()
    forma = (malla.nx, malla.ny, malla.nz)
    diseno = activo & ~fija
    Emin = 1e-6 * E0
    KE = rigidez_elemento(malla.h, 1.0, nu)
    act = activo.ravel()
    edof_a = malla.edof[act]
    edof_a = edof_a.astype(np.int32)
    iK = np.repeat(edof_a, 24, axis=1).ravel()
    jK = np.tile(edof_a, (1, 24)).ravel()

    # grados de libertad que tocan algun elemento activo y no estan fijos
    usados = np.zeros(malla.ndof, bool)
    usados[edof_a.ravel()] = True
    libres = np.where(usados)[0]
    libres = np.setdiff1d(libres, apoyos)
    B = _modos_rigidos(malla.coords_nodos())[libres] if pyamg else None

    # filtro de densidad por convolucion (simetrico)
    w = _nucleo_cono(rmin_vox)
    mascara = activo.astype(float)
    Hs = ndimage.convolve(mascara, w, mode="constant")
    Hs[Hs == 0] = 1.0

    def filtrar(v):
        return ndimage.convolve(v * mascara, w, mode="constant") / Hs * mascara

    def filtrar_t(v):
        return ndimage.convolve(v / Hs * mascara, w, mode="constant") * mascara

    def proyectar(xt, beta, eta=0.5):
        a, b = np.tanh(beta * eta), np.tanh(beta * (1 - eta))
        xp = (a + np.tanh(beta * (xt - eta))) / (a + b)
        dxp = beta * (1 - np.tanh(beta * (xt - eta)) ** 2) / (a + b)
        return xp, dxp

    x = np.where(diseno, volfrac, 0.0)
    x[fija] = 1.0
    historia = []
    U_prev = [None] * len(cargas)
    beta_i, it_beta, c_prev = 0, 0, None
    for it in range(1, iter_max + 1):
        beta = betas[beta_i]
        xt = filtrar(x)
        xPhys, dxp = proyectar(xt, beta)
        xPhys[fija] = 1.0
        xPhys[~activo] = 0.0

        xe = xPhys.ravel()[act]
        sK = (KE.ravel()[None, :] * (Emin + xe[:, None] ** penal * (E0 - Emin))).ravel()
        K = sp.coo_matrix((sK, (iK, jK)), shape=(malla.ndof, malla.ndof)).tocsr()
        Kf = K[libres][:, libres]
        Kf = (Kf + Kf.T) * 0.5

        # directo (una factorizacion por iteracion, sirve para todos los casos de
        # carga) si el problema es chico; si no, CG + multigrilla
        directo = len(libres) <= limite_directo
        if directo:
            lu = splu(Kf.tocsc(), permc_spec="MMD_AT_PLUS_A")
        elif pyamg:
            # coarse_solver="splu": el defecto ("pinv") arma una pseudoinversa densa del
            # nivel grueso (~3000 incognitas) en cada iteracion y tardaba ~8 s
            ml = pyamg.smoothed_aggregation_solver(Kf, B=B, symmetry="symmetric", max_coarse=500,
                                                   coarse_solver="splu")
        c = 0.0
        dc = np.zeros(act.sum())
        for n, F in enumerate(cargas):
            u = np.zeros(malla.ndof)
            if directo:
                u[libres] = lu.solve(F[libres])
            elif pyamg:
                x0 = U_prev[n][libres] if U_prev[n] is not None else None
                u[libres] = ml.solve(F[libres], x0=x0, tol=1e-6, accel="cg", maxiter=400)
            else:
                from scipy.sparse.linalg import cg
                Mi = sp.diags(1 / Kf.diagonal())
                u[libres], _ = cg(Kf, F[libres], M=Mi, maxiter=4000)
            U_prev[n] = u
            ue = u[edof_a]
            ce = np.einsum("ij,jk,ik->i", ue, KE, ue)
            c += float(((Emin + xe ** penal * (E0 - Emin)) * ce).sum())
            dc += -penal * xe ** (penal - 1) * (E0 - Emin) * ce

        dc_full = np.zeros(forma).ravel()
        dc_full[act] = dc
        dc_full = dc_full.reshape(forma)
        dc_x = filtrar_t(dc_full * dxp)
        dv_x = filtrar_t(np.ones(forma) * dxp)

        # OC sobre la zona de diseno
        l1, l2, mov = 1e-12, 1e12, 0.2
        xd = x[diseno]
        dcd = np.minimum(dc_x[diseno], -1e-15)
        dvd = np.maximum(dv_x[diseno], 1e-15)
        while (l2 - l1) / (l1 + l2) > 1e-4:
            lm = 0.5 * (l1 + l2)
            xn = np.clip(xd * np.sqrt(-dcd / dvd / lm), np.maximum(0, xd - mov), np.minimum(1, xd + mov))
            xpn, _ = proyectar(_filtrar_parcial(filtrar, x, diseno, xn), beta)
            if xpn[diseno].mean() > volfrac:
                l1 = lm
            else:
                l2 = lm
        cambio = float(np.abs(xn - xd).max())
        x[diseno] = xn

        vol = float(xPhys[diseno].mean())
        historia.append({"iter": it, "beta": beta, "flexibilidad": c, "vol": vol, "cambio": cambio})
        informar(f"it {it:3d}  beta {beta:2d}  flexibilidad {c:12.4f}  vol {vol:.3f}  "
                 f"cambio {cambio:.3f}  ({time.time() - t0:5.0f} s)")

        it_beta += 1
        convergio = c_prev is not None and abs(c - c_prev) / max(c, 1e-12) < tol and cambio < 0.05
        c_prev = c
        if (it_beta >= iter_por_beta or convergio) and beta_i < len(betas) - 1:
            beta_i, it_beta, c_prev = beta_i + 1, 0, None
        elif convergio and beta_i == len(betas) - 1:
            break

    xPhys[fija] = 1.0
    xPhys[~activo] = 0.0
    return xPhys, {"historia": historia, "segundos": time.time() - t0}


def _filtrar_parcial(filtrar, x, diseno, xn):
    y = x.copy()
    y[diseno] = xn
    return filtrar(y)
