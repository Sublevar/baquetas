# Tornilleria del kit (dic 2026)

Cambio de tornillos y tuercas. **Sin probar impreso**: las cuentas salen del codigo y de las
medidas a calibre; solo se verifico que compila.

## Como se usa (tanda aparte, la linea principal no cambia)

Solo para esta tanda. La linea principal sigue con las tuercas de tabla de siempre
(`_tornilleria = "anterior"` en `config.scad`). La tanda sale con:

    ./build.sh pico04 --comunes          # -> stl_tornillos_comunes/pico04/
    ./build.sh pico08 --comunes          # -> stl_tornillos_comunes/pico08/
    ./build.sh pico04 --comunes junta_T  # una sola pieza

`--comunes` pasa `-D _tornilleria="comunes"` y exporta **solo las versiones livianas** (huso
por defecto, mas anillo y burbujas); se saltean las `macizas/`. `stl_tornillos_comunes/` no
se versiona (`.gitignore`).

## Lo comprado

| Uso | Tornillo | Tuerca |
|---|---|---|
| Presion (todas las piezas) | N.10-24 UNC (3/16") x 1/2", cabeza tanque o redonda | hex 3/16" UNC, 8,7 entre caras (max 9,3) |
| Eje central Hirth | 1/4"-20 UNC x 1 3/4", cabeza tanque o redonda | hex 1/4" UNC, 11,1 entre caras |

## Medidas reales vs. lo que tenia el codigo

| | Antes (codigo / tornillo viejo) | Medido |
|---|---|---|
| Tuerca 3/16", alto | 2,78 (tabla ANSI, 7/64") | **4,5** |
| Tuerca 3/16", entre caras | 8,73 | 8,7 (igual) |
| Tornillo 3/16", largo total | 13 (cabeza avellanada) | **16** (cabeza redonda; ~12,7 bajo cabeza + ~3,3 de cabeza) |
| Tuerca 1/4", alto | 5,56 (7/32") | **6,0** |
| Tuerca 1/4", entre caras | 11,11 | 11,1 (igual) |
| Tornillo 1/4", largo total | — | **48,5** (44,45 bajo cabeza + ~4 de cabeza) |

El ancho entre caras coincide con la tabla, asi que **el grosor de las piezas (g) no cambia**:
g sale de `diametro + holgura + 2,5 x entre caras` (`grosor_baqueta`). Lo que cambia es la
profundidad del alojamiento de la tuerca.

## Que se cambio

- `utils/tuerca_UNC-UNF.scad`: subtipo nuevo `"comprada"` (`tuerca_unc_comprada`), con 4,5 mm
  para N.10 y 6,0 mm para 1/4"; el resto de las medidas cae en la tabla normal.
- `config.scad`: `_tornilleria` (`"anterior"` por defecto | `"comunes"`). Con `"comunes"`,
  `_subtipo_tuerca = "comprada"` en todas las piezas con tornillo de presion: juntas T y
  dobles, hirth, patas, apoyos, tripodes, domos, muebles, bridas, porta rollos.
- `hueco_baqueta.scad`: `agujero_tuerca(..., bolsillo = -1)` permite fijar la profundidad del
  alojamiento (pasa `profundidad_bolsillo` a las tres librerias).
- `hirth.scad`: `_prof_tuerca_central = 7` (solo con `"comunes"`; si no, -1 = tabla) para la tuerca del eje central (todos los modos:
  `tope`, cilindros, calado, inv, plano). Las librerias suman 0,2 de holgura: queda en 7,2.

## Tornillo de presion 3/16" (juntas T, Hirth y el resto)

Seccion radial de la pared (desde el hueco del palo hacia afuera), con los valores por defecto
(`pico04`, palo 24 + 0,5):

| | Antes | Ahora |
|---|---|---|
| Pared total (g/2 - r) | 10,91 | 10,91 |
| Alojamiento de tuerca (sobre el hueco) | 2,98 | 4,70 |
| Plastico entre tuerca y asiento de cabeza | 4,68 | 2,96 |
| Rebaje de cabeza (Ø 11,3) | 3,25 | 3,25 |
| Tuerca que asoma dentro del hueco del palo | **1,5** (el "area saliente") | 0 |

- La cabeza apoya a 7,66 mm del hueco del palo. Con ~12,7 bajo cabeza la punta puede entrar
  hasta ~5 mm en el hueco: sobra recorrido para apretar (antes ~2 mm).
- La rosca toma la tuerca entera (4,5 mm) antes de llegar al palo.
- El rebaje de la cabeza no se toco: sigue la tabla de cabeza avellanada (Ø 10,74 + 0,6,
  3,25 de alto) y la cabeza redonda medida (~3,3) entra igual. **Medir el diametro de la
  cabeza**: una "tanque" (truss) N.10 de norma mide ~12,3 y no entraria en 11,3; si entra
  como se comprobo, es redonda (~9,5) o tanque chica.
- Quedan 2,96 mm de plastico entre la tuerca y la cabeza: es lo que trabaja al apretar.
  Probar que no se aplaste ni se parta (sobre todo en el huso, donde el lobulo es fino de
  costado: 2,3 mm entre las puntas de la tuerca y el borde del lobulo, igual que antes).

## Eje central de la Hirth (1/4" x 1 3/4")

Pila de las dos mitades (modo estandar `cilindros_calado`, y tambien `tope`): 2 x g/2 = 46,3 mm.

| | |
|---|---|
| Rebaje de cabeza en A | 4,06 (+0,5 de entrada) |
| Alojamiento de tuerca en B | 7,2 (antes 5,76) |
| Tuerca dentro del alojamiento | 6,0: queda hundida ~1,2 mm |
| Punta del tornillo respecto de la cara de B | sobresale ~2,2 mm |

- La profundidad del alojamiento no mueve la punta (eso lo fija el asiento de la cabeza en A):
  el tornillo de 1 3/4" sobresale ~2 mm de la cara de abajo de B con o sin el cambio, como se
  vio al armar ("casi no sobresale"). La tuerca entra con holgura de 1,2 mm y la rosca la
  atraviesa entera (la punta pasa ~3,4 mm la tuerca).
- Si se quiere la punta al ras: hundir ~2,5 mm mas el rebaje de la cabeza en A (no se hizo).

## Efectos secundarios

- `terminal_varilla` (tripode rebatible): la camisa va a medida de la tuerca
  (`trb_d_cuerpo`) y la ranura lateral usa su alto, asi que crece ~3,4 mm de diametro
  (de Ø 24,4 a ~27,8). Revisar si eso molesta en el armado.
- Bisagras del tripode rebatible: 3/16" pasante con tuerca por fuera; con tornillos de 1/2"
  verificar que alcance el largo para la tuerca de 4,5 mm.
- Las piezas de la linea principal (y las ya impresas) tienen alojamientos de 2,98 mm: con
  estas tuercas asoman 1,5 mm dentro del hueco. Con el kit, usar `stl_tornillos_comunes/`.

## A probar

- Imprimir una `junta_T` y una `hirth_B` y verificar: tuerca 3/16" al ras del hueco, tuerca
  1/4" entra y no gira, apriete sin partir el plastico entre tuerca y cabeza.
- Confirmar el diametro de cabeza del 3/16" y del 1/4" (rebajes Ø 11,3 y Ø 14,1).
