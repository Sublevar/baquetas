# Estetica bioinspirada: forma fluida, metaballs y optimizacion

Objetivo: aligerar las piezas y darles una estetica propia con formas fluidas (metaballs,
filetes suaves, huecos de borde redondeado). Lo bioinspirado es el criterio (material donde
hace falta, sin cantos vivos, gradientes), **no imitar un hueso**. Descartado: red de
puntales finos (muy fina) y tuneles de Voronoi (literal, con aristas).

## Tecnica probada: metaballs (superficies implicitas)
- Jim Blinn (1982, "blobby objects") y Wyvill (1986, "soft objects", nucleo de alcance
  finito): cada elemento aporta un campo y la superficie es donde la suma vale un umbral.
  Dos elementos cercanos se funden con un cuello suave; un elemento negativo abre un hueco
  de borde redondeado. (Citados de memoria, no verificados en esta busqueda.)
- Implementado en OpenSCAD puro (`utils/metaballs.scad`, marching tetrahedra), hoy archivado en
  la rama `investigacion/aligerado`: la malla sale facetada. En main quedo el corte limpio por CSG
  (burbujas, ver `pendientes.md`).

## Referentes

**Joris Laarman, Bone Chair / Bone Furniture (2006).** Usa el algoritmo de Claus Mattheck
y Lothar Hartzheim (Karlsruhe), que imita como crecen arboles y huesos: ponen material solo
donde hace falta. El software se desarrollo para la industria automotriz (piezas de chasis;
las fuentes nombran a Opel / General Motors) y Laarman lo aplico a muebles. Se parte de un
bloque con cargas aplicadas y se va sacando el material que no trabaja. Silla en aluminio
(MoMA). Lectura estetica: ramas gruesas que se abren y se vuelven a juntar, huecos grandes
de borde blando, todo continuo (sin uniones visibles).

**Claus Mattheck (CAO / SKO).** Dos reglas que se pueden usar sin software: (1) el material
crece donde la tension es alta y se retira donde es baja (como el hueso, ley de Wolff);
(2) las transiciones son curvas de tension constante: sin cantos vivos (como la union de una
rama con el tronco).

**Zaha Hadid / parametricismo (Patrik Schumacher).** Superficies continuas, sin aristas,
gradientes en vez de modulos repetidos: el patron cambia de tamano y densidad a lo largo de
la pieza en funcion de un campo (aca: la distancia a los palos).

**Otros:** D'Arcy Thompson (*On Growth and Form*, 1917) y Frei Otto (forma encontrada por
el proceso, no dibujada); Neri Oxman (ecologia material: la densidad del material varia
con la funcion); Nervous System (Rosenkrantz y Louis-Rosenberg: patrones de crecimiento
simulados para joyeria y objetos impresos); Michael Hansmeyer (subdivision algoritmica).

**Hueso como estructura.** Cortical (cascara densa) + trabecular (red interior alineada con
las cargas, mas densa donde entra la fuerza). Investigacion academica que lo lleva al diseno
estructural: tesis del MIT *Trabecular topology* (remodelado oseo como metodo de diseno) y
la revision *Down to the Bone* (Materials, 2021) sobre conceptos bioinspirados en el hueso
para producto y arquitectura.

**Diseno posthumanista.** Corre al autor humano del centro: la forma la "encuentra" un
proceso (crecimiento, optimizacion, simulacion) y el disenador define reglas, cargas y
material. En la busqueda no aparecio un texto que una explicitamente posthumanismo,
parametricismo y optimizacion; queda para investigar (Rosi Braidotti como entrada teorica).

## Que se toma para las piezas

| Criterio | Como queda en `junta_T(aligerado = "burbujas" / "burbujas_extremo")` |
|---|---|
| Sacar material donde no trabaja | perforaciones grandes lejos de los tornillos, chicas cerca |
| Patron de Turing / burbujas | tamanos variados, reparto parejo; el extremo llena "maximo primero" |
| Sin cantos vivos (Mattheck) | elipses de borde curvo con chaflan de 45 grados |
| Exactitud donde hace falta | tubo de cada tornillo, bocas y huecos de palo: CSG exacto |

## Que fuentes sirven
Validas para esta linea: Mattheck (reglas de forma), Laarman (estetica de ramas fundidas),
Hadid/parametricismo (continuidad y gradientes), Nervous System (crecimiento simulado
impreso). Menos utiles ahora: las de hueso trabecular (MIT, *Down to the Bone*), porque
apuntan a imitar la microestructura del hueso, que no es el objetivo.

## Fuentes
- https://www.phillips.com/article/3516598
- https://www.phillips.com/article/96602744/the-bone-chair
- https://www.moma.org/collection/works/110207
- https://collections.vam.ac.uk/item/O1255920
- https://www.smithsonianmag.com/smithsonian-institution/have-we-been-building-chairs-all-wrong-180965194/
- https://dspace.mit.edu/handle/1721.1/111530
- https://doi.org/10.3390%2Fma14154226
