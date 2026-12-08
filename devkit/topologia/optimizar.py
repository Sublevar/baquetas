"""
Devkit de optimizacion topologica para baquetas.

  python optimizar.py casos/junta_T.json --perfil pico04

Flujo (el SCAD es la unica fuente de la geometria):
  1. OpenSCAD exporta las zonas de la pieza: dominio (envolvente maciza),
     fija (husos: material obligatorio) y vacia (huecos de palos y tornillos).
  2. Se voxeliza: activo = dominio - vacia; fija = fija - vacia.
  3. Apoyos y cargas sobre la superficie de los huecos (cilindros del caso).
  4. SIMP 3D (simp3d.py).
  5. Malla: marching cubes + suavizado Taubin, recortada al dominio y unida a
     la zona fija -> topologia/<caso>_<perfil>.stl
     OpenSCAD la importa y le resta los huecos exactos (junta_T_topo).
El caso "caja" (sin SCAD) sirve de prueba: voladizo clasico.
"""
import argparse
import json
import os
import subprocess
import sys
import tempfile
import time

import numpy as np

import simp3d

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


def log(*a):
    print(*a, flush=True)


def openscad_bin():
    for c in (os.environ.get("OPENSCAD"), "openscad",
              "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"):
        if c and (os.path.isabs(c) and os.path.exists(c) or not os.path.isabs(c)):
            try:
                subprocess.run([c, "--version"], capture_output=True, check=True)
                return c
            except (OSError, subprocess.CalledProcessError):
                continue
    sys.exit("no encuentro openscad")


def exportar_zona(pieza, perfil, destino):
    cmd = [openscad_bin(), "-D", f'_perfil="{perfil}"', "-D", f'pieza="{pieza}"',
           "-o", destino, os.path.join(RAIZ, "piezas.scad")]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0 or not os.path.exists(destino):
        sys.exit(f"OpenSCAD fallo con {pieza}:\n{r.stderr}")


def voxelizar(malla_tri, centros):
    """bool por voxel: el centro esta dentro de la malla."""
    forma = centros.shape[:3]
    p = centros.reshape(-1, 3)
    dentro = np.zeros(len(p), bool)
    # solo los puntos dentro de la caja de la malla
    lo, hi = malla_tri.bounds
    caja = np.all((p >= lo) & (p <= hi), axis=1)
    if caja.any():
        dentro[caja] = malla_tri.contains(p[caja])
    return dentro.reshape(forma)


def nodos_cilindro(xyz, usados, cil, h):
    """Nodos usados a distancia <= radio_max del eje del cilindro y dentro de su largo."""
    eje = np.asarray(cil["eje"], float)
    eje /= np.linalg.norm(eje)
    c = np.asarray(cil["centro"], float)
    d = xyz - c
    t = d @ eje
    rho = np.linalg.norm(d - np.outer(t, eje), axis=1)
    sel = usados & (rho <= cil["radio_max"]) & (np.abs(t) <= cil["largo"] / 2)
    return np.where(sel)[0], d, t, rho, eje


def armar_cargas(malla, usados, caso):
    xyz = malla.coords_nodos()
    apoyos = []
    for a in caso["apoyos"]:
        n, *_ = nodos_cilindro(xyz, usados, a, malla.h)
        if len(n) == 0:
            sys.exit(f"apoyo sin nodos: {a}")
        apoyos.append(np.concatenate([3 * n, 3 * n + 1, 3 * n + 2]))
    apoyos = np.unique(np.concatenate(apoyos))
    cargas = []
    for cg in caso["cargas"]:
        F = np.zeros(malla.ndof)
        n, d, t, rho, eje = nodos_cilindro(xyz, usados, cg["cilindro"], malla.h)
        if len(n) == 0:
            sys.exit(f"carga sin nodos: {cg['nombre']}")
        if "fuerza" in cg:
            f = np.asarray(cg["fuerza"], float) / len(n)
            for k in range(3):
                F[3 * n + k] += f[k]
        if "momento" in cg:  # torsion alrededor del eje del cilindro
            r = d[n] - np.outer(t[n], eje)
            tang = np.cross(eje, r)
            tang /= np.linalg.norm(tang, axis=1)[:, None]
            f = tang * (cg["momento"] / (len(n) * rho[n]))[:, None]
            for k in range(3):
                F[3 * n + k] += f[:, k]
        log(f"carga {cg['nombre']}: {len(n)} nodos")
        cargas.append(F)
    log(f"apoyos: {len(apoyos) // 3} nodos")
    return apoyos, cargas


def malla_salida(xPhys, malla, iso=0.5, taubin=10):
    import trimesh
    from skimage import measure
    v = np.pad(xPhys, 1)
    verts, caras, _, _ = measure.marching_cubes(v, level=iso, spacing=(malla.h,) * 3)
    verts += malla.origen + 0.5 * malla.h - malla.h  # centro del voxel, menos el relleno
    m = trimesh.Trimesh(verts, caras, process=True)
    m.fix_normals()
    if taubin:
        trimesh.smoothing.filter_taubin(m, iterations=taubin)
    return m


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("caso")
    ap.add_argument("--perfil", default="pico04")
    ap.add_argument("--voxel", type=float, help="lado del voxel (mm); pisa el del caso")
    ap.add_argument("--iter", type=int, help="iteraciones maximas; pisa el del caso")
    ap.add_argument("--volfrac", type=float, help="fraccion de volumen; pisa el del caso")
    args = ap.parse_args()

    import trimesh
    caso = json.load(open(args.caso))
    nombre = caso["nombre"]
    h = args.voxel or caso.get("voxel", 2.0)
    volfrac = args.volfrac or caso.get("volfrac", 0.3)
    iter_max = args.iter or caso.get("iter", 80)
    linea = {"pico04": 0.45, "pico08": 0.85}.get(args.perfil, 0.45)
    # espesor minimo: el mayor entre 2 voxeles y el pedido en lineas
    rmin_mm = max(caso.get("lineas_min", 4) * linea, 1.5 * h)
    rmin_vox = rmin_mm / h
    log(f"caso {nombre}  perfil {args.perfil}  voxel {h} mm  volfrac {volfrac}  rmin {rmin_mm:.2f} mm")

    tmp = tempfile.mkdtemp()
    if "pieza_scad" in caso:
        p = caso["pieza_scad"]
        zonas = {}
        for z in ("dominio", "fija", "vacia"):
            dst = os.path.join(tmp, f"{z}.stl")
            log(f"OpenSCAD: {p}_zona_{z}")
            exportar_zona(f"{p}_zona_{z}", args.perfil, dst)
            zonas[z] = trimesh.load(dst, force="mesh")
        lo, hi = zonas["dominio"].bounds
    else:  # caja de prueba
        lo, hi = np.zeros(3), np.asarray(caso["caja"], float)
        zonas = None
    n = np.ceil((hi - lo) / h).astype(int)
    malla = simp3d.Malla(*n, h, origen=lo)
    log(f"grilla {n[0]} x {n[1]} x {n[2]} = {n.prod()} voxeles")

    centros = malla.centros()
    if zonas:
        t = time.time()
        dom = voxelizar(zonas["dominio"], centros)
        vac = voxelizar(zonas["vacia"], centros)
        fij = voxelizar(zonas["fija"], centros)
        activo = dom & ~vac
        fija = fij & activo
        log(f"voxelizado en {time.time() - t:.0f} s: activos {activo.sum()}  fijos {fija.sum()}")
    else:
        activo = np.ones(tuple(n), bool)
        fija = np.zeros(tuple(n), bool)

    usados = np.zeros(malla.nnod, bool)
    usados[malla.edof[activo.ravel()][:, ::3].ravel() // 3] = True
    if zonas is None:  # caja: apoyo en la cara x = 0, carga en el borde inferior de x = L
        xyz = malla.coords_nodos()
        n0 = np.where(np.isclose(xyz[:, 0], lo[0]))[0]
        apoyos = np.concatenate([3 * n0, 3 * n0 + 1, 3 * n0 + 2])
        nL = np.where(np.isclose(xyz[:, 0], lo[0] + n[0] * h) & np.isclose(xyz[:, 2], lo[2]))[0]
        F = np.zeros(malla.ndof)
        F[3 * nL + 2] = -caso.get("fuerza", 100.0) / len(nL)
        cargas = [F]
    else:
        apoyos, cargas = armar_cargas(malla, usados, caso)

    xPhys, info = simp3d.optimizar(malla, activo, fija, apoyos, cargas, volfrac, rmin_vox,
                                   iter_max=iter_max, informar=log)

    m = malla_salida(xPhys, malla, taubin=caso.get("taubin", 10))
    if zonas:
        # recortar al dominio y unir los husos exactos del SCAD
        m = trimesh.boolean.intersection([m, zonas["dominio"]], engine="manifold")
        m = trimesh.boolean.union([m, zonas["fija"]], engine="manifold")
    os.makedirs(os.path.join(RAIZ, "topologia"), exist_ok=True)
    salida = os.path.join(RAIZ, "topologia", f"{nombre}_{args.perfil}.stl")
    m.export(salida)
    reporte = {
        "caso": nombre, "perfil": args.perfil, "voxel_mm": h, "volfrac": volfrac,
        "rmin_mm": rmin_mm, "grilla": n.tolist(), "segundos": round(info["segundos"]),
        "iteraciones": len(info["historia"]),
        "flexibilidad_final": info["historia"][-1]["flexibilidad"],
        "volumen_cuerpo_cm3": round(m.volume / 1000, 1),
        "estanca": bool(m.is_watertight),
        "historia": info["historia"],
    }
    json.dump(reporte, open(salida.replace(".stl", ".json"), "w"), indent=1)
    log(f"listo: {salida}  volumen {m.volume / 1000:.1f} cm3 (sin restar huecos)  "
        f"estanca {m.is_watertight}  {info['segundos']:.0f} s")


if __name__ == "__main__":
    main()
