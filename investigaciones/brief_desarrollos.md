# Baquetas: un sistema abierto de acoples para varillas de madera

*Brief del proyecto, diciembre de 2026.*

## De qué se trata

Baquetas es un sistema de diseño abierto y modular para construir estructuras móviles y
desmontables con varillas de madera comunes (baquetas de 24 mm) y piezas impresas en 3D.
La idea es simple: la madera hace de estructura, y las piezas impresas resuelven cada
encuentro. Uniones, ángulos, apoyos, bisagras, pies.

El sistema apunta a costos módicos y a materiales que se consiguen en cualquier ferretería o
maderera. Las baquetas se compran por metro y los tornillos son estándar. Las piezas se imprimen
en una impresora hogareña y todo se arma y se desarma con una llave.

El mismo sistema cubre un espectro amplio:

- **Prototipos y docencia:** maquetas y estructuras para explorar formas y enseñar.
- **Diseño y arte:** instalaciones, montajes y estructuras efímeras.
- **Entornos domésticos y de taller:** estantes, muebles y soportes.
- **Estructuras grandes:** domos, trípodes y armazones que se llevan al campo y se vuelven a
  guardar.

## La pieza que lo une todo

Todo el sistema descansa en un mismo gesto: **un hueco donde entra la baqueta y un tornillo
que la aprieta**. Cada pieza tiene ese acople, con una tuerca escondida dentro del plástico y
un tornillo de 3/16" que presiona la madera. No hay pegamento ni encastres a presión que se
gasten. Se afloja, se mueve y se vuelve a apretar.

Como el acople es siempre el mismo, una baqueta cortada para un mueble sirve después para un
trípode o un domo. Las piezas cambian; el palo y el tornillo no.

El proyecto también tiene en cuenta que no todas las impresoras son iguales. Hay dos perfiles
de impresión: uno para boquilla fina (0.4 mm) y otro para boquilla gruesa (0.8 mm, más rápida).
Cada perfil ajusta la holgura para que la madera entre justa en los dos casos.

## Cómo fue creciendo

**Julio de 2026: el acople.** El proyecto empezó por el problema más chico y más importante:
cómo alojar una tuerca dentro de un cilindro impreso para que un tornillo apriete la madera. De
esas pruebas salieron los huecos con tuerca prisionera y los avellanados. A fin de mes había un
primer prototipo funcional y empezaron las primeras juntas: a 90°, en T, en línea y en serie.

**Agosto: la boquilla gruesa.** Para imprimir más rápido y con piezas más fuertes, se ajustó
todo para boquilla de 0.8 mm. Así nació la idea de los perfiles de impresión.

**Septiembre y octubre: ángulos, patas y apoyos.** Llegaron las juntas a cualquier ángulo, los
pies para apoyar en el piso, las rótulas, los acoples de pared y los soportes de estante. El
sistema dejó de ser solo uniones entre palos y empezó a tocar el mundo: el piso, la pared, el
mueble.

**Noviembre: diagonales, trípodes y la junta Hirth.** Con las diagonales y los trípodes aparecieron
las primeras estructuras que se paran solas. En paralelo se trabajó la **junta Hirth**, una unión
de dientes radiales que permite girar un palo respecto de otro de a un diente (15°) y fijarlo con
un solo tornillo. Es la articulación del sistema: lo que lo vuelve ajustable. También se
investigaron cierres sin tornillo, con brazos flexibles, para palos de escoba de diámetro
irregular, y una línea de muebles: estantes, cajones y paneles.

**Diciembre: estructuras completas.** Con las piezas básicas probadas, el sistema pasó a
proponer objetos enteros:

- **Junta Hirth estándar:** de todas las variantes se eligió una como la de uso general.
- **Trípode rebatible:** un pie plegable al estilo de los pies de luz, con tirantes metálicos,
  que se abre y se cierra deslizando un collar. Tiene una versión reforzada.
- **Domos geodésicos:** de 2,20 m de diámetro, o de 4 m si se usan baquetas enteras. Los propios
  archivos calculan cuántos conectores imprimir, a qué largo cortar cada palo y cuántas baquetas
  comprar.
- **Bridas:** conectores para fijar baquetas a madera y otras superficies, incluidos los rincones
  de una caja.
- **Estante para rollos de filamento:** 16 rollos sobre baquetas, con barras que se levantan para
  cambiar un rollo sin desarmar nada.

En el camino el sistema aprendió a hacer cuentas. Además de dibujar las piezas, el diseño de una
estructura entrega la lista de compras: qué imprimir, qué cortar, cuántas baquetas comprar y
cómo aprovecharlas. Por ejemplo, el domo se dimensionó para sacar dos palos de cada baqueta de
120 cm.

## Qué está probado

Ya se imprimieron y probaron:

- **Las juntas básicas**: dobles, en T, en ángulo, en serie, uniones y terminales.
- **Las juntas Hirth**, en versiones anteriores a la estándar elegida en diciembre.
- **Las patas, los apoyos y los trípodes.**

Esto valida lo central: el acople con tuerca prisionera, las holguras de los perfiles y la idea
de que una pieza impresa puede sostener una estructura de madera.

Lo de diciembre todavía no se imprimió: la Hirth estándar, el trípode rebatible, los domos,
las bridas y el estante. Tampoco se probaron las líneas de muebles y de cierres sin tornillo.
Está diseñado y verificado en el modelo, pero falta la prueba real.

## Hacia dónde va

- Imprimir y probar las estructuras de diciembre, empezando por las más chicas (bridas y
  estante), antes de pasar al domo.
- Agregar a los domos un pie o un anclaje al piso.
- Retomar el perfil rectangular, que está en las premisas del proyecto desde el principio, para
  listones además de varillas redondas.
- Seguir con las uniones sin tornillo y con los muebles, que abren el sistema a palos más baratos
  y a usos domésticos.

## Dónde está cada cosa

| Familia | Archivo | Estado |
| --- | --- | --- |
| Acople base (hueco, tuerca, avellanado) | `hueco_baqueta.scad`, `utils/` | Probado |
| Juntas básicas | `juntas.scad` | Probado |
| Juntas Hirth | `hirth.scad` | Probado (versiones anteriores); estándar nueva sin probar |
| Patas y apoyos | `patas.scad`, `apoyos.scad` | Probado |
| Trípodes y diagonales | `tripodes.scad`, `diagonales.scad` | Probado |
| Trípode rebatible | `tripode_rebatible.scad` | Sin probar |
| Domos | `domos.scad` | Sin probar |
| Bridas | `bridas.scad` | Sin probar |
| Estante de rollos | `porta_rollos.scad` | Sin probar |
| Sin tornillo y elementos flexibles | `sin_tornillo.scad`, `elementos_flex.scad` | Sin probar |
| Muebles | `muebles.scad` | Sin probar |

El detalle técnico de cada familia está en `readme.md`, y lo que falta revisar en
`investigaciones/pendientes.md`.
