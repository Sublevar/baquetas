# Baquetas
## Sistema modula de acoples (impresos 3D) para varillas de madera


## consejos dei mpresion
para pico 0.4 o menos holguras de 0.5 mm estan bien
para picos de 0.8 esrecomendabl e subir la holgura

## estado de pruebas (impresas)
Por defecto las piezas salen **huecas** (`_aligerado = "huso"`); las macizas salen como `*_maciza`
en `stl/<perfil>/macizas/`. Detalle pieza por pieza y registro de cada impresion:
`investigaciones/pruebas.md` (actualizar los dos al probar algo).

| pieza / grupo | maciza | hueca / aligerada |
|---|---|---|
| `junta_T` | **probada OK** | sin probar (hueca, anillo, burbujas) |
| `junta_doble` a 90 | **probada OK** | sin probar (hueca, anillo) |
| otras juntas (`doble_linea`, `array_*`, `angulo`, `union_lineal`, `terminal`) | sin probar | sin probar |
| Hirth | **probada OK** (versiones anteriores al estandar) | — |
| Hirth estandar (`hirth_A/B`: calado con tope en U, amplio rango) | sin probar (`hirth_A/B_maciza`) | sin probar (`hirth_A/B`, defecto) |
| Hirth de giro 360 (`hirth_inv*`, `hirth_plano*`) y otros modos nuevos | sin probar | — |
| patas (`pata_base`, rotula) | **probada OK** | sin probar (`pata_base`) |
| apoyos | **probada OK** | sin probar (`pared_perpendicular`) |
| tripode (hub y puntas) | **probada OK** | sin probar |
| tripode rebatible (collares, topes, `tapa_pata`) | **probada OK** | sin probar |
| tripode rebatible `terminal_varilla` | **probada OK** | — (ya va a medida) |
| domo 2V (conectores, kit en `stl/<perfil>/domos/2v/`) | sin probar | sin probar |
| diagonales, sin tornillo, elementos flex, muebles, bridas, porta rollos | sin probar | — |

## estructura y uso
+ `config.scad`: valores comunes y perfiles de impresion (`pico04`, `pico08`)
+ `juntas.scad`, `hirth.scad` (un solo script; estandar = `junta_hirth()` sin argumentos: `cilindros_calado` con `forma_tope = "media_cana"`, piezas `hirth_A`/`hirth_B`; `junta_hirth(modo = "tope" | "cilindros" | "cilindros_90" | "cilindros_calado" | "cilindros_inv" | "plano")`: tope con pared; cilindros macizos con hull + cilindro que niega los dientes + union de dientes, palos libres solo entre 150 y 210 grados; `cilindros_90` libres desde 90 grados; `cilindros_calado` con tope en V invertida, angulo minimo 2*atan(w/d); `cilindros_inv` y `plano` con dientes en la cara plana y giro libre en 360; `alinear_ejes` pone los ejes de los dos palos en el mismo plano (por defecto en `tope`, opcional en `cilindros_inv`/`plano`; los cilindros ya lo estan); tornillo central pasante), `patas.scad`, `apoyos.scad`: piezas (cada una trae una demo al abrirla)
+ `hueco_baqueta.scad` y `utils/`: huecos, tuercas y avellanados
+ `utils/aligerado.scad` + `_aligerado` en `config.scad`: cuerpo liviano `"huso"` (manga fina + lobulo ovalado por tornillo, liso; puente hueco en las juntas) o `"anillo"` (husos + almas, esqueleto); `"huso"` por defecto, macizas como `*_maciza`, esqueleto `*_anillo` (sin probar; ver `investigaciones/aligerar_acoples.md`)
+ `diagonales.scad`: acoples con diagonal a cualquier angulo y brazos (angulo 90)
+ `tripodes.scad`: hub de patas (`pie_tripode`) y zapata (`punta_pata`)
+ `bridas.scad`: conectores tipo sombrero para madera y otras superficies (tornillo para madera avellanado): `brida_sombrero` (recta, inclinada, pasante, con nervios), `brida_lateral` (baqueta paralela a la superficie) y `brida_esquinero` (rincon interior de caja, 2 o 3 caras)
+ `porta_rollos.scad`: estante para rollos de filamento: 4 postes y 4 barras de baqueta (2 niveles, adelante y atras) mas travesanos abajo y arriba; `esquina_estante` (pie y tapa), `cuna_estante` (cuna en U abierta, la barra se levanta para cambiar rollos), `buje_rollo`, `tope_rollo`; `estante_rollos()` arma e informa que imprimir, largos de corte y cuantas baquetas comprar
+ `domos.scad`: domos geodesicos (icosaedro, frecuencia 2V/3V/4V..., radio 1.1 m (2.2 m de diametro, 35 baquetas) por defecto): `domo_conector(tipo)` con los angulos fijos por tipo de vertice (tipo 0 = central), `domo_info()` dice cuantos conectores imprimir, cuantos palos y a que largo cortarlos, y el plan de corte sobre baquetas de 1200 mm (cuantas comprar); con `_domo_radio = 0` el radio sale del largo de la baqueta; `domo_armado()` vista previa; version 2 en el mismo archivo (`domo_v2_info()` / `domo_v2_armado()`): un palo por baqueta entera de 1200 mm, domo de ~4 m con los mismos conectores
+ `tripode_rebatible.scad`: tripode plegable tipo pie de luz: `collar_deslizante` (bisagra de las patas), `collar_tope` (tirantes), `collar_pata` (ajusta la apertura), `tapa_pata` y `terminal_varilla`; tirantes de planchuela o de varilla redonda; `tripode_rebatible()` arma todo e informa la separacion entre collares por apertura
+ `calculadora.scad` + `calcular.sh`: largos de varilla y angulos (hipotenusa = adyacente / cos)
+ `utils/trigonometria.scad`: funciones de la calculadora y de las distancias minimas
+ `sin_tornillo.scad` + `utils/flexion.scad`: acoples de brazos flexibles para palos de 22 a 24 mm no simetricos (ver `investigaciones/alternativas_sin_tornillo.md`, seccion 6)
+ `elementos_flex.scad`: manguito, hub de cruce, bandeja, canasto, brazo de estante, multi-gancho, base y tapa con plato; los parametros del palo estan en `config.scad` (`_palo_*`) y los puntos a probar marcados `PRUEBAS:`
+ `muebles.scad`: con tornillo de presion, para armar estantes, cajones y paneles entre 4 palos: `esquinero_tabla`, `guia_cajon`, `bolsillo_panel` (esquinero triangular de 3 agujeros, sin cantos; propuesta y pendientes en `investigaciones/propuesta_muebles.md`; sin probar impresas)
+ `piezas.scad` + `build.sh`: exportan un STL por pieza en `stl/<perfil>/<tipo>/`
+ `investigaciones/pendientes.md`: advertencias y lo que falta hacer (leer antes de imprimir)
+ `investigaciones/tornilleria.md`: tornillos y tuercas del kit (medidas reales, eje central de la Hirth); tanda aparte con `./build.sh pico04 --comunes` -> `stl_tornillos_comunes/` (solo livianas)
+ `investigaciones/pruebas.md`: que piezas se probaron impresas (maciza / hueca) y registro de pruebas
+ `stl/<perfil>/domos/2v/README.md`: domo geodesico 2V listo para hacer (cortes, cantidades, ferreteria, armado), junto a los conectores (unico archivo versionado dentro de `stl/`, ver `.gitignore`)
+ `Dockerfile`: lo mismo sin instalar nada (Docker). No hay compilacion automatica en GitHub

        ./build.sh              # todas, perfil pico04
        ./build.sh pico08       # todas, perfil pico08
        ./build.sh pico08 hirth_A   # una sola pieza

### calculadora
        ./calcular.sh diagonal dx=600 dz=400            # puntal entre poste y travesano
        ./calcular.sh diagonal angulo=40 dx=600
        ./calcular.sh cruz dx=800 dz=600                # diagonales de un marco
        ./calcular.sh tripode altura=700 apertura=20 patas=3
        ./calcular.sh diagonal dx=600 dz=400 _perfil=pico08
        ./calcular.sh flexible d_min=22 d_max=24 ovalidad=0.5 precarga=0.3   # acople sin tornillo

+ `bambu/`: proyecto y STL de Bambu Studio
+ `investigaciones/`: ideas y codigo apartado para retomar; `alternativas_sin_tornillo.md` documenta los mecanismos deslizables; `sistemas_sin_tornillo_2.md` es la segunda ronda de investigacion; `propuesta_muebles.md` la de muebles
## premisas
+ los acoples son imprimibles y modulares.

    + juntas fijas
    + juntas hirth
    + topes
    + armaduras-anillos pasantes u otras piezas
    + moviles
+ se tendran en cuenta 2 perfiles
    
    + Circulares
    + Rectangulares 
+ las fijaciones entre partes se conciben para usar un tornillo fijado a la madera o un sistema de tornillo prensando la madera 

openScad dev refes: 
https://makerworld.com/es/models/825780-round-rod-connections#profileId-978553

https://cults3d.com/es/modelo-3d/herramientas/hirth-joint-for-20x20-extrusions?__cf_chl_f_tk=msKc5sPsWW3fqOsVxsy736P1camn4km5BtMFdVSwxXQ-1783204669-1.0.1.1-_QzsqwWdSxtgmj2dVkRNoU_TCHy9uAzFhrWwxQBOtOg 

https://github.com/AkBKukU/scad-HirthJoint

https://www.thingiverse.com/thing:6200292

https://cults3d.com/en/3d-model/tool/hirth-joint-with-openscad
