# Optimizacion topologica en Docker (Windows, PowerShell). En mac / Linux: devkit/optimizar.sh
#
#   .\devkit\optimizar.ps1 prueba
#   .\devkit\optimizar.ps1 voladizo
#   .\devkit\optimizar.ps1 junta_T pico04
#   .\devkit\optimizar.ps1 junta_T pico08 --voxel 1.5 --volfrac 0.2
param(
    [Parameter(Mandatory = $true)][string]$Caso,
    [string]$Perfil = "pico04",
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Resto
)
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$imagen = "baquetas-topologia"
docker build -q -t $imagen devkit/topologia | Out-Null
docker run --rm -v "${PWD}:/app" $imagen "casos/$Caso.json" --perfil $Perfil @Resto
