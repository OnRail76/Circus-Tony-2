#!/usr/bin/env python3
"""make_title.py - pantalla de titulo de CIRCUS TONY 2 (logotipo dibujado por codigo, no la caratula).

Filas 0-12: carpa, marquesina con bombillas, CIRCUS / TONY 2 en letras grandes, Tony y Zak, subtitulo.
Filas 13-23: menu (texto con la fuente del juego, se escribe en tiempo de ejecucion).
Las bombillas usan los colores 13 y 14, que el juego intercambia para que parpadeen.
"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from smsgfx import sms_color, encode_tile, tile_key, color_rgb
from art_font import G as FONT
import kit

OUT = os.path.join(os.path.dirname(__file__), '..', 'build', 'gen')
FONT_BASE = 176
RGB = [(0, 0, 0), (0, 0, 1), (1, 0, 1), (1, 0, 2), (2, 0, 1), (2, 0, 0), (3, 0, 0), (3, 1, 0),
       (2, 1, 0), (3, 2, 0), (3, 3, 3), (3, 3, 0), (3, 3, 2), (3, 3, 1), (3, 0, 2), (0, 3, 3)]
PAL = [sms_color(*c) for c in RGB]
W, H = 256, 13 * 8
img = [[1] * W for _ in range(H)]
spr = [[False] * W for _ in range(H)]     # pixeles que van con la paleta de sprites (heroes)


def px(x, y, c):
    if 0 <= x < W and 0 <= y < H:
        img[y][x] = c


# ---- carpa (filas 0-2)
for y in range(24):
    for x in range(W):
        stripe = (x // 8) % 2
        if y < 14:
            c = 6 if stripe == 0 else 12
            if x % 8 == 7:
                c = 5 if stripe == 0 else 13
            if y == 0:
                c = 5 if stripe == 0 else 8
        elif y < 16:
            c = 9 if y == 14 else 8
        else:
            # lenguas festoneadas
            d = y - 16
            xm = x % 8
            if xm >= d // 2 + (1 if d > 3 else 0) and xm <= 7 - d // 2 and d < 7:
                c = 6 if stripe == 0 else 12
            else:
                c = 1
        px(x, y, c)

# ---- letras grandes (fuente x3) con relleno dorado, brillo y sombra roja
def big_text(text, cx, y0, fill=9, hi=11, shadow=5, outline=1, scale=3):
    w = len(text) * 8 * scale
    x0 = cx - w // 2
    # mascara
    mask = set()
    for i, ch in enumerate(text):
        g = FONT[ch]
        for gy in range(8):
            for gx in range(8):
                if g[gy][gx] == '#':
                    for sy in range(scale):
                        for sx in range(scale):
                            mask.add((x0 + (i * 8 + gx) * scale + sx, y0 + gy * scale + sy))
    # sombra (abajo-derecha) y contorno
    for (x, y) in mask:
        for dx, dy in ((2, 2), (1, 2), (2, 1)):
            if (x + dx, y + dy) not in mask:
                px(x + dx, y + dy, shadow)
    for (x, y) in mask:
        for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            if (x + dx, y + dy) not in mask and img[y + dy][x + dx] in (1, 3):
                px(x + dx, y + dy, outline)
    for (x, y) in mask:
        top = (x, y - 1) not in mask
        px(x, y, hi if top or ((y - y0) % scale == 0 and (x + y) % 5 == 0) else fill)


# marquesina con bombillas (filas 3-9 aprox.)
MX0, MX1, MY0, MY1 = 16, 239, 25, 80
for y in range(MY0, MY1 + 1):
    for x in range(MX0, MX1 + 1):
        edge = y in (MY0, MY1) or x in (MX0, MX1)
        inner = y in (MY0 + 1, MY1 - 1) or x in (MX0 + 1, MX1 - 1)
        px(x, y, 8 if edge else (9 if inner else 3))
for x in range(MX0 + 6, MX1 - 3, 8):
    c = 13 if (x // 8) % 2 else 14
    for (yy) in (MY0, MY1):
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                if abs(dx) + abs(dy) < 2:
                    px(x + dx, yy + dy, c)
for y in range(MY0 + 6, MY1 - 3, 8):
    c = 13 if (y // 8) % 2 else 14
    for xx in (MX0, MX1):
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                if abs(dx) + abs(dy) < 2:
                    px(xx + dx, y + dy, c)
big_text("CIRCUS", 128, 29)
big_text("TONY", 112, 55)
big_text("2", 196, 52, fill=6, hi=7, shadow=2, scale=3)

# subtitulo en crema, centrado al pixel
sub = "THE CURSED CIRCUS"
sx0 = 128 - len(sub) * 8 // 2
for i, ch in enumerate(sub):
    g = FONT[ch]
    for gy in range(7):
        for gx in range(8):
            if g[gy][gx] == '#':
                px(sx0 + i * 8 + gx, 89 + gy, 12)
                px(sx0 + i * 8 + gx + 1, 89 + gy + 1, 4) if img[89 + gy + 1][sx0 + i * 8 + gx + 1] == 1 else None

# Tony y Zak (paleta de sprites) a los lados del subtitulo
for name, x0, y0 in (('tony_stand_ne_r', 8, 80), ('lola_stand_nw_l', 224, 80)):
    p = kit.pix(name)
    for y in range(24):
        for x in range(24):
            if p[y][x]:
                img[y0 + y][x0 + x] = p[y][x]
                spr[y0 + y][x0 + x] = True

# ---- teselado: los tiles con pixeles de heroe se codifican enteros con la paleta de sprites
SPAL = kit.PAL_CRAM
rgb_bg = [color_rgb(c) for c in PAL]
rgb_sp = [color_rgb(c) for c in SPAL]
tiles, tindex, nt = [], {}, []
for ty in range(13):
    for tx in range(32):
        cell = [[img[ty * 8 + y][tx * 8 + x] for x in range(8)] for y in range(8)]
        sp = any(spr[ty * 8 + y][tx * 8 + x] for y in range(8) for x in range(8))
        attr = 0
        if sp:
            # fondo marino -> indice 1 de la paleta de sprites (marino 0,0,1): coincide
            t = []
            for y in range(8):
                row = []
                for x in range(8):
                    if spr[ty * 8 + y][tx * 8 + x]:
                        row.append(img[ty * 8 + y][tx * 8 + x])
                    else:
                        want = rgb_bg[img[ty * 8 + y][tx * 8 + x]]
                        best = min(range(1, 16), key=lambda i: sum((a - b) ** 2 for a, b in zip(rgb_sp[i], want)))
                        row.append(best)
                t.append(row)
            cell = t
            attr = 0x08
        k = tile_key(cell)
        if k not in tindex:
            tindex[k] = len(tiles)
            tiles.append(cell)
        nt.append((tindex[k], attr))
print("titulo: %d tiles (max %d; los que pasan de %d van a la zona de sprites)" % (len(tiles), FONT_BASE + 192, FONT_BASE))
assert len(tiles) <= FONT_BASE + 192
os.makedirs(OUT, exist_ok=True)
with open(os.path.join(OUT, 'title_tiles.bin'), 'wb') as f:
    for t in tiles:
        f.write(encode_tile(t))
mp = bytearray()
for (t, a) in nt:
    v = t if t < FONT_BASE else 256 + t - FONT_BASE
    mp += bytes([v & 255, a | (v >> 8)])
for _ in range(32 * 11):
    mp += bytes([FONT_BASE & 255, FONT_BASE >> 8])
open(os.path.join(OUT, 'title_map.bin'), 'wb').write(mp)
with open(os.path.join(OUT, 'title.inc'), 'w') as f:
    f.write("TITLE_NTILES EQU %d\n" % min(len(tiles), FONT_BASE))
    f.write("TITLE_NTILES2 EQU %d\n" % max(0, len(tiles) - FONT_BASE))
    f.write("title_pal:\n    db %s\n" % ','.join('$%02X' % c for c in PAL))
if '--preview' in sys.argv:
    from PIL import Image
    im = Image.new('RGB', (W, H))
    for y in range(H):
        for x in range(W):
            im.putpixel((x, y), (rgb_sp if spr[y][x] else rgb_bg)[img[y][x]])
    im.resize((W * 3, H * 3), Image.NEAREST).save(os.path.join(OUT, 'pv_title.png'))
