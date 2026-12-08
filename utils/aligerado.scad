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
