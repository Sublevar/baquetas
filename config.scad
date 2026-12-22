/* ============================================================
   CONFIG COMUN
   Un solo lugar para los valores compartidos por todas las
   piezas. Se carga con:  include <config.scad>
   (include, no use: use no exporta variables)

   Para otra impresora / pico: elegir el perfil (abajo) y regenerar
   todo, o pisarlo desde la linea de comandos:
       openscad -D '_perfil="pico08"' ...
   ./build.sh pico08 lo hace por vos.
   ============================================================ */

/* ---------- PERFILES DE IMPRESION ----------
   Cada perfil fija los valores que dependen de la boquilla.
   Para agregar uno: una fila nueva en _perfiles.
     pico04: boquilla 0.4 o menor, holgura radial 0.5 mm
     pico08: boquilla 0.8 (Bambu A1, extra draft custom), holgura 1.5 mm
   Columnas: [nombre, holgura radial (mm), ancho de linea (mm)]
   El ancho de linea sirve para que las paredes del aligerado sean
   multiplo de perimetros (ver utils/aligerado.scad).                   */
_perfil = "pico04";    // "pico04" | "pico08"

_perfiles = [
    ["pico04", 0.5, 0.45],
    ["pico08", 1.5, 0.85],
];

_i_perfil = [for (i = [0 : len(_perfiles) - 1]) if (_perfiles[i][0] == _perfil) i];
assert(len(_i_perfil) == 1,
       str("config.scad: perfil desconocido '", _perfil, "' (ver _perfiles)"));

// Baqueta / eje
_diametro        = 24;     // diametro interior del eje (mm)
_holgura         = _perfiles[_i_perfil[0]][1];   // holgura radial: sale del perfil
_poly_n          = 16;     // resolucion de circulos
_ancho_linea     = _perfiles[_i_perfil[0]][2];   // ancho de linea: sale del perfil

// Tornillo de presion / tuerca
_familia_tuerca  = "UNC";       // "UNC" | "UNF" | "metrica" | "whitworth"
// Tanda de tornilleria (ver investigaciones/tornilleria.md):
//   "anterior" = linea principal, tuercas de tabla (lo de siempre).
//   "comunes"  = tanda de tornillos comunes del kit (cabeza tanque/redonda,
//                tuercas medidas mas altas: 3/16" 4,5 mm, 1/4" 6 mm) y tuerca
//                central de la Hirth en 7 mm. Sale con
//                ./build.sh pico04 --comunes  ->  stl_tornillos_comunes/pico04/
_tornilleria     = "anterior";  // "anterior" | "comunes"
// "comprada" = tuercas del kit medidas con calibre (solo UNC 3/16" y 1/4"):
// mismo ancho entre caras que la tabla, mas altas. Con "normal" la tuerca
// del kit de 3/16" asoma 1,5 mm dentro del hueco del palo.
_subtipo_tuerca  = _tornilleria == "comunes" ? "comprada" : "normal";
                   // "normal" | "delgada" | "autoblocante" | "brida" | "comprada"
_medida_tornillo = 0.1875;      // pulgadas para UNC/UNF/whitworth; mm para metrica

// Grosor de material para alojar tornillo (profundidad_pieza)
_profundidad     = 20;

// Pared minima entre dos huecos de baqueta que se acercan (mm).
// Con pico 0.8 conviene >= 2 perimetros (1.6 mm); 3 queda comodo.
_pared_min       = 3;

/* ---------- ALIGERADO (utils/aligerado.scad) ----------
   SIN PROBAR IMPRESO. "no" = cuerpo macizo de siempre.
   "huso"   = manga fina + un lobulo por tornillo que llega al exterior de
              siempre, todo en un hull: seccion ovalada que se afina (liso).
              En las juntas el puente queda hueco por dentro.
   "anillo" = los mismos husos + almas en cruz en vez del puente (esqueleto,
              mas ahorro, aspecto de nervios).
   "huso" es el defecto (sin probar impreso). Las macizas salen como
   piezas *_maciza en piezas.scad (aligerado = "no").
   Lo usan juntas.scad, acople_pared y pata_base (via acople_cuerpo) y las
   piezas *_maciza y *_anillo de piezas.scad.
   Investigacion: investigaciones/aligerar_acoples.md                  */
_aligerado       = "huso";   // "no" | "huso" | "anillo"
_pared_manga     = 0;      // pared de la manga fina (mm); 0 = automatica
_alma            = 0;      // espesor de las almas del puente (mm); 0 = automatico

/* ---------- JUNTA HIRTH (hirth.scad) ----------
   Crestas por vuelta: el paso de giro es 360/_n_dientes grados.
   Tambien fija los pasos libres del modo "cilindros_calado"
   (ver investigaciones/hirth_tope_calado.md).                    */
_n_dientes       = 24;

/* ---------- PALO DE ESCOBA (acoples sin tornillo) ----------
   AJUSTAR DESPUES DE LAS PRUEBAS: estos valores gobiernan sin_tornillo.scad y
   elementos_flex.scad. Imprimir primero calibre_palo y prueba_agarre con el palo
   real, y recien despues tocar estos numeros (ver investigaciones/).            */
_palo_min           = 22;     // diametro nominal del palo mas fino (mm)
_palo_max           = 24;     // diametro nominal del palo mas grueso (mm)
_palo_ovalidad      = 0.5;    // margen a cada lado para palos no simetricos (mm)
_palo_precarga      = 0.3;    // apriete radial sobre el palo mas fino (mm)
_palo_espesor_brazo = 2.4;    // espesor radial de cada brazo flexible (mm)
_palo_largo_flex    = 30;     // largo de la zona flexible junto a la boca (mm)
