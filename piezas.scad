include <config.scad>
use <juntas.scad>
use <hirth.scad>
use <patas.scad>
use <apoyos.scad>
use <diagonales.scad>
use <tripodes.scad>
use <tripode_rebatible.scad>
use <sin_tornillo.scad>
use <elementos_flex.scad>
use <muebles.scad>
use <domos.scad>
use <bridas.scad>
use <porta_rollos.scad>

/* ============================================================
   SELECTOR DE PIEZAS
   Una pieza fisica por STL. Se elige con -D:

     openscad -D 'pieza="junta_doble"' -o junta_doble.stl piezas.scad

   build.sh recorre toda la lista y ordena los STL por tipo.
   Para agregar una pieza: una linea aca y una en build.sh.
   ============================================================ */
pieza = "ninguna";

// --- juntas ---
if      (pieza == "junta_doble")             junta_doble();
else if (pieza == "junta_doble_linea")       junta_doble(rot_a = 0, rot_b = 0);
else if (pieza == "junta_array_gradual")     junta_array(modo = "gradual");
else if (pieza == "junta_array_extremos")    junta_array(modo = "extremos");
else if (pieza == "junta_array_degrade")     junta_array(modo = "degrade");
else if (pieza == "junta_array_solo_extremos") junta_array(modo = "solo_extremos");
else if (pieza == "junta_T")                 junta_T();
else if (pieza == "junta_angulo")            junta_angulo();
else if (pieza == "union_lineal")            union_lineal();
else if (pieza == "terminal")                terminal();
// --- aligeradas (sin probar; ver investigaciones/aligerar_acoples.md) ---
// "huso": lobulo ovalado por tornillo, liso, puente hueco por dentro. "anillo" = husos + almas (esqueleto).
else if (pieza == "junta_doble_liviana")     junta_doble(aligerado = "huso");
else if (pieza == "junta_T_liviana")         junta_T(aligerado = "huso");
else if (pieza == "union_lineal_liviana")    union_lineal(aligerado = "huso");
else if (pieza == "terminal_liviana")        terminal(aligerado = "huso");
else if (pieza == "junta_doble_anillo")      junta_doble(aligerado = "anillo");
else if (pieza == "junta_T_anillo")          junta_T(aligerado = "anillo");
// --- optimizacion topologica (devkit/topologia): zonas que lee el devkit y la pieza final ---
else if (pieza == "junta_T_zona_dominio")    junta_T(zona = "dominio");
else if (pieza == "junta_T_zona_fija")       junta_T(zona = "fija");
else if (pieza == "junta_T_zona_vacia")      junta_T(zona = "vacia");
else if (pieza == "junta_T_topo")            junta_T_topo();

// --- hirth (cada mitad en su propio marco, dientes hacia arriba) ---
// ESTANDAR: cilindros_calado + media_cana (defecto de junta_hirth)
else if (pieza == "hirth_A")                 junta_hirth(vista = "A");
else if (pieza == "hirth_B")                 junta_hirth(vista = "B");
else if (pieza == "hirth_tope_A")            junta_hirth(modo = "tope", vista = "A");
else if (pieza == "hirth_tope_B")            junta_hirth(modo = "tope", vista = "B");
else if (pieza == "hirth_cil_A")             junta_hirth(modo = "cilindros", vista = "A");
else if (pieza == "hirth_cil_B")             junta_hirth(modo = "cilindros", vista = "B");
else if (pieza == "hirth_cil90_A")           junta_hirth(modo = "cilindros_90", vista = "A");
else if (pieza == "hirth_cil90_B")           junta_hirth(modo = "cilindros_90", vista = "B");
else if (pieza == "hirth_calado_v_A")        junta_hirth(modo = "cilindros_calado", forma_tope = "v", vista = "A");
else if (pieza == "hirth_calado_v_B")        junta_hirth(modo = "cilindros_calado", forma_tope = "v", vista = "B");
else if (pieza == "hirth_inv_A")             junta_hirth(modo = "cilindros_inv", vista = "A");
else if (pieza == "hirth_inv_B")             junta_hirth(modo = "cilindros_inv", vista = "B");
else if (pieza == "hirth_inv_pas_A")         junta_hirth(modo = "cilindros_inv", vista = "A", asiento = "pasante");
else if (pieza == "hirth_inv_pas_B")         junta_hirth(modo = "cilindros_inv", vista = "B", asiento = "pasante");
else if (pieza == "hirth_inv_al_A")          junta_hirth(modo = "cilindros_inv", vista = "A", alinear_ejes = true);
else if (pieza == "hirth_inv_al_B")          junta_hirth(modo = "cilindros_inv", vista = "B", alinear_ejes = true);
else if (pieza == "hirth_plano_A")           junta_hirth(modo = "plano", vista = "A");
else if (pieza == "hirth_plano_B")           junta_hirth(modo = "plano", vista = "B");
else if (pieza == "hirth_plano_pas_A")       junta_hirth(modo = "plano", vista = "A", asiento = "pasante");
else if (pieza == "hirth_plano_pas_B")       junta_hirth(modo = "plano", vista = "B", asiento = "pasante");

// --- patas ---
else if (pieza == "pata_base")               pata_base();
else if (pieza == "pata_base_liviana")       pata_base(aligerado = "huso");
else if (pieza == "rotula_vastago")          pata_rotula(vista = "vastago");
else if (pieza == "rotula_copa")             pata_rotula(vista = "copa");

// --- apoyos ---
else if (pieza == "pared_perpendicular")     acople_pared();
else if (pieza == "pared_perpendicular_liviana") acople_pared(aligerado = "huso");
else if (pieza == "pared_paralelo")          acople_pared(modo = "paralelo", largo = 70);
else if (pieza == "estante_un_brazo")        apoyo_estante();
else if (pieza == "estante_esquinero")       apoyo_estante(brazos = [0, 90]);


// --- diagonales y brazos (angulo desde el poste; ver diagonales.scad) ---
else if (pieza == "diagonal_45")             acople_diagonal(angulo = 45);
else if (pieza == "diagonal_45_doble")       acople_diagonal(angulo = 45, azimuts = [0, 180]);
else if (pieza == "diagonal_135")            acople_diagonal(angulo = 135);
else if (pieza == "brazo")                   acople_brazo();
else if (pieza == "brazo_esquinero")         acople_brazo(azimuts = [0, 90]);

// --- tripodes ---
else if (pieza == "tripode_3")               pie_tripode(patas = 3, apertura = 25);
else if (pieza == "tripode_4")               pie_tripode(patas = 4, apertura = 20);
else if (pieza == "punta_pata_25")           punta_pata(apertura = 25);
else if (pieza == "punta_pata_20")           punta_pata(apertura = 20);

// --- tripode rebatible (ver tripode_rebatible.scad; tirante de planchuela o de varilla) ---
else if (pieza == "trb_collar_deslizante")   collar_deslizante();
else if (pieza == "trb_tope_planchuela")     collar_tope(tirante = "planchuela");
else if (pieza == "trb_tope_varilla")        collar_tope(tirante = "varilla");
else if (pieza == "trb_collar_pata_planchuela") collar_pata(tirante = "planchuela");
else if (pieza == "trb_collar_pata_varilla") collar_pata(tirante = "varilla");
else if (pieza == "trb_tapa_pata")           tapa_pata();
else if (pieza == "trb_terminal_varilla")    terminal_varilla();


// --- sin tornillo, para palos de 22 a 24 mm (ver sin_tornillo.scad); salen de pie, boca arriba ---
else if (pieza == "flexible_acople")         rotate([0, -90, 0]) acople_flexible();
else if (pieza == "flexible_collar")         rotate([0, -90, 0]) collar_flexible();
else if (pieza == "flexible_tapon")          rotate([0, -90, 0]) tapon_flexible();
else if (pieza == "flexible_cuna")           cuna_ajuste();
else if (pieza == "flexible_calibre")        calibre_palo();
else if (pieza == "flexible_prueba")         prueba_flexible();


// --- elementos sin tornillo (ver elementos_flex.scad; PRUEBAS pendientes alli) ---
else if (pieza == "elem_manguito_tope")      manguito_tope();
else if (pieza == "elem_hub_cruce")          hub_cruce();
else if (pieza == "elem_bandeja")            bandeja();
else if (pieza == "elem_canasto")            canasto();
else if (pieza == "elem_brazo_estante")      brazo_estante();
else if (pieza == "elem_multi_gancho")       multi_gancho();
else if (pieza == "elem_base")               base_flex();
else if (pieza == "elem_tapa_plato")         tapa_plato();

// --- muebles con tornillo de presion (ver muebles.scad) ---
else if (pieza == "mueble_esquinero_tabla")  rotate([180, 0, 0]) esquinero_tabla();   // placa contra la cama
else if (pieza == "mueble_guia_cajon")       guia_cajon();
else if (pieza == "mueble_bolsillo_panel")   bolsillo_panel();

// --- domos geodesicos 2V (ver domos.scad; cantidades y plan de corte en domo_info) ---
// los angulos no dependen del radio; otra frecuencia = otros tipos (domo_conector(k, frecuencia = n))
else if (pieza == "domo2v_conector_0")       domo_conector(0, frecuencia = 2);   // central (5 bocas) x6
else if (pieza == "domo2v_conector_1")       domo_conector(1, frecuencia = 2);   // 6 bocas x10
else if (pieza == "domo2v_conector_2")       domo_conector(2, frecuencia = 2);   // base, 4 bocas x10

// --- bridas tipo sombrero para madera y superficies (ver bridas.scad) ---
else if (pieza == "brida_recta")             brida_sombrero();
else if (pieza == "brida_recta_pasante")     brida_sombrero(pasante = true);
else if (pieza == "brida_recta_nervios")     brida_sombrero(nervios = true);
else if (pieza == "brida_45")                brida_sombrero(angulo = 45);
else if (pieza == "brida_45_pasante")        brida_sombrero(angulo = 45, pasante = true);
else if (pieza == "brida_lateral_pasante")   brida_lateral();
else if (pieza == "brida_lateral_ciega")     brida_lateral(pasante = false);
else if (pieza == "brida_esquinero_2")       brida_esquinero(caras = 2);
else if (pieza == "brida_esquinero_3")       brida_esquinero(caras = 3);

// --- estante de rollos de filamento (ver porta_rollos.scad; cortes y compras en estante_rollos()) ---
else if (pieza == "rollo_esquina")           esquina_estante();   // pie y tapa, x8
else if (pieza == "rollo_cuna")              cuna_estante();      // x8
else if (pieza == "rollo_buje")              buje_rollo();        // x2 por rollo
else if (pieza == "rollo_tope")              tope_rollo();

else echo(str("piezas.scad: pieza desconocida o sin elegir -> '", pieza, "'"));
