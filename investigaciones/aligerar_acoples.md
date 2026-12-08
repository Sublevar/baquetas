# Aligerar los acoples (menos material, impresion mas rapida)

Estado: **implementado como opcion (`_aligerado = "huso"` o `"anillo"`), sin probar impreso, solo compila.**
Codigo: `utils/aligerado.scad` (reglas + geometria), `baqueta_solida` (`hueco_baqueta.scad`),
`acople_cuerpo` (`utils/acople.scad`), `juntas.scad`, `acople_pared` (perpendicular) y `pata_base`.
`huso` es el defecto; las macizas para comparar son `*_maciza` en `piezas.scad` (`stl/<perfil>/macizas/`).

## 1. Diagnostico
`grosor_baqueta()` = `(diametro + holgura) + ancho_tuerca * 2.5`. Con palo de 24, holgura 0.5
y tuerca 3/16" UNC (8.73 mm entre caras, 2.78 mm de alto): **Ø46.3 mm, pared de 10.9 mm maciza
en todo el contorno y todo el largo**. La tuerca, el tornillo y la cabeza ocupan solo una franja
de ~11 mm de ancho alrededor de cada tornillo. El resto es plastico que no trabaja.

Ademas las juntas (`junta_doble`, `junta_T`, `union_lineal`, `junta_angulo`, `junta_array`) hacen
`hull()` de los cuerpos: el puente entre palos queda como un bloque solido.

En FDM el tiempo depende casi linealmente del volumen extruido (a caudal maximo) y del relleno:
una pared de 11 mm son 2-4 perimetros + relleno + 2-4 perimetros interiores; una pared fina hecha
solo de perimetros no tiene relleno, ni cambios de patron, ni viajes.

Medido sobre el STL (pico04, `junta_doble`, mismo exterior 86.3 x 46.3 x 46.3):

| pieza | maciza | liviana (`anillo`) | ahorro |
|---|---|---|---|
| `junta_doble` (STL real, con huecos) | 104.0 cm³ | 61.7 cm³ | 41 % |
| manguito de 40 mm (cuenta, sin huecos) | 49 cm³ | 33 cm³ | 32 % |
| acople ciego de 60 mm (cuenta, sin hueco) | 73 cm³ | 39 cm³ | 46 % |

Cuanto mas largo el cuerpo, mas se ahorra (el anillo es fijo y la manga crece poco).

### Ronda 2: el huso (reemplaza al anillo y a la cascara)
¿Hace falta el anillo? No: solo daba profundidad al tornillo (tuerca adentro, cabeza afuera) y
eso hace falta en la direccion de cada tornillo, no en 360 grados. El **huso** es el `hull()` de
la manga fina y un lobulo cilindrico por tornillo que llega a g/2 (cara plana para la cabeza, mismo
tornillo de 20 mm). Sale convexo y liso: seccion ovalada con 2 tornillos opuestos, huevo con 1,
triangulo redondeado con 3, afinandose sin escalones hasta la manga en las puntas. El cuerpo
recibe `cantidad_tornillos` y `angulo_tornillo` (los mismos que su `hueco_baqueta`).

Modos (`_aligerado`): `"huso"` = husos y, en las juntas, el puente hueco por dentro (exterior liso,
cavidad cerrada con piel de `pared`); `"anillo"` = husos + almas en cruz (esqueleto, mas ahorro).
Exterior con 64 facetas; el hueco del palo sigue en `poly_n` (16) para no cambiar el ajuste.
Medido en STL (pico04):

| pieza | maciza | ronda 1 `cascara` | ronda 1 `anillo` | **`huso`** | `anillo` (husos + almas) |
|---|---|---|---|---|---|
| `junta_doble` | 104.0 cm³ | 82.3 | 63.7 | **55.4 (-47 %)** | 46.9 (-55 %) |
| `junta_T` | 205.3 cm³ | 133.6 | 89.5 | **86.1 (-58 %)** | 66.8 (-67 %) |

## 2. Estrategias para FDM rapido (lo que se aplica)
1. **Pared = n perimetros x ancho de linea.** Sin relleno: mas rapido y mas fuerte por gramo.
   `pared_min_linea()` redondea hacia arriba: pico04 (0.45) -> 8 perimetros = 3.6 mm;
   pico08 (0.85) -> 5 perimetros = 4.25 mm. En el slicer, poner al menos esa cantidad de
   perimetros para que la manga salga toda en paredes.
2. **Refuerzo local solo donde va el tornillo.** Anillo con el exterior de siempre (asi tornillo,
   tuerca y avellanado no cambian, mismo tornillo de 20 mm) y chaflanes de 45 grados: imprime sin
   soportes con el eje del palo vertical u horizontal.
3. **Almas en vez de bloques.** El `hull()` del puente se cambia por dos placas en cruz (`alma`):
   la flexion del puente la toma el alto de la placa, no el bloque lleno (como una viga doble T).
4. **Orientacion.** La tension circunferencial (la que abre la manga al apretar el tornillo)
   queda dentro de la capa si el eje del palo es vertical: es la orientacion mas fuerte para la
   manga. Con el eje horizontal la manga trabaja entre capas (PLA: ~la mitad de resistencia).

## 3. Algoritmos de remocion / simulacion (alternativas documentadas)
| metodo | que hace | pros | contras para este proyecto |
|---|---|---|---|
| **Reglas analiticas** (elegido) | formulas de viga/anillo dimensionan pared y alma | sin dependencias, en OpenSCAD, parametrico, instantaneo | aproximado; no ve concentraciones de tension |
| SIMP (Sigmund, "top88"/"top99") | malla de elementos con densidad 0..1, penaliza densidades intermedias, minimiza flexibilidad con volumen fijo | clasico, 88 lineas de Python/Matlab; en 2D sobre la seccion del manguito o el puente da la forma optima | necesita numpy/scipy (no instalados); 3D es lento; el resultado es una imagen que hay que redibujar en SCAD |
| ESO / BESO | quita (y en BESO repone) los elementos con menos tension en cada iteracion | intuitivo, resultado 0/1 sin grises | mismas dependencias y redibujo que SIMP |
| FEA externo (FreeCAD FEM + CalculiX) | se carga el STL, se fija el hueco del palo y se aplica la fuerza del tornillo / de flexion | valida la pieza real con sus huecos; muestra donde sobra material | manual, hay que mallar y elegir el material ortotropo de FDM |
| Diseno generativo (Fusion 360) | SIMP/level-set en la nube con restricciones de fabricacion | resultados organicos, restriccion "aditivo" | cerrado, no parametrico, formas lentas de imprimir |
| Slicer (modificadores, relleno adaptativo/gyroid, "solo perimetros" por zona) | no cambia la geometria, cambia el relleno | cero cambios de codigo | no saca el volumen de afuera, solo el de adentro; el tiempo baja poco |

Por que analitico: las piezas son cilindros con cargas conocidas (tornillo de presion, palanca del
palo); las formulas cerradas dan el orden de magnitud correcto, se recalculan solas con el perfil y
la medida del palo y no agregan dependencias. Para validar una pieza concreta, el siguiente paso
seria FEA con FreeCAD sobre `junta_doble.stl` (huso); para explorar formas nuevas del puente,
SIMP 2D (requiere `python3 -m venv` + `pip install numpy scipy`).

### Discusion: ¿optimizacion topologica?
Ventajas: pone material solo en los caminos de carga, da formas organicas, rinde en puentes y
brazos (junta_T, diagonales, cartelas de muebles). Desventajas: sale una malla, no un SCAD
parametrico (si cambia el palo, la holgura o el perfil hay que recalcular); SIMP supone material
isotropo (el PLA es mas debil entre capas); sin filtro de voladizo genera formas que piden soporte
(mas lento de imprimir); depende de cargas supuestas; el espesor minimo tiene que ser >= varias
lineas; en 3D es pesado. En la manga rinde poco (la forma la dictan el palo y el tornillo).
Conclusion: buen camino para los puentes, como herramienta aparte. Se implemento como devkit
hibrido en Docker (`devkit/topologia/`, ver su README): el SCAD exporta las zonas (dominio, fija =
husos, vacia = huecos), Python optimiza y devuelve el cuerpo, OpenSCAD resta los huecos exactos.
**Estado (2026-12-08):** el devkit se movio a la rama `investigacion/topologia` (no esta en main).
La `junta_T` con 40 iteraciones no dio una pieza util. En main se sigue con un aligerado
bioinspirado: perforaciones en burbuja (`junta_T(aligerado = "burbujas" | "burbujas_extremo")`;
ver `estetica_bioinspirada.md`; otros experimentos en la rama `investigacion/aligerado`).

## 4. Modelo analitico (supuestos SIN VALIDAR, constantes en `utils/aligerado.scad`)
- PLA impreso: `sigma_al = 20 MPa` admisible (conservador por la union entre capas).
- Manga como anillo con carga puntual del tornillo y reaccion opuesta:
  `M = F*R/pi`, `t = sqrt(6M/(b*sigma))`. Con `F = 300 N`, R ~ 14 mm, b = 40 mm -> t = 3.2 mm,
  por debajo de la minima absoluta (`pared_min_al = 3.5 mm`), que manda.
  Nota: donde aprieta el tornillo esta el anillo completo (~11 mm), asi que la manga fina solo
  toma la presion repartida del palo y la flexion general.
- Alma del puente: `e = 6M/(h^2*sigma)` con `M_puente_al = 15 N*m` (unos 5 kg a 30 cm) y h = Ø
  de la manga -> ~2.2 mm; manda la pared (3.6 / 4.25 mm).
- Tiempo: `minutos_aprox(volumen, caudal)`; referencia ~15 mm³/s (pico04) y ~35 mm³/s (pico08).
  Solo orientativo: el slicer es la medida real.

## 5. Siguientes pasos
1. Imprimir `junta_doble_maciza` y `junta_doble` (huso) en PLA con los dos picos; comparar peso y tiempo
   en Bambu Studio, apretar el tornillo hasta que patine o se marque y cargar el puente.
2. Hecho (sin probar impreso): `_aligerado = "huso"` es el defecto en `config.scad`.
3. Hecho: el huso (lobulo por tornillo) reemplazo al anillo.
4. Anillo mas bajo: hoy el anillo mantiene Ø`grosor_baqueta` para no cambiar el tornillo de 20 mm;
   la tuerca solo necesita ~r + 2.8 + 2 + cabeza (Ø~41). Con un tornillo mas corto se baja el anillo.
5. Extender a `hirth.scad` (dientes y topes dependen de g), `diagonales.scad` (el collar con la
   diagonal entrando en una manga fina puede dejar cuchillas), tripodes, domos, muebles, bridas,
   porta_rollos, sin_tornillo y elementos_flex.
