"""stage1.py - ACTO 01: LA GRAN CARPA MALDITA (dibujo del escenario y recorrido).

Recorrido (256 columnas, la camara solo avanza):
  A   0- 63  entrada y graderio: duendes por ambos lados, plataformas bajas, capsula R
  B  64-127  la pista: aros de fuego, leones liberados de los carromatos
  C 128-191  jaulas: duendes fusileros sobre las jaulas, canones, capsula S
  D 192-223  pista principal: minijefe CANON DOBLE (bloquea la camara), punto de control
  arena 224-255  BAFOMET, REY DOMADOR
"""
from levelkit import *
from smsgfx import sms_color
import kit
from art_font import G as FONT

RGB = [(0, 0, 0), (0, 0, 1), (1, 0, 1), (1, 0, 2), (2, 0, 1), (2, 0, 0), (3, 0, 0), (3, 1, 0),
       (2, 1, 0), (3, 2, 0), (3, 3, 3), (3, 3, 0), (3, 3, 2), (2, 2, 1), (1, 1, 0), (0, 3, 3)]
PAL = [sms_color(*c) for c in RGB]
CM = {'.': 0, 'k': 1, 'p': 2, 'P': 3, 'm': 4, 'c': 5, 'r': 6, 'o': 7, 'b': 8, 'g': 9, 'w': 10,
      'y': 11, 'e': 12, 't': 13, 'd': 14, 'C': 15, '_': -1}


def I(lines):
    return img(lines, CM)


def rep(lines, n):
    return [l * n for l in lines]


# ------------------------------------------------------------------ motivos (periodo 16 px)
CANOPY = I([
    "cccccccctttttttt",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "gggggggggggggggg",
    "bbbbbbbbbbbbbbbb",
    "rrrrrrrceeeeeeet",
    "rrrrrrrceeeeeeet",
    "prrrrrcppeeeeetp",
    "pprrrcppppeeetpp",
    "ppprcppppppetppp",
    "pppppppppppppppp",
    "pppppppppppppppp",
    "pppppppppppppppp",
    "bppppppppppppppb",
    "pbbppppppppppbbp",
    "pppbbbbbbbbbbppp",
    "ppppyyyppCCCpppp",
    "pppppyppppCppppp",
    "pppppppppppppppp",
    "pppppppppppppppp",
    "pppppppppppppppp",
])
WALL = I(["pppppppp"] * 8)
SEAM = I(["Ppppppppp"[:8]] * 8)
TIER_A = I([
    "pppkkkppppppkkkp",
    "ppkkkkkppppkkkkk",
    "ppkykykppppkykyk",
    "ppkkkkkppppkkkkk",
    "pkkkkkkkppkkkkkk",
    "kkkkkkkkkkkkkkkk",
    "mmmmmmmmmmmmmmmm",
    "cccccccccccccccc",
])
TIER_B = I([
    "ppppppkkkppppppp",
    "kkkppkkkkkpppkkk",
    "kkkppkCkCkpppkCk",
    "kkkppkkkkkpppkkk",
    "kkkkpkkkkkkpkkkk",
    "kkkkkkkkkkkkkkkk",
    "mmmmmmmmmmmmmmmm",
    "cccccccccccccccc",
])
BARRIER = I([
    "gggggggggggggggg",
    "rrrrrrrrrrrrrrrr",
    "rrrrrrryrrrrrrrr",
    "rrrrrryyyrrrrrrr",
    "rrryyyyyyyyyrrrr",
    "rrrrryyyyyrrrrrr",
    "rrrrryyryyrrrrrr",
    "rrrryrrrrryrrrrr",
    "rrrrrrrrrrrrrrrr",
    "cccccccccccccccc",
    "eeeeeeeeeeeeeeee",
    "cccccccccccccccc",
    "rrrrrrrrrrrrrrrr",
    "rrrrrrrrrrrrrrrr",
    "gggggggggggggggg",
    "bbbbbbbbbbbbbbbb",
])
FLOOR = I([
    "eeeeeeeeeeeeeeee",
    "tttttttttttttttt",
    "ttbttttetttbtttt",
    "tttttbtttttttett",
    "tbtttttttbtttttt",
    "ttttettttttttbtt",
    "tttttttbtttttttt",
    "bttttttttettbttt",
    "bbbbbbbbbbbbbbbb",
    "bbdbbbbbbbbbdbbb",
    "bbbbbbdbbbbbbbbb",
    "bdbbbbbbbbdbbbbb",
    "bbbbbbbbbbbbbbbb",
    "bbbbdbbbbbbbbdbb",
    "bbbbbbbbdbbbbbbb",
    "dbbbbbbbbbbbbbbb",
])
FLOOR_DEEP = I([
    "dbbbbbbbbbbbbbbb",
    "bbbbbbbbdbbbbbbb",
    "bbbbdbbbbbbbbdbb",
    "bbbbbbbbbbbbbbbb",
    "bdbbbbbbbbdbbbbb",
    "bbbbbbdbbbbbbbbb",
    "bbdbbbbbbbbbdbbb",
    "bbbbbbbbbbbbbbbb",
])
POLE = I(["_kgegk__"] * 8)
POLE_TOP = I(["__kyyk__", "_kyyyyk_", "_kyeyyk_", "_kyyyyk_", "__kkkk__", "_kgegk__", "_kgegk__", "_kgegk__"])
PLANK = I(["kkkkkkkkkkkkkkkkkkkkkkkk", "kyyyyyyyyyyyyyyyyyyyyyyk", "kgggegggggggegggggggegkk",
           "kbbbbbbbbbbbbbbbbbbbbbbk", "kdddddddddddddddddddddkk", "_kkkkkkkkkkkkkkkkkkkkkk_",
           "__kgk______________kgk__", "___k________________k___"])


def drum(w):
    """Pedestal de circo (tambor) solido: w columnas x 2 filas, opaco."""
    px = w * 8
    rows = []
    rows.append('k' + 'g' * (px - 2) + 'k')
    rows.append('k' + 'y' * (px - 2) + 'k')
    rows.append('k' + 'g' * (px - 2) + 'k')
    for i in range(10):
        r = ''
        for x in range(px):
            if x == 0 or x == px - 1:
                r += 'k'
            elif (x // 4) % 2 == 0:
                r += 'r'
            else:
                r += 'e' if i < 9 else 'c'
        rows.append(r)
    rows.append('k' + 'g' * (px - 2) + 'k')
    rows.append('k' + 'b' * (px - 2) + 'k')
    rows.append('k' * px)
    return I(rows)


def wagon(w):
    """Jaula sobre ruedas: w columnas x 4 filas. Techo = plataforma."""
    px = w * 8
    rows = ['k' * px, 'k' + 'y' * (px - 2) + 'k', 'k' + 'g' * (px - 2) + 'k', 'c' * px]
    for i in range(14):
        r = ''
        for x in range(px):
            if x < 2 or x >= px - 2:
                r += 'r' if 0 < x < px - 1 else 'k'
            elif x % 6 == 3:
                r += 'g'
            elif x % 6 == 4:
                r += 'b'
            else:
                r += 'k' if i < 13 else 'p'
        rows.append(r)
    rows.append('k' + 'g' * (px - 2) + 'k')
    rows += ['k' + 'r' * (px - 2) + 'k'] * 3
    rows.append('k' + 'c' * (px - 2) + 'k')
    rows.append('k' * px)
    # ruedas (dos), filas 24-31
    wheel = ["__kkkk__", "_kbggbk_", "kbgddgbk", "kgdkkdgk", "kgdkkdgk", "kbgddgbk", "_kbggbk_", "__kkkk__"]
    for i in range(8):
        r = list('_' * px)
        for cx in (4, px - 12):
            for j, ch in enumerate(wheel[i]):
                if ch != '_':
                    r[cx + j] = ch
        rows.append(''.join(r))
    return I(rows)


def cart(w):
    """Carro del minijefe CANON DOBLE: w columnas x 3 filas, solido."""
    px = w * 8
    rows = ['k' * px, 'k' + 'e' * (px - 2) + 'k', 'k' + 'g' * (px - 2) + 'k']
    for i in range(9):
        r = ''
        for x in range(px):
            if x == 0 or x == px - 1:
                r += 'k'
            elif (x + i) % 8 < 2 and 2 < i < 7:
                r += 'y'
            else:
                r += 'P' if i < 8 else 'k'
        rows.append(r)
    rows.append('k' + 'g' * (px - 2) + 'k')
    rows.append('k' * px)
    wheel = ["__kkkk__", "_kbggbk_", "kbgddgbk", "kgdkkdgk", "kgdkkdgk", "kbgddgbk", "_kbggbk_", "__kkkk__"]
    for i in range(8):
        r = list('_' * px)
        for cx in (4, px // 2 - 4, px - 12):
            for j, ch in enumerate(wheel[i]):
                if ch != '_':
                    r[cx + j] = ch
        rows.append(''.join(r))
    return I(rows)


def curtain_tile(col_phase, row, w=2):
    """Telon rojo con pliegues: periodo de 2 tiles."""
    out = []
    for y in range(8):
        r = ''
        for x in range(8):
            xx = (col_phase * 8 + x) % 16
            if xx in (0, 1):
                r += 'c'
            elif xx in (2, 3, 4):
                r += 'r'
            elif xx == 5:
                r += 'o'
            elif xx in (6, 7, 8, 9, 10):
                r += 'r'
            elif xx in (11, 12):
                r += 'c'
            else:
                r += 'm'
        out.append(r)
    return I(out)


CURTAIN_HEM = I(["gggggggggggggggg", "yyyyyyyyyyyyyyyy", "gggggggggggggggg", "rgrgrgrgrgrgrgrg",
                 "_g_g_g_g_g_g_g_g", "_y___y___y___y__", "________________", "________________"])


def sign(text):
    """Cartel de bombillas con texto (fila de 3 tiles: borde, texto, borde)."""
    n = len(text) + 2
    px = n * 8
    top = ''.join('y' if (x // 4) % 2 == 0 else 'o' for x in range(px))
    rows = []
    for y in range(8):
        if y in (2, 5):
            rows.append(''.join('y' if x % 8 == 3 else 'k' for x in range(px)))
        elif y in (3, 4):
            rows.append(''.join('w' if x % 8 == 3 else 'k' for x in range(px)))
        else:
            rows.append('k' * px)
    mid = []
    for y in range(8):
        r = 'kgy__' if False else ''
        line = ''
        for i in range(n):
            if i == 0:
                line += 'kgk' + ('y' if y in (2, 5) else 'k') + 'kkkk'
            elif i == n - 1:
                line += 'kkkk' + ('y' if y in (2, 5) else 'k') + 'kgk'
            else:
                g = FONT[text[i - 1]][y]
                line += ''.join('y' if c == '#' else 'c' for c in g)
        mid.append(line)
    bot = list(rows)
    return I(rows), I(mid), I(bot)


# ------------------------------------------------------------------ construccion
def build():
    L = Level(1, PAL, seed=11)

    def tile_at(image, px, py):
        h, w = len(image), len(image[0])
        return [[image[(py + y) % h][(px + x) % w] for x in range(8)] for y in range(8)]

    # fondo base
    for x in range(W):
        for y in range(H):
            if y < 4:
                t = tile_at(CANOPY, x * 8, y * 8)
            elif y < 10:
                t = SEAM if x % 4 == 0 else WALL
            elif y < 16:
                t = tile_at(TIER_A if (y % 2 == 0) else TIER_B, x * 8, 0)
            elif y < 18:
                t = tile_at(BARRIER, x * 8, (y - 16) * 8)
            elif y < 20:
                t = tile_at(FLOOR, x * 8, (y - 18) * 8)
            else:
                t = tile_at(FLOOR_DEEP, x * 8, 0)
            L.put(x, y, t)
        for y in range(GROUND, H):
            L.cls[x][y] = C_SOLID
    # mastiles de la carpa (detras del graderio)
    for x in range(6, ARENA - 8, 16):
        L.stamp(x, 4, POLE_TOP)
        for y in range(5, 10):
            L.stamp(x, y, POLE)

    def pit(x0, x1):
        for x in range(x0, x1 + 1):
            for y in range(GROUND, H):
                L.put(x, y, solid(0), C_EMPTY)
            L.put(x, 16, tile_at(BARRIER, x * 8, 0))
            L.put(x, 17, solid(1))

    def plank(x0, wtiles, row):
        im = [r[:wtiles * 8] if len(r) >= wtiles * 8 else r for r in PLANK]
        # extiende la tabla a la anchura pedida
        rows = []
        for r in PLANK:
            core = r[8:16]
            rows.append(r[:8] + core * (wtiles - 2) + r[16:24])
        L.stamp(x0, row, rows)
        L.set_cls(x0, x0 + wtiles - 1, row, row, C_ONEWAY)

    def put_drum(x0, w, row):
        L.stamp(x0, row, drum(w), C_SOLID)

    def put_wagon(x0, w):
        L.stamp(x0, 14, wagon(w))
        L.set_cls(x0, x0 + w - 1, 14, 14, C_ONEWAY)

    # telon de entrada (columnas 0-3)
    for x in range(0, 4):
        for y in range(0, 17):
            L.put(x, y, curtain_tile(x % 2, y))
        L.stamp(x, 17, [r[(x % 2) * 8:(x % 2) * 8 + 8] for r in CURTAIN_HEM])
    # cartel de bienvenida centrado en la primera pantalla
    st, sm, sb = sign("EL CIRCO MALDITO")
    L.stamp(7, 5, st)
    L.stamp(7, 6, sm)
    L.stamp(7, 7, sb)

    # ---------------- A: entrada y graderio (0-63)
    plank(14, 5, 13)
    plank(26, 4, 11)
    put_drum(36, 3, 16)
    plank(44, 6, 12)
    pit(52, 54)
    put_drum(58, 2, 16)
    # ---------------- B: la pista (64-127)
    put_wagon(66, 6)
    plank(80, 5, 12)
    put_wagon(96, 6)
    plank(108, 4, 11)
    put_drum(118, 3, 16)
    # ---------------- C: jaulas (128-191)
    put_wagon(130, 6)
    put_wagon(140, 6)
    plank(150, 4, 10)
    pit(156, 158)
    put_wagon(162, 6)
    put_drum(172, 2, 16)
    plank(176, 5, 11)
    put_wagon(184, 6)
    # ---------------- D: pista principal y minijefe (192-223)
    L.stamp(206, 15, cart(8), C_SOLID)
    L.set_cls(206, 213, 15, 15, C_ONEWAY)
    L.mini = (206, 15)
    # puerta del rey: telon que enmarca la arena
    def drape(x0, x1, y1):
        for x in range(x0, x1 + 1):
            for y in range(0, y1):
                L.put(x, y, curtain_tile(x % 2, y))
            L.stamp(x, y1, [r[(x % 2) * 8:(x % 2) * 8 + 8] for r in CURTAIN_HEM])
    drape(ARENA - 2, ARENA - 1, 17)
    # ---------------- arena: el palco oscuro del rey, enmarcado por telones
    for x in range(ARENA + 21, W):
        for y in range(4, 18):
            L.put(x, y, solid(0))
    drape(ARENA + 19, ARENA + 20, 17)
    for x in range(ARENA + 21, W):
        L.stamp(x, 3, [r[(x % 2) * 8:(x % 2) * 8 + 8] for r in CURTAIN_HEM])
    poses = {}
    for p in ('idle', 'windup', 'attack', 'rage'):
        poses[p] = kit.pix('bafomet_%s_l' % p)
    L.boss = (ARENA + 23, 10, poses)
    L.checkpoints = [0, 64, 128, 192, ARENA - 4]
    L.extra = whip_tiles
    enemies(L)
    return L


WHIP_OV = I(["________", "________", "kkkkkkkk", "bbbbbbbb", "dddddddd", "kkkkkkkk", "________", "________"])
TIP_OV = I(["________", "_y______", "yoykkkkk", "_oybbbbb", "yoyddddd", "_y_kkkkk", "________", "________"])


def whip_tiles(L, addtile):
    """Latigo de Bafomet: tiles de la fila 17 de la arena con el latigo (cabecera +352) y la punta (+384)."""
    whip, tip = [], []
    for c in range(32):
        base = L.bg[ARENA + min(c, 18)][17]     # el latigo solo recorre la pista (columnas 1-22)
        whip.append(addtile(overlay(base, WHIP_OV)))
        tip.append(addtile(overlay(base, TIP_OV)))
    return {352: whip, 384: tip}


def feet(row):
    """y de los pies sobre la fila de tiles 'row' (plataforma o suelo)."""
    return 16 + row * 8 - 1


def enemies(L):
    G = feet(GROUND)
    CANNON_FLOOR = G - 11            # pivote de un cañon apoyado en el suelo
    gen = lambda trig, n, side: L.spawn(trig, T_GEN, 0, G, (n << 4) | side)
    pod = lambda trig, y, item: L.spawn(trig, T_POD, EDGE_R, y, item)
    # ---------------- A: entrada y graderio
    gen(3, 3, 0)
    L.place(17, T_IMP, feet(13))
    pod(8, 56, I_R)
    L.place(28, T_IMP, feet(11))
    gen(18, 4, 2)
    L.place(47, T_RIFLE, feet(12))
    gen(34, 3, 1)                    # duendes por la espalda
    L.place(60, T_IMP, feet(16), 1)
    # ---------------- B: la pista (aros de fuego y leones)
    L.spawn(58, T_HOOP, EDGE_R, G)
    L.place(69, T_LION, G)
    L.spawn(70, T_HOOP, EDGE_R, G)
    L.spawn(80, T_HOOP, EDGE_R, G)
    pod(84, 48, I_B)
    L.spawn(90, T_LION, EDGE_L, G)
    L.place(99, T_LION, G)
    L.spawn(92, T_HOOP, EDGE_R, G)
    gen(100, 3, 2)
    L.place(110, T_RIFLE, feet(11))
    L.spawn(108, T_HOOP, EDGE_R, G)
    # ---------------- C: jaulas
    L.place(132, T_RIFLE, feet(14))
    L.place(142, T_RIFLE, feet(14))
    pod(124, 52, I_S)
    L.place(150, T_CANNON, CANNON_FLOOR)
    gen(130, 4, 2)
    L.place(152, T_RIFLE, feet(10))
    L.place(164, T_RIFLE, feet(14))
    L.place(173, T_CANNON, feet(16) - 11)
    L.place(179, T_CANNON, CANNON_FLOOR)
    pod(150, 44, I_L)
    gen(156, 3, 1)
    L.place(186, T_RIFLE, feet(14))
    pod(170, 60, I_1)
    # ---------------- D: pista principal y minijefe
    gen(186, 3, 0)
    L.spawn(186, T_MINI, 206 * 8, feet(15) - 11)
    pod(196, 52, I_G)
    pod(206, 40, I_MEDAL)
