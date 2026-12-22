#!/usr/bin/env bash
# Exporta un STL por pieza fisica, ordenado por tipo.
#
#   ./build.sh                 # perfil pico04 -> stl/pico04/
#   ./build.sh pico08          # perfil pico08 -> stl/pico08/
# Los perfiles estan definidos en config.scad (_perfiles).
#   ./build.sh pico04 hirth_A  # una sola pieza
#   OUT=/otra/carpeta ./build.sh
#   docker build -t baquetas . && docker run --rm -v "$PWD/stl:/app/stl" baquetas ./build.sh pico08
#   ./build.sh pico04 --comunes   # tanda de tornillos comunes -> stl_tornillos_comunes/pico04/
#                                 # (_tornilleria="comunes", solo versiones livianas: sin macizas/)
#
# Para agregar una pieza: lineas en piezas.scad y en LISTA (tipo/nombre:pieza).
set -euo pipefail
cd "$(dirname "$0")"

# openscad del PATH (Linux, Docker, CI); si no esta, la ruta de macOS; OPENSCAD=... lo pisa
if [[ -z "${OPENSCAD:-}" ]]; then
  if command -v openscad >/dev/null; then OPENSCAD="$(command -v openscad)"
  elif [[ -x /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD ]]; then OPENSCAD=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
  else echo "build.sh: no encuentro openscad (instalarlo o usar OPENSCAD=/ruta/openscad)" >&2; exit 2
  fi
fi
# --comunes en cualquier posicion: tanda de tornillos comunes (ver investigaciones/tornilleria.md)
COMUNES=0; POS=()
for a in "$@"; do
  if [[ "$a" == "--comunes" ]]; then COMUNES=1; else POS+=("$a"); fi
done
PERFIL="${POS[0]:-pico04}"
SOLO="${POS[1]:-}"
if (( COMUNES )); then OUT="${OUT:-stl_tornillos_comunes}/$PERFIL"; else OUT="${OUT:-stl}/$PERFIL"; fi

ARGS=(-D "_perfil=\"$PERFIL\"")   # config.scad valida que el perfil exista
(( COMUNES )) && ARGS+=(-D '_tornilleria="comunes"')

LISTA=(
  juntas/doble:junta_doble
  juntas/doble_linea:junta_doble_linea
  juntas/array_gradual:junta_array_gradual
  juntas/array_extremos:junta_array_extremos
  juntas/array_degrade:junta_array_degrade
  juntas/array_solo_extremos:junta_array_solo_extremos
  juntas/T:junta_T
  juntas/angulo:junta_angulo
  juntas/union_lineal:union_lineal
  juntas/terminal:terminal
  macizas/junta_doble:junta_doble_maciza
  macizas/junta_T:junta_T_maciza
  macizas/union_lineal:union_lineal_maciza
  macizas/terminal:terminal_maciza
  livianas/junta_doble_anillo:junta_doble_anillo
  livianas/junta_T_anillo:junta_T_anillo
  livianas/junta_T_burbujas:junta_T_burbujas
  livianas/junta_T_burbujas_extremo:junta_T_burbujas_extremo
  hirth/A:hirth_A
  hirth/B:hirth_B
  macizas/hirth/A:hirth_A_maciza
  macizas/hirth/B:hirth_B_maciza
  hirth/tope_A:hirth_tope_A
  hirth/tope_B:hirth_tope_B
  hirth/cil_A:hirth_cil_A
  hirth/cil_B:hirth_cil_B
  hirth/cil90_A:hirth_cil90_A
  hirth/cil90_B:hirth_cil90_B
  hirth/calado_v_A:hirth_calado_v_A
  hirth/calado_v_B:hirth_calado_v_B
  hirth/inv_A:hirth_inv_A
  hirth/inv_B:hirth_inv_B
  hirth/inv_pas_A:hirth_inv_pas_A
  hirth/inv_pas_B:hirth_inv_pas_B
  hirth/inv_al_A:hirth_inv_al_A
  hirth/inv_al_B:hirth_inv_al_B
  hirth/plano_A:hirth_plano_A
  hirth/plano_B:hirth_plano_B
  hirth/plano_pas_A:hirth_plano_pas_A
  hirth/plano_pas_B:hirth_plano_pas_B
  patas/base:pata_base
  macizas/pata_base:pata_base_maciza
  patas/rotula_vastago:rotula_vastago
  patas/rotula_copa:rotula_copa
  apoyos/pared_perpendicular:pared_perpendicular
  macizas/pared_perpendicular:pared_perpendicular_maciza
  apoyos/pared_paralelo:pared_paralelo
  apoyos/estante_un_brazo:estante_un_brazo
  apoyos/estante_esquinero:estante_esquinero
  diagonales/diagonal_45:diagonal_45
  diagonales/diagonal_45_doble:diagonal_45_doble
  diagonales/diagonal_135:diagonal_135
  diagonales/brazo:brazo
  diagonales/brazo_esquinero:brazo_esquinero
  tripodes/hub_3_patas:tripode_3
  tripodes/hub_4_patas:tripode_4
  tripodes/punta_pata_25:punta_pata_25
  tripodes/punta_pata_20:punta_pata_20
  macizas/tripodes/hub_3_patas:tripode_3_maciza
  macizas/tripodes/hub_4_patas:tripode_4_maciza
  macizas/tripodes/punta_pata_25:punta_pata_25_maciza
  macizas/tripodes/punta_pata_20:punta_pata_20_maciza
  tripode_rebatible/collar_deslizante:trb_collar_deslizante
  tripode_rebatible/planchuela/collar_tope:trb_tope_planchuela
  tripode_rebatible/planchuela/collar_pata:trb_collar_pata_planchuela
  tripode_rebatible/varilla/collar_tope:trb_tope_varilla
  tripode_rebatible/varilla/collar_pata:trb_collar_pata_varilla
  tripode_rebatible/varilla/terminal_varilla:trb_terminal_varilla
  tripode_rebatible/tapa_pata:trb_tapa_pata
  macizas/tripode_rebatible/collar_deslizante:trb_collar_deslizante_maciza
  macizas/tripode_rebatible/planchuela/collar_tope:trb_tope_planchuela_maciza
  macizas/tripode_rebatible/planchuela/collar_pata:trb_collar_pata_planchuela_maciza
  macizas/tripode_rebatible/varilla/collar_tope:trb_tope_varilla_maciza
  macizas/tripode_rebatible/varilla/collar_pata:trb_collar_pata_varilla_maciza
  macizas/tripode_rebatible/tapa_pata:trb_tapa_pata_maciza
  sin_tornillo/calibre_palo:flexible_calibre
  sin_tornillo/prueba_agarre:flexible_prueba
  sin_tornillo/acople:flexible_acople
  sin_tornillo/collar_deslizante:flexible_collar
  sin_tornillo/tapon:flexible_tapon
  sin_tornillo/cuna_ajuste:flexible_cuna
  elementos/manguito_tope:elem_manguito_tope
  elementos/hub_cruce:elem_hub_cruce
  elementos/bandeja:elem_bandeja
  elementos/canasto:elem_canasto
  elementos/brazo_estante:elem_brazo_estante
  elementos/multi_gancho:elem_multi_gancho
  elementos/base:elem_base
  elementos/tapa_plato:elem_tapa_plato
  muebles/esquinero_tabla:mueble_esquinero_tabla
  muebles/guia_cajon:mueble_guia_cajon
  muebles/bolsillo_panel:mueble_bolsillo_panel
  bridas/recta:brida_recta
  bridas/recta_pasante:brida_recta_pasante
  bridas/recta_nervios:brida_recta_nervios
  bridas/45:brida_45
  bridas/45_pasante:brida_45_pasante
  bridas/lateral_pasante:brida_lateral_pasante
  bridas/lateral_ciega:brida_lateral_ciega
  bridas/esquinero_2_caras:brida_esquinero_2
  bridas/esquinero_3_caras:brida_esquinero_3
  estante_rollos/esquina:rollo_esquina
  estante_rollos/cuna:rollo_cuna
  estante_rollos/buje:rollo_buje
  estante_rollos/tope:rollo_tope
  domos/2v/conector_0_central:domo2v_conector_0
  domos/2v/conector_1:domo2v_conector_1
  domos/2v/conector_2_base:domo2v_conector_2
)

fallos=0
for item in "${LISTA[@]}"; do
  destino="${item%%:*}"; pieza="${item##*:}"
  [[ -n "$SOLO" && "$SOLO" != "$pieza" ]] && continue
  # tornillos comunes: solo las versiones livianas
  (( COMUNES )) && [[ "$destino" == macizas/* ]] && continue
  mkdir -p "$OUT/$(dirname "$destino")"
  if "$OPENSCAD" "${ARGS[@]}" -D "pieza=\"$pieza\"" -o "$OUT/$destino.stl" piezas.scad >/dev/null 2>"$OUT/$destino.log"; then
    rm -f "$OUT/$destino.log"; echo "ok     $OUT/$destino.stl"
  else
    echo "FALLO  $pieza (ver $OUT/$destino.log)"; fallos=$((fallos+1))
  fi
done
exit $((fallos > 0))
