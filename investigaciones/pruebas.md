# Registro de pruebas impresas

Que se imprimio y anduvo, y que falta probar. Actualizar cada vez que se imprime algo
(tabla de estado + una linea en el registro de abajo + la tabla resumen de `readme.md`).

Desde dic 2026 el defecto es **hueco** (`_aligerado = "huso"` en `config.scad`): el STL con el
nombre comun (`juntas/T.stl`, `patas/base.stl`...) es la version hueca. Las macizas salen como
`*_maciza` (`stl/<perfil>/macizas/`). Lo probado hasta ahora es **todo macizo**.

Marcas: **OK** = impresa y anduvo · **sin probar** = solo compila · **—** = no hay esa version.
`hueca` = huso (puente hueco, cavidad cerrada); `anillo` = esqueleto; `burbujas` = huso perforado.

## Estado por pieza

### Juntas (`juntas.scad`)
| pieza | maciza | hueca / aligerada | notas |
|---|---|---|---|
| `junta_T` | **OK** (`junta_T_maciza`) | sin probar: hueca (`junta_T`), anillo, burbujas, burbujas_extremo | la salida de la cabeza (ver abajo) cambia tambien la maciza: ahora no queda la cuna sobre los tornillos principales |
| `junta_doble` (a 90) | **OK** (`junta_doble_maciza`) | sin probar: hueca (`junta_doble`), anillo | |
| `junta_doble_linea` | sin probar | sin probar (hueca) | no tiene entrada `*_maciza` |
| `junta_array_*` (4 modos) | sin probar | sin probar (hueca) | no tiene entrada `*_maciza` |
| `junta_angulo` | sin probar | sin probar (hueca) | no tiene entrada `*_maciza`; ver nota de `angulo_tornillo` en pendientes |
| `union_lineal` | sin probar | sin probar (hueca) | maciza: `union_lineal_maciza` |
| `terminal` | sin probar | sin probar (hueca) | maciza: `terminal_maciza` |

### Hirth (`hirth.scad`; solo la estandar tiene version hueca)
| pieza | maciza | notas |
|---|---|---|
| versiones anteriores (tope, cilindros, cilindros_90) | **OK** | lo probado fue anterior al estandar actual; `tope` cambio despues (`alinear_ejes`, z_c = 0) |
| `hirth_A/B` (estandar: `cilindros_calado` + media cana = tope en U, amplio rango) | sin probar (`hirth_A/B_maciza`) | **hueca por defecto**, sin probar: camisa fina + lobulos + quilla, puente vaciado. No confundir con la de 360 (`hirth_inv*`, `hirth_plano*`) |
| `hirth_calado_v`, `hirth_inv*`, `hirth_plano*` | sin probar | |

### Patas, apoyos, tripodes
| pieza | maciza | hueca | notas |
|---|---|---|---|
| `pata_base` | **OK** (`pata_base_maciza`) | sin probar (`pata_base`) | |
| `rotula_vastago`, `rotula_copa` | **OK** | — | |
| `pared_perpendicular` | **OK** (`pared_perpendicular_maciza`) | sin probar (`pared_perpendicular`) | |
| `pared_paralelo`, `estante_un_brazo`, `estante_esquinero` | **OK** | — | |
| `tripode_3`, `tripode_4`, `punta_pata_25/20` | **OK** (`*_maciza`) | sin probar (nombre comun) | hueco: camisas finas + lobulo; el hub lleva un nudo esferico en el centro |

### Tripode rebatible (`tripode_rebatible.scad`)
| pieza | maciza | hueca / aligerada | notas |
|---|---|---|---|
| `trb_collar_deslizante` | **OK** (`*_maciza`) | sin probar (nombre comun) | collares: camisa fina + lobulo del tornillo; horquillas iguales |
| `trb_tope_planchuela`, `trb_tope_varilla` (topes) | **OK** (`*_maciza`) | sin probar | |
| `trb_collar_pata_planchuela`, `trb_collar_pata_varilla` | **OK** (`*_maciza`) | sin probar | |
| `trb_tapa_pata` | **OK** (`trb_tapa_pata_maciza`) | sin probar | cupula y camisa finas + lobulo, mismo largo (no cambia el armado) |
| `trb_terminal_varilla` | **OK** | — | ya va a medida (tuerca lateral), sin version aligerada |

### Sin probar (todo macizo)
Diagonales y brazos, sin tornillo (`flexible_*`), elementos flex (`elem_*`), muebles, bridas,
estante de rollos. Domos: `domo2v_conector_*` salen **huecos** (camisas finas + lobulo + nudo
central de Ø manga + 2 paredes), kit: `stl/<perfil>/domos/2v/` (README fuente en `kits/domo_2v/`); maciza con `aligerado = "no"`.

## Cambios posteriores a las pruebas (re-verificar al imprimir)
- **Salida de la cabeza del tornillo** (`hueco_baqueta`, `salida_cabeza`): un cilindro de Ø cabeza
  hacia afuera, del largo del tornillo. Afecta a todas las piezas con tornillo de presion. Solo saca
  material que tapaba la cabeza (cuna del hull en la `junta_T`, piel en las huecas); donde el
  camino estaba libre la pieza no cambia.

## Registro (agregar una linea por impresion)
| fecha | pieza | version | perfil | resultado | notas |
|---|---|---|---|---|---|
| antes de dic 2026 | junta_T, junta_doble (90), patas, apoyos, tripodes, tripode rebatible, hirth (versiones anteriores) | maciza | pico04 | OK | registro hecho despues, sin detalle |
