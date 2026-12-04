include <config.scad>
use <hueco_baqueta.scad>
use <utils/acople.scad>
use <utils/trigonometria.scad>
use <domos.scad>          // plan de corte (domo_ffd, geo_ordenar, str_lista, sum_lista)

/* ============================================================
   ESTANTE PARA ROLLOS DE FILAMENTO CON BAQUETAS
   4 postes verticales en las esquinas y 4 barras horizontales para
   los rollos: 2 niveles, una barra adelante y otra atras en cada uno.
   Travesanos de baqueta abajo y arriba (X e Y) para rigidizar.

        vista de frente                vista de costado
     [E]=============[E]   <- travesano X     [E]=======[E]   <- travesano Y
      |                |                      |          |
     [C]--o-o-o-o-o--[C]   <- barra nivel 2   [C]o      o[C]
      |                |                      |          |
     [C]--o-o-o-o-o--[C]   <- barra nivel 1   [C]o      o[C]
      |                |                      |          |
     [E]=============[E]   <- travesano X     [E]=======[E]
        adelante (y atras igual)              adelante  atras

     esquina_estante  [E] pie y tapa (la misma pieza; arriba va dada
                      vuelta): hueco ciego para el poste y dos brazos
                      ciegos a 90 grados para los travesanos X e Y.
                      Apoya plana en el piso. Van 8.
     cuna_estante     [C] collar que corre por el poste (tornillo de
                      presion) con una cuna en U abierta arriba: la barra
                      del rollo apoya y se levanta para cambiar rollos.
                      Van 8 (4 por nivel).
     buje_rollo       cono que entra en el agujero del rollo (cubre de
                      _pr_d_min a _pr_d_max) y gira libre sobre la barra.
                      Dos por rollo.
     tope_rollo       anillo con tornillo de presion para fijar rollos
                      en un lugar de la barra (opcional).

   estante_rollos() arma todo e informa (echo) que imprimir, los largos
   de corte y cuantas baquetas comprar (plan de corte de domos.scad).
   ============================================================ */

/* ---------- PARAMETROS ---------- */
_pr_d_rollo   = 200;    // diametro exterior del rollo (1 kg: ~200 mm)
_pr_ancho     = 70;     // ancho del rollo
_pr_por_barra = 4;      // rollos por barra (4 barras -> 16 rollos)
_pr_luz       = 20;     // luz entre rollos y estructura (mm)
_pr_d_min     = 48;     // agujero central de rollo mas chico que se quiere cubrir
_pr_d_max     = 80;     // y el mas grande
_pr_alto_buje = 22;
_pr_luz_eje   = 0.5;    // luz extra (diametral) para que el buje gire en la barra
_pr_prof      = 40;     // profundidad de los huecos ciegos
_pr_piso      = 5;      // macizo bajo el poste en la esquina
_pr_alto_cuna = 50;     // alto del collar de la cuna
_pr_largo_cuna = 30;    // lo que sale la cuna del collar
_pr_baqueta   = 1200;   // largo de las baquetas que se compran
_pr_kerf      = 3;      // sierra

function pr_g() = grosor_baqueta(_diametro, _holgura, _familia_tuerca, _subtipo_tuerca, _medida_tornillo);
function pr_r_h() = (_diametro + _holgura) / 2;
function pr_d_eje() = _diametro + 2 * _holgura + _pr_luz_eje;     // agujero de giro del buje
function pr_d_cuna() = _diametro + 2 * _holgura;                  // la barra apoya, no gira
function pr_fondo_brazo() = pr_r_h() + _pared_min;                // eje del poste -> fondo de un brazo
function pr_tope_cuna() = pr_r_h() + 3;                           // eje del poste -> punta de la barra
function pr_z_cuna() = _pr_alto_cuna - pr_d_cuna() / 2 - 6;       // eje de la barra sobre la base del collar

/* ============================================================
   BUJE Y TOPE
   ============================================================ */
// Boca grande abajo (se imprime asi). Un faldon de 3 mm y el cono hasta d_min.
module buje_rollo(d_min = _pr_d_min, d_max = _pr_d_max, alto = _pr_alto_buje) {
    difference() {
        union() {
            cylinder(d = d_max, h = 3, $fn = 96);
            translate([0, 0, 3]) cylinder(d1 = d_max, d2 = d_min, h = alto - 3, $fn = 96);
        }
        translate([0, 0, -1]) cylinder(d = pr_d_eje(), h = alto + 2, $fn = 48);
        // chaflan en las dos bocas del agujero
        translate([0, 0, -0.01]) cylinder(d1 = pr_d_eje() + 2, d2 = pr_d_eje(), h = 1, $fn = 48);
        translate([0, 0, alto - 0.99]) cylinder(d1 = pr_d_eje(), d2 = pr_d_eje() + 2, h = 1, $fn = 48);
    }
}

module tope_rollo(largo = 20, profundidad_pieza = _profundidad) {
    difference() {
        rotate([0, -90, 0])
            acople_cuerpo(
                largo = largo, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                medida_tornillo = _medida_tornillo
            );
        rotate([0, -90, 0]) translate([-1, 0, 0])
            acople_hueco(
                largo = largo + 1, profundidad_hueco = largo + 2,
                cantidad_tornillos = 1, angulo_tornillo = 0,
                profundidad_pieza = profundidad_pieza,
                diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                medida_tornillo = _medida_tornillo
            );
    }
}

/* ============================================================
   ESQUINA (pie / tapa)
   Poste en Z, hueco ciego desde arriba con piso de _pr_piso. Brazos a +X y
   +Y apoyados en la base (z = 0..g): se imprime sin soportes y apoya plano
   en el piso. Tornillos de presion: brazos hacia arriba, poste a 225 grados.
   ============================================================ */
module esquina_estante(profundidad_hueco = _pr_prof, profundidad_pieza = _profundidad) {
    g  = pr_g();
    fb = pr_fondo_brazo();
    Lb = fb + profundidad_hueco;
    Lp = _pr_piso + profundidad_hueco;

    module brazo(az) rotate([0, 0, az]) translate([0, 0, g / 2]) children();

    difference() {
        union() {
            rotate([0, -90, 0])
                acople_cuerpo(
                    largo = Lp, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
            for (az = [0, 90]) hull() {
                brazo(az) acople_cuerpo(
                    largo = Lb, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
                rotate([0, 0, az]) translate([0, -g / 2, 0]) cube([Lb, g, 1]);   // base plana
            }
        }
        rotate([0, -90, 0])
            acople_hueco(
                largo = Lp, profundidad_hueco = profundidad_hueco,
                cantidad_tornillos = 1, angulo_tornillo = 225 - 180,
                profundidad_pieza = profundidad_pieza,
                diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                medida_tornillo = _medida_tornillo
            );
        for (az = [0, 90]) brazo(az)
            acople_hueco(
                largo = Lb, profundidad_hueco = profundidad_hueco,
                cantidad_tornillos = 1, angulo_tornillo = 0,
                profundidad_pieza = profundidad_pieza,
                diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                medida_tornillo = _medida_tornillo
            );
    }
}

/* ============================================================
   CUNA
   Collar pasante en Z (z = 0.._pr_alto_cuna) y cuna en U hacia +X, abierta
   arriba, con el eje de la barra en z = pr_z_cuna(). La barra hace tope a
   pr_tope_cuna() del eje del poste. Tornillo de presion del lado opuesto.
   ============================================================ */
module cuna_estante(largo_cuna = _pr_largo_cuna, profundidad_pieza = _profundidad) {
    g   = pr_g();
    H   = _pr_alto_cuna;
    zc  = pr_z_cuna();
    d_u = pr_d_cuna();
    xe  = g / 2 + largo_cuna;

    difference() {
        union() {
            rotate([0, -90, 0])
                acople_cuerpo(
                    largo = H, diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                    familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                    medida_tornillo = _medida_tornillo
                );
            translate([0, -g / 2, 0]) cube([xe, g, H]);
        }
        // poste pasante + tornillo de presion a 180 (lejos de la cuna)
        rotate([0, -90, 0]) translate([-1, 0, 0])
            acople_hueco(
                largo = H + 1, profundidad_hueco = H + 2,
                cantidad_tornillos = 1, angulo_tornillo = 180 - 180,
                profundidad_pieza = profundidad_pieza,
                diametro = _diametro, holgura = _holgura, poly_n = _poly_n,
                familia_tuerca = _familia_tuerca, subtipo_tuerca = _subtipo_tuerca,
                medida_tornillo = _medida_tornillo
            );
        // cuna en U abierta arriba
        translate([pr_tope_cuna(), 0, 0]) rotate([0, 90, 0])
            hull() {
                translate([-zc, 0, 0]) cylinder(d = d_u, h = xe, $fn = 32);
                translate([-(H + 10), 0, 0]) cylinder(d = d_u, h = xe, $fn = 32);
            }
        // chaflan en la entrada de la U
        translate([pr_tope_cuna(), 0, H]) rotate([0, 90, 0])
            linear_extrude(height = xe) polygon([[0, -d_u / 2 - 3], [3, -d_u / 2], [3, d_u / 2], [0, d_u / 2 + 3], [-1, d_u / 2 + 3], [-1, -d_u / 2 - 3]]);
    }
}

/* ============================================================
   MEDIDAS DEL ESTANTE
   W: entre ejes de postes (izquierda-derecha), D: (adelante-atras)
   z1, z2: ejes de las barras de los rollos; H: alto total
   ============================================================ */
function pr_medidas(n = _pr_por_barra, d = _pr_d_rollo, ancho = _pr_ancho, luz = _pr_luz) =
    let(g    = pr_g(),
        paso = ancho + 2 * 15 + 4,                       // rollo + bujes asomando + luz
        W    = n * paso + 2 * (g / 2 + _pr_largo_cuna) + luz,
        D    = d + luz + g,                              // rollos de adelante y de atras no se tocan
        z1   = g + d / 2 + luz,                          // rollos de abajo por encima de los travesanos
        z2   = z1 + d + luz,
        H    = z2 + d / 2 + luz + g)                     // travesanos de arriba por encima de los rollos
    [W, D, z1, z2, H, paso];

/* ============================================================
   ARMADO (vista previa; baquetas y rollos en gris)
   ============================================================ */
module estante_rollos(n = _pr_por_barra, d = _pr_d_rollo, ancho = _pr_ancho, rollos = true) {
    m   = pr_medidas(n, d, ancho);
    W = m[0]; D = m[1]; z1 = m[2]; z2 = m[3]; H = m[4]; paso = m[5];
    g   = pr_g();
    fb  = pr_fondo_brazo();
    zc  = pr_z_cuna();

    // largos de corte
    L_poste = H - 2 * _pr_piso;
    L_barra = W - 2 * pr_tope_cuna() - 2;            // 1 mm de luz contra cada tope
    L_tx    = W - 2 * fb;
    L_ty    = D - 2 * fb;
    nombres = ["poste", "barra de rollos", "travesano X", "travesano Y"];
    largos  = [L_poste, L_barra, L_tx, L_ty];
    piezas  = [for (x = geo_ordenar([for (k = [0 : 3]) for (i = [0 : 3]) [-largos[k], k]])) [-x[0], x[1]]];
    plan    = domo_ffd(piezas, _pr_baqueta, _pr_kerf);
    pats    = [for (b = plan) geo_ordenar_num(b[1])];
    unic    = [for (k = [0 : len(pats) - 1]) if (len([for (j = [0 : 1 : k - 1]) if (pats[j] == pats[k]) 1]) == 0) k];

    echo(str("ESTANTE DE ROLLOS: ", 4 * n, " rollos de ", d, " x ", ancho, " mm (", n, " por barra). ",
             "Exterior aprox ", round(W + g), " x ", round(D + g), " x ", round(H), " mm (ancho x fondo x alto)"));
    echo(str("  IMPRIMIR: 8 esquina_estante, 8 cuna_estante, ", 8 * n, " buje_rollo"));
    for (k = [0 : 3])
        echo(str("  CORTAR 4 ", nombres[k], " a ", r1(largos[k]), " mm"));
    if (max(largos) > _pr_baqueta)
        echo(str("ADVERTENCIA estante: hay piezas mas largas que la baqueta (", _pr_baqueta, " mm)"));
    else {
        echo(str("  PLAN DE CORTE: baquetas de ", _pr_baqueta, " mm -> COMPRAR ", len(plan), " baquetas"));
        for (k = unic)
            echo(str("    ", len([for (p = pats) if (p == pats[k]) 1]), " x baqueta -> ",
                     str_lista([for (t = pats[k]) nombres[t]]), "  (sobran ", r1(max(0, plan[k][0] - _pr_kerf)), " mm)"));
    }
    echo(str("  Cunas: eje de la barra a ", r1(z1), " y ", r1(z2), " mm del piso -> base del collar a ",
             r1(z1 - zc), " y ", r1(z2 - zc), " mm"));

    for (sx = [-1, 1], sy = [-1, 1]) {
        P = [sx * W / 2, sy * D / 2];
        // brazos de la esquina hacia el centro: +X/+Y giran segun el cuadrante
        az = sx > 0 ? (sy > 0 ? 180 : 90) : (sy > 0 ? 270 : 0);
        translate([P[0], P[1], 0]) {
            rotate([0, 0, az]) esquina_estante();
            // tapa: dada vuelta (y -> -y), el giro que deja los brazos igual que abajo es -az - 90
            translate([0, 0, H]) rotate([180, 0, 0]) rotate([0, 0, -az - 90]) esquina_estante();
            for (z = [z1, z2]) translate([0, 0, z - zc]) rotate([0, 0, sx > 0 ? 180 : 0]) cuna_estante();
            % translate([0, 0, _pr_piso]) cylinder(d = _diametro, h = L_poste, $fn = 24);
        }
    }
    // travesanos y barras
    for (z = [g / 2, H - g / 2]) {
        for (sy = [-1, 1]) % translate([-L_tx / 2, sy * D / 2, z]) rotate([0, 90, 0]) cylinder(d = _diametro, h = L_tx, $fn = 24);
        for (sx = [-1, 1]) % translate([sx * W / 2, -L_ty / 2, z]) rotate([-90, 0, 0]) cylinder(d = _diametro, h = L_ty, $fn = 24);
    }
    for (z = [z1, z2], sy = [-1, 1]) {
        % translate([-L_barra / 2, sy * D / 2, z]) rotate([0, 90, 0]) cylinder(d = _diametro, h = L_barra, $fn = 24);
        if (rollos)
            for (k = [0 : n - 1]) {
                xc = -n * paso / 2 + paso * (k + 0.5);
                % translate([xc - ancho / 2, sy * D / 2, z]) rotate([0, 90, 0])
                    difference() {
                        cylinder(d = d, h = ancho, $fn = 48);
                        translate([0, 0, -1]) cylinder(d = 55, h = ancho + 2, $fn = 24);
                    }
                for (s = [-1, 1])
                    translate([xc + s * (ancho / 2 + 3), sy * D / 2, z]) rotate([0, -s * 90, 0]) buje_rollo();
            }
    }
}

/* ============================================================
   DEMO
   ============================================================ */
estante_rollos();

// piezas como se imprimen
translate([500, 0, 0]) esquina_estante();
translate([620, 0, 0]) cuna_estante();
translate([720, 0, 0]) buje_rollo();
translate([820, 0, 0]) tope_rollo();
