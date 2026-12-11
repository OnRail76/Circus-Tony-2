# CIRCUS TONY 2 — THE CURSED CIRCUS
## Original PSG soundtrack · V1.0 · Sega Master System

20 composiciones originales: circo maldito, acción run-and-gun, alegría inquietante y créditos synthwave. No se utilizan samples ni melodías copiadas de Contra, Circus Charlie o Bubble Bobble. Las referencias son de ambiente y lenguaje musical.

### Escucha
Abre los 20 archivos de `ESCUCHAR_OGG/` en VLC, mpv o tu reproductor habitual. Son renderizados de los VGM NTSC con Game Music Emu (libgme), no versiones con instrumentación extra. Cada pista en bucle se escucha una vuelta completa; las de un solo disparo terminan. Los OGG no se usan dentro de la ROM. La música suma 9 min 31 s contando una vuelta de cada pista. El final dura 1 min 26 s.

### Música en la consola
- PSG nativo Sega/SN76489: tres tonos cuadrados y un canal de ruido. Sin FM, PCM ni periféricos. Mono.
- `VGM/PAL/` y `VGM/NTSC/`: VGM 1.50, 50/60 Hz respectivamente. Los temas largos tienen puntero de loop; los jingles terminan.
- `BIN/PAL/` y `BIN/NTSC/`: flujo CT2-PSG v1 de escrituras PSG compactado por esperas. No es un archivo PSGlib ni un VGM renombrado.
- `ROM_BANKS/PAL/` y `ROM_BANKS/NTSC/`: 7 bancos de 16 KiB por región (112 KiB reservados por región); escoger una sola región salvo que el juego necesite las dos. Datos sin relleno: PAL 97 101 B, NTSC 106 756 B. Los bancos son relativos; no son ROM arrancables. Pueden recolocarse según el mapa del juego.
- `DRIVER/ct2_music.c` y `.h`: reproductor portable C, callback de escritura PSG y actualización por VBlank.
- `DRIVER/ct2_banks.h`: IDs y tabla de banco/desplazamiento/tamaño/loop para cada región; definir `CT2_PAL` para PAL.
- `DRIVER/sms_example.c`: ejemplo SDCC Z80, puerto 0x7F, slot 2 del mapper Sega. Adaptar al mapper y a la disposición real del proyecto. No se proporciona una ROM de prueba.
- `componer.py`: fuente editable de la composición, con patrones de notas, armonías, arreglos, BPM, envolventes y exportación. No requiere dependencias para regenerar VGM/BIN.
- `empaquetar_bancos.py`: repack de bancos y tabla C. `escuchar.py`: genera OGG (libgme y ffmpeg). `verificar_driver.py`: test C host (gcc).
- `TRACKLIST.csv`, `manifest.json`: tiempos, BPM, loops, tamaños y escrituras máximas. `AUDIO_CHECK.json`: medidas del render NTSC, ganancia uniforme; no hay normalización individual.

### Orden de uso sugerido
1. Inicio: `CT2_TITLE_JINGLE` (opcional), luego `CT2_TITLE` (loop).
2. Al comenzar una fase, `CT2_STAGE1`...`CT2_STAGE5` (loop).
3. Antes del jefe, `CT2_BOSS_WARNING`; terminado el aviso, `CT2_BOSS1`...`CT2_BOSS5` (loop).
4. Fases 1–4: `CT2_STAGE_CLEAR`, después `CT2_NEXT_STAGE`, y música de la fase siguiente.
5. OCTOKING derrotado: `CT2_VICTORY`, luego `CT2_ENDING` (sin loop, créditos).
6. Si se agotan vidas: `CT2_GAME_OVER`; si se permite continuar, `CT2_CONTINUE` (loop); si no, volver a título. `CT2_SECRET` queda disponible para un bonus o secreto.

### Integración
Colocar los bancos binarios contiguos en la ROM, en una región libre de 16 KiB por banco. Ajustar `CT2_FIRST_ROM_BANK` al primer banco real, definir `CT2_PAL` si la build corre a 50 Hz, y compilar el driver. Las funciones de ejemplo deben residir en memoria fija, con un shadow del mapper actualizado por el motor. Al llamar a `game_music_vblank`, el slot de datos de música se mapea temporalmente y se restaura. El puntero de la pista solo se desreferencia mientras está visible su banco. No ejecutar código desde el slot que se cambia. Llamar a `game_music_vblank()` una vez por interrupción de VBlank; usar `game_music_play(CT2_STAGE1)` para arrancar una canción y `game_music_stop()` para silenciar. Para encadenar jingles, consultar `music.playing` o exponer un getter desde el módulo de ejemplo. Proteger llamadas start/stop frente a una interrupción simultánea si se invocan desde main. El driver no depende de la librería de sonido del motor.

La música usa los cuatro canales. Si el juego tiene SFX, hace falta arbitraje de canales en su motor: por ejemplo, reservar o robar ruido momentáneamente y restaurar el estado musical al devolverlo. Este pack no incluye mezclador/arbitraje SFX; no escribir al PSG desde dos rutinas sin coordinar. No modificar la cadencia del tick para adaptar PAL/NTSC: elegir la variante correspondiente. Si se selecciona una región de forma dinámica, añadir selección de tabla/bancos a la integración.

### Formato CT2-PSG v1
Cada registro tiene una cabecera `hhhh nnnn`: nibble superior = espera posterior en VBlanks (0–15), nibble inferior = número de escrituras PSG inmediatamente siguientes (0–13). Duración total del registro = 1 + nibble superior VBlanks, contando el tick actual. Los bytes de datos son escrituras literales al puerto 0x7F. La cabecera 0xFF marca fin: si loop, reiniciar al primer registro en el mismo tick; si no, silenciar los cuatro canales y terminar. Un 0xFF en los datos no es un fin. El primer registro inicializa todos los canales. No hay saltos ni referencias fuera del banco. Formato pensado para bajo coste de decodificación.

### Validación efectuada
- 40 pares VGM/BIN: equivalencia de todas las escrituras y esperas, cabeceras VGM, tamaños, bucles y silencio final.
- Driver C compilado en host GCC con `-Wall -Wextra -Werror`; comparadas todas las escrituras por tick de las 40 pistas con los VGM, incluyendo vuelta al inicio, final y stop.
- Mapas de bancos: comprobada reconstrucción exacta de cada pista a partir de sus bytes en cada banco.
- 20 renders NTSC decodificados por libgme, comprobados no silenciosos y sin saturación de PCM; exportados a OGG. No se ha hecho una evaluación auditiva humana ni prueba de ejecución en una SMS física, emulador de ROM o en el motor de Circus Tony 2. El ejemplo SDCC no se ha compilado para Z80 en este entorno. Se requiere validar mapper, presupuesto de VBlank y convivencia con SFX en el juego final.

### Referencias técnicas
- https://www.smspower.org/Development/SN76489
- https://www.smspower.org/Development/IOPortMap
- https://vgmrips.theclassicgamer.net/VGM_Specification

### Lista de temas

| ID | Tema | Uso | Duración | Loop |
|---|---|---|---:|:---:|
| 00_title_jingle | Step Right In! | Arranque / logotipo | 3.4 s | No |
| 01_title | Welcome to the Cursed Circus | Menú principal | 38.9 s | Sí |
| 02_stage1 | Smile or Die | Fase 1 — La gran carpa maldita | 45.7 s | Sí |
| 03_boss1 | Crack of the Infernal Whip | Bafomet, Rey Domador | 31.6 s | Sí |
| 04_stage2 | Hellbound Express | Fase 2 — El tren de los condenados | 41.7 s | Sí |
| 05_boss2 | Teeth on the Tracks | Locomotora Carnívora | 29.4 s | Sí |
| 06_stage3 | Everybody Laugh! | Fase 3 — La feria de las pesadillas | 48.0 s | Sí |
| 07_boss3 | The Last Laugh | Grin, Rey Payaso | 30.6 s | Sí |
| 08_stage4 | Above the Burning Big Top | Fase 4 — El circo de las alturas | 46.8 s | Sí |
| 09_boss4 | The Guillotine March | El Gran Verdugo | 33.1 s | Sí |
| 10_stage5 | Through the Laughing Void | Fase 5 — El circo dimensional | 42.7 s | Sí |
| 11_boss5 | OCTOKING — The Abyss Has Teeth | Jefe final: OCTOKING, Rey del Abismo | 40.0 s | Sí |
| 12_boss_warning | Something Wicked Comes | Aviso de jefe | 3.5 s | No |
| 13_stage_clear | Another Act Survived | Jefe derrotado / fase superada | 6.1 s | No |
| 14_next_stage | On With the Show! | Cartel de fase siguiente | 4.3 s | No |
| 15_game_over | No More Applause | Game over | 8.8 s | No |
| 16_continue | One Last Ticket | Continue / cuenta atrás | 13.3 s | Sí |
| 17_victory | The Curse Is Broken | Victoria final | 13.6 s | No |
| 18_ending | Neon Sunrise Beyond the Tent | Final / créditos synthwave | 86.0 s | No |
| 19_secret | A Ticket From Another Dimension | Secreto / bonus | 3.4 s | No |
