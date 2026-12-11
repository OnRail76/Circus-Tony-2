"""stage3.py - ACTO 03: LA FERIA DE LAS PESADILLAS (camara que sigue al jugador).

Recorrido (256 columnas):
  A   0- 63  casetas de feria: payasos con bombas y duendes; toldos y mostradores como plataformas; capsula S
  B  64-127  carruseles sobre fosos: plataformas que suben y bajan (tres alturas), globos y bombas
  C 128-191  casa de los espejos: dobles decorativos (paleta apagada), marionetas del techo, fusileros
  D 192-223  sala de la risa: MINIJEFE MARIONETA GIGANTE (26), la camara se para
  arena 224-255  GRIN, REY PAYASO, sobre el escenario de la feria
"""
from stagekit import *
from smsgfx import sms_color
import kit

RGB = [(0, 0, 0), (0, 0, 1), (3, 0, 3), (0, 1, 3), (2, 0, 1), (2, 0, 0), (3, 0, 0), (1, 0, 2),
       (0, 0, 2), (3, 2, 0), (3, 3, 3), (3, 3, 0), (2, 2, 3), (1, 1, 2), (0, 2, 3), (0, 3, 3)]
PAL = [sms_color(*c) for c in RGB]
CM = {'.': 0, 'k': 1, 'M': 2, 'E': 3, 'p': 4, 'c': 5, 'r': 6, 'v': 7, 'B': 8, 'g': 9, 'w': 10,
      'y': 11, 'L': 12, 'D': 13, 'b': 14, 'C': 15, '_': -1}
FLOOR = 18


def I(lines):
    return img(lines, CM)


SKY = I(["........"] * 8)
SKY2 = I(["kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk"])
SKYMIX = I(["........", "........", "....k...", "........", "k.......", "........", "......k.", "........"])
BULBS = I(["______________________________yy", "k__________________________kk_yy", "_kk______________________kk_____",
           "___kk__________________kk_______", "_____kkk____________kkk_________", "__MM____kkkk____kkkk______EE____",
           "__MM________kkkk__________EE____", "________________________________"])
TENTS = I(["___________________v____________", "__________________vvv___________", "_________________vvvvv__________",
           "________________vvvvvvv_________", "_______v_______vvvvvvvvv________", "______vvv_____vvvvvvvvvvv_____v_",
           "_____vvvvv___vvvvvvvvvvvvv___vvv", "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv"])
BACK = I(["vvvvvvvv", "vvvvvvvv", "vvvkvvvv", "vvvvvvvv", "vvvvvvvv", "vvvvvvkv", "vvvvvvvv", "vvvvvvvv"])
DARK = I(["kkkkkkkk", "kkkkkkkk", "kkkBkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkBk", "kkkkkkkk", "kkkkkkkk"])
CHECK = I(["MMMMkkkk", "MMMMkkkk", "MMMMkkkk", "MMMMkkkk", "kkkkMMMM", "kkkkMMMM", "kkkkMMMM", "kkkkMMMM"])
FLOORTOP = I(["yyyyyyyy", "gggggggg", "MMMMkkkk", "MMMMkkkk", "MMMMkkkk", "kkkkMMMM", "kkkkMMMM", "kkkkMMMM"])
UNDER = I(["pppppppp", "pkpppppp", "pppppkpp", "kkkkkkkk", "pppppppp", "pppkpppp", "pppppppk", "kkkkkkkk"])
PIT = I(["........"] * 8)
# casetas
AWN = I(["MMMMwwwwMMMMwwww", "MMMMwwwwMMMMwwww", "MMMMwwwwMMMMwwww", "MMMMwwwwMMMMwwww", "MMMMwwwwMMMMwwww",
         "MMMMwwwwMMMMwwww", "_MM__ww__MM__ww_", "__M___w___M___w_"])
AWNTOP = I(["gggggggggggggggg", "yyyyyyyyyyyyyyyy", "MMMMwwwwMMMMwwww", "MMMMwwwwMMMMwwww", "MMMMwwwwMMMMwwww",
            "MMMMwwwwMMMMwwww", "MMMMwwwwMMMMwwww", "MMMMwwwwMMMMwwww"])
BOOTH_IN = I(["BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB"])
PRIZES = I(["BBMBBBBB", "BMMMBByB", "BBMBByyy", "BBMBBByB", "BEEEBBBB", "BEBEBMMB", "BEEEBMMB", "BBBBBBBB"])
COUNTER = I(["gggggggg", "yyyyyyyy", "pppppppp", "pkppppkp", "pppppppp", "pppkpppp", "pppppppp", "kkkkkkkk"])
COUNTERF = I(["pppppppp", "ppkppppp", "pppppppp", "pppppkpp", "pppppppp", "pkpppppp", "pppppppp", "kkkkkkkk"])
POST = I(["___gg___"] * 8)
SIGN = ["gggggggggggggggggggggggg", "gkkkkkkkkkkkkkkkkkkkkkkg", "gkyyykykyyykkyyykkkkkkkg", "gkkykkykykykykkykkkkkkkg",
        "gkkykkykyyykkykykkkkkkkg", "gkkykkykykykkykykkkkkkkg", "gkkykkykykkykyyykkkkkkkg", "gkkkkkkkkkkkkkkkkkkkkkkg",
        "gggggggggggggggggggggggg"]
# carrusel
CANOPY = I(["____________yy__________________", "__________yyyyyy________________", "________MMwwMMwwMM______________",
            "______MMwwMMwwMMwwMM____________", "____MMwwMMwwMMwwMMwwMM__________", "__MMwwMMwwMMwwMMwwMMwwMM________",
            "MMwwMMwwMMwwMMwwMMwwMMwwMMwwMMww", "MMwwMMwwMMwwMMwwMMwwMMwwMMwwMMww"])
CANOPY_B = I(["ggggggggggggggggggggggggggggggggg"[:32], "yMyMyMyMyMyMyMyMyMyMyMyMyMyMyMyM", "_y_y_y_y_y_y_y_y_y_y_y_y_y_y_y_y",
              "________________________________", "________________________________", "________________________________",
              "________________________________", "________________________________"])
POLE = I(["___gyg__", "___gyg__", "___gyg__", "___gyg__", "___ggg__", "___gyg__", "___gyg__", "___gyg__"])
VOID = I(["kkkkkkkk", "kkkkkkkk", "kkBkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkBkk", "kkkkkkkk", "kkkkkkkk"])
PEDGE_L = I(["yyyyyyyy", "ggggggk.", "MMMMMk..", "MMMMk...", "kkkk....", "kkk.....", "kk......", "k......."])
PEDGE_R = I(["yyyyyyyy", ".kgggggg", "..kMMMMM", "...kMMMM", "....kkkk", ".....kkk", "......kk", ".......k"])
# espejos
MCEIL = I(["vvvvvvvv", "vgvvvvgv", "vvvvvvvv", "gggggggg", "yyyyyyyy", "kkkkkkkk", "MkMkMkMk", "kkkkkkkk"])
MWALL = I(["kkkkkkkk", "kvkkkkkk", "kkkkkkkk", "kkkkkvkk", "kkkkkkkk", "kkkkkkkk", "kvkkkkkk", "kkkkkkkk"])
LEDGE = I(["gggggggg", "yyyyyyyy", "kvvvvvvk", "kkvvvvkk", "___kk___", "___kk___", "________", "________"])


def mirror(L, x0, y0, wv=4, hv=9, warp=0):
    """Espejo con marco dorado y un 'doble' apagado (decoracion, sin colision). Dos variantes."""
    w, h = wv * 8, hv * 8
    im = [[-1] * w for _ in range(h)]
    v = warp % 2
    for y in range(h):
        for x in range(w):
            if x < 2 or x >= w - 2 or y < 2 or y >= h - 2:
                im[y][x] = 11 if (x in (0, w - 1) or y in (0, h - 1)) else 9
            else:
                im[y][x] = 13 if (x + y) % 8 in (0, 1) else 8
    cx = w // 2
    for y in range(16, h - 8):
        t = (y - 16) / (h - 24)
        if t < 0.2:
            hw = 4 if v else 3                      # cabeza
        elif t < 0.6:
            hw = 7 if v else 3                      # cuerpo (ancho o estirado)
        else:
            hw = 5 if v else 2
            if (y // 2) % 2 == 0 and not v:
                hw = 3
        for x in range(cx - hw, cx + hw):
            im[y][x] = 7
    L.stamp(x0, y0, im)


def booth(L, x0, w=7, sign=False):
    x1 = x0 + w - 1
    for x in range(x0, x1 + 1):
        lx = (x - x0) * 8
        L.put(x, 10, tile_at(AWNTOP, lx, 0), C_ONEWAY)
        over(L, x, 11, AWN, lx, 0)
        for y in range(12, 15):
            L.put(x, y, tile_at(PRIZES if (x - x0) % 3 == 1 and y == 13 else BOOTH_IN, 0, 0))
        L.put(x, 15, tile_at(COUNTER, 0, 0), C_ONEWAY)
        for y in (16, 17):
            L.put(x, y, tile_at(COUNTERF, 0, 0))
    for x in (x0, x1):
        for y in range(11, 15):
            over(L, x, y, POST)
    if sign:
        L.stamp(x0 + w // 2 - 1, 8, I(SIGN))


def floor(L, x0, x1):
    for x in range(x0, x1 + 1):
        L.put(x, FLOOR, tile_at(FLOORTOP, 0, 0), C_SOLID)
        for y in range(FLOOR + 1, H):
            L.put(x, y, tile_at(UNDER, 0, (y - FLOOR - 1) * 8))


def pit(L, x0, x1):
    for x in range(x0, x1 + 1):
        for y in range(FLOOR, H):
            L.put(x, y, tile_at(VOID, 0, 0), C_EMPTY)
    L.put(x0 - 1, FLOOR, tile_at(PEDGE_R, 0, 0), C_SOLID)
    L.put(x1 + 1, FLOOR, tile_at(PEDGE_L, 0, 0), C_SOLID)


def carousel(L, x0, x1):
    """Toldo del carrusel (filas 4-6) con poste central decorativo; debajo, foso."""
    for x in range(x0, x1 + 1):
        lx = (x - x0) * 8
        over(L, x, 5, CANOPY, lx, 0)
        L.put(x, 6, tile_at(I(["MMwwMMwwMMwwMMww"] * 8), lx, 0))
        over(L, x, 7, CANOPY_B, lx, 0)
    cx = (x0 + x1) // 2
    L.stamp(cx - 1, 2, I(["____yy____", "___yyyy___", "__yMMMMy__", "_yMMyyMMy_", "yMMywwyMMy", "yyyyyyyyyy", "_MMMMMMMM_",
                          "__MwMwMw__"]))
    for y in range(8, 18):
        over(L, cx, y, POLE)


def giant_puppet():
    """Marioneta gigante colgada de hilos: 48 x 104 px (6 x 13 tiles), imagen con -1 transparente."""
    w, h = 48, 104
    im = [[-1] * w for _ in range(h)]

    def put(x, y, c):
        if 0 <= x < w and 0 <= y < h:
            im[y][x] = c

    def disc(cx, cy, r, c, ry=None):
        ry = ry or r
        for y in range(cy - ry, cy + ry + 1):
            for x in range(cx - r, cx + r + 1):
                if ((x - cx) / r) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    put(x, y, c)
    # hilos
    for y in range(0, 26):
        put(23, y, 12)
        put(6, y + 30, 12) if y < 22 else None
        put(41, y + 30, 12) if y < 22 else None
    for y in range(0, 30):
        put(6, y, 12)
        put(41, y, 12)
    # pelo y cara
    disc(12, 36, 7, 2)
    disc(35, 36, 7, 2)
    disc(23, 36, 13, 10, 14)
    disc(23, 37, 3, 6)                          # nariz
    for x in range(15, 32):
        put(x, 44 + (abs(x - 23) < 6), 6)       # boca sonriente
    for x in range(17, 30):
        put(x, 45 + (abs(x - 23) < 5), 5)
    for (ex, ey) in ((17, 31), (29, 31)):
        disc(ex, ey, 2, 3)
        put(ex, ey, 1)
    for x in range(14, 33):
        put(x, 26, 7)
        put(x, 25, 2) if 16 < x < 31 else None
    # gorguera y cuerpo a rayas
    for y in range(50, 56):
        for x in range(10 + (55 - y), 38 - (55 - y)):
            put(x, y, 10 if (x // 3) % 2 else 12)
    for y in range(56, 82):
        half = 10 + (y - 56) // 4
        for x in range(23 - half, 24 + half):
            put(x, y, 2 if ((x - y) // 4) % 2 else 11)
    for y in range(52, 66):                     # brazos colgando
        put(6, y, 7)
        put(7, y, 2)
        put(41, y, 7)
        put(40, y, 2)
    disc(6, 67, 3, 10)
    disc(41, 67, 3, 10)
    for y in range(82, 100):                    # piernas
        for x in (16, 17, 18, 29, 30, 31):
            put(x, y, 7 if y % 6 < 3 else 3)
    for x in range(12, 21):
        put(x, 100, 6), put(x, 101, 6)
    for x in range(27, 36):
        put(x, 100, 6), put(x, 101, 6)
    return im


def stage_curtain(L, x0, x1, side):
    for x in range(x0, x1 + 1):
        for y in range(0, FLOOR):
            fold = I(["cccrrcck", "cccrrcck", "ccrrccck", "ccrrccck", "cccrrcck", "cccrrcck", "ccrrccck", "ccrrccck"])
            L.put(x, y, tile_at(fold, 0, 0))
    for x in range(x0, x1 + 1):
        L.put(x, 0, tile_at(I(["gggggggg", "yyyyyyyy", "cccccccc", "cgcgcgcg", "cccccccc", "cccrrcck", "cccrrcck", "cccrrcck"]), 0, 0))


def build():
    L = Level(3, PAL, seed=33)
    for x in range(W):
        for y in range(H):
            if y < 3:
                L.put(x, y, tile_at(SKY, 0, 0))
            elif y < 4:
                L.put(x, y, tile_at(SKY2, 0, 0))
                over(L, x, y, BULBS, x * 8, 0)
            elif y < 8:
                L.put(x, y, tile_at(SKYMIX if (x * 7 + y) % 5 == 0 else SKY2, 0, 0))
            elif y == 8:
                L.put(x, y, tile_at(BACK, 0, 0))
                over(L, x, y, TENTS, x * 8, 0)
            elif y < FLOOR:
                L.put(x, y, tile_at(BACK if y < 12 else DARK, 0, 0))
    floor(L, 0, W - 1)
    # ---------------- A: casetas
    booth(L, 4, 7, sign=True)
    booth(L, 16, 6)
    booth(L, 27, 7, sign=True)
    booth(L, 40, 6)
    booth(L, 51, 8, sign=True)
    # ---------------- B: carruseles sobre fosos
    carousel(L, 70, 100)
    pit(L, 77, 95)
    carousel(L, 104, 124)
    pit(L, 108, 119)
    # ---------------- C: casa de los espejos (techo bajo con marionetas)
    for x in range(128, 192):
        for y in range(0, 4):
            L.put(x, y, tile_at(MCEIL if y == 3 else I(["vvvvvvvv"] * 8), 0, 0), C_SOLID if y == 3 else None)
        for y in range(4, FLOOR):
            L.put(x, y, tile_at(MWALL, 0, 0))
    for i, mx in enumerate(range(130, 190, 6)):
        mirror(L, mx, 7, 4, 9, warp=i)
    for (a, b) in ((140, 145), (158, 163), (176, 181)):
        for x in range(a, b + 1):
            over(L, x, 13, LEDGE, 0, 0, C_ONEWAY)
    # ---------------- D: sala de la risa con la marioneta gigante
    for x in range(192, ARENA):
        for y in range(0, 4):
            L.put(x, y, tile_at(MCEIL if y == 3 else I(["vvvvvvvv"] * 8), 0, 0), C_SOLID if y == 3 else None)
        for y in range(4, FLOOR):
            L.put(x, y, tile_at(DARK, 0, 0))
    L.stamp(206, 4, giant_puppet())
    for (a, b) in ((196, 200), (214, 219)):
        for x in range(a, b + 1):
            over(L, x, 14, LEDGE, 0, 0, C_ONEWAY)
    # ---------------- arena: escenario con telones; GRIN a la derecha
    for x in range(ARENA, W):
        for y in range(0, FLOOR):
            L.put(x, y, tile_at(DARK if y > 2 else SKY, 0, 0))
    stage_curtain(L, ARENA, ARENA + 1, 0)
    for x in range(ARENA, W):
        L.put(x, FLOOR, tile_at(I(["gggggggg", "yyyyyyyy", "pppppppp", "pkpppppp", "pppppppp", "kkkkkkkk", "pppppkpp", "pppppppp"]), 0, 0), C_SOLID)
    for x in range(ARENA + 2, W):
        over(L, x, 1, BULBS, x * 8, 0)
    poses = {p: kit.pix('grin_%s_l' % p) for p in ('idle', 'windup', 'attack', 'rage')}
    L.boss = (247, 10, poses)
    L.boss_late = True
    L.backdrop = 1
    L.erase = (206, 211, 4, 17)
    L.blank = tile_at(DARK, 0, 0)
    L.checkpoints = [0, 64, 128, 190, ARENA - 4]
    enemies(L)
    return L


def enemies(L):
    F = feet(FLOOR)
    gen = lambda trig, n, side, y: L.spawn(trig, T_GEN, 0, y, (n << 4) | side)
    pod = lambda trig, y, item: L.spawn(trig, T_POD, EDGE_R, y, item)
    plat = lambda col, y, ph: L.place(col, T_PLAT, y, ph)
    # ---------------- A: casetas
    L.place(14, T_CLOWN, F)
    gen(4, 3, 0, F)
    L.place(22, T_IMP, feet(15))
    L.place(30, T_CLOWN, feet(10))
    pod(18, 60, I_S)
    L.place(38, T_IMP, F)
    L.place(46, T_CLOWN, F)
    gen(36, 3, 2, F)
    L.place(56, T_IMP, feet(10))
    L.place(62, T_CLOWN, F)
    # ---------------- B: carruseles (plataformas de feria: suben y bajan)
    plat(80, 112, 0)
    plat(86, 112, 1)
    plat(92, 112, 2)
    plat(111, 112, 1)
    plat(116, 112, 3)
    pod(72, 44, I_R)
    L.place(100, T_CLOWN, F)
    L.place(126, T_CLOWN, F)
    pod(100, 52, I_B)
    gen(98, 2, 0, F)
    # ---------------- C: espejos
    for col in (136, 150, 166, 184):
        L.place(col, T_PUPPET, 40)
    L.place(143, T_RIFLE, feet(13))
    L.place(161, T_RIFLE, feet(13))
    L.place(179, T_RIFLE, feet(13))
    gen(134, 3, 2, F)
    L.place(156, T_CLOWN, F)
    pod(150, 72, I_L)
    L.place(172, T_IMP, F)
    gen(170, 2, 0, F)
    # ---------------- D: marioneta gigante (cabeza en x 207..213 tiles, y 4..7 -> nucleo en la cara)
    L.spawn(188, T_MINI, 206 * 8 + 23, 16 + 4 * 8 + 36, 0x41)
    L.spawn(190, T_PUPPET, 198 * 8, 40, 0)
    pod(196, 50, I_MEDAL)
