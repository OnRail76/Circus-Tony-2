# CIRCUS TONY 2: THE CURSED CIRCUS

![Carátula oficial](atlas/caratula.png)

**Sega Master System · V1.0 · © 2026 Tony C. Ware**

Un circo maldito. Dos domadores armados. Cinco actos de locura circense. Run and gun de desarrollo nativo para Master System, con Tony (rojo) y Zak (azul), y cooperativo local simultáneo para dos jugadores.

## Características

- Cinco actos, cinco minijefes y cinco jefes finales.
- Disparo en ocho direcciones, saltos, trapecios y plataformas móviles.
- Cinco armas, dos dificultades (NORMAL y HARDCORE) y banda sonora PSG propia.
- ROM de 512 KiB, mapper Sega, NTSC 60 Hz.
- Código fuente Z80, herramientas de construcción, atlas gráfico y biblia de diseño ilustrada.

## Controles

Cruceta: movimiento y apuntado. Botón 1: disparo. Botón 2: salto. Abajo: cuerpo a tierra; abajo + 2: bajar de una plataforma. PAUSE: pausa. En el título, izquierda/derecha selecciona jugadores y botón 2 cambia dificultad.

## Construcción

Requiere Python 3 y Pillow. Desde la raíz del proyecto:

```sh
python3 -m pip install Pillow
sh build.sh
```

Resultado: `build/ct2.sms`. La ROM distribuida es `ct2_v1.0.sms`.

## Descargas y documentación

[Releases](https://github.com/OnRail76/Circus-Tony-2/releases) · [Biblia de diseño V1.0](CIRCUS_TONY_2_GDD_V1.0.pdf) · [Atlas gráfico](atlas/) · [Instrucciones completas](LEEME.txt)

La ROM ha sido verificada mediante compilación reproducible. La documentación indica pruebas en emulador NTSC, no en consola física.

SHA-256 de la ROM V1.0: `d123691995fed7c6b835cfbdecdf2aa20bac4543aa8d44d6120b327edf7e38de`.

© 2026 Tony C. Ware. Sega Master System es una marca de sus respectivos titulares.
