# Pendientes y advertencias

Estado: todo compila en OpenSCAD. **Estado de pruebas pieza por pieza: `pruebas.md`** (actualizarlo
al imprimir). Probadas, todas macizas: `junta_T`, `junta_doble` a 90, patas, apoyos, tripodes,
tripode rebatible y Hirth (versiones anteriores al estandar). Las versiones huecas (defecto) y
aligeradas, y las demas uniones, estan **sin probar**.

## Tornilleria nueva (dic 2026, `investigaciones/tornilleria.md`, sin probar, solo compila)
- **Tanda aparte**: `./build.sh <perfil> --comunes` -> `stl_tornillos_comunes/<perfil>/`, solo
  livianas. La linea principal sigue igual (`_tornilleria = "anterior"` en `config.scad`).
- Tuercas compradas mas altas que la tabla ANSI: 3/16" 4,5 mm (antes 2,78) y 1/4" 6 mm.
  Con `"comunes"`, `_subtipo_tuerca = "comprada"` agranda el alojamiento en todas las piezas
  (con la linea principal la tuerca de 3/16" asoma 1,5 mm dentro del hueco del palo). g no cambia.
- Tuerca central de la Hirth: alojamiento de 7 mm (`_prof_tuerca_central` en `hirth.scad`, solo "comunes").
  El 1/4" x 1 3/4" sobresale ~2 mm de la cara de B (no depende del alojamiento).
- Probar: tuerca al ras en `junta_T` y Hirth, plastico entre tuerca y cabeza (2,96 mm) al
  apretar, diametro real de las cabezas, y `terminal_varilla` que crece ~3,4 mm.

## Muebles (`muebles.scad`)
- **Alta probabilidad de que se rompan.** Las placas planas de `esquinero_tabla`, `guia_cajon`
  y `bolsillo_panel` salen de un collar con una placa en voladizo de 8 mm; la union placa-collar
  es donde van a fallar (y las capas quedan en el sentido peor al imprimir de pie).
- **A agregar: un triangulo a modo de L (refuerzo/cartela)** bajo cada placa, entre el collar y
  la placa, para trabajar a compresion y no solo a flexion. Antes habia una cartela (se saco al
  quitar los cantos); hay que volver a ponerla como triangulo en L, **sin cantos laterales**,
  y definir si se imprime de pie o con la placa en la cama.
- Los tornillos de presion tambien pueden deslizar bajo carga (ver `propuesta_muebles.md`):
  segundo tornillo o tope inferior.

## Hirth (`hirth.scad`, un solo script, `junta_hirth(modo = ...)`)
- **Estandar elegido (a imprimir y probar): `cilindros_calado` + `forma_tope = "media_cana"`**,
  defecto de `junta_hirth()`. Piezas: `hirth_A`/`hirth_B` = estandar; el tope original pasa a
  `hirth_tope_A/B` y el calado en V a `hirth_calado_v_A/B`.
- Modos hechos: `tope` (original), `cilindros` (palos libres solo 150-210 grados) y
  `cilindros_90` (libres desde 90 grados, recortando los flancos del hull con `r_corte = radio + 10`).
  El valor `radio + 10` se midio solo con los valores por defecto (R30, 24 dientes, `pico04`);
  verificar con `pico08`, otros radios y otros numeros de dientes.
- **A realizar: variante de cilindros con alto = diametro del acople.** Hoy el cilindro mide el
  radio del acople (g/2) y el eje del palo cae a la altura de los dientes. La variante con el
  cilindro del alto del diametro (g) queda pendiente de disenar y comparar.
- **A realizar: hirths con angulos "al punto de los dientes".** Anotado tal cual; interpretacion
  a confirmar: que los angulos posibles de la junta (y su rango libre) queden definidos y
  calculados en funcion del paso de los dientes (360/n_dientes), con la tabla de pasos libres
  informada por la propia pieza, en vez de medirlos a mano.
- **Nuevos (sin probar, solo compilan): `cilindros_calado`, `cilindros_inv` y `plano`.**
  - `plano` es la ex `hirth_plano.scad` (archivo borrado, migrado a `hirth.scad`). Se arreglo el
    tornillo central: antes el hull disco-palo tapaba la tuerca y la cabeza. Ahora se resta despues
    del hull (`hirth_tornillo_central`), con `asiento = "eje"` (canal desde abajo hasta el eje del
    palo) o `"pasante"` (pie plano abajo, tornillo de unos 100 mm).
  - `cilindros_inv`: los dientes van en la cara plana y cada palo queda de su lado del plano de
    union (giro libre en 360). Es `hirth_plano_mitad` con base = g/2.
  - `cilindros_calado`: tope en V invertida (o `forma_tope = "media_cana"`) a `d_tope` del eje.
    La cuenta es theta_min = 2*atan(w/d), con w = g/2 + luz_tope (para angulos chicos da ~2w/d rad).
    Con `d_tope = 0` sale de `angulo_min` (45). Matematica en `hirth_tope_calado.md`. **Verificar con `vista = "choque"` en
    `pasos = k_min`** (tiene que salir vacia): la cuenta toma el palo como franja de ancho 2w y
    deja aparte el flanco del hull (que llega hasta d_tope). Con 45 grados el acople se alarga
    (largo = d_tope + profundidad del hueco).
- **Nuevo (sin probar, solo compila): ejes de los palos en el mismo plano (`alinear_ejes`).**
  Referencia z = 0 = plano medio de los dientes; B es A volteada, asi que el desfase entre ejes
  es 2*|z_c|. `tope`: ahora por defecto z_c = 0 y el tope crece a max(alto_tope, g/2) (antes el
  desfase era 2*(alto_tope - g/2)); cambia la geometria de `hirth_A/B` y el largo del tornillo
  central. Cilindros: ya tenian z_c = 0. `cilindros_inv`/`plano`: opcional (`hirth_inv_al_A/B`),
  fuerza asiento pasante y niega los dientes con r_corte = radio + 10 como `cilindros_90`, asi que
  se pierde el giro libre en 360. **Verificar `vista = "choque"`** en tope (pasos 6) y en inv
  alineado (pasos 6 = 90 grados): tiene que salir vacia.
## Tripode rebatible (`tripode_rebatible.scad`, probado impreso, macizo)
- Topologia: patas articuladas en el collar de ARRIBA (deslizante), tirantes desde el collar de
  ABAJO (tope fijo) hasta un `collar_pata` regulable. Con los tirantes bajando del tope hacia la
  pata, **subir el collar deslizante abre las patas y bajarlo las pliega** (ver la tabla del echo).
- Verificar en el armado que nada choque en todo el recorrido (de 0 grados hasta el maximo): solo
  se razono a mano que las lenguas y los cuerpos quedan fuera de las horquillas. Con la pata
  plegada (0 grados) pasa por fuera de las horquillas del tope (`trb_r_pin_pata`).
- Tornillos de las bisagras: 3/16" pasante con tuerca por fuera (sin alojamiento de tuerca).
  Ver si conviene tuerca autoblocante para regular la friccion.
- Horquillas en voladizo de ~70 mm en el collar deslizante: probar la resistencia.
- Version unica (se saco la reforzada): mejillas 5 mm, ojo R8, lenguas 8 mm, collares de 40 mm,
  un tornillo de presion. Las mejillas de cada horquilla se unen con un piso de 4 mm
  (`_trb_piso`) en la base, desde el collar hasta `r_pin - r_giro - luz` (lo que gira apunta
  hacia abajo o hacia afuera, nunca hacia el collar: se verifico con el armado de 0 a 50 grados).
  Probar si alcanza contra la flexion lateral de las mejillas.
- `tapa_pata` y `terminal_varilla` terminan en cupula (`_trb_cupula`, 0 = corte plano) y la boca
  lleva chaflan (`_trb_chaflan`); la pieza se alarga lo que mide la cupula.
- `terminal_varilla`: la tuerca de 3/16" no pasa por el hueco de la varilla (8 mm), asi que entra
  por una ranura lateral que sale a la cara del cuerpo (`trb_tuerca_lateral`). Probar que la
  tuerca entre y que la ranura no debilite el cuerpo.
  La camisa del terminal va a medida (`trb_d_cuerpo`): Ø 24,4 en vez de 30,3, con 1 mm entre
  hueco y tuerca, 2,5 mm entre tuerca y cabeza (`_trb_pared_cabeza`) y la cabeza apoyada en un
  asiento plano (~1,4 mm de rebaje) en vez del avellanado. Mismo tornillo 3/16".

## Domos (`domos.scad`, nuevo, sin probar, solo compila; kit con README en `stl/<perfil>/domos/2v/`)
- 2V radio 1 m verificado contra la tabla conocida: 26 conectores (6 de 5 bocas, 10 de 6, 10 de
  4 en la base), 30 palos A y 35 B. Plan de corte con 1200 mm: 33 baquetas.
- Los conectores de la base (4 bocas) no tienen pie ni anclaje al piso: pendiente.
- Conectores con la cara exterior plana (rebaje) para imprimir sin soportes: revisar que las bocas
  (apenas hacia arriba) salgan bien sin soporte.
- Tipos por firma (angulos entre pares de palos); si en 3V/4V aparecen conectores espejo se
  agrupan en uno solo: verificar en esas frecuencias antes de imprimir.
- Plan de corte: first fit decreasing (no siempre el optimo, en general a 1 baqueta del optimo).

## Bridas y porta rollos (`bridas.scad`, `porta_rollos.scad`, nuevos, sin probar, solo compilan)
- Bridas: tornillo para madera 4.5 mm con cabeza avellanada de 9 (como apoyos.scad). La inclinada
  imprime el acople a 45 grados en voladizo: revisar la cara de abajo. Los agujeros de los
  esquineros quedan horizontales al imprimir.
- Estante de rollos (`porta_rollos.scad`): el buje cubre agujeros de rollo de 48 a 80 mm y gira
  con holgura de perfil + 0.5 mm sobre la barra: probar que gire suave sin bailar. Las barras
  apoyan sueltas en cunas en U (no rigidizan): la rigidez la dan los travesanos de abajo y
  arriba y el apriete de los tornillos de presion de las esquinas. Probar si hace falta una cruz
  (diagonal) atras.

## Aligerado (`_aligerado = "huso"` por defecto | `"anillo"` | `"no"`, sin probar, solo compila)
- Huso: manga fina (pico04 3.6 mm, pico08 4.25 mm) + un lobulo por tornillo que llega al exterior
  de siempre, todo en un hull (seccion ovalada, lisa). En las juntas el puente queda hueco por
  dentro (cavidad cerrada). `junta_doble` 104 -> 55.4 cm³, `junta_T` 205 -> 86.1 cm³ (STL, pico04).
  `anillo` = husos + almas en cruz (esqueleto). Investigacion: `aligerar_acoples.md`.
- **`huso` es el defecto** (`_aligerado = "huso"` en `config.scad`): `junta_doble`, `junta_T`,
  `union_lineal`, `terminal`, `pata_base`, `pared_perpendicular` y tambien `junta_doble_linea`,
  `junta_array_*` y `junta_angulo` salen huecas (estas ultimas nunca revisadas en huso).
  Macizas para comparar: `*_maciza` (`stl/<perfil>/macizas/`). Esqueleto: `junta_doble_anillo`,
  `junta_T_anillo`.
- **Tambien huecos por defecto (dic 2026, sin probar):** tripode (`pie_tripode`, `punta_pata`),
  tripode rebatible (collares y `tapa_pata`; `terminal_varilla` no cambia) y conectores del domo.
  Las versiones probadas (macizas) salen como `*_maciza` (`stl/<perfil>/macizas/...`).
  Revisar: en el hub del tripode y en el domo las camisas finas se unen solo por un nudo esferico
  central (Ø manga + 2 paredes): probar que esa union aguante.
- **Hirth estandar hueca (dic 2026, sin probar):** `hirth_A/B` (`cilindros_calado` + media cana)
  salen huecas: palo de camisa fina con lobulos de los dos tornillos (+-Z) y una quilla plana
  abajo para imprimir sin soportes; el puente disco -> tope vaciado por dentro (cavidad cerrada,
  techo plano de ~21 mm de puente). Disco, dientes, tope y angulos sin cambios. Macizas:
  `hirth_A/B_maciza`. Los modos de 360 (`cilindros_inv`, `plano`) siguen macizos.
  Posible mejora: con la camisa fina el medio ancho del palo baja de g/2 a manga/2, asi que w
  (y el angulo minimo) podria achicarse; hoy se dejo igual.
- **Arreglado: la cabeza del tornillo quedaba tapada.** El avellanado iba solo hacia adentro desde
  g/2: en el huso la cara plana del lobulo quedaba coplanar con su tapa (piel encima) y en la
  `junta_T` el hull hacia la rama pasaba por encima de los tornillos principales (tambien en la
  maciza). Ahora `hueco_baqueta` vacia una salida de Ø cabeza hacia afuera, del largo del tornillo
  (`salida_cabeza`, -1 = `profundidad_pieza`). Afecta a todo lo que usa `hueco_baqueta` /
  `acople_hueco`; solo quita material que ya impedia meter el tornillo. Revisar en el STL.
- **A probar:** imprimir maciza vs hueca en PLA con los dos picos; peso y tiempo en el slicer,
  apriete del tornillo (que el lobulo y la manga no se abran), carga del puente y el techo de la
  cavidad cerrada.
- `junta_angulo`: el cuerpo A recibe `angulo_tornillo = 180` porque su hueco va volteado
  (`rotate([0,180,90])`); verificar con 1 o 3 tornillos que lobulo y tornillo coincidan.
- Pendiente: lobulo mas bajo con tornillo mas corto, y extender a hirth, diagonales y el resto.

## Optimizacion topologica (`devkit/topologia/`, nuevo, sin probar impreso)
- SIMP 3D en Docker (`devkit/optimizar.sh <caso> <perfil>`); primer caso `junta_T`; pieza final
  `junta_T_topo` (importa `topologia/junta_T_<perfil>.stl` y resta los huecos). No esta en
  `build.sh` hasta que se genere y se revise el STL. Ver `devkit/topologia/README.md`.
- Estado y como seguir: ver "Estado" en `devkit/topologia/README.md`. Probar el entorno con
  `devkit/optimizar.sh prueba`; `voladizo` ya corrio (94 s); `junta_T` quedo a medias (detenido).
- Falta: correr `junta_T` entero y revisarlo, filtro de voladizo (direccion de impresion),
  validar cargas, casos para diagonales y cartelas de muebles.

## Compilacion
- `build.sh` funciona en Linux/Docker (usa `openscad` del PATH; la ruta de macOS es solo un
  respaldo). Sin compilacion automatica en GitHub (workflow quitado).

## Junta con burbujas (`junta_T`, piezas `junta_T_burbujas` y `junta_T_burbujas_extremo`, sin probar, solo compilan)
- Base: la junta hueca (`huso`, CSG exacto). Perforaciones pasantes en Y, corte limpio con chaflan
  de 45 grados (`perforaciones_y` en `utils/aligerado.scad`). Referentes: patrones de Turing y
  colecciones de burbujas (ver `estetica_bioinspirada.md`). Elipses alineadas con el borde mas
  cercano; tamano segun un campo (chicas junto a los tornillos, grandes lejos, +-25 % de ruido).
  Se respeta un tubo alrededor de cada tornillo y un borde en el contorno y las bocas.
- `"burbujas"` (`burbujas`): candidatos de mayor a menor radio pedido. ~25 % del contorno
  perforado, ~40 burbujas, nervio 2 mm (hasta 3.6 junto a los tornillos). 64-70 cm3.
- `"burbujas_extremo"` (`burbujas_densas`): relleno "maximo primero" (en cada paso la burbuja mas
  grande que entra en todo el contorno). ~41 % perforado, 11-12 burbujas grandes (radio 2 a ~15 mm),
  nervio medido >= 2.1 mm. 50-54 cm3 (pico04): -39 % respecto de la hueca, -74 % de la maciza.
- El nervio entre elipses se calcula aproximado (+0.3 mm de margen); se midio por muestreo.
- Medidas a ojo, sin calculo de carga. Las perforaciones sobre las mangas abren la camisa.
- Pendiente: perforaciones en el perimetro (direcciones Z y X); llevarlo a las otras juntas.

## Experimentos archivados (rama `investigacion/aligerado`)
- Trazos (huecos curvos que se afinan, una pared por vez), caminantes (tuneles 3D tallados en un
  nudo macizo con mapa de calor) y metaballs (`utils/metaballs.scad`, superficies implicitas en
  OpenSCAD puro). Cada uno con sus notas en `pendientes.md` de esa rama.
- Antes se probaron y descartaron (no quedaron en git): patron espiral, red de puntales finos
  (trabecular), tuneles de Voronoi rectos, metaballs con Voronoi ponderado por ruido.

- La optimizacion topologica (devkit SIMP en Docker) quedo en la rama `investigacion/topologia`;
  se saco de main porque el resultado de la `junta_T` no sirvio.

## Union lineal
- Arreglado: el hueco del segundo palo caia encima del primero (`desface_centro = [0, 0, -ancho]`);
  ahora es el espejo del primero (huecos de -30 a 25 y de 35 a 90, pared de 10 mm al medio).
