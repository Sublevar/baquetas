include <config.scad>
use <hueco_baqueta.scad>
use <utils/acople.scad>
use <utils/trigonometria.scad>
use <utils/aligerado.scad>

/* ============================================================
   DOMOS GEODESICOS CON BAQUETAS
   Icosaedro con un vertice arriba, cada cara dividida en
   `frecuencia` (2V, 3V, 4V...) y proyectada a la esfera. Se queda
   la parte con z >= corte * radio (corte = 0: media esfera).

   - domo_conector(tipo): un conector (hub) por TIPO de vertice, con
     una boca ciega por palo en su angulo fijo y un tornillo de
     presion por boca. tipo 0 = pieza central (arriba de todo).
     Los tipos salen ordenados de arriba hacia abajo.
   - domo_info(): echo de tipos de conector (cuantos imprimir) y de
     palos (cuantos y a que largo cortarlos).
   - domo_armado(): vista previa del domo entero.
   - Plan de corte: con el largo de las baquetas que se compran
     (`_domo_baqueta`, 1200 mm) domo_info reparte los palos en baquetas
     (primero el mas largo, en la primera baqueta donde entre) y dice
     cuantas baquetas hacen falta y que sale de cada una.
     radio = 0: el radio sale de la baqueta, para que de cada una salgan
     `_domo_por_baqueta` palos del largo mayor.

   LOS ANGULOS NO DEPENDEN DEL RADIO: los mismos conectores sirven
   para cualquier radio; el radio solo cambia el largo de los palos.

   Frecuencia par (2, 4) con corte = 0: media esfera exacta, la base
   cae sobre vertices. Frecuencia impar: elegir `corte` a la altura
   de una fila de vertices (domo_info avisa si la base queda irregular).

   Marco del conector: Z = normal hacia afuera de la esfera (el nodo,
   donde se cruzan los ejes de los palos, en el origen), X = hacia el
   primer palo. Para imprimir se da vuelta (cara exterior contra la
   cama, con un rebaje plano) y las bocas quedan apenas hacia arriba;
   los tornillos de presion miran hacia adentro del domo (hacia arriba
   al imprimir).
   ============================================================ */

/* ---------- PARAMETROS ---------- */
_domo_radio      = 1100;   // 2.2 m de diametro: 35 baquetas de 1200 (A + B) con ~2 cm de margen por baqueta. Radio de la esfera, al nodo de los conectores (mm); 0 = sale de la baqueta
_domo_baqueta    = 1200;   // largo de las baquetas que se compran (mm)
_domo_por_baqueta = 2;     // con radio = 0: cuantos palos del largo mayor salen de una baqueta
_domo_kerf       = 3;      // lo que se come cada corte de sierra (mm)
_domo_frecuencia = 2;      // 2V, 3V, 4V...
_domo_corte      = 0;      // base del domo en z = corte * radio (0 = media esfera)
_domo_prof       = 45;     // profundidad de cada boca
_domo_rebaje     = 2;      // plano de apoyo al imprimir (mm por encima del borde del cuerpo)

/* VERSION 2: palos de baqueta entera (1 palo por baqueta de 1200 mm). El radio sale de la
   baqueta (~2 m, domo de ~4 m de diametro). Mismos conectores que la version 1: los
   angulos no dependen del radio. Ver domo_v2_info() / domo_v2_armado().              */
_domo2_baqueta     = 1200;
_domo2_por_baqueta = 1;

/* ---------- GEOMETRIA DEL ICOSAEDRO ---------- */
_phi = (1 + sqrt(5)) / 2;
_ico_v0 = [[-1, _phi, 0], [1, _phi, 0], [-1, -_phi, 0], [1, -_phi, 0],
           [0, -1, _phi], [0, 1, _phi], [0, -1, -_phi], [0, 1, -_phi],
           [_phi, 0, -1], [_phi, 0, 1], [-_phi, 0, -1], [-_phi, 0, 1]];
_ico_f = [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11],
          [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
          [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
          [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]];
// girar en X para que el vertice 5 (0, 1, phi) quede arriba
function geo_rot_x(p, a) = [p[0], p[1] * cos(a) - p[2] * sin(a), p[1] * sin(a) + p[2] * cos(a)];
function geo_unit(v) = v / norm(v);
_ico_v = [for (p = _ico_v0) geo_unit(geo_rot_x(p, atan(1 / _phi)))];

/* ---------- UTILIDADES ---------- */
// orden por la primera componente: [[clave, valor], ...]
function geo_ordenar(v) = len(v) <= 1 ? v
    : let(p = v[floor(len(v) / 2)][0])
      concat(geo_ordenar([for (x = v) if (x[0] < p) x]),
             [for (x = v) if (x[0] == p) x],
             geo_ordenar([for (x = v) if (x[0] > p) x]));
function geo_ordenar_num(v) = [for (x = geo_ordenar([for (y = v) [y]])) x[0]];
function geo_uniq(pts) =
    [for (i = [0 : len(pts) - 1])
        if (len([for (j = [0 : 1 : i - 1]) if (norm(pts[j] - pts[i]) < 1e-6) 1]) == 0) pts[i]];
function geo_indice(p, V) = [for (i = [0 : len(V) - 1]) if (norm(V[i] - p) < 1e-6) i][0];

/* ---------- ESFERA GEODESICA (radio 1) ---------- */
function geo_bary(f, n, i, j) =
    geo_unit((i * _ico_v[f[0]] + j * _ico_v[f[1]] + (n - i - j) * _ico_v[f[2]]) / n);
function geo_vertices(n) =
    geo_uniq([for (f = _ico_f) for (i = [0 : n]) for (j = [0 : n - i]) geo_bary(f, n, i, j)]);
// cada arista pertenece a un solo triangulo "hacia arriba" (i, j), (i+1, j), (i, j+1)
function geo_aristas(n, V) =
    let(crudas = [for (f = _ico_f) for (i = [0 : n - 1]) for (j = [0 : n - 1 - i])
                     each [[geo_bary(f, n, i, j), geo_bary(f, n, i + 1, j)],
                           [geo_bary(f, n, i, j), geo_bary(f, n, i, j + 1)],
                           [geo_bary(f, n, i + 1, j), geo_bary(f, n, i, j + 1)]]],
        pares  = [for (e = crudas) let(a = geo_indice(e[0], V), b = geo_indice(e[1], V)) [min(a, b), max(a, b)]])
    [for (k = [0 : len(pares) - 1])
        if (len([for (m = [0 : 1 : k - 1]) if (pares[m] == pares[k]) 1]) == 0) pares[k]];

function sum_lista(v) = len(v) == 0 ? 0 : v[0] + sum_lista([for (k = [1 : 1 : len(v) - 1]) v[k]]);
function str_lista(v, sep = " + ") =
    len(v) == 0 ? "" : len(v) == 1 ? v[0] : str(v[0], sep, str_lista([for (k = [1 : len(v) - 1]) v[k]], sep));

/* ---------- DOMO ----------
   domo_datos -> [V (todos los vertices, radio 1), D (indices del domo, de arriba
   hacia abajo), E (aristas del domo, pares de indices)]                          */
function domo_datos(n = _domo_frecuencia, corte = _domo_corte) =
    let(V  = geo_vertices(n),
        E  = geo_aristas(n, V),
        z0 = corte - 1e-6,
        D  = [for (p = geo_ordenar([for (i = [0 : len(V) - 1]) if (V[i][2] >= z0) [-V[i][2], i]])) p[1]],
        Ed = [for (e = E) if (V[e[0]][2] >= z0 && V[e[1]][2] >= z0) e])
    [V, D, Ed];

function domo_vecinos(dm, i) = [for (e = dm[2]) if (e[0] == i) e[1] else if (e[1] == i) e[0]];
function domo_dirs(dm, i) = [for (j = domo_vecinos(dm, i)) geo_unit(dm[0][j] - dm[0][i])];
// firma de un vertice: cantidad de palos + angulos entre todos los pares (0.1 grado)
function domo_firma(dm, i) =
    let(d = domo_dirs(dm, i), m = len(d))
    [m, geo_ordenar_num([for (a = [0 : m - 1]) for (b = [a + 1 : 1 : m - 1])
                             round(acos(max(-1, min(1, d[a] * d[b]))) * 10) / 10])];
// tipos de conector: [[vertice representativo, cantidad, firma], ...] de arriba hacia abajo
function domo_tipos(dm) =
    let(D = dm[1], F = [for (i = D) domo_firma(dm, i)])
    [for (k = [0 : len(D) - 1])
        if (len([for (m = [0 : 1 : k - 1]) if (F[m] == F[k]) 1]) == 0)
            [D[k], len([for (x = F) if (x == F[k]) 1]), F[k]]];
function domo_tipo_de(dm, T, i) =
    let(f = domo_firma(dm, i)) [for (k = [0 : len(T) - 1]) if (T[k][2] == f) k][0];
// angulo minimo entre dos palos de un mismo conector, en todo el domo
function domo_ang_min(T) = min([for (t = T) min(t[2][1])]);
// nodo -> fondo de cada boca, igual en todos los conectores (los palos se cortan con una sola cuenta)
function domo_fondo(T, pared = _pared_min) =
    fondo_minimo((_diametro + _holgura) / 2, pared, domo_ang_min(T));
// marco del conector: [X, Y, N]
function domo_marco(dm, i) =
    let(N  = geo_unit(dm[0][i]),
        d0 = domo_dirs(dm, i)[0],
        X  = geo_unit(d0 - (d0 * N) * N))
    [X, cross(N, X), N];

/* ============================================================
   CONECTOR
   ============================================================ */
module domo_conector_dm(dm, T, tipo, impresion = true, detalle = true,
                        profundidad_hueco = _domo_prof, pared = _pared_min,
                        angulo_tornillo = 180,      // 180: tornillo hacia adentro del domo
                        profundidad_pieza = _profundidad,
                        aligerado = _aligerado) {   // "no" | "huso": camisas finas + lobulo (SIN PROBAR)
    assert(tipo < len(T), str("domo_conector: tipo ", tipo, " no existe (hay ", len(T), ")"));
    i    = T[tipo][0];
    M    = domo_marco(dm, i);
    dirs = [for (d = domo_dirs(dm, i)) [d * M[0], d * M[1], d * M[2]]];
    g    = grosor_baqueta(_diametro, _holgura, _familia_tuerca, _subtipo_tuerca, _medida_tornillo);
    f    = domo_fondo(T, pared);
    boca = f + profundidad_hueco;
    pared = pared_manga(_diametro + _holgura, profundidad_hueco, _ancho_linea, _pared_manga);
    // nudo central: macizo Ø g, o con aligerado un nudo de Ø manga + 2 paredes
    d_nudo = aligerado == "no" ? g : grosor_manga(_diametro, _holgura, pared) + 2 * pared;

    module boca_en(d) rotate([0, 0, atan2(d[1], d[0])]) rotate([0, -asin(d[2]), 0]) children();

    module pieza()
        difference() {
            union() {
                sphere(d = d_nudo, $fn = aligerado == "no" ? 2 * _poly_n : 64);
                for (d = dirs) boca_en(d)
                    acople_cuerpo(
                        largo = boca, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                        familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                        medida_tornillo = _medida_tornillo,
                        aligerado = aligerado, pared = pared, profundidad_hueco = profundidad_hueco,
                        cantidad_tornillos = 1, angulo_tornillo = angulo_tornillo
                    );
            }
            if (detalle)
                for (d = dirs) boca_en(d)
                    acople_hueco(
                        largo = boca, profundidad_hueco = profundidad_hueco,
                        cantidad_tornillos = 1, angulo_tornillo = angulo_tornillo,
                        profundidad_pieza = profundidad_pieza,
                        diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                        familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                        medida_tornillo = _medida_tornillo
                    );
        }

    // impresion: cara exterior contra la cama, con un rebaje plano para apoyar
    if (impresion) {
        // el rebaje se mide desde el exterior del nudo (cara de afuera del domo)
        z = d_nudo / 2 - _domo_rebaje;
        translate([0, 0, z]) intersection() {
            rotate([180, 0, 0]) pieza();
            translate([-2 * boca, -2 * boca, -z]) cube(4 * boca);
        }
    } else
        pieza();
}

module domo_conector(tipo = 0, frecuencia = _domo_frecuencia, corte = _domo_corte,
                     impresion = true, profundidad_hueco = _domo_prof, angulo_tornillo = 180,
                     aligerado = _aligerado) {
    dm = domo_datos(frecuencia, corte);
    domo_conector_dm(dm, domo_tipos(dm), tipo, impresion = impresion,
                     profundidad_hueco = profundidad_hueco, angulo_tornillo = angulo_tornillo,
                     aligerado = aligerado);
}

/* ---------- RADIO Y PLAN DE CORTE ---------- */
// cuerdas (radio 1) de todas las aristas del domo
function domo_cuerdas(dm) = [for (e = dm[2]) norm(dm[0][e[0]] - dm[0][e[1]])];
// radio = 0: el palo mas largo (cortado) ocupa 1/por_baqueta de la baqueta
function domo_radio(radio, dm, f, baqueta = _domo_baqueta, por_baqueta = _domo_por_baqueta,
                    kerf = _domo_kerf) =
    radio > 0 ? radio
              : ((baqueta - (por_baqueta - 1) * kerf) / por_baqueta + 2 * f) / max(domo_cuerdas(dm));

/* Primero el mas grande en la primera baqueta donde entra (first fit decreasing).
   piezas: [[largo, tipo], ...] de mayor a menor. Cada pieza consume largo + kerf;
   la baqueta tiene baqueta + kerf (el ultimo corte no hace falta).
   Devuelve [[sobrante, [tipos...]], ...], una entrada por baqueta.          */
function domo_ffd(piezas, baqueta, kerf, bins = []) =
    len(piezas) == 0 ? bins
    : let(p     = piezas[0][0] + kerf,
          libre = [for (b = [0 : 1 : len(bins) - 1]) if (bins[b][0] >= p - 1e-6) b],
          resto = [for (k = [1 : 1 : len(piezas) - 1]) piezas[k]])
      domo_ffd(resto, baqueta, kerf,
               len(libre) == 0
                   ? concat(bins, [[baqueta + kerf - p, [piezas[0][1]]]])
                   : [for (b = [0 : len(bins) - 1])
                         b == libre[0] ? [bins[b][0] - p, concat(bins[b][1], [piezas[0][1]])] : bins[b]]);

/* ============================================================
   LISTA DE CORTE Y DE IMPRESION
   ============================================================ */
module domo_info(radio = _domo_radio, frecuencia = _domo_frecuencia, corte = _domo_corte,
                 baqueta = _domo_baqueta, por_baqueta = _domo_por_baqueta, kerf = _domo_kerf,
                 pared = _pared_min) {
    dm = domo_datos(frecuencia, corte);
    V  = dm[0];
    T  = domo_tipos(dm);
    f  = domo_fondo(T, pared);
    R  = domo_radio(radio, dm, f, baqueta, por_baqueta, kerf);
    cuerdas = [for (c = domo_cuerdas(dm)) round(R * c * 10) / 10];
    largos  = geo_ordenar_num([for (k = [0 : len(cuerdas) - 1])
                                   if (len([for (m = [0 : 1 : k - 1]) if (cuerdas[m] == cuerdas[k]) 1]) == 0)
                                       cuerdas[k]]);
    en_base = len([for (i = dm[1]) if (abs(V[i][2] - corte) < 1e-6) 1]);

    echo(str("DOMO ", frecuencia, "V, radio ", r1(R), " mm", radio > 0 ? "" : str(" (sale de baquetas de ",
             baqueta, " mm, ", por_baqueta, " palos mayores por baqueta)"),
             ", diametro ", r1(2 * R), " mm, corte ", corte, ": ",
             len(dm[1]), " conectores, ", len(dm[2]), " palos. Nodo -> fondo de boca ", r1(f),
             " mm (angulo minimo entre palos ", domo_ang_min(T), " grados)"));
    for (k = [0 : len(T) - 1])
        echo(str("  conector tipo ", k, ": imprimir ", T[k][1], " (", T[k][2][0], " bocas)",
                 k == 0 ? "  <- pieza central" : ""));
    for (k = [0 : len(largos) - 1])
        echo(str("  palo ", chr(65 + k), ": ", len([for (c = cuerdas) if (c == largos[k]) 1]),
                 " unidades, entre nodos ", largos[k], " mm -> CORTAR a ", r1(largos[k] - 2 * f), " mm"));

    // plan de corte (largos de corte, de mayor a menor)
    piezas = [for (x = geo_ordenar([for (c = cuerdas)
                  let(k = [for (q = [0 : len(largos) - 1]) if (largos[q] == c) q][0])
                  [-(c - 2 * f), k]])) [-x[0], x[1]]];
    largas = [for (p = piezas) if (p[0] > baqueta + 0.1) p];   // 0.1: redondeo de radio = 0
    if (len(largas) > 0)
        echo(str("ADVERTENCIA domo: ", len(largas), " palos miden mas que la baqueta (", baqueta,
                 " mm): bajar el radio o usar baquetas mas largas"));
    else {
        plan  = domo_ffd(piezas, baqueta, kerf);
        // patrones distintos de corte (tipos ordenados), con cuantas baquetas usan cada uno
        pats  = [for (b = plan) geo_ordenar_num(b[1])];
        unic  = [for (k = [0 : len(pats) - 1])
                    if (len([for (m = [0 : 1 : k - 1]) if (pats[m] == pats[k]) 1]) == 0) k];
        sobra = [for (b = plan) max(0, b[0] - kerf)];   // si entra justo, el ultimo corte no se hace
        echo(str("  PLAN DE CORTE: baquetas de ", baqueta, " mm (sierra ", kerf, " mm) -> COMPRAR ",
                 len(plan), " baquetas (desperdicio total ", r1(sum_lista(sobra)), " mm)"));
        for (k = unic)
            echo(str("    ", len([for (p = pats) if (p == pats[k]) 1]), " x baqueta -> ",
                     str_lista([for (t = pats[k]) chr(65 + t)]), "  (sobran ", r1(sobra[k]), " mm)"));
    }
    if (en_base == 0)
        echo(str("ADVERTENCIA domo: ningun vertice en el plano de corte (", corte,
                 "); la base queda irregular. Probar otro corte o frecuencia par con corte = 0"));
}

/* ============================================================
   ARMADO (vista previa; colores por tipo, baquetas en gris)
   detalle = false: conectores sin huecos (mucho mas rapido)
   ============================================================ */
module domo_armado(radio = _domo_radio, frecuencia = _domo_frecuencia, corte = _domo_corte,
                   baqueta = _domo_baqueta, por_baqueta = _domo_por_baqueta, detalle = false) {
    dm = domo_datos(frecuencia, corte);
    V  = dm[0];
    T  = domo_tipos(dm);
    f  = domo_fondo(T);
    R  = domo_radio(radio, dm, f, baqueta, por_baqueta);
    colores = ["tomato", "gold", "yellowgreen", "deepskyblue", "orchid", "orange", "turquoise", "khaki"];

    domo_info(radio, frecuencia, corte, baqueta, por_baqueta);
    for (i = dm[1]) {
        M = domo_marco(dm, i);
        P = R * V[i];
        k = domo_tipo_de(dm, T, i);
        color(colores[k % len(colores)])
            multmatrix([[M[0][0], M[1][0], M[2][0], P[0]],
                        [M[0][1], M[1][1], M[2][1], P[1]],
                        [M[0][2], M[1][2], M[2][2], P[2]],
                        [0, 0, 0, 1]])
                domo_conector_dm(dm, T, k, impresion = false, detalle = detalle);
    }
    for (e = dm[2]) {
        a = R * V[e[0]];
        b = R * V[e[1]];
        d = geo_unit(b - a);
        % translate(a + f * d) rotate([0, acos(d[2]), atan2(d[1], d[0])])
            cylinder(d = _diametro, h = norm(b - a) - 2 * f, $fn = 16);
    }
}

/* ---------- VERSION 2: palos de 120 cm ---------- */
module domo_v2_info(frecuencia = _domo_frecuencia, corte = _domo_corte) {
    domo_info(0, frecuencia, corte, _domo2_baqueta, _domo2_por_baqueta);
}
module domo_v2_armado(frecuencia = _domo_frecuencia, corte = _domo_corte, detalle = false) {
    domo_armado(0, frecuencia, corte, _domo2_baqueta, _domo2_por_baqueta, detalle);
}

/* ============================================================
   DEMO
   ============================================================ */
// version 1 (por defecto): 2.2 m de diametro
domo_armado();
// version 2: palos de baqueta entera de 120 cm (~4 m de diametro)
translate([0, 4500, 0]) domo_v2_armado();

// conectores como se imprimen
_dm_demo = domo_datos();
_T_demo  = domo_tipos(_dm_demo);
for (k = [0 : len(_T_demo) - 1])
    translate([1400 + 200 * k, 0, 0]) domo_conector_dm(_dm_demo, _T_demo, k);
