use <utils/tuercas_metricas.scad>;
use <utils/tuerca_UNC-UNF.scad>;
use <utils/tuerca_whitworth.scad>;
use <utils/avellanado_metrico.scad>;
use <utils/avellanado_whitworth.scad>;
use <utils/avellanado_americano.scad>;
use <utils/aligerado.scad>;

/* ============================================================
   PARÁMETROS GENERALES
   ============================================================ */

hueco_principal        = true;
diametro               = 24;     // diámetro de la baqueta/eje (mm)
poly_n                 = 16;
holgura                = .5;
largo_hueco_principal  = 120;
desface_centro = [0,0,0];
angulo_tornillo        = 0;      // ángulo de arranque del primer tornillo (grados)

// --- 1) Elegí la FAMILIA de rosca/tuerca ---
// "UNC" | "UNF" | "metrica" | "whitworth"
familia_tuerca  = "UNC";

// --- Elegí el SUBTIPO (vocabulario unificado) ---
// "normal" | "delgada" | "autoblocante" | "brida"
// (para UNC/UNF esto se traduce internamente a "jam"/"nylon")
subtipo_tuerca  = "normal";

// Medida del tornillo/rosca:
//   - "metrica"            -> milímetros (ej: 8 para M8)
//   - "UNC" / "UNF" / "whitworth" -> pulgadas decimales (ej: 0.1875 = 3/16")
medida_tornillo    = 0.1875;
profundidad_pieza  = 12;

// --- 2) Elegí cuántos tornillos (se distribuyen equiespaciados) ---
cantidad_tornillos = 1;      // 1, 2, 3, 4, 6, lo que necesites

ancho_baqueta = 30;           // largo del cilindro macizo (eje Y de la pieza)

/* ============================================================
   NORMALIZACIÓN DE SUBTIPOS ENTRE FAMILIAS
   UNC/UNF usan "jam"/"nylon", metrica/whitworth usan
   "delgada"/"autoblocante". Acá se traduce automáticamente.
   ============================================================ */

function subtipo_interno(familia, subtipo) =
    (familia == "UNC" || familia == "UNF") ?
        (subtipo == "delgada"      ? "jam"   :
         subtipo == "autoblocante" ? "nylon" :
         subtipo) : // "normal" y "brida" ya coinciden
    subtipo; // metrica y whitworth usan el vocabulario tal cual

/* ============================================================
   FUNCIONES AUX: ancho de llave según familia/subtipo/medida
   ============================================================ */

function ancho_tuerca(familia, subtipo, medida) =
    (familia == "UNC" || familia == "UNF") ? tuerca_unc(medida, subtipo_interno(familia, subtipo))[0] :
    (familia == "metrica")                 ? tuerca_metrica(medida, subtipo)[0] :
    (familia == "whitworth")                ? tuerca_whitworth(medida, subtipo)[0] :
    0;

function datos_tuerca(familia, subtipo, medida) =
    (familia == "UNC" || familia == "UNF") ? tuerca_unc(medida, subtipo_interno(familia, subtipo)) :
    (familia == "metrica")                 ? tuerca_metrica(medida, subtipo) :
    (familia == "whitworth")                ? tuerca_whitworth(medida, subtipo) :
    [0, 0, 0];

/* ============================================================
   FUNCIÓN AUX: profundidad estándar del avellanado (cabeza
   del tornillo) según familia, tomada de cada librería de
   avellanado (misma unidad que medida_tornillo de esa familia).
   ============================================================ */
function profundidad_avellano_tuerca(familia, medida) =
    (familia == "UNC" || familia == "UNF") ? altura_cabeza_americano(medida) :
    (familia == "metrica")                 ? altura_cabeza(medida) :
    (familia == "whitworth")                ? altura_cabeza_whitworth(medida) :
    0;

// Grosor de material necesario para alojar la tuerca elegida:
// diámetro del eje (+holgura) + 2 veces el ancho de llave de la tuerca.
// Es la misma cuenta que usabas a mano:
//   grosor = d + tuerca_unc(0.25,"normal")[0] * 2;
// Ahora con DEFAULTS: podés llamarla sin argumentos y toma los
// valores globales de arriba, o pisar solo los que necesites:
//   grosor_baqueta()                              -> usa todos los defaults
//   grosor_baqueta(medida = 8, familia = "metrica") -> pisa solo esos dos
reiterar_tuerca= 2.5;
function grosor_baqueta(
    diametro = diametro,
    holgura  = holgura,
    familia  = familia_tuerca,
    subtipo  = subtipo_tuerca,
    medida   = medida_tornillo
) = (diametro + holgura) + ancho_tuerca(familia, subtipo, medida) * reiterar_tuerca;

/* ============================================================
   ALIGERADO (ver utils/aligerado.scad)
   grosor_manga : diametro exterior de la manga fina
   ancho_anillo : diametro del lobulo de cada tornillo (huso): lo mas
                  grande entre la tuerca (entre puntas) y la cabeza del
                  tornillo, + un margen a cada lado de media pared
                  (minimo 2 mm).
   ============================================================ */
function grosor_manga(diametro = diametro, holgura = holgura, pared = 4) =
    diametro + holgura + 2 * pared;

function diametro_cabeza_familia(familia, medida) =
    (familia == "UNC" || familia == "UNF") ? diametro_cabeza_americano(medida) :
    (familia == "metrica")                 ? diametro_cabeza(medida) :
    (familia == "whitworth")               ? diametro_cabeza_whitworth(medida) :
    0;

function ancho_anillo(familia = familia_tuerca, subtipo = subtipo_tuerca,
                      medida = medida_tornillo, pared = 4) =
    max(ancho_tuerca(familia, subtipo, medida) / cos(30),
        diametro_cabeza_familia(familia, medida) + 0.6) + 2 * max(2, pared / 2);

/* ============================================================
   DISTRIBUCIÓN RADIAL CON children()
   Reparte "cantidad" copias de lo que le pases como hijo,
   girando alrededor del eje X, a distancia "radio", empezando
   en "angulo_offset".
   ============================================================ */

module distribuir_radial(cantidad, radio, angulo_offset = 0) {
    paso = 360 / cantidad;
    for (i = [0 : cantidad - 1]) {
        rotate([angulo_offset + i * paso, 0, 0])
            translate([0, 0, radio])
                children();
    }
}

module distribuir_radial_opuesto(cantidad, radio, angulo_offset = 0) {
    paso = 360 / cantidad;
    for (i = [0 : cantidad - 1]) {
        rotate([angulo_offset + i * paso + 180, 0, 0])
            translate([0, 0, radio])
                children();
    }
}

/* ============================================================
   SELECTOR DE AGUJERO+TUERCA SEGÚN FAMILIA
   Acá se conecta cada librería real con su nombre correcto.
   ============================================================ */

// bolsillo: profundidad del alojamiento de la tuerca (mm); -1 = alto de la tuerca
// segun la tabla (las librerias le suman su holgura de altura, 0.2 en UNC)
module agujero_tuerca(familia, subtipo, medida, profundidad_pieza, alivio, bolsillo = -1) {
    if (familia == "UNC" || familia == "UNF") {
        agujero_con_tuerca_unc(
            medida,
            profundidad_pieza = profundidad_pieza,
            tipo   = subtipo_interno(familia, subtipo),
            serie  = familia,
            profundidad_bolsillo = bolsillo,
            alivio = alivio
        );
    } else if (familia == "metrica") {
        agujero_con_tuerca_metrica(
            medida,
            tipo = subtipo,
            profundidad_pieza = profundidad_pieza,
            profundidad_bolsillo = bolsillo,
            alivio = alivio
        );
    } else if (familia == "whitworth") {
        agujero_con_tuerca_whitworth(
            medida,
            profundidad_pieza = profundidad_pieza,
            tipo = subtipo,
            profundidad_bolsillo = bolsillo,
            alivio = alivio
        );
    } else {
        echo(str("ATENCION: familia_tuerca desconocida: ", familia));
    }
}

/* ============================================================
   SELECTOR DE AVELLANADO (cabeza del tornillo) SEGÚN FAMILIA
   Solo el hueco cónico/cilíndrico para la cabeza, sin bolsillo
   de tuerca ni agujero pasante propio.
   ============================================================ */

module avellanado_tuerca(familia, medida, profundidad_avellano) {
    if (familia == "UNC" || familia == "UNF") {
        avellanado_cilindrico_americano(
            diametro_rosca_pulg = medida,
            profundidad_avellano = profundidad_avellano
        );
    } else if (familia == "metrica") {
        avellanado_cilindrico(
            diametro_rosca = medida,
            profundidad_avellano = profundidad_avellano
        );
    } else if (familia == "whitworth") {
        avellanado_cilindrico_whitworth(
            diametro_rosca_pulg = medida,
            profundidad_avellano = profundidad_avellano
        );
    } else {
        echo(str("ATENCION: familia_tuerca desconocida (avellanado): ", familia));
    }
}

/* ============================================================
   MÓDULO PRINCIPAL (el hueco / agujeros a restar)
   ============================================================ */

module hueco_baqueta(
    diametro              = diametro,
    holgura               = holgura,
    largo_hueco_principal = largo_hueco_principal,
    poly_n                = poly_n,
    familia_tuerca        = familia_tuerca,
    subtipo_tuerca        = subtipo_tuerca,
    medida_tornillo       = medida_tornillo,
    cantidad_tornillos    = cantidad_tornillos,
    profundidad_pieza     = profundidad_pieza,
    angulo_tornillo       = angulo_tornillo,
    hueco_principal       = hueco_principal,
    desface_centro        = desface_centro,
    agujero_cara_actual   = true,
    agujero_cara_opuesta  = true,
    salida_cabeza         = -1      // largo libre hacia afuera de la cabeza (mm); -1 = profundidad_pieza
) {
    d_ = diametro + holgura;
    r_ = d_ / 2;
    c_ = ancho_tuerca(familia_tuerca, subtipo_tuerca, medida_tornillo);
    datos_tuerca_ = datos_tuerca(familia_tuerca, subtipo_tuerca, medida_tornillo);
    espesor_tuerca_ = datos_tuerca_[1];
    diametro_brida_ = datos_tuerca_[2];
    largo_tornillo_ = profundidad_pieza;
    sagita_ = r_ - sqrt(pow(r_, 2) - pow(c_ / 2, 2)) + holgura;

    grosor_exterior_ = grosor_baqueta(diametro, holgura, familia_tuerca, subtipo_tuerca, medida_tornillo);
    radio_exterior_ = grosor_exterior_ / 2;
    profundidad_avellano_ = profundidad_avellano_tuerca(familia_tuerca, medida_tornillo);

    echo(str(
        "Tuerca -> familia=", familia_tuerca,
        " subtipo=", subtipo_tuerca,
        " medida=", medida_tornillo,
        " ancho_caras=", c_,
        " espesor=", espesor_tuerca_,
        " brida=", diametro_brida_
    ));
    largo_hueco_vastago_ = largo_tornillo_ - espesor_tuerca_ - profundidad_avellano_;
    echo(str(
        "Tornillo -> largo=", largo_tornillo_,
        " profundidad_avellanado=", profundidad_avellano_,
        " largo_hueco_vastago=", largo_hueco_vastago_
    ));
    echo(str(
        "Baqueta_solida -> diametro_interior=", d_,
        " radio_interior=", r_,
        " diametro_exterior=", grosor_exterior_,
        " radio_exterior=", radio_exterior_
    ));

    if (hueco_principal) {
        rotate([0, 90, 0]){
            translate(desface_centro){
                cylinder(d = d_, h = largo_hueco_principal, center = true, $fn = poly_n);
            }
        }
    }

    if (agujero_cara_actual)
        distribuir_radial(cantidad_tornillos, r_, angulo_tornillo)
            agujero_tuerca(familia_tuerca, subtipo_tuerca, medida_tornillo, profundidad_pieza, sagita_);

    // El avellanado va en la misma cara externa, alineado con cada tornillo:
    // de afuera hacia adentro queda avellanado -> tornillo (vástago) ->
    // hueco de la tuerca, y el hueco_principal atraviesa todo por el centro.
    // Debe arrancar justo en el radio exterior REAL de la baqueta_solida
    // (radio_exterior_), no a "profundidad_pieza" del eje, que es otra
    // medida y puede quedar flotando fuera del sólido.
    if (agujero_cara_opuesta)
        distribuir_radial(cantidad_tornillos, r_, angulo_tornillo)
            translate([0, 0, radio_exterior_ - r_])
                rotate([0, 180, 0])
                    avellanado_tuerca(familia_tuerca, medida_tornillo, profundidad_avellano_);

    // Salida de la cabeza: el avellanado solo va hacia adentro desde g/2. Sin esto
    //  - en el huso la cara plana del lobulo queda coplanar con la tapa del
    //    avellanado y el booleano deja una piel que tapa la cabeza;
    //  - en la junta_T el hull hacia la rama pasa por encima de los tornillos
    //    principales (cuna de 1.5-3.5 mm), tambien en la maciza.
    // Se vacia un cilindro de O cabeza hacia afuera, del largo del tornillo (el
    // lugar que hace falta para meterlo). Donde el camino ya estaba libre no cambia nada.
    salida_ = salida_cabeza < 0 ? profundidad_pieza : salida_cabeza;
    if (agujero_cara_opuesta && salida_ > 0)
        distribuir_radial(cantidad_tornillos, r_, angulo_tornillo)
            translate([0, 0, radio_exterior_ - r_ - 0.01])
                cylinder(d = diametro_cabeza_familia(familia_tuerca, medida_tornillo) + 0.6,
                         h = salida_ + 0.01, $fn = 32);
}

/* ============================================================
   PIEZA MACIZA (cilindro exterior ya con grosor calculado)
   ============================================================ */

module baqueta_solida(
    diametro              = diametro,
    holgura               = holgura,
    familia_tuerca        = familia_tuerca,
    subtipo_tuerca        = subtipo_tuerca,
    medida_tornillo       = medida_tornillo,
    ancho_baqueta         = ancho_baqueta,
    poly_n                = poly_n,
    aligerado             = "no",   // "no" | "huso" | "anillo" (ver utils/aligerado.scad)
    pared                 = 4,      // pared de la manga fina si aligerado != "no"
    x_anillo              = 0,      // estacion de los tornillos (x del centro)
    fn_exterior           = 64,     // facetas del exterior en las versiones livianas
    // los tornillos tienen que ser los mismos que en el hueco_baqueta de este cuerpo
    cantidad_tornillos    = cantidad_tornillos,
    angulo_tornillo       = angulo_tornillo
) {
    g = grosor_baqueta(diametro, holgura, familia_tuerca, subtipo_tuerca, medida_tornillo);
    if (aligerado == "no") {
        rotate([0, 90, 0])
            cylinder(d = g, h = ancho_baqueta, center = true, $fn = poly_n);
    } else {
        D  = grosor_manga(diametro, holgura, pared);
        w  = ancho_anillo(familia_tuerca, subtipo_tuerca, medida_tornillo, pared);
        d_ = diametro + holgura;
        translate([-ancho_baqueta / 2, 0, 0])
            cuerpo_liviano(ancho_baqueta, d_, D, g, w, [ancho_baqueta / 2 + x_anillo],
                           angulos_tornillos(cantidad_tornillos, angulo_tornillo),
                           pared, fn_exterior);
        echo(str("Aligerado (", aligerado, ") -> pared=", pared, " manga=", D,
                 " lobulo=", w, " hasta g=", g, " tornillos=", cantidad_tornillos));
    }
}

/* ============================================================
   USO
   ============================================================ */

difference() {
    baqueta_solida();
    hueco_baqueta();
}
translate([0,50,0])    
hueco_baqueta();

translate([0,-50,0])    
difference() {
    baqueta_solida(ancho_baqueta=10);
 translate([-5,0,0])    

    hueco_baqueta();
}

// --- Ejemplos de otras combinaciones, solo cambiando parámetros ---
// difference() {
//     baqueta_solida(familia_tuerca = "metrica", subtipo_tuerca = "autoblocante", medida_tornillo = 6);
//     hueco_baqueta(cantidad_tornillos = 6, familia_tuerca = "metrica", subtipo_tuerca = "autoblocante", medida_tornillo = 6);
// }

// grosor_baqueta() con distintos overrides:
// echo(grosor_baqueta());                                 // todo por defecto
// echo(grosor_baqueta(medida = 8, familia = "metrica"));   // pisa solo medida y familia
