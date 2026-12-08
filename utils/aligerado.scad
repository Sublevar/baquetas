/* ============================================================
   ALIGERADO DE ACOPLES (reglas analiticas + geometria comun)
   Investigacion y supuestos: investigaciones/aligerar_acoples.md

   Idea: el cuerpo macizo de hoy (Ø grosor_baqueta, ~46 mm para palo
   de 24) se reemplaza por
     - una MANGA fina (pared = n perimetros x ancho de linea) en todo
       el largo, y
     - un LOBULO por tornillo que llega al exterior de siempre
       (g/2), todo envuelto en un hull: el HUSO (seccion ovalada que se
       afina hasta la manga, liso, sin escalones).
   La cara del lobulo queda a g/2: el tornillo, la tuerca y el
   avellanado quedan en el mismo lugar y con el mismo largo.
   En las juntas el puente se vacia por dentro ("huso") o se reemplaza
   por almas en cruz ("anillo", esqueleto) (hull_aligerado).

   SUPUESTOS (PLA, sin validar con impresiones; calibrar):
     F_tornillo_al : fuerza radial del tornillo de presion sobre el palo (N)
     sigma_al      : tension admisible del PLA impreso (MPa = N/mm2),
                     conservadora (union entre capas ~ la mitad del material)
     M_puente_al   : momento de diseno en el puente entre dos palos (N*mm)
     pared_min_al  : pared minima absoluta de la manga (mm), antes de
                     redondear a multiplo del ancho de linea
     flujo         : caudal volumetrico real de la impresora (mm3/s)
   ============================================================ */

F_tornillo_al = 300;      // N
sigma_al      = 20;       // N/mm2 (PLA)
M_puente_al   = 15000;    // N*mm (15 N*m: unos 5 kg colgados a 30 cm)
pared_min_al  = 3.5;      // mm

// ---------- reglas de pared ----------
// Redondea hacia arriba a un multiplo del ancho de linea: una pared
// hecha solo de perimetros no lleva relleno (mas rapida y mas fuerte).
function pared_min_linea(ancho_linea, minimo = pared_min_al) =
    ceil(minimo / ancho_linea - 1e-6) * ancho_linea;

// Anillo de radio medio R y largo b con una carga puntual F (tornillo
// de presion; la reaccion del palo del lado opuesto). Momento maximo
// en el punto de carga M ~ F*R/pi (anillo con dos cargas diametrales).
// sigma = 6M/(b t^2)  ->  t = sqrt(6M/(b*sigma))
function pared_anillo(F, R, b, sigma = sigma_al) =
    sqrt(6 * (F * R / PI) / (b * sigma));

// Alma (placa) del puente entre dos palos, de alto h, a flexion:
// sigma = 6M/(e h^2)  ->  e = 6M/(h^2*sigma)
function alma_min(M, h, sigma = sigma_al) = 6 * M / (h * h * sigma);

// Pared de la manga: la mayor entre la regla de flexion y la minima
// absoluta, redondeada a multiplo de linea. forzada > 0 la pisa.
function pared_manga(d_int, largo, ancho_linea, forzada = 0,
                     F = F_tornillo_al, sigma = sigma_al) =
    forzada > 0 ? forzada :
    let(t0 = pared_anillo(F, d_int / 2 + pared_min_al / 2, largo, sigma))
    pared_min_linea(ancho_linea, max(t0, pared_min_al));

// Alma del puente: la regla de flexion o la pared, la mayor, a multiplo de linea.
function alma_puente(h, pared, ancho_linea, forzada = 0,
                     M = M_puente_al, sigma = sigma_al) =
    forzada > 0 ? forzada :
    pared_min_linea(ancho_linea, max(alma_min(M, h, sigma), pared));

// tiempo aproximado solo por volumen (no cuenta viajes ni capas)
function minutos_aprox(vol_mm3, flujo) = vol_mm3 / flujo / 60;

// angulos de los tornillos (misma convencion que distribuir_radial en
// hueco_baqueta.scad: rotate([angulo + i*paso, 0, 0]) sobre el eje X)
function angulos_tornillos(cantidad, angulo = 0) =
    cantidad < 1 ? [] : [for (i = [0 : cantidad - 1]) angulo + i * 360 / cantidad];

/* ------------------------------------------------------------
   HUSO (eje X, desde x = 0 hasta x = largo)
   El anillo de la version anterior solo servia para darle profundidad
   al tornillo (tuerca adentro, cabeza afuera); eso hace falta en la
   direccion de cada tornillo, no en 360 grados. El huso es
     hull( manga Ø D a todo el largo,
           un LOBULO por tornillo en cada estacion )
   El lobulo es un cilindro radial Ø w desde el hueco (d_/2) hasta g/2:
   su cara exterior queda plana y a g/2 (apoyo de la cabeza, mismo
   tornillo de siempre). Al ser convexo sale liso: seccion ovalada con
   2 tornillos opuestos, huevo con 1, triangulo redondeado con 3, y se
   afina sin escalones hasta la manga en las puntas.
     d_         : diametro del hueco (diametro + holgura)
     D          : diametro exterior de la manga fina
     g          : grosor_baqueta (alcance del lobulo)
     w          : ancho del lobulo (ancho_anillo en hueco_baqueta.scad)
     estaciones : x de cada anillo de tornillos
     angulos    : angulos de los tornillos (angulos_tornillos)
   ------------------------------------------------------------ */
module huso(largo, d_, D, g, w, estaciones, angulos, fn = 64) {
    hull() {
        rotate([0, 90, 0]) cylinder(d = D, h = largo, $fn = fn);
        for (x = estaciones, a = angulos)
            translate([x, 0, 0]) rotate([a, 0, 0]) translate([0, 0, d_ / 2])
                cylinder(d = w, h = g / 2 - d_ / 2, $fn = fn);
    }
}

/* ------------------------------------------------------------
   CUERPO LIVIANO: el huso, con dos variantes que pide hull_aligerado
   en las juntas (variables especiales, se propagan a los hijos):
     $al_interior = true -> el huso achicado en pared por todos lados
                            (lo que se vacia del puente)
     $al_nucleo   = true -> el huso tal cual (lo que se conserva)
   ------------------------------------------------------------ */
module cuerpo_liviano(largo, d_, D, g, w, estaciones, angulos, pared, fn = 64) {
    if (!is_undef($al_interior) && $al_interior)
        translate([pared, 0, 0])
            huso(largo - 2 * pared, d_ - 2 * pared, max(D - 2 * pared, 0.1), g - 2 * pared,
                 max(w - 2 * pared, 0.1), [for (x = estaciones) x - pared], angulos, fn);
    else
        huso(largo, d_, D, g, w, estaciones, angulos, fn);
}

/* ------------------------------------------------------------
   HULL ALIGERADO (juntas)
   "no"     : hull() de los hijos, como siempre (bloque macizo).
   "huso"   : exterior = hull() de los husos (liso); se vacia el hull de
              los husos interiores menos los husos: queda hueco solo el
              puente, con piel de espesor pared. Cavidad cerrada.
   "anillo" : (esqueleto) los husos + una placa (alma) por cada normal:
              hull de la rebanada de espesor alma de cada hijo en el
              plano por el origen con esa normal. Por defecto en cruz.
   Los huecos de las baquetas se restan despues, como siempre.
   ------------------------------------------------------------ */
module _placa_al(n, e) {
    rotate([0, acos(n[2] / norm(n)), atan2(n[1], n[0])])
        cube([2000, 2000, e], center = true);
}

module hull_aligerado(modo = "no", alma = 4, normales = [[0, 0, 1], [0, 1, 0]]) {
    if (modo == "no") {
        hull() children();
    } else if (modo == "huso") {
        difference() {
            hull() children();
            difference() {
                hull() let($al_interior = true) children();
                let($al_nucleo = true) children();
            }
        }
    } else {
        children();
        for (n = normales)
            hull() for (i = [0 : $children - 1])
                intersection() { children(i); _placa_al(n, alma); }
    }
}

/* ------------------------------------------------------------
   PERFORACIONES EN BURBUJA (corte limpio por CSG, sin mallas)
   Referentes: patrones de Turing (manchas) y colecciones de burbujas:
   tamanos variados pero repartidos parejo, las chicas llenan los
   huecos que dejan las grandes.
   Relleno adaptativo en 2D (plano XZ):
     - candidatos al azar (semilla fija) dentro de un poligono convexo P
       (contorno de la pieza, antihorario)
     - cada candidato pide un radio rf del campo: de r_min junto a las
       zonas excluidas (tornillos) a r_max a distancia L, +-var por ruido
     - se acepta con r = min(rf, lugar libre / alargamiento) si r >= r_min;
       el lugar libre respeta el borde, las exclusiones y un nervio con
       las burbujas ya puestas (el nervio engrosa junto a los tornillos)
     - elipse alargada hasta 1 + alarg junto al contorno, con el eje mayor
       paralelo al borde mas cercano (sigue el contorno, como una vena);
       un poco mas alargadas lejos de `centro`
   Exclusiones: segmentos [[a, b, radio], ...] (ej. el eje de cada tornillo).
   Resultado: [[x, z, r, angulo, alargamiento], ...]
   ------------------------------------------------------------ */
function _seg2(p, a, b) =
    let(ab = b - a, t = max(0, min(1, (p - a) * ab / (ab * ab)))) norm(p - (a + t * ab));

// distancia con signo al poligono convexo antihorario (positiva adentro)
function _poli_dist(p, P) =
    min([for (i = [0 : len(P) - 1])
            let(a = P[i], e = P[(i + 1) % len(P)] - a)
            (e[0] * (p[1] - a[1]) - e[1] * (p[0] - a[0])) / norm(e)]);

function _ondas2(n, frec, sem) =
    let(r = rands(0, 1, 2 * n, sem))
    [for (i = [0 : n - 1]) [360 * frec * [cos(360 * r[2 * i]), sin(360 * r[2 * i])], 360 * r[2 * i + 1]]];

function _ruido2(p, o) = [for (k = o) sin(k[0] * p + k[1])] * [for (k = o) 1] / sqrt(len(o) / 2);

function _suave(x) = x <= 0 ? 0 : x >= 1 ? 1 : x * x * (3 - 2 * x);

// radio de una elipse (semiejes el*r y r, eje mayor a `ang`) en la direccion phi, por unidad de r
function _f_elipse(el, ang, phi) = let(c = cos(phi - ang), s = sin(phi - ang)) el / sqrt(c * c + el * el * s * s);

function _burb(cand, i, acc, P, excl, borde, r_min, r_max, nervio, L, centro, o, alarg, var, crece = 0.8) =
    i >= len(cand) ? acc :
    let(p  = cand[i],
        dE = min([for (e = excl) _seg2(p, e[0], e[1]) - e[2]]),
        nv = nervio * (1 + crece * (1 - _suave(dE / L))),
        // borde mas cercano: la elipse se alinea con el (sigue el contorno, como una vena)
        dl = [for (k = [0 : len(P) - 1])
                 let(a = P[k], e = P[(k + 1) % len(P)] - a)
                 (e[0] * (p[1] - a[1]) - e[1] * (p[0] - a[0])) / norm(e)],
        dP = min(dl),
        k0 = [for (k = [0 : len(dl) - 1]) if (dl[k] == dP) k][0],
        eb = P[(k0 + 1) % len(P)] - P[k0],
        ang = atan2(eb[1], eb[0]),
        el = 1 + alarg * (1 - _suave((dP - borde) / 12)) + 0.15 * _suave(norm(p - centro) / 40),
        rf = _rf(dE, p, r_min, r_max, L, o, var),
        // contorno: funcion de soporte de la elipse contra cada lado (exacta en un convexo)
        rP = min([for (k = [0 : len(P) - 1])
                     let(e = P[(k + 1) % len(P)] - P[k], n = [-e[1], e[0]] / norm(e),
                         nu = n * [cos(ang), sin(ang)], nw = n * [-sin(ang), cos(ang)])
                     (dl[k] - borde) / sqrt(el * el * nu * nu + nw * nw)]),
        // otras burbujas: radio de cada elipse en la direccion de la otra. Es aproximado
        // (subestima el acercamiento entre elipses alargadas): +0.3 mm de margen
        rB = len(acc) == 0 ? 1e9 :
             min([for (q = acc)
                     let(d = [q[0], q[1]] - p, phi = atan2(d[1], d[0]))
                     (norm(d) - q[2] * _f_elipse(q[4], q[3], phi + 180) - nv - 0.3) / _f_elipse(el, ang, phi)]),
        r  = min(rf, rP, dE / el, rB),
        nuevo = r >= r_min ? [[p[0], p[1], r, ang, el]] : [])
    _burb(cand, i + 1, concat(acc, nuevo), P, excl, borde, r_min, r_max, nervio, L, centro, o,
          alarg, var, crece);

// radio pedido: de r_min (junto a los tornillos) a r_max (a L o mas), +-var por ruido;
// con piso en 1.2 r_min para que el ruido no deje vacias las zonas de burbujas chicas
function _rf(dE, p, r_min, r_max, L, o, var) =
    max(1.2 * r_min, (r_min + (r_max - r_min) * _suave(dE / L)) * (1 + var * _ruido2(p, o)));

function _qs_al(v) = len(v) <= 1 ? v :
    let(p = v[floor(len(v) / 2)][0])
    concat(_qs_al([for (e = v) if (e[0] < p) e]), [for (e = v) if (e[0] == p) e],
           _qs_al([for (e = v) if (e[0] > p) e]));

// los candidatos se prueban de mayor a menor radio pedido (como se acomodan las
// burbujas): primero las grandes donde el campo lo permite, despues las chicas
// crece: cuanto engrosa el nervio junto a las exclusiones (0.8 = hasta 1.8 veces)
function burbujas(P, excl, n_cand = 1500, r_min = 2.5, r_max = 9, nervio = 2.5, L = 10,
                  borde = 4, centro = [0, 0], semilla = 1, alarg = 0.7, var = 0.25, crece = 0.8) =
    let(lo = [min([for (q = P) q[0]]), min([for (q = P) q[1]])],
        hi = [max([for (q = P) q[0]]), max([for (q = P) q[1]])],
        c  = rands(0, 1, 2 * n_cand, semilla),
        o  = _ondas2(5, 1 / 30, semilla + 1),
        crudo = [for (i = [0 : n_cand - 1]) lo + [c[2 * i] * (hi[0] - lo[0]), c[2 * i + 1] * (hi[1] - lo[1])]],
        cand = [for (e = _qs_al([for (p = crudo)
                    if (_poli_dist(p, P) > borde)
                    let(dE = min([for (x = excl) _seg2(p, x[0], x[1]) - x[2]]))
                    [-_rf(dE, p, r_min, r_max, L, o, var), p]]))
                e[1]])
    _burb(cand, 0, [], P, excl, borde, r_min, r_max, nervio, L, centro, o, alarg, var, crece);

/* Relleno "maximo primero" (alivianado extremo): en cada paso se pone la burbuja mas
   grande que entra en todo el contorno (como se acomoda una espuma) y se actualiza el
   lugar de cada candidato solo contra la ultima. Deja muchos menos intersticios que
   `burbujas` (que prueba los candidatos en un orden fijo). Mismo formato de salida.
   Candidato: [p, angulo, alargamiento, nervio local, radio posible]                   */
function _burb_max(C, acc, n_max, r_min) =
    len(acc) >= n_max ? acc :
    let(rmax = max([for (c = C) c[4]]))
    rmax < r_min ? acc :
    let(k  = [for (i = [0 : len(C) - 1]) if (C[i][4] == rmax) i][0],
        b  = [C[k][0][0], C[k][0][1], rmax, C[k][1], C[k][2]],
        C2 = [for (i = [0 : len(C) - 1])
                 let(c = C[i], d = [b[0], b[1]] - c[0], phi = atan2(d[1], d[0]),
                     lim = (norm(d) - b[2] * _f_elipse(b[4], b[3], phi + 180) - c[3] - 0.3)
                           / _f_elipse(c[2], c[1], phi))
                 [c[0], c[1], c[2], c[3], i == k ? 0 : min(c[4], lim)]])
    _burb_max(C2, concat(acc, [b]), n_max, r_min);

function burbujas_densas(P, excl, n_cand = 2000, r_min = 2, r_max = 12, nervio = 2, L = 6,
                         borde = 2.5, centro = [0, 0], semilla = 1, alarg = 0.7, var = 0.25,
                         crece = 0.3, n_max = 120) =
    let(lo = [min([for (q = P) q[0]]), min([for (q = P) q[1]])],
        hi = [max([for (q = P) q[0]]), max([for (q = P) q[1]])],
        c  = rands(0, 1, 2 * n_cand, semilla),
        o  = _ondas2(5, 1 / 30, semilla + 1),
        C  = [for (i = [0 : n_cand - 1])
                 let(p  = lo + [c[2 * i] * (hi[0] - lo[0]), c[2 * i + 1] * (hi[1] - lo[1])],
                     dl = [for (k = [0 : len(P) - 1])
                              let(a = P[k], e = P[(k + 1) % len(P)] - a)
                              (e[0] * (p[1] - a[1]) - e[1] * (p[0] - a[0])) / norm(e)],
                     dP = min(dl))
                 if (dP > borde + r_min)
                 let(k0 = [for (k = [0 : len(dl) - 1]) if (dl[k] == dP) k][0],
                     eb = P[(k0 + 1) % len(P)] - P[k0],
                     ang = atan2(eb[1], eb[0]),
                     el = 1 + alarg * (1 - _suave((dP - borde) / 12)) + 0.15 * _suave(norm(p - centro) / 40),
                     dE = min([for (e = excl) _seg2(p, e[0], e[1]) - e[2]]),
                     nv = nervio * (1 + crece * (1 - _suave(dE / L))),
                     rP = min([for (k = [0 : len(P) - 1])
                                  let(e = P[(k + 1) % len(P)] - P[k], n = [-e[1], e[0]] / norm(e),
                                      nu = n * [cos(ang), sin(ang)], nw = n * [-sin(ang), cos(ang)])
                                  (dl[k] - borde) / sqrt(el * el * nu * nu + nw * nw)]),
                     r0 = min(_rf(dE, p, r_min, r_max, L, o, var), rP, dE / el))
                 [p, ang, el, nv, r0]])
    _burb_max(C, [], n_max, r_min);

// perforaciones pasantes en Y con chaflan de 45 grados en las dos caras (y = +-y_cara)
module perforaciones_y(B, y_cara, chaflan = 0.8, largo = 400, fn = 48) {
    module elipse(b, extra) rotate(b[3]) scale([b[4], 1]) circle(r = b[2] + extra, $fn = fn);
    for (b = B)
        translate([b[0], 0, b[1]]) rotate([90, 0, 0]) {   // 2D (u, v) -> (x, z); extrusion en Y
            linear_extrude(height = largo, center = true) elipse(b, 0);
            for (s = [-1, 1]) hull() {
                translate([0, 0, s * (y_cara - chaflan)]) linear_extrude(height = 0.01, center = true) elipse(b, 0);
                translate([0, 0, s * (y_cara + 0.5)]) linear_extrude(height = 0.01, center = true) elipse(b, chaflan + 0.5);
            }
        }
}

