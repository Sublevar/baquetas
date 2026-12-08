include <config.scad>
use <hueco_baqueta.scad>
use <utils/acople.scad>
use <utils/trigonometria.scad>
use <utils/avellanado_americano.scad>
use <utils/avellanado_metrico.scad>
use <utils/avellanado_whitworth.scad>
use <utils/aligerado.scad>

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
     metalica redonda con lengua perforada; van dos por tirante. La varilla
     (8 mm) es mas fina que la tuerca del tornillo de presion, asi que la
     tuerca no puede entrar por el hueco: entra por una ranura lateral que
     sale a la cara del cuerpo (trb_tuerca_lateral). La camisa se dimensiona
     a medida (trb_d_cuerpo) en vez de con grosor_baqueta, y la cabeza apoya
     en un asiento plano en lugar del avellanado: Ø ~24,5 en vez de ~30,3.
   tapa_pata y terminal_varilla terminan en cupula (media elipse) hacia la
   lengua, en vez de un corte plano, y la boca lleva un chaflan.

   Dos versiones del tirante (parametro `tirante`):
     "planchuela": planchuela perforada en las puntas, entra directo en la
                   horquilla (ranura = espesor de la planchuela + holgura).
     "varilla"   : varilla redonda dentro de terminal_varilla; la lengua del
                   terminal entra en la horquilla.

   Version unica. Las dos mejillas de cada horquilla se unen con un piso en
   la base (z = 0 a _trb_piso), desde el collar hasta antes de la zona de
   giro: la horquilla queda en U, sin mejillas sueltas, y el piso apoya en
   la cama (sin voladizos). Un solo tornillo de presion por collar.

   Con los tirantes bajando del tope hacia la pata, SUBIR el collar
   deslizante abre las patas y BAJARLO las pliega. tripode_rebatible() arma
   todo e informa (echo) la separacion entre collares para cada apertura.

   Aligerado (`aligerado`, defecto _aligerado de config.scad = "huso"; SIN
   PROBAR: lo probado impreso es la version maciza, piezas *_maciza):
     collares : camisa fina + lobulo del tornillo de presion (acople_cuerpo).
     tapa_pata: cupula y camisa finas + lobulo del tornillo, en un hull.
     terminal_varilla: sin cambio (ya va a medida, tuerca lateral).

   Marcos locales (para el armado):
     collares   : eje del palo = Z, base en z = 0 (cara de impresion),
                  horquillas hacia +X, pasante a lo largo de Y, en z = z_pin.
                  Lo que gira en la horquilla queda siempre del lado z < z_pin.
     tapa_pata y terminal_varilla: pasante en el origen (eje Y), el cuerpo
                  sigue hacia +X y la boca queda en el extremo +X.
   Cada horquilla arranca desde la base (z = 0) y va pegada al collar en toda
   su altura, con el piso en la base: se imprime sin soportes. El collar_tope se puede montar dado vuelta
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
_trb_piel_tuerca  = 1;    // tuerca lateral: plastico entre el hueco y la tuerca
_trb_pared_cabeza = 2.5;  // tuerca lateral: plastico entre la tuerca y el asiento de la cabeza

_trb_r_ojo      = 8;      // material alrededor del pasante
_trb_e_oreja    = 5;      // espesor de cada mejilla
_trb_lengua     = 8;      // espesor de las lenguas impresas
_trb_alto       = 40;     // alto de los collares
_trb_piso       = 4;      // piso que une las mejillas en la base de la horquilla
// posicion del tornillo de presion (fraccion del alto del collar / del hueco)
_trb_pos_tornillo = [0.5];

/* ---------- MEDIDAS DERIVADAS ---------- */
function trb_g(diametro = _diametro) =
    grosor_baqueta(diametro, _holgura, _familia_tuerca, _subtipo_tuerca, _medida_tornillo);
function trb_z_pin() = _trb_r_ojo + 1;                    // pasante sobre la base del collar
function trb_largo_lengua() = _trb_r_ojo + _trb_luz_giro;  // pasante -> punta de la cupula
// ranura de la horquilla segun lo que entra en ella
function trb_ranura(tirante) =
    (tirante == "planchuela" ? _trb_planchuela[1] : _trb_lengua) + _holgura;
// radio que barre lo que gira en la horquilla (punta de planchuela o lengua)
function trb_r_giro(tirante) =
    tirante == "planchuela" ? norm([_trb_planchuela[0] / 2, _trb_borde_pl]) : _trb_r_ojo;
// pasante de la horquilla -> eje del palo (lo que gira no toca el collar)
function trb_r_pin_tirante(tirante) = trb_g() / 2 + trb_r_giro(tirante) + _trb_luz_giro;
// collar deslizante: con la pata plegada (vertical) la pata pasa por fuera
// de las horquillas del tope
function trb_r_pin_pata(tirante) =
    trb_r_pin_tirante(tirante) + _trb_r_ojo + trb_g() / 2 + _trb_luz_giro;
function trb_fondo(diametro) = (diametro + _holgura) / 2 + 3;   // deja lugar al cono del fondo

// Tornillo de presion con tuerca lateral (hueco mas fino que la tuerca, p. ej. la varilla)
function trb_tuerca() = datos_tuerca(_familia_tuerca, _subtipo_tuerca, _medida_tornillo);
function trb_tuerca_lateral(diametro) = diametro + _holgura < trb_tuerca()[0] + 0.6;
function trb_d_cabeza() =
    (_familia_tuerca == "UNC" || _familia_tuerca == "UNF") ? diametro_cabeza_americano(_medida_tornillo) :
    _familia_tuerca == "metrica" ? diametro_cabeza(_medida_tornillo) :
    diametro_cabeza_whitworth(_medida_tornillo);
// del eje al asiento plano de la cabeza: hueco + piel + tuerca + pared
function trb_z_asiento(diametro) =
    (diametro + _holgura) / 2 + _trb_piel_tuerca + trb_tuerca()[1] + 0.3 + _trb_pared_cabeza;
// diametro exterior del acople: a medida con tuerca lateral (el asiento de la
// cabeza entra justo en la camisa), si no el de grosor_baqueta
function trb_d_cuerpo(diametro) =
    trb_tuerca_lateral(diametro)
        ? 2 * norm([trb_z_asiento(diametro), trb_d_cabeza() / 2 + 0.3])
        : trb_g(diametro);
function trb_h_cupula(diametro) = _trb_cupula * trb_d_cuerpo(diametro) / 2;
// pasante -> fondo del hueco (lo que se descuenta del palo)
function trb_hasta_fondo(diametro) =
    trb_largo_lengua() + trb_h_cupula(diametro) + trb_fondo(diametro);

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
// con el pasante en (r_pin, 0, z_pin) a lo largo de Y, unidas por un piso
// en la base. Lo que gira (radio r_giro) apunta siempre hacia abajo o hacia
// afuera (desde -Z hacia +X, nunca hacia el collar; ver el armado), y al
// apuntar hacia abajo pasa por z = 0: el piso termina en
// x = r_pin - r_giro - luz, con un corte vertical.
module trb_horquilla(x_in, r_pin, ranura, alto, r_giro) {
    e    = _trb_e_oreja;
    r_o  = _trb_r_ojo;
    z_p  = trb_z_pin();
    x_p  = r_pin - r_giro - _trb_luz_giro;     // fin del piso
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
            // piso: une las mejillas en la base (apoya en la cama)
            if (x_p > x_in)
                translate([x_in, -ranura / 2 - 0.01, 0])
                    cube([x_p - x_in, ranura + 0.02, _trb_piso]);
        }
        translate([r_pin, 0, z_p]) rotate([90, 0, 0])
            cylinder(d = _trb_d_pasante, h = ranura + 2 * e + 2, center = true, $fn = 24);
    }
}

// Collar sobre un palo con horquillas y tornillos de presion.
//   azimuts: hacia donde salen las horquillas
//   az_tornillo: azimut del tornillo de presion (lejos de las horquillas)
//   pasante: false = hueco ciego con piso (el palo termina en el collar)
module trb_collar(
    r_pin,
    ranura,
    r_giro,
    azimuts            = [0, 120, 240],
    az_tornillo        = 60,
    pasante            = true,
    piso               = 5,
    profundidad_pieza  = _profundidad,
    aligerado          = _aligerado   // "no" | "huso" (utils/aligerado.scad)
) {
    alto  = _trb_alto;
    pared = pared_manga(_diametro + _holgura, alto, _ancho_linea, _pared_manga);
    r_h   = (_diametro + _holgura) / 2;
    prof  = pasante ? alto + 2 : alto - piso;
    largo = pasante ? alto + 1 : alto;
    difference() {
        union() {
            rotate([0, -90, 0])
                acople_cuerpo(
                    largo = alto, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo,
                    // estacion del tornillo igual que en acople_hueco: f * alto
                    aligerado = aligerado, pared = pared, posiciones = _trb_pos_tornillo,
                    profundidad_hueco = alto, cantidad_tornillos = 1,
                    angulo_tornillo = az_tornillo - 180
                );
            for (az = azimuts) rotate([0, 0, az])
                trb_horquilla(r_h + 1, r_pin, ranura, alto, r_giro);
        }
        // pasante (o ciego desde arriba) + tornillos de presion
        rotate([0, -90, 0])
            acople_hueco(
                largo = largo, profundidad_hueco = prof,
                cantidad_tornillos = 1,
                posiciones = [for (f = _trb_pos_tornillo) (f * alto - (largo - prof)) / prof],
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
module trb_cuerpo_cupula(diametro, largo, h_c, chaflan = _trb_chaflan,
                         radio = -1) {   // -1 = trb_d_cuerpo / 2 (maciza)
    R = radio > 0 ? radio : trb_d_cuerpo(diametro) / 2;
    n = 12;
    cup = h_c > 0
        ? [for (i = [0 : n]) let(t = 90 * i / n) [R * sin(t), h_c * (1 - cos(t))]]
        : [[R, 0]];
    rotate([0, 90, 0])
        rotate_extrude($fn = _poly_n)
            polygon(concat([[0, 0]], cup,
                           [[R, h_c + largo - chaflan], [R - chaflan, h_c + largo], [0, h_c + largo]]));
}

// Tornillo de presion con la tuerca metida por una ranura lateral, para
// huecos mas finos que la tuerca (por adentro no pasa). Mismo marco que
// hueco_baqueta despues de distribuir_radial: el tornillo sobre +Z, la cara
// del hueco en z = r_h y la superficie exterior en z = R. La ranura corre
// hacia +Y hasta salir del cuerpo; la tuerca va girada 30 grados para que
// el ancho de la ranura sea el de entre caras (no gira al apretar).
// Impresa de pie (eje del palo vertical) la ranura queda horizontal y su
// techo es un puente del espesor de la tuerca. La cabeza apoya en un asiento
// plano a z_as (trb_z_asiento), rebajado lo justo en la camisa.
module trb_hueco_tuerca_lateral(diametro, R) {
    r_h    = (diametro + _holgura) / 2;
    t      = trb_tuerca();
    r_hex  = (t[0] / 2 + 0.3) / cos(30);
    esp    = t[1] + 0.3;
    d_v    = diametro_tornillo_mm(_familia_tuerca, _medida_tornillo) + 1;
    z_t    = r_h + _trb_piel_tuerca;
    // vastago: del hueco al exterior
    translate([0, 0, r_h - 1]) cylinder(d = d_v, h = R - r_h + 2, $fn = 24);
    // tuerca + ranura hasta afuera
    hull() for (y = [0, R + 1])
        translate([0, y, z_t]) rotate([0, 0, 30]) cylinder(r = r_hex, h = esp, $fn = 6);
    // asiento plano de la cabeza
    translate([0, 0, trb_z_asiento(diametro)])
        cylinder(d = trb_d_cabeza() + 0.6, h = R, $fn = 32);
}

// Acople ciego con lengua perforada: pasante en el origen (eje Y), cupula y
// cuerpo hacia +X. El fondo del hueco termina en cono para imprimir boca abajo.
//   impresion = true: de pie, boca contra la cama y la lengua arriba.
// Si el hueco es mas fino que la tuerca (varilla), tuerca lateral y camisa a
// medida (trb_tuerca_lateral / trb_d_cuerpo).
module trb_acople_lengua(diametro, profundidad_hueco, impresion = false,
                         angulo_tornillo = 90, profundidad_pieza = _profundidad,
                         aligerado = _aligerado) {
    lateral = trb_tuerca_lateral(diametro);
    // aligerado: solo con tuerca por adentro (la lateral ya va a medida)
    liviano = aligerado != "no" && !lateral;
    r_h   = (diametro + _holgura) / 2;
    r_o   = _trb_r_ojo;
    t     = _trb_lengua;
    l_t   = trb_largo_lengua();
    h_c   = trb_h_cupula(diametro);
    x0    = l_t + h_c;                 // arranque del cilindro
    fondo = trb_fondo(diametro);
    largo = fondo + profundidad_hueco;

    module pieza()
        difference() {
            union() {
                if (liviano) {
                    // cupula + camisa fina (Ø manga) + lobulo del tornillo hasta g/2, en un
                    // hull (como el huso). La cupula conserva su largo h_c: el pasante y
                    // el fondo quedan donde estaban (mismas cuentas del armado).
                    g_  = trb_g(diametro);
                    pa  = pared_manga(diametro + _holgura, profundidad_hueco, _ancho_linea, _pared_manga);
                    D   = grosor_manga(diametro, _holgura, pa);
                    w   = ancho_anillo(_familia_tuerca, _subtipo_tuerca, _medida_tornillo, pa);
                    hull() {
                        translate([l_t, 0, 0]) trb_cuerpo_cupula(diametro, largo, h_c, radio = D / 2);
                        for (p = _trb_pos_tornillo)
                            translate([x0 + fondo + p * profundidad_hueco, 0, 0])
                                rotate([angulo_tornillo, 0, 0]) translate([0, 0, r_h])
                                    cylinder(d = w, h = g_ / 2 - r_h, $fn = 64);
                    }
                } else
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
                    cantidad_tornillos = 1,
                    posiciones = lateral ? [] : _trb_pos_tornillo,
                    angulo_tornillo = angulo_tornillo,
                    profundidad_pieza = profundidad_pieza,
                    diametro = diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
            if (lateral)
                for (p = _trb_pos_tornillo)
                    translate([x0 + fondo + p * profundidad_hueco, 0, 0])
                        rotate([angulo_tornillo, 0, 0])
                            trb_hueco_tuerca_lateral(diametro, trb_d_cuerpo(diametro) / 2);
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

module collar_deslizante(tirante = "planchuela", aligerado = _aligerado) {
    trb_collar(trb_r_pin_pata(tirante), trb_ranura("lengua"), trb_r_giro("lengua"),
               aligerado = aligerado);
}

module collar_tope(tirante = "planchuela", pasante = true, aligerado = _aligerado) {
    trb_collar(trb_r_pin_tirante(tirante), trb_ranura(tirante), trb_r_giro(tirante),
               pasante = pasante, aligerado = aligerado);
}

module collar_pata(tirante = "planchuela", aligerado = _aligerado) {
    trb_collar(trb_r_pin_tirante(tirante), trb_ranura(tirante), trb_r_giro(tirante),
               azimuts = [0], az_tornillo = 180, aligerado = aligerado);
}

module tapa_pata(impresion = true, aligerado = _aligerado) {
    trb_acople_lengua(_diametro, _trb_prof_pata, impresion, aligerado = aligerado);
}

module terminal_varilla(impresion = true) {
    trb_acople_lengua(_trb_d_varilla, _trb_prof_var, impresion);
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
    largo_tirante = 300,
    pos_collar    = 360,   // con largo_tirante: separacion a 0 grados ~ pos_collar - largo_tirante (> alto del collar)
    largo_pata    = 900,
    largo_poste   = 800
) {
    zp   = trb_z_pin();
    r_ps = trb_r_pin_pata(tirante);
    r_pt = trb_r_pin_tirante(tirante);
    off  = r_pt;                       // el collar_pata usa la misma horquilla que el tope
    alto = _trb_alto;
    sep  = trb_separacion(apertura, pos_collar, largo_tirante, r_ps, r_pt, off);

    echo(str("Tripode rebatible (", tirante, "): pasante pata a ", r1(r_ps),
             " mm del eje, tirante a ", r1(r_pt), " mm; pasante -> fondo de la tapa_pata ",
             r1(trb_hasta_fondo(_diametro)), " mm. Separacion entre pasantes de los collares:"));
    for (a = [0 : 10 : 70]) {
        s_a = trb_separacion(a, pos_collar, largo_tirante, r_ps, r_pt, off);
        echo(str("  apertura ", a, " grados -> ",
                 is_undef(s_a) ? "el tirante no alcanza"
                 : s_a < alto + 1 ? str(r1(s_a), " mm (CHOCAN los collares)")
                 : str(r1(s_a), " mm")));
    }
    if (tirante == "varilla")
        echo(str("  varilla a cortar: ",
                 r1(largo_tirante - 2 * trb_hasta_fondo(_trb_d_varilla)), " mm"));

    assert(!is_undef(sep), str("tripode_rebatible: a ", apertura, " grados el tirante no alcanza"));

    u = [sin(apertura), 0, -cos(apertura)];
    n = [-cos(apertura), 0, -sin(apertura)];

    % translate([0, 0, -largo_poste / 2]) cylinder(d = _diametro, h = largo_poste, $fn = 32);
    collar_tope(tirante);
    translate([0, 0, sep]) collar_deslizante(tirante);

    for (az = [0, 120, 240]) rotate([0, 0, az]) {
        P = [r_ps, 0, zp + sep];
        S = [r_pt, 0, zp];
        A = P + pos_collar * u + off * n;
        v = A - S;
        b = atan2(v[2], v[0]);

        translate(P) rotate([0, 90 - apertura, 0]) {
            tapa_pata(impresion = false);
            % translate([trb_hasta_fondo(_diametro), 0, 0]) rotate([0, 90, 0])
                cylinder(d = _diametro, h = largo_pata, $fn = 32);
        }
        translate(P + (pos_collar - zp) * u) rotate([0, 180 - apertura, 0])
            collar_pata(tirante);

        if (tirante == "planchuela")
            % hull() for (p = [S, A]) translate(p) rotate([90, 0, 0])
                cylinder(d = _trb_planchuela[0], h = _trb_planchuela[1], center = true, $fn = 32);
        else {
            translate(S) rotate([0, -b, 0]) terminal_varilla(impresion = false);
            translate(A) rotate([0, 180 - b, 0]) terminal_varilla(impresion = false);
            % translate(S) rotate([0, 90 - b, 0])
                cylinder(d = _trb_d_varilla, h = norm(v), $fn = 24);
        }
    }
}

/* ============================================================
   DEMO
   ============================================================ */
tripode_rebatible(apertura = 30, tirante = "planchuela");
translate([1200, 0, 0]) tripode_rebatible(apertura = 30, tirante = "varilla");

// piezas sueltas, como se imprimen
translate([0, -400, 0]) {
    collar_deslizante();
    translate([200, 0, 0]) collar_tope();
    translate([400, 0, 0]) collar_pata();
    translate([550, 0, 0]) tapa_pata();
    translate([650, 0, 0]) terminal_varilla();
}
