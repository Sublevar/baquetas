# Kit: domo geodesico 2V con baquetas

Media esfera geodesica de frecuencia 2 (icosaedro dividido en 2), armada con baquetas de madera
de Ø24 mm y conectores impresos con tornillo de presion. Generado con `domos.scad`
(`domo_info()` / `domo_v2_info()`); si se cambia algo en `config.scad` o `domos.scad`, volver a
sacar los numeros y los STL.

> **SIN PROBAR IMPRESO.** Los conectores solo compilan. Imprimir primero un conector de cada tipo,
> probar el ajuste con un palo y el tornillo, y recien despues el resto. Ver pendientes al final.

## Dos tamanos con los mismos conectores
Los angulos no dependen del radio: los tres conectores sirven para los dos domos; solo cambia
el largo de los palos.

| | Version 1 (defecto) | Version 2 (palo = baqueta entera) |
|---|---|---|
| diametro | 2.2 m (radio 1100 mm) | ~4.06 m (radio 2028.6 mm) |
| alto | ~1.1 m | ~2.03 m |
| palo A | 30 x **547.5 mm** | 30 x **1055 mm** |
| palo B | 35 x **626.1 mm** | 35 x **1200 mm** (baqueta entera) |
| baquetas de 1200 mm a comprar | **35** | **65** |

Largos de corte = largo final del palo (ya descontado lo que entra en cada conector: 26.9 mm del
nodo al fondo de la boca, a cada lado). Sierra de 3 mm.

### Plan de corte
- **Version 1:** 30 baquetas -> un A + un B cada una (sobran ~20 mm); 5 baquetas -> un B cada
  una (sobran ~570 mm).
- **Version 2:** 35 baquetas enteras como B; 30 baquetas cortadas a 1055 como A (sobran 142 mm).

Marcar los palos (A / B) con color o cinta al cortarlos: se parecen mucho.

## Que imprimir (`stl/<perfil>/domos/2v/`, junto a este README)
| archivo | tipo | bocas | cantidad |
|---|---|---|---|
| `conector_0_central.stl` | 0 (central y anillo de pentagonos) | 5 | **6** |
| `conector_1.stl` | 1 | 6 | **10** |
| `conector_2_base.stl` | 2 (base) | 4 | **10** |
| | | total | **26 conectores** |

- **Version aligerada (hueca)**, el defecto del proyecto: cada boca es una camisa fina con un
  lobulo solo donde va el tornillo, y el nudo central es una esfera chica (Ø manga + 2 paredes)
  en vez de la maciza de Ø46. Para la maciza: `domo_conector(k, aligerado = "no")`.
- Salen orientados para imprimir: cara exterior (rebaje plano de 2 mm) contra la cama, bocas apenas
  hacia arriba. Sin soportes en principio (revisar el voladizo de las bocas en el slicer).
- Exportar: `./build.sh pico04 domo2v_conector_0` (y `_1`, `_2`), o `./build.sh` entero; este README
  se copia solo a `stl/<perfil>/domos/2v/`. Otro perfil (`pico08`, holgura 1.5 mm): `./build.sh pico08 ...`.
  La fuente de este README esta en `kits/domo_2v/README.md` (`stl/` no se versiona).

## Ferreteria
Un tornillo de presion por boca: 6x5 + 10x6 + 10x4 = **130 bocas**.
- 130 tornillos **3/16" UNC x 20 mm** (cabeza cilindrica/avellanada segun el alojamiento)
- 130 tuercas **3/16" UNC** normales (van en el bolsillo hexagonal de cada boca)
- Comprar unos 10 % de repuesto.

## Armado
1. Ubicar el conector central (tipo 0) arriba; los otros 5 del tipo 0 forman el anillo de
   pentagonos. Los tipo 2 (4 bocas) van en el suelo, en la base.
2. Cada conector tipo 0 recibe 5 palos A (los que salen de los pentagonos son los cortos).
   Los B unen los hexagonos (tipo 1) entre si y con la base. Usar `domo_armado()` en OpenSCAD
   (abrir `domos.scad`, F5) como guia: cada tipo tiene su color y se ve que palo va donde.
3. Armar de arriba hacia abajo o en el suelo por anillos, con los tornillos flojos; apretar todo
   cuando el domo cierra.
4. Los tornillos miran hacia adentro del domo.

## Pendientes (de `investigaciones/pendientes.md`)
- Los conectores de la base (tipo 2) no tienen pie ni anclaje al piso.
- Revisar que las bocas salgan bien sin soporte.
- Plan de corte por "first fit decreasing" (en general a 1 baqueta del optimo).
- Registrar la prueba en `investigaciones/pruebas.md`.
