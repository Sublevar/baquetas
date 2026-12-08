# Devkit: optimizacion topologica

Saca material donde no trabaja usando SIMP 3D (el metodo clasico de Sigmund / "top88" llevado
a 3D). Corre todo en Docker: no hace falta instalar Python ni librerias (mac, Linux, Windows).

## Uso
```
devkit/optimizar.sh prueba                   # 1) comprobar el entorno: rapido (estimado < 1 min, sin medir)
devkit/optimizar.sh voladizo                 # prueba del algoritmo (viga en voladizo, ~1.5 min)
devkit/optimizar.sh junta_T pico04           # puente de la junta T
devkit/optimizar.sh junta_T pico08 --voxel 1.5 --volfrac 0.2 --iter 100
./build.sh pico04 junta_T_topo               # pieza final: cuerpo optimizado - huecos exactos
```
Windows (PowerShell): `.\devkit\optimizar.ps1 junta_T pico04`.
La primera vez se construye la imagen `baquetas-topologia` (un par de minutos: compila pyamg en arm64).

Salida en `topologia/`: `<caso>_<perfil>.stl` (cuerpo: puente optimizado + husos exactos, SIN los
huecos) y `<caso>_<perfil>.json` (parametros, tiempo, volumen e historia de la flexibilidad).

## Estado (8 dic 2026) y como seguir
- Imagen Docker: se construye y anda en mac arm64 (pyamg se compila; por eso lleva g++).
- `voladizo`: corrido y terminado, 94 s, 7.1 cm3 (20 % de la caja), malla estanca:
  `topologia/voladizo_pico04.stl` para mirar.
- `prueba`: caso chico agregado al final; todavia no se corrio (tiempo estimado, no medido).
- `junta_T`: corrido a medias y detenido a pedido (28 iteraciones en 170 s, ~6 s cada una, la
  flexibilidad bajaba normal). Falta correrlo entero (~80 iteraciones, ~8 min estimados), mirar el
  STL y despues `./build.sh pico04 junta_T_topo`. Recien ahi agregar `junta_T_topo` a `build.sh`.
- Lecciones de velocidad: pyamg con el nivel grueso por defecto ("pinv") tardaba 8 s por
  iteracion -> `coarse_solver="splu"` (25 veces mas rapido). SuperLU directo en 3D es lento (36 s)
  y queda apagado (`limite_directo = 0`). No correr dos contenedores a la vez.
- Pendientes: filtro de voladizo, validar cargas, casos para diagonales y cartelas.

## Como funciona
1. **El SCAD manda.** La pieza exporta tres zonas (`junta_T(zona = ...)` en `juntas.scad`):
   `dominio` (la envolvente maciza: donde puede haber material), `fija` (los husos de cada palo:
   material obligatorio, la manga y el lobulo del tornillo) y `vacia` (huecos de palos y tornillos).
2. Voxeliza (`voxel` mm) y arma apoyos y cargas sobre la superficie de los huecos, segun los
   cilindros del caso (`casos/<caso>.json`).
3. SIMP: rigidez E(x) = Emin + x^3 (E0 - Emin), minimiza la flexibilidad sumada de todos los casos
   de carga con la fraccion de volumen `volfrac` sobre la zona libre. Filtro de densidad con radio
   = max(`lineas_min` x ancho de linea, 1.5 voxel) (espesor minimo imprimible) y proyeccion
   Heaviside (beta 1 -> 16) para que no queden grises. Solver CG + multigrilla (pyamg).
4. Marching cubes + suavizado Taubin, recorte al dominio y union con los husos exactos.
5. OpenSCAD importa el STL y resta los huecos exactos (`junta_T_topo`), asi el ajuste del palo y
   del tornillo es el mismo que en el resto de las piezas.

## Un caso nuevo
- En el SCAD: un parametro `zona` en el modulo de la pieza (ver `junta_T`), tres lineas en
  `piezas.scad` (`<pieza>_zona_dominio|fija|vacia`) y un modulo `<pieza>_topo` como `junta_T_topo`.
- En `casos/<pieza>.json`: `apoyos` y `cargas` como cilindros (`eje`, `centro`, `radio_max` =
  radio hasta donde se toman los nodos desde el eje, `largo`), con `fuerza` [N] o `momento` [N mm].

## Limitaciones (leer antes de imprimir)
- Material isotropo: el PLA impreso es mas debil entre capas. Orientar la pieza para que los
  cordones principales queden en el plano de la capa.
- Sin filtro de voladizo todavia: la forma puede pedir soportes. Siguiente paso: filtro de
  Langelaar con la direccion de impresion.
- Las cargas son supuestas (300 N por direccion); el resultado es tan bueno como esas cargas.
- La malla no es parametrica: si cambia el palo, la holgura o el perfil, hay que recalcular.
- Voxel de 2 mm = rapido (minutos) pero grueso; 1.5 mm o menos multiplica tiempo y memoria.
- Nada de esto esta probado impreso.
