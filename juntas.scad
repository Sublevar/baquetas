use <hueco_baqueta.scad>
use <utils/utils.scad>
use <utils/aligerado.scad>

/* ============================================================
   VARIABLES GLOBALES
   Funcionan como $fn: cambialas una sola vez aca arriba y
   afectan a todos los modulos que no sobreescriban el parametro.
   ============================================================ */

// Baqueta, rosca y profundidad: ver config.scad
include <config.scad>
_holgura_a       = _holgura;    // holgura radial extremo A
_holgura_b       = _holgura;    // holgura radial extremo B
_ancho_baqueta   = 40;     // longitud del cilindro macizo (mm)

// Defaults de ensamble
_distancia       = 40;     // separacion entre baquetas en arrays / juntas dobles
_cantidad        = 5;      // cantidad de elementos en arrays
_cantidad_junta_angular        = 2; 

_angulo           = 90;

_cantidad_tornillos=2;

// Aligerado (config.scad: _aligerado, _pared_manga, _alma; reglas en utils/aligerado.scad)
// Pared de la manga y alma del puente: automaticas si en config valen 0.
_pared_al = pared_manga(_diametro + _holgura, _ancho_baqueta, _ancho_linea, _pared_manga);
_alma_al  = alma_puente(_diametro + _holgura + 2 * _pared_al, _pared_al, _ancho_linea, _alma);

/* ============================================================
   JUNTA DOBLE
   Conecta dos baquetas separadas por distancia.
   rot_a / rot_b: rotacion en Y de cada brazo (grados).
     rot_a=90, rot_b=0   -> perpendicular (default)
     rot_a=0,  rot_b=0   -> en linea
     rot_a=90, rot_b=120 -> con giro parcial
   ============================================================ */
module junta_doble(
    ancho_baqueta      = _ancho_baqueta,
    distancia          = _distancia,
    rot_a              = 90,
    rot_b              = 0,
    cantidad_tornillos = 2,
    profundidad_pieza  = _profundidad,
    diametro           = _diametro,
    holgura_a          = _holgura_a,
    holgura_b          = _holgura_b,
    poly_n             = _poly_n,
    familia_tuerca     = _familia_tuerca,
    subtipo_tuerca     = _subtipo_tuerca,
    medida_tornillo    = _medida_tornillo,
    aligerado          = _aligerado,   // "no" | "huso" | "anillo" (utils/aligerado.scad)
    pared              = _pared_al,
    alma               = _alma_al
) {
    difference() {
        hull_aligerado(aligerado, alma) {
            rotate([0, rot_a, 90])
                baqueta_solida(
                    ancho_baqueta   = ancho_baqueta,
                    diametro        = diametro,
                    holgura         = holgura_a,
                    poly_n          = poly_n,
                    familia_tuerca  = familia_tuerca,
                    subtipo_tuerca  = subtipo_tuerca,
                    medida_tornillo = medida_tornillo,
                    aligerado       = aligerado,
                    pared           = pared,
                    cantidad_tornillos = cantidad_tornillos);
            translate([distancia, 0, 0]) rotate([0, rot_b, 90])
                baqueta_solida(
                    ancho_baqueta   = ancho_baqueta,
                    diametro        = diametro,
                    holgura         = holgura_b,
                    poly_n          = poly_n,
                    familia_tuerca  = familia_tuerca,
                    subtipo_tuerca  = subtipo_tuerca,
                    medida_tornillo = medida_tornillo,
                    aligerado       = aligerado,
                    pared           = pared,
                    cantidad_tornillos = cantidad_tornillos);
        }
        rotate([0, rot_a, 90])
            hueco_baqueta(
                cantidad_tornillos = cantidad_tornillos,
                profundidad_pieza  = profundidad_pieza,
                diametro           = diametro,
                holgura            = holgura_a,
                poly_n             = poly_n,
                familia_tuerca     = familia_tuerca,
                subtipo_tuerca     = subtipo_tuerca,
                medida_tornillo    = medida_tornillo
            );
        translate([distancia, 0, 0]) rotate([0, rot_b, 90])
            hueco_baqueta(
                cantidad_tornillos = cantidad_tornillos,
                profundidad_pieza  = profundidad_pieza,
                diametro           = diametro,
                holgura            = holgura_b,
                poly_n             = poly_n,
                familia_tuerca     = familia_tuerca,
                subtipo_tuerca     = subtipo_tuerca,
                medida_tornillo    = medida_tornillo
            );
    }
}


/* ============================================================
   JUNTA ARRAY
   N baquetas en linea con cuatro modos de rotacion:
     "gradual"       -> rotacion distribuida uniformemente en todos los elementos
     "extremos"      -> extremos a rot_principal, cuerpo fijo a rot_cuerpo
     "degrade"       -> extremos a rot_total, cuerpo graduado
     "solo_extremos" -> hull solo entre los dos extremos, sin perforaciones intermedias
                        (rot_a_extremo=0, rot_b_extremo=0, sep_extremos libre)
   ============================================================ */
module junta_array(
    cantidad           = _cantidad,
    distancia          = _distancia,
    ancho_baqueta      = _ancho_baqueta,
    rot_total          = 90,   // rango completo de rotacion (grados)
    rot_principal      = 90,   // rotacion de extremos en modo "extremos"
    rot_cuerpo         = 45,   // rotacion del cuerpo en modo "extremos"
    modo               = "gradual",  // "gradual" | "extremos" | "degrade" | "solo_extremos"
    rot_a_extremo      = 0,    // rotacion del primer extremo en modo "solo_extremos"
    rot_b_extremo      = 0,    // rotacion del segundo extremo en modo "solo_extremos"
    sep_extremos       = -1,   // separacion entre extremos en "solo_extremos" (-1 = distancia*cantidad)
    cantidad_tornillos = 2,
    profundidad_pieza  = _profundidad,
    diametro           = _diametro,
    holgura_a          = _holgura_a,
    holgura_b          = _holgura_b,
    interpolar_holgura = true,   // true: interpola entre holgura_a y holgura_b; false: todos usan holgura_b
    poly_n             = _poly_n,
    familia_tuerca     = _familia_tuerca,
    subtipo_tuerca     = _subtipo_tuerca,
    medida_tornillo    = _medida_tornillo,
    aligerado          = _aligerado,   // "no" | "huso" | "anillo" (utils/aligerado.scad)
    pared              = _pared_al,
    alma               = _alma_al
) {
    rot_parcial = rot_total / (cantidad - 1);
    function holgura_en(i) =
        interpolar_holgura
            ? holgura_a + (holgura_b - holgura_a) * (i - 1) / (cantidad - 1)
            : holgura_b;

    function rot_en(i) =
        modo == "extremos"
            ? ((i == 1 || i == cantidad) ? rot_principal : rot_cuerpo)
        : modo == "degrade"
            ? ((i == 1 || i == cantidad) ? rot_total : rot_parcial * i)
        : // "gradual" y "solo_extremos" usan la misma distribucion gradual
            rot_parcial * i;

    if (modo == "solo_extremos") {
        // Hull entre dos extremos; rot y separacion propios, independientes del array.
        _sep = (sep_extremos < 0) ? distancia * cantidad : sep_extremos;
        difference() {
            hull_aligerado(aligerado, alma) {
                rotate([0, rot_a_extremo, 90])
                    baqueta_solida(
                        ancho_baqueta   = ancho_baqueta,
                        diametro        = diametro,
                        holgura         = holgura_a,
                        poly_n          = poly_n,
                        familia_tuerca  = familia_tuerca,
                        subtipo_tuerca  = subtipo_tuerca,
                        medida_tornillo = medida_tornillo,
                        aligerado       = aligerado,
                        pared           = pared,
                        cantidad_tornillos = cantidad_tornillos);
                translate([_sep, 0, 0])
                    rotate([0, rot_b_extremo, 90])
                        baqueta_solida(
                            ancho_baqueta   = ancho_baqueta,
                            diametro        = diametro,
                            holgura         = holgura_b,
                            poly_n          = poly_n,
                            familia_tuerca  = familia_tuerca,
                            subtipo_tuerca  = subtipo_tuerca,
                            medida_tornillo = medida_tornillo,
                            aligerado       = aligerado,
                            pared           = pared,
                            cantidad_tornillos = cantidad_tornillos);
            }
            rotate([0, rot_a_extremo, 90])
                hueco_baqueta(
                    cantidad_tornillos = cantidad_tornillos,
                    profundidad_pieza  = profundidad_pieza,
                    diametro           = diametro,
                    holgura            = holgura_a,
                    poly_n             = poly_n,
                    familia_tuerca     = familia_tuerca,
                    subtipo_tuerca     = subtipo_tuerca,
                    medida_tornillo    = medida_tornillo
                );
            translate([_sep, 0, 0])
                rotate([0, rot_b_extremo, 90])
                    hueco_baqueta(
                        cantidad_tornillos = cantidad_tornillos,
                        profundidad_pieza  = profundidad_pieza,
                        diametro           = diametro,
                        holgura            = holgura_b,
                        poly_n             = poly_n,
                        familia_tuerca     = familia_tuerca,
                        subtipo_tuerca     = subtipo_tuerca,
                        medida_tornillo    = medida_tornillo
                    );
        }
    } else {
        difference() {
            hull_aligerado(aligerado, alma)
                for (i = [1:cantidad])
                    translate([distancia * i, 0, 0])
                        rotate([0, rot_en(i), 90])
                            baqueta_solida(
                                ancho_baqueta   = ancho_baqueta,
                                diametro        = diametro,
                                holgura         = holgura_en(i),
                                poly_n          = poly_n,
                                familia_tuerca  = familia_tuerca,
                                subtipo_tuerca  = subtipo_tuerca,
                                medida_tornillo = medida_tornillo,
                                aligerado       = aligerado,
                                pared           = pared,
                                cantidad_tornillos = cantidad_tornillos);
            for (i = [1:cantidad])
                translate([distancia * i, 0, 0])
                    rotate([0, rot_en(i), 90])
                        hueco_baqueta(
                            cantidad_tornillos = cantidad_tornillos,
                            profundidad_pieza  = profundidad_pieza,
                            diametro           = diametro,
                            holgura            = holgura_en(i),
                            poly_n             = poly_n,
                            familia_tuerca     = familia_tuerca,
                            subtipo_tuerca     = subtipo_tuerca,
                            medida_tornillo    = medida_tornillo
                        );
        }
    }
}


/* ============================================================
   JUNTA T
   Dos baquetas perpendiculares; el segundo brazo gira 90 en Y.
   cantidad_main: tornillos en el brazo principal
   cantidad_rama: tornillos en el brazo transversal
   ============================================================ */
module junta_T(
    ancho_baqueta      = 60,
    desface_centro     = [0, 0, -5],
    cantidad_main      = 2,
    cantidad_rama      = 1,
    profundidad_pieza  = _profundidad,
    diametro           = _diametro,
    holgura_a          = _holgura_a,
    holgura_b          = _holgura_b,
    poly_n             = _poly_n,
    familia_tuerca     = _familia_tuerca,
    subtipo_tuerca     = _subtipo_tuerca,
    medida_tornillo    = _medida_tornillo,
    aligerado          = _aligerado,   // "no" | "huso" | "anillo" (utils/aligerado.scad)
    pared              = _pared_al,
    alma               = _alma_al,
    // zonas para la optimizacion topologica (devkit/topologia):
    //   "pieza"   : la pieza normal
    //   "dominio" : envolvente maciza (donde puede haber material)
    //   "fija"    : husos de los dos palos (material obligatorio)
    //   "vacia"   : huecos de los palos y tornillos (sin material)
    zona               = "pieza"
) {
    module cuerpos(al) {
        baqueta_solida(
            ancho_baqueta   = ancho_baqueta,
            diametro        = diametro,
            holgura         = holgura_a,
            poly_n          = poly_n,
            familia_tuerca  = familia_tuerca,
            subtipo_tuerca  = subtipo_tuerca,
            medida_tornillo = medida_tornillo,
            aligerado       = al,
            pared           = pared,
            cantidad_tornillos = cantidad_main);
        translate([ancho_baqueta, 0, 0]) rotate([0, 90, 0])
            baqueta_solida(
                ancho_baqueta   = ancho_baqueta,
                diametro        = diametro,
                holgura         = holgura_b,
                poly_n          = poly_n,
                familia_tuerca  = familia_tuerca,
                subtipo_tuerca  = subtipo_tuerca,
                medida_tornillo = medida_tornillo,
                aligerado       = al,
                pared           = pared,
                cantidad_tornillos = cantidad_rama);
    }
    module huecos() {
        hueco_baqueta(
            cantidad_tornillos    = cantidad_main,
            profundidad_pieza     = profundidad_pieza,
            largo_hueco_principal = ancho_baqueta,
            desface_centro        = desface_centro,
            diametro              = diametro,
            holgura               = holgura_a,
            poly_n                = poly_n,
            familia_tuerca        = familia_tuerca,
            subtipo_tuerca        = subtipo_tuerca,
            medida_tornillo       = medida_tornillo
        );
        translate([ancho_baqueta, 0, 0]) rotate([0, 90, 0])
            hueco_baqueta(
                cantidad_tornillos    = cantidad_rama,
                profundidad_pieza     = profundidad_pieza,
                largo_hueco_principal = ancho_baqueta,
                diametro              = diametro,
                holgura               = holgura_b,
                poly_n                = poly_n,
                familia_tuerca        = familia_tuerca,
                subtipo_tuerca        = subtipo_tuerca,
                medida_tornillo       = medida_tornillo
            );
    }

    if (zona == "dominio")    hull() cuerpos("no");
    else if (zona == "fija")  cuerpos("huso");
    else if (zona == "vacia") huecos();
    else difference() {
        hull_aligerado(aligerado, alma) cuerpos(aligerado);
        huecos();
    }
}

/* Junta T con el cuerpo de la optimizacion topologica (devkit/topologia).
   El cuerpo sale de topologia/junta_T_<perfil>.stl (ya incluye los husos);
   aca se le restan los huecos exactos. Si el STL no existe, sale vacio
   (correr devkit/optimizar.sh junta_T <perfil>).                        */
module junta_T_topo(archivo = str("topologia/junta_T_", _perfil, ".stl")) {
    difference() {
        import(archivo);
        junta_T(zona = "vacia");
    }
}




/* ============================================================
   JUNTA Angulo
   Dos baquetas perpendiculares; el segundo brazo gira 90 en Y.
   cantidad_main: tornillos en el brazo principal
   cantidad_rama: tornillos en el brazo transversal
   ============================================================ */
module junta_angulo(
    ancho_baqueta      = 60,
    desface_centro     = [0, 0, -5],
    cantidad_main      = 2,
    cantidad_tornillos      = _cantidad_tornillos,
    profundidad_pieza  = _profundidad,
    diametro           = _diametro,
    holgura_a          = _holgura_a,
    holgura_b          = _holgura_b,
    poly_n             = _poly_n,
    familia_tuerca     = _familia_tuerca,
    subtipo_tuerca     = _subtipo_tuerca,
    medida_tornillo    = _medida_tornillo,
    cantidad           = _cantidad_junta_angular,
    angulo_total             = _angulo,
    aligerado          = _aligerado,   // "no" | "huso" | "anillo" (utils/aligerado.scad)
    pared              = _pared_al,
    alma               = _alma_al
) {
    difference() {
       
        //translate([ 0,ancho_baqueta, 0])rotate([0, 0,angulo ])
        //rotate_around(angulo, [0, 0,ancho_baqueta], [0,0, 0]){
        c= cantidad- 1;
        paso_ang= angulo_total / c;
        
        for(rot_y=[0:paso_ang:angulo_total])
         // almas: plano XY y el plano vertical que contiene a los dos ejes
         hull_aligerado(aligerado, alma, [[0, 0, 1], [cos(rot_y), sin(rot_y), 0]]) {
        rotate([0, 0,rot_y ])
        translate([ 0,ancho_baqueta, 0])rotate([0, 0,90 ])
            baqueta_solida(
                ancho_baqueta   = ancho_baqueta,
                diametro        = diametro,
                holgura         = holgura_a,
                poly_n          = poly_n,
                familia_tuerca  = familia_tuerca,
                subtipo_tuerca  = subtipo_tuerca,
                medida_tornillo = medida_tornillo,
                aligerado       = aligerado,
                pared           = pared,
                cantidad_tornillos = cantidad_main,
                // el hueco va con rotate([0,180,90]): angulo espejado (180 - a)
                angulo_tornillo = 180);
            //}
            translate([0, 0, 0]) rotate([0, 90, 0])
            
                baqueta_solida(
                    ancho_baqueta   = ancho_baqueta,
                    diametro        = diametro,
                    holgura         = holgura_b,
                    poly_n          = poly_n,
                    familia_tuerca  = familia_tuerca,
                    subtipo_tuerca  = subtipo_tuerca,
                    medida_tornillo = medida_tornillo,
                    aligerado       = aligerado,
                    pared           = pared,
                    cantidad_tornillos = cantidad_tornillos,
                    angulo_tornillo = angulo_total / 2);
        }
 for(rot_y=[0:paso_ang:angulo_total])
        rotate([0, 0,rot_y ])
        translate([ 0,ancho_baqueta, 0])rotate([0, 180,90])        hueco_baqueta(
            cantidad_tornillos    = cantidad_main,
            profundidad_pieza     = profundidad_pieza,
            largo_hueco_principal = ancho_baqueta,
            desface_centro        = desface_centro,
            diametro              = diametro,
            holgura               = holgura_a,
            poly_n                = poly_n,
            familia_tuerca        = familia_tuerca,
            subtipo_tuerca        = subtipo_tuerca,
            medida_tornillo       = medida_tornillo
        );
        translate([0, 0, 0]) rotate([0,90, 0])
            hueco_baqueta(
                profundidad_pieza     = profundidad_pieza,
                largo_hueco_principal = ancho_baqueta,
                diametro              = diametro,
                holgura               = holgura_b,
                poly_n                = poly_n,
                familia_tuerca        = familia_tuerca,
                subtipo_tuerca        = subtipo_tuerca,
                medida_tornillo       = medida_tornillo,
                cantidad_tornillos    = cantidad_tornillos,
                angulo_tornillo        = angulo_total/2
                );
                //profundidad_avellano // escribir module hueco_baqueta(

   }
    
    //MEJORAR EL AVELLANADO ya que la profundidad 
    //    cantidad_tornillos    = cantidad_tornillos,
    //angulo_tornillo       = angulo_tornillo,
}


/* ============================================================
   UNION LINEAL
   Dos baquetas colineales con sus huecos descentrados hacia
   la junta (desface_centro opuesto en cada extremo).
   ============================================================ */
module union_lineal(
    ancho_baqueta      = 60,
    desface_centro     = [0, 0, -5],
    cantidad_tornillos = 2,
    profundidad_pieza  = _profundidad,
    diametro           = _diametro,
    holgura_a          = _holgura_a,
    holgura_b          = _holgura_b,
    poly_n             = _poly_n,
    familia_tuerca     = _familia_tuerca,
    subtipo_tuerca     = _subtipo_tuerca,
    medida_tornillo    = _medida_tornillo,
    aligerado          = _aligerado,   // "no" | "huso" | "anillo" (utils/aligerado.scad)
    pared              = _pared_al,
    alma               = _alma_al
) {
    difference() {
        hull_aligerado(aligerado, alma) {
            baqueta_solida(
                ancho_baqueta   = ancho_baqueta,
                diametro        = diametro,
                holgura         = holgura_a,
                poly_n          = poly_n,
                familia_tuerca  = familia_tuerca,
                subtipo_tuerca  = subtipo_tuerca,
                medida_tornillo = medida_tornillo,
                aligerado       = aligerado,
                pared           = pared,
                cantidad_tornillos = cantidad_tornillos);
            translate([ancho_baqueta, 0, 0])
                baqueta_solida(
                    ancho_baqueta   = ancho_baqueta,
                    diametro        = diametro,
                    holgura         = holgura_b,
                    poly_n          = poly_n,
                    familia_tuerca  = familia_tuerca,
                    subtipo_tuerca  = subtipo_tuerca,
                    medida_tornillo = medida_tornillo,
                    aligerado       = aligerado,
                    pared           = pared,
                    cantidad_tornillos = cantidad_tornillos);
        }
        hueco_baqueta(
            cantidad_tornillos    = cantidad_tornillos,
            profundidad_pieza     = profundidad_pieza,
            largo_hueco_principal = ancho_baqueta,
            desface_centro        = desface_centro,
            diametro              = diametro,
            holgura               = holgura_a,
            poly_n                = poly_n,
            familia_tuerca        = familia_tuerca,
            subtipo_tuerca        = subtipo_tuerca,
            medida_tornillo       = medida_tornillo
        );
        translate([ancho_baqueta, 0, 0])
            hueco_baqueta(
                cantidad_tornillos    = cantidad_tornillos,
                profundidad_pieza     = profundidad_pieza,
                largo_hueco_principal = ancho_baqueta,
                desface_centro        = [0, 0, -ancho_baqueta],
                diametro              = diametro,
                holgura               = holgura_b,
                poly_n                = poly_n,
                familia_tuerca        = familia_tuerca,
                subtipo_tuerca        = subtipo_tuerca,
                medida_tornillo       = medida_tornillo
            );
    }
}


/* ============================================================
   TERMINAL / TAPON
   Un solo extremo de baqueta, cerrado.
   ============================================================ */
module terminal(
    ancho_baqueta      = 60,
    desface_centro     = [0, 0, -5],
    cantidad_tornillos = 2,
    profundidad_pieza  = _profundidad,
    diametro           = _diametro,
    holgura_a          = _holgura_a,
    poly_n             = _poly_n,
    familia_tuerca     = _familia_tuerca,
    subtipo_tuerca     = _subtipo_tuerca,
    medida_tornillo    = _medida_tornillo,
    aligerado          = _aligerado,   // "no" | "huso" | "anillo" (utils/aligerado.scad)
    pared              = _pared_al,
    alma               = _alma_al
) {
    difference() {
        baqueta_solida(
            ancho_baqueta   = ancho_baqueta,
            diametro        = diametro,
            holgura         = holgura_a,
            poly_n          = poly_n,
            familia_tuerca  = familia_tuerca,
            subtipo_tuerca  = subtipo_tuerca,
            medida_tornillo = medida_tornillo,
            aligerado       = aligerado,
            pared           = pared,
            cantidad_tornillos = cantidad_tornillos);
        hueco_baqueta(
            cantidad_tornillos    = cantidad_tornillos,
            profundidad_pieza     = profundidad_pieza,
            largo_hueco_principal = ancho_baqueta,
            desface_centro        = desface_centro,
            diametro              = diametro,
            holgura               = holgura_a,
            poly_n                = poly_n,
            familia_tuerca        = familia_tuerca,
            subtipo_tuerca        = subtipo_tuerca,
            medida_tornillo       = medida_tornillo
        );
    }
}


/* ============================================================
   TERMINAL CON EXTREMO GENÉRICO
   El children() define la forma del extremo/capuchón.

   alinear:
     "extremo"  -> origen del children() se ubica en la cara
                   exterior del cuerpo (x = ancho_baqueta/2).
                   Útil para esferas centradas en ese plano.
     "centrado" -> origen del children() coincide con el centro
                   del cuerpo (x = 0). Posicionamiento manual.

   cortar_cuerpo (default: false):
     false -> union simple: baqueta_solida + children().
              Solo se resta hueco_baqueta (comportamiento por defecto).
     true  -> adicionalmente recorta la parte del children() que
              quedaría dentro del cuerpo (x < extremo_x), dejando
              solo el capuchón que sobresale.
   ============================================================ */
module terminal_cosa(
    ancho_baqueta      = 60,
    desface_centro     = [0, 0, -5],
    alinear            = "extremo",   // "extremo" | "centrado"
    cortar_cuerpo      = true,
    cantidad_tornillos = 2,
    profundidad_pieza  = _profundidad,
    diametro           = _diametro,
    holgura_a          = _holgura_a,
    poly_n             = _poly_n,
    familia_tuerca     = _familia_tuerca,
    subtipo_tuerca     = _subtipo_tuerca,
    medida_tornillo    = _medida_tornillo,
    aligerado          = _aligerado,   // "no" | "huso" | "anillo" (utils/aligerado.scad)
    pared              = _pared_al,
    alma               = _alma_al
) {
    extremo_x = ancho_baqueta / 2;
    offset_x  = (alinear == "extremo") ? extremo_x : 0;

    difference() {
        union() {
            baqueta_solida(
                ancho_baqueta   = ancho_baqueta,
                diametro        = diametro,
                holgura         = holgura_a,
                poly_n          = poly_n,
                familia_tuerca  = familia_tuerca,
                subtipo_tuerca  = subtipo_tuerca,
                medida_tornillo = medida_tornillo,
                aligerado       = aligerado,
                pared           = pared,
                cantidad_tornillos = cantidad_tornillos);
            if (cortar_cuerpo) {
                // Solo la parte del children() que sobresale del extremo.
                difference() {
                    translate([offset_x, 0, 0]) children();
                    translate([extremo_x - 500, 0, 0]) cube(1000, center = true);
                }
            } else {
                // Union directa: el children() se superpone libremente con el cuerpo.
                translate([offset_x, 0, 0]) children();
            }
        }
        hueco_baqueta(
            cantidad_tornillos    = cantidad_tornillos,
            profundidad_pieza     = profundidad_pieza,
            largo_hueco_principal = ancho_baqueta,
            desface_centro        = desface_centro,
            diametro              = diametro,
            holgura               = holgura_a,
            poly_n                = poly_n,
            familia_tuerca        = familia_tuerca,
            subtipo_tuerca        = subtipo_tuerca,
            medida_tornillo       = medida_tornillo
        );
    }
}


/* ============================================================
   DEMO
   Una instancia de cada junta con los valores por defecto.
   ============================================================ */

// Doble perpendicular (rot_a=90, rot_b=0, default)
junta_doble();

// Doble en linea (ambos a 0)
translate([-100, -50, 0])
    junta_doble(rot_a = 0, rot_b = 0);

// Doble con giro parcial (120)
translate([-100, 50, 0])
    junta_doble(rot_a = 90, rot_b = 120);

// Array gradual (rotacion distribuida uniformemente)
translate([100, 0, 0])
    junta_array(modo = "gradual");

// Array extremos (extremos 90, cuerpo 45)
translate([100, -150, 0])
    junta_array(modo = "extremos");

// Array degrade (extremos a rot_total, cuerpo graduado)
translate([100, -250, 0])
    junta_array(modo = "degrade");

// Array solo extremos: hull entre el primero y el ultimo, sin perforaciones intermedias
translate([100, -350, 0])
    junta_array(modo = "solo_extremos");

// Junta T
translate([100, 100, 0])
    junta_T();

    
// Junta angulo
translate([-100, 360, 0])
    color([.75,0,.25])junta_angulo();
    
    
    
// Union lineal
translate([300, 100, 0])
    union_lineal();

// Terminal / tapon
translate([300, 200, 0])
    terminal();

// Terminal con extremo esférico (union directa, default)
translate([300, 300, 0])
    terminal_cosa()
        sphere(
            d  = grosor_baqueta(_diametro, _holgura_a, _familia_tuerca, _subtipo_tuerca, _medida_tornillo),
            $fn = _poly_n
        );

// Terminal con extremo cilíndrico (con recorte del lado del cuerpo activado)
translate([300, 400, 0])
    terminal_cosa(cortar_cuerpo = true)
        cylinder(r = 20, h = 22);
