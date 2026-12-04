include <config.scad>
use <hueco_baqueta.scad>
use <utils/acople.scad>
use <utils/trigonometria.scad>

/* ============================================================
   BRIDAS (conectores tipo "sombrero" / top hat)
   Una baqueta fijada a una superficie plana (madera, MDF, pared)
   con tornillos para madera avellanados. Todas salen apoyadas en
   la cama tal como se imprimen (sin soportes).

     brida_sombrero  ala plana + acople. angulo = 90: perpendicular;
                     angulo < 90: inclinada (45, 60...). pasante = true:
                     la baqueta atraviesa la tabla (agujerear la tabla).
                     nervios = true: dos nervios de refuerzo (cargas en
                     voladizo: perchero, porta rollos de pared).
     brida_lateral   la baqueta corre paralela a la superficie, sobre un
                     sillin macizo. pasante (sigue de largo) o ciega (termina).
     brida_esquinero rincon interior de una caja: 2 caras (las dos paredes,
                     la baqueta pasa vertical por la esquina) o 3 caras
                     (paredes + piso, la baqueta termina en el piso).

   Ver tambien acople_pared() en apoyos.scad (la version simple).
   Tornillo de presion sobre la baqueta: el de config.scad (3/16" con tuerca).
   ============================================================ */

/* ---------- PARAMETROS ---------- */
_br_d_tornillo = 4.5;   // tornillo para madera (mm), igual que apoyos.scad
_br_d_cabeza   = 9;     // cabeza avellanada
_br_espesor    = 5;     // espesor del ala
_br_prof       = 40;    // profundidad del hueco de la baqueta
_br_borde      = 4;     // material entre la cabeza del tornillo y el borde del ala

function br_g() = grosor_baqueta(_diametro, _holgura, _familia_tuerca, _subtipo_tuerca, _medida_tornillo);
function br_r_h() = (_diametro + _holgura) / 2;

// Agujero para tornillo de madera que entra por +Z: avellanado en z = e, pasante hacia abajo.
module br_agujero(e = _br_espesor) {
    a = (_br_d_cabeza - _br_d_tornillo) / 2;   // alto del cono a 90 grados
    translate([0, 0, -1]) cylinder(d = _br_d_tornillo + 0.4, h = e + 2, $fn = 20);
    translate([0, 0, e - a]) cylinder(d1 = _br_d_tornillo + 0.4, d2 = _br_d_cabeza + 0.4, h = a + 0.01, $fn = 24);
    translate([0, 0, e]) cylinder(d = _br_d_cabeza + 0.4, h = 50, $fn = 24);   // cabeza libre por arriba
}

// Ala: hull de los ojos de los tornillos y del contorno extra, con los agujeros.
module br_ala(agujeros, e = _br_espesor) {
    r_ojo = _br_d_cabeza / 2 + _br_borde;
    difference() {
        hull() {
            for (p = agujeros) translate(p) cylinder(r = r_ojo, h = e, $fn = 32);
            linear_extrude(height = e) children();
        }
        for (p = agujeros) translate(p) br_agujero(e);
    }
}

/* ============================================================
   BRIDA SOMBRERO
   Ala en z = 0..espesor (contra la superficie), acople hacia +Z, inclinado
   hacia +X cuando angulo < 90. Tornillo de presion por el lado de arriba
   (azimut 180, el que queda accesible cuando esta inclinada).
   ============================================================ */
module brida_sombrero(
    angulo             = 90,     // entre la baqueta y la superficie
    pasante            = false,
    nervios            = false,
    profundidad_hueco  = _br_prof,
    n_tornillos        = 4,
    cantidad_tornillos = 1,
    profundidad_pieza  = _profundidad
) {
    e    = _br_espesor;
    g    = br_g();
    R    = g / 2;
    r_h  = br_r_h();
    th   = 90 - angulo;                          // inclinacion desde la vertical
    // fondo del hueco por el eje: el hueco no muerde el ala (ciega)
    f    = pasante ? 0 : fondo_sobre_plano(r_h, e + 1, th);
    L    = f + profundidad_hueco;
    ext  = R * tan(th) + 1;                      // el cilindro arranca debajo del ala
    r_c  = R / cos(th);                          // semieje de la huella del acople sobre el ala
    r_t  = r_c + _br_d_cabeza / 2 + 2;           // radio de los tornillos
    // perpendicular: tornillos repartidos; inclinada: atras y a los costados (lejos de donde se inclina)
    agujeros = th == 0
        ? [for (i = [0 : n_tornillos - 1]) let(a = 45 + i * 360 / n_tornillos) r_t * [cos(a), sin(a), 0]]
        : [[-r_t, 0, 0], [0, R + _br_d_cabeza / 2 + 2, 0], [0, -(R + _br_d_cabeza / 2 + 2), 0]];

    module eje() rotate([0, th, 0]) rotate([0, -90, 0]) children();   // X del acople -> eje inclinado

    difference() {
        union() {
            br_ala(agujeros) scale([r_c / R, 1]) circle(r = R, $fn = _poly_n);
            intersection() {
                eje() translate([-ext, 0, 0])
                    acople_cuerpo(
                        largo = L + ext, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                        familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                        medida_tornillo = _medida_tornillo
                    );
                translate([-500, -500, 0]) cube(1000);
            }
            // nervios en +-Y (entre los tornillos a 45 grados): mover la brida para que queden
            // del lado de la carga
            if (nervios && th == 0) {
                r_n = r_t * cos(180 / n_tornillos) + _br_d_cabeza / 2 + _br_borde - 1;   // borde del ala entre tornillos
                for (s = [-1, 1]) rotate([0, 0, s * 90])
                    rotate([90, 0, 0]) linear_extrude(height = 5, center = true)
                        polygon([[R - 1, 0], [r_n, 0], [r_n, e], [R - 1, e + 0.6 * profundidad_hueco]]);
            }
        }
        eje()
            if (pasante)
                // de x = -ext - 2 (bajo el ala) a la boca; tornillo a media altura del acople
                translate([-ext - 1, 0, 0]) acople_hueco(
                    largo = L + ext + 2, profundidad_hueco = L + ext + 3,
                    cantidad_tornillos = cantidad_tornillos,
                    posiciones = [(L / 2 + ext + 2) / (L + ext + 3)],
                    angulo_tornillo = 0, profundidad_pieza = profundidad_pieza,
                    diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
            else
                acople_hueco(
                    largo = L, profundidad_hueco = profundidad_hueco,
                    cantidad_tornillos = cantidad_tornillos, angulo_tornillo = 0,
                    profundidad_pieza = profundidad_pieza,
                    diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
        // pasante: abre tambien el ala (ext ya la cruza); recortar lo que asome bajo z = 0
        translate([-500, -500, -100]) cube([1000, 1000, 100]);
    }
}

/* ============================================================
   BRIDA LATERAL
   Baqueta paralela a la superficie, a lo largo de X. Sillin macizo
   hasta el ala (sin voladizos), dos tornillos por lado, tornillo de
   presion arriba.
   ============================================================ */
module brida_lateral(
    largo              = 50,
    pasante            = true,
    profundidad_hueco  = _br_prof,   // solo ciega
    cantidad_tornillos = 1,
    profundidad_pieza  = _profundidad
) {
    e   = _br_espesor;
    g   = br_g();
    R   = g / 2;
    y_t = R + _br_d_cabeza / 2 + 2;
    x_t = max(largo / 2 - _br_d_cabeza / 2 - _br_borde, 0);
    agujeros = [for (sx = [-1, 1], sy = [-1, 1]) [sx * x_t, sy * y_t, 0]];
    L   = pasante ? largo : max(largo, profundidad_hueco + 4);

    module tubo() translate([-L / 2, 0, R]) children();

    difference() {
        union() {
            br_ala(agujeros) square([L, g], center = true);
            hull() {
                tubo() acople_cuerpo(
                    largo = L, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
                translate([-L / 2, -R, 0]) cube([L, g, e]);
            }
        }
        tubo()
            if (pasante)
                translate([-1, 0, 0])
                    acople_hueco(
                        largo = L + 1, profundidad_hueco = L + 2,
                        cantidad_tornillos = cantidad_tornillos, angulo_tornillo = 0,
                        profundidad_pieza = profundidad_pieza,
                        diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                        familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                        medida_tornillo = _medida_tornillo
                    );
            else
                acople_hueco(
                    largo = L, profundidad_hueco = profundidad_hueco,
                    cantidad_tornillos = cantidad_tornillos, angulo_tornillo = 0,
                    profundidad_pieza = profundidad_pieza,
                    diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
    }
}

/* ============================================================
   BRIDA ESQUINERO (rincon interior de una caja)
   Paredes de la caja en x = 0 e y = 0, la pieza adentro (x, y > 0).
   La baqueta vertical (Z) queda tangente a las dos paredes.
     caras = 2: dos alas verticales, hueco pasante (baqueta de esquina).
     caras = 3: mas el piso (z = 0..espesor), hueco ciego.
   Se imprime asi como sale: alas de pie, sin soportes.
   ============================================================ */
module brida_esquinero(
    caras              = 2,
    alto               = 60,
    profundidad_hueco  = _br_prof,   // solo caras = 3
    cantidad_tornillos = 1,
    profundidad_pieza  = _profundidad
) {
    e   = _br_espesor;
    g   = br_g();
    R   = g / 2;
    c   = e + R - 3;                               // eje de la baqueta en (c, c): el acople se mete 3 mm en las alas
    w   = e + g + _br_d_cabeza + 2 * _br_borde;    // ancho de cada ala
    t   = e + g + _br_d_cabeza / 2 + _br_borde / 2;// posicion de los tornillos sobre el ala
    H   = caras == 3 ? max(alto, e + profundidad_hueco + 2) : alto;
    zs  = [H * 0.3, H * 0.75];

    module eje() translate([c, c, 0]) rotate([0, -90, 0]) children();

    difference() {
        union() {
            cube([e, w, H]);                       // ala contra la pared x = 0
            cube([w, e, H]);                       // ala contra la pared y = 0
            if (caras == 3) cube([w, w, e]);       // piso
            eje() acople_cuerpo(
                largo = H, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                medida_tornillo = _medida_tornillo
            );
        }
        // tornillos a las paredes (avellanado del lado de adentro) y al piso
        for (z = zs) {
            translate([0, t, z]) rotate([0, 90, 0]) br_agujero(e);    // Z del agujero -> +X
            translate([t, 0, z]) rotate([-90, 0, 0]) br_agujero(e);   // Z del agujero -> +Y
        }
        if (caras == 3) translate([t, t, 0]) br_agujero(e);
        // baqueta + tornillo de presion hacia la diagonal libre (azimut 45)
        eje()
            if (caras == 3)
                acople_hueco(
                    largo = H, profundidad_hueco = profundidad_hueco,
                    cantidad_tornillos = cantidad_tornillos, angulo_tornillo = 45 - 180,
                    profundidad_pieza = profundidad_pieza,
                    diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
            else
                translate([-1, 0, 0])
                    acople_hueco(
                        largo = H + 1, profundidad_hueco = H + 2,
                        cantidad_tornillos = cantidad_tornillos, angulo_tornillo = 45 - 180,
                        profundidad_pieza = profundidad_pieza,
                        diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                        familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                        medida_tornillo = _medida_tornillo
                    );
    }
}

/* ============================================================
   DEMO (como se imprimen)
   ============================================================ */
brida_sombrero();
translate([100, 0, 0]) brida_sombrero(pasante = true);
translate([200, 0, 0]) brida_sombrero(nervios = true);
translate([320, 0, 0]) brida_sombrero(angulo = 45);
translate([0, 120, 0]) brida_lateral();
translate([120, 120, 0]) brida_lateral(pasante = false);
translate([220, 100, 0]) brida_esquinero(caras = 2);
translate([320, 100, 0]) brida_esquinero(caras = 3);
