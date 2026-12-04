include <config.scad>
use <hueco_baqueta.scad>
use <utils/acople.scad>
use <utils/trigonometria.scad>

/* ============================================================
   TRIPODE REBATIBLE (tipo pie de luz)
   Poste central y patas: baquetas. Tirantes: metal (planchuela o varilla).

        poste
          |
     [collar_deslizante]--o tapa_pata           o = tornillo pasante
          |                 \  pata               (bisagra)
          |                  \
     [collar_tope]--o         \
          |          \ tirante [collar_pata]
          |           \_______o/
                               \

   - collar_deslizante: corre por el poste y se traba con tornillo de
     presion (metal, por fuera). 3 horquillas: bisagra de la punta de cada pata.
   - collar_tope: fijo en el poste (tornillo de presion). 3 horquillas: un
     extremo de cada tirante.
   - tapa_pata: acople ciego en la punta de arriba de la pata, con una lengua
     perforada que entra en la horquilla del collar deslizante.
   - collar_pata: corre por la pata y se traba con tornillo de presion
     (ajusta la apertura). 1 horquilla para el otro extremo del tirante.
   - terminal_varilla (solo version "varilla"): acople ciego para la varilla
     metalica redonda con lengua perforada; van dos por tirante.
   tapa_pata y terminal_varilla terminan en cupula (media elipse) hacia la
   lengua, en vez de un corte plano, y la boca lleva un chaflan.

   Dos versiones del tirante (parametro `tirante`):
     "planchuela": planchuela perforada en las puntas, entra directo en la
                   horquilla (ranura = espesor de la planchuela + holgura).
     "varilla"   : varilla redonda dentro de terminal_varilla; la lengua del
                   terminal entra en la horquilla.

   reforzado = true (todas las piezas): mejillas, ojo y lenguas mas gruesos,
   collares mas altos, dos tornillos de presion (uno sobre otro) y un puente
   entre las mejillas de cada horquilla por encima de la zona de giro.

   Con los tirantes bajando del tope hacia la pata, SUBIR el collar
   deslizante abre las patas y BAJARLO las pliega. tripode_rebatible() arma
   todo e informa (echo) la separacion entre collares para cada apertura.

   Marcos locales (para el armado):
     collares   : eje del palo = Z, base en z = 0 (cara de impresion),
                  horquillas hacia +X, pasante a lo largo de Y, en z = z_pin.
                  Lo que gira en la horquilla queda siempre del lado z < z_pin.
     tapa_pata y terminal_varilla: pasante en el origen (eje Y), el cuerpo
                  sigue hacia +X y la boca queda en el extremo +X.
   Cada horquilla arranca desde la base (z = 0) y va pegada al collar en toda
   su altura: se imprime sin soportes (el puente del reforzado es un puente
   corto, del ancho de la ranura). El collar_tope se puede montar dado vuelta
   si los tirantes tienen que salir hacia arriba.
   ============================================================ */

/* ---------- PARAMETROS ---------- */
_trb_d_pasante  = diametro_tornillo_mm(_familia_tuerca, _medida_tornillo) + _holgura;  // tornillo de las bisagras (3/16")
_trb_luz_giro   = 2;      // luz entre lo que gira y lo fijo
_trb_planchuela = [12, 3];// ancho x espesor de la planchuela
_trb_borde_pl   = 10;     // centro del agujero -> punta de la planchuela
_trb_d_varilla  = 8;      // diametro de la varilla redonda
_trb_prof_pata  = 45;     // profundidad del hueco de tapa_pata
_trb_prof_var   = 30;     // profundidad del hueco de terminal_varilla
_trb_cupula     = 0.9;    // largo de la cupula / radio del cuerpo (0 = corte plano)
_trb_chaflan    = 2;      // chaflan de la boca (mm)

// normal / reforzado
function trb_r_ojo(ref)    = ref ? 11 : 8;    // material alrededor del pasante
function trb_e_oreja(ref)  = ref ? 7  : 5;    // espesor de cada mejilla
function trb_lengua(ref)   = ref ? 10 : 8;    // espesor de las lenguas impresas
function trb_alto(ref)     = ref ? 55 : 40;   // alto de los collares
// posiciones de los tornillos de presion (fraccion del alto del collar / del hueco)
function trb_pos_collar(ref) = ref ? [0.3, 0.7] : [0.5];
function trb_pos_hueco(ref)  = ref ? [0.3, 0.75] : [0.5];

/* ---------- MEDIDAS DERIVADAS ---------- */
function trb_g(diametro = _diametro) =
    grosor_baqueta(diametro, _holgura, _familia_tuerca, _subtipo_tuerca, _medida_tornillo);
function trb_z_pin(ref) = trb_r_ojo(ref) + 1;                    // pasante sobre la base del collar
function trb_largo_lengua(ref) = trb_r_ojo(ref) + _trb_luz_giro;  // pasante -> punta de la cupula
// ranura de la horquilla segun lo que entra en ella
function trb_ranura(tirante, ref) =
    (tirante == "planchuela" ? _trb_planchuela[1] : trb_lengua(ref)) + _holgura;
// radio que barre lo que gira en la horquilla (punta de planchuela o lengua)
function trb_r_giro(tirante, ref) =
    tirante == "planchuela" ? norm([_trb_planchuela[0] / 2, _trb_borde_pl]) : trb_r_ojo(ref);
// pasante de la horquilla -> eje del palo (lo que gira no toca el collar)
function trb_r_pin_tirante(tirante, ref) = trb_g() / 2 + trb_r_giro(tirante, ref) + _trb_luz_giro;
// collar deslizante: con la pata plegada (vertical) la pata pasa por fuera
// de las horquillas del tope
function trb_r_pin_pata(tirante, ref) =
    trb_r_pin_tirante(tirante, ref) + trb_r_ojo(ref) + trb_g() / 2 + _trb_luz_giro;
function trb_fondo(diametro) = (diametro + _holgura) / 2 + 3;   // deja lugar al cono del fondo
function trb_h_cupula(diametro) = _trb_cupula * trb_g(diametro) / 2;
// pasante -> fondo del hueco (lo que se descuenta del palo)
function trb_hasta_fondo(diametro, ref) =
    trb_largo_lengua(ref) + trb_h_cupula(diametro) + trb_fondo(diametro);

/* Separacion vertical entre el pasante del collar_tope (S) y el del collar
   deslizante (P) para una apertura `a` (grados desde la vertical).
     u = (sin a, -cos a)   direccion de la pata, hacia abajo
     n = (-cos a, -sin a)  normal hacia el poste
     A = P + L*u + off*n   pasante del collar_pata (L por la pata desde P)
   |A - S| = s, con A por debajo de S (tirante hacia abajo y afuera).
   undef: el tirante no alcanza.                                      */
function trb_separacion(a, L, s, r_ps, r_pt, off) =
    let(dx = r_ps + L * sin(a) - off * cos(a) - r_pt)
    abs(dx) > s ? undef : L * cos(a) + off * sin(a) - sqrt(s * s - dx * dx);

/* ============================================================
   PIEZAS BASE
   ============================================================ */

// Horquilla: dos mejillas pegadas al collar desde la base hasta `alto`,
// con el pasante en (r_pin, 0, z_pin) a lo largo de Y.
// r_giro: radio de lo que gira adentro; el puente (reforzado) arranca por encima.
module trb_horquilla(x_in, r_pin, ranura, alto, r_giro, ref = false) {
    e    = trb_e_oreja(ref);
    r_o  = trb_r_ojo(ref);
    z_p  = trb_z_pin(ref);
    module perfil()
        hull() {
            translate([x_in, 0]) square([1, alto]);
            translate([x_in, 0]) square([r_pin - x_in, 1]);
            translate([r_pin, z_p]) circle(r = r_o, $fn = 48);
        }
    difference() {
        union() {
            for (s = [-1, 1])
                translate([0, s * (ranura + e) / 2 + e / 2, 0]) rotate([90, 0, 0])
                    linear_extrude(height = e) perfil();
            // puente entre mejillas: cierra la horquilla en caja por encima de la zona de giro
            if (ref)
                intersection() {
                    translate([0, ranura / 2 + 0.01, 0]) rotate([90, 0, 0])
                        linear_extrude(height = ranura + 0.02) perfil();
                    translate([x_in, -ranura, z_p + r_giro + _trb_luz_giro])
                        cube([r_pin + r_o, 2 * ranura, alto]);
                }
        }
        translate([r_pin, 0, z_p]) rotate([90, 0, 0])
            cylinder(d = _trb_d_pasante, h = ranura + 2 * e + 2, center = true, $fn = 24);
    }
}

// Collar sobre un palo con horquillas y tornillos de presion.
//   azimuts: hacia donde salen las horquillas
//   az_tornillo: azimut de los tornillos de presion (lejos de las horquillas);
//                en el reforzado van dos, uno sobre otro
//   pasante: false = hueco ciego con piso (el palo termina en el collar)
module trb_collar(
    r_pin,
    ranura,
    r_giro,
    ref                = false,
    azimuts            = [0, 120, 240],
    az_tornillo        = 60,
    pasante            = true,
    piso               = 5,
    profundidad_pieza  = _profundidad
) {
    alto  = trb_alto(ref);
    r_h   = (_diametro + _holgura) / 2;
    prof  = pasante ? alto + 2 : alto - piso;
    largo = pasante ? alto + 1 : alto;
    difference() {
        union() {
            rotate([0, -90, 0])
                acople_cuerpo(
                    largo = alto, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
            for (az = azimuts) rotate([0, 0, az])
                trb_horquilla(r_h + 1, r_pin, ranura, alto, r_giro, ref);
        }
        // pasante (o ciego desde arriba) + tornillos de presion
        rotate([0, -90, 0])
            acople_hueco(
                largo = largo, profundidad_hueco = prof,
                cantidad_tornillos = 1,
                posiciones = [for (f = trb_pos_collar(ref)) (f * alto - (largo - prof)) / prof],
                angulo_tornillo = az_tornillo - 180,   // 0 = azimut 180
                profundidad_pieza = profundidad_pieza,
                diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                medida_tornillo = _medida_tornillo
            );
    }
}

// Cuerpo de revolucion sobre +X desde x = 0: cupula (cuarto de elipse, de 0
// al radio R en h_c, tangente al cilindro), cilindro y chaflan en la boca.
module trb_cuerpo_cupula(diametro, largo, h_c, chaflan = _trb_chaflan) {
    R = trb_g(diametro) / 2;
    n = 12;
    cup = h_c > 0
        ? [for (i = [0 : n]) let(t = 90 * i / n) [R * sin(t), h_c * (1 - cos(t))]]
        : [[R, 0]];
    rotate([0, 90, 0])
        rotate_extrude($fn = _poly_n)
            polygon(concat([[0, 0]], cup,
                           [[R, h_c + largo - chaflan], [R - chaflan, h_c + largo], [0, h_c + largo]]));
}

// Acople ciego con lengua perforada: pasante en el origen (eje Y), cupula y
// cuerpo hacia +X. El fondo del hueco termina en cono para imprimir boca abajo.
//   impresion = true: de pie, boca contra la cama y la lengua arriba.
module trb_acople_lengua(diametro, profundidad_hueco, ref = false, impresion = false,
                         angulo_tornillo = 90, profundidad_pieza = _profundidad) {
    r_h   = (diametro + _holgura) / 2;
    r_o   = trb_r_ojo(ref);
    t     = trb_lengua(ref);
    l_t   = trb_largo_lengua(ref);
    h_c   = trb_h_cupula(diametro);
    x0    = l_t + h_c;                 // arranque del cilindro
    fondo = trb_fondo(diametro);
    largo = fondo + profundidad_hueco;

    module pieza()
        difference() {
            union() {
                translate([l_t, 0, 0]) trb_cuerpo_cupula(diametro, largo, h_c);
                // lengua: del ojo hasta el final de la cupula (queda embebida en ella)
                hull() {
                    rotate([90, 0, 0]) cylinder(r = r_o, h = t, center = true, $fn = 48);
                    translate([l_t, -t / 2, -r_o]) cube([h_c + 1, t, 2 * r_o]);
                }
            }
            rotate([90, 0, 0]) cylinder(d = _trb_d_pasante, h = t + 2, center = true, $fn = 24);
            translate([x0, 0, 0])
                acople_hueco(
                    largo = largo, profundidad_hueco = profundidad_hueco,
                    cantidad_tornillos = 1, posiciones = trb_pos_hueco(ref),
                    angulo_tornillo = angulo_tornillo,
                    profundidad_pieza = profundidad_pieza,
                    diametro = diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
            // techo del hueco en cono (sin puente al imprimir boca abajo)
            translate([x0 + fondo, 0, 0]) rotate([0, -90, 0])
                cylinder(r1 = r_h, r2 = 0, h = r_h, $fn = _poly_n);
        }

    if (impresion)
        translate([0, 0, x0 + largo]) rotate([0, 90, 0]) pieza();
    else
        pieza();
}

/* ============================================================
   PIEZAS
   ============================================================ */

module collar_deslizante(tirante = "planchuela", reforzado = false) {
    trb_collar(trb_r_pin_pata(tirante, reforzado), trb_ranura("lengua", reforzado),
               trb_r_giro("lengua", reforzado), reforzado);
}

module collar_tope(tirante = "planchuela", reforzado = false, pasante = true) {
    trb_collar(trb_r_pin_tirante(tirante, reforzado), trb_ranura(tirante, reforzado),
               trb_r_giro(tirante, reforzado), reforzado, pasante = pasante);
}

module collar_pata(tirante = "planchuela", reforzado = false) {
    trb_collar(trb_r_pin_tirante(tirante, reforzado), trb_ranura(tirante, reforzado),
               trb_r_giro(tirante, reforzado), reforzado, azimuts = [0], az_tornillo = 180);
}

module tapa_pata(reforzado = false, impresion = true) {
    trb_acople_lengua(_diametro, _trb_prof_pata, reforzado, impresion);
}

module terminal_varilla(reforzado = false, impresion = true) {
    trb_acople_lengua(_trb_d_varilla, _trb_prof_var, reforzado, impresion);
}

/* ============================================================
   ARMADO (vista previa; las baquetas y el metal van en gris)
   apertura      : pata respecto de la vertical (grados)
   largo_tirante : entre centros de los agujeros del tirante
   pos_collar    : pasante superior -> pasante del collar_pata, por la pata
   ============================================================ */
module tripode_rebatible(
    apertura      = 30,
    tirante       = "planchuela",
    reforzado     = false,
    largo_tirante = 300,
    pos_collar    = 360,   // con largo_tirante: separacion a 0 grados ~ pos_collar - largo_tirante (> alto del collar)
    largo_pata    = 900,
    largo_poste   = 800
) {
    ref  = reforzado;
    zp   = trb_z_pin(ref);
    r_ps = trb_r_pin_pata(tirante, ref);
    r_pt = trb_r_pin_tirante(tirante, ref);
    off  = r_pt;                       // el collar_pata usa la misma horquilla que el tope
    alto = trb_alto(ref);
    sep  = trb_separacion(apertura, pos_collar, largo_tirante, r_ps, r_pt, off);

    echo(str("Tripode rebatible (", tirante, ref ? ", reforzado" : "", "): pasante pata a ", r1(r_ps),
             " mm del eje, tirante a ", r1(r_pt), " mm; pasante -> fondo de la tapa_pata ",
             r1(trb_hasta_fondo(_diametro, ref)), " mm. Separacion entre pasantes de los collares:"));
    for (a = [0 : 10 : 70]) {
        s_a = trb_separacion(a, pos_collar, largo_tirante, r_ps, r_pt, off);
        echo(str("  apertura ", a, " grados -> ",
                 is_undef(s_a) ? "el tirante no alcanza"
                 : s_a < alto + 1 ? str(r1(s_a), " mm (CHOCAN los collares)")
                 : str(r1(s_a), " mm")));
    }
    if (tirante == "varilla")
        echo(str("  varilla a cortar: ",
                 r1(largo_tirante - 2 * trb_hasta_fondo(_trb_d_varilla, ref)), " mm"));

    assert(!is_undef(sep), str("tripode_rebatible: a ", apertura, " grados el tirante no alcanza"));

    u = [sin(apertura), 0, -cos(apertura)];
    n = [-cos(apertura), 0, -sin(apertura)];

    % translate([0, 0, -largo_poste / 2]) cylinder(d = _diametro, h = largo_poste, $fn = 32);
    collar_tope(tirante, ref);
    translate([0, 0, sep]) collar_deslizante(tirante, ref);

    for (az = [0, 120, 240]) rotate([0, 0, az]) {
        P = [r_ps, 0, zp + sep];
        S = [r_pt, 0, zp];
        A = P + pos_collar * u + off * n;
        v = A - S;
        b = atan2(v[2], v[0]);

        translate(P) rotate([0, 90 - apertura, 0]) {
            tapa_pata(ref, impresion = false);
            % translate([trb_hasta_fondo(_diametro, ref), 0, 0]) rotate([0, 90, 0])
                cylinder(d = _diametro, h = largo_pata, $fn = 32);
        }
        translate(P + (pos_collar - zp) * u) rotate([0, 180 - apertura, 0])
            collar_pata(tirante, ref);

        if (tirante == "planchuela")
            % hull() for (p = [S, A]) translate(p) rotate([90, 0, 0])
                cylinder(d = _trb_planchuela[0], h = _trb_planchuela[1], center = true, $fn = 32);
        else {
            translate(S) rotate([0, -b, 0]) terminal_varilla(ref, impresion = false);
            translate(A) rotate([0, 180 - b, 0]) terminal_varilla(ref, impresion = false);
            % translate(S) rotate([0, 90 - b, 0])
                cylinder(d = _trb_d_varilla, h = norm(v), $fn = 24);
        }
    }
}

/* ============================================================
   DEMO
   ============================================================ */
tripode_rebatible(apertura = 30, tirante = "planchuela");
translate([1200, 0, 0]) tripode_rebatible(apertura = 30, tirante = "varilla", reforzado = true);

// piezas sueltas, como se imprimen (arriba normales, abajo reforzadas)
for (i = [0, 1]) translate([0, -400 - 250 * i, 0]) {
    collar_deslizante(reforzado = i == 1);
    translate([200, 0, 0]) collar_tope(reforzado = i == 1);
    translate([400, 0, 0]) collar_pata(reforzado = i == 1);
    translate([550, 0, 0]) tapa_pata(reforzado = i == 1);
    translate([650, 0, 0]) terminal_varilla(reforzado = i == 1);
}
