#!/usr/bin/env bash
# Optimizacion topologica en Docker (mac / Linux). En Windows: devkit/optimizar.ps1
#
#   devkit/optimizar.sh prueba                 # comprobar el entorno (rapido)
#   devkit/optimizar.sh voladizo               # prueba del algoritmo (sin SCAD)
#   devkit/optimizar.sh junta_T pico04         # caso de devkit/topologia/casos/junta_T.json
#   devkit/optimizar.sh junta_T pico08 --voxel 1.5 --volfrac 0.2
#
# Salida: topologia/<caso>_<perfil>.stl (+ .json con la historia). Despues:
#   ./build.sh pico04 junta_T_topo
set -euo pipefail
cd "$(dirname "$0")/.."
CASO="${1:?uso: devkit/optimizar.sh <caso> [perfil] [opciones]}"
PERFIL="${2:-pico04}"
shift; [[ $# -gt 0 ]] && shift
IMAGEN=baquetas-topologia
docker build -q -t "$IMAGEN" devkit/topologia >/dev/null
docker run --rm -v "$PWD:/app" "$IMAGEN" "casos/$CASO.json" --perfil "$PERFIL" "$@"
