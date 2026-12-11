"""stage5.py - ACTO 05: EL CIRCO DIMENSIONAL (camara que sigue al jugador).

Recorrido (256 columnas):
  A   0- 63  el portal: oleadas de octolings y ruedas de fuego
  B  64-127  plataformas flotantes fijas en su sitio que suben y bajan (alturas y ritmos distintos), capsula L
  C 128-191  ultimo desfile: duendes, payasos, murcielagos y cañones; MINIJEFE MASCARA DIMENSIONAL (32)
  D 192-223  silencio breve y WARNING
  arena 224-255  OCTOKING, REY DEL ABISMO
"""
from stagekit import *
from smsgfx import sms_color
import kit

RGB = [(0, 0, 0), (0, 0, 1), (2, 0, 3), (3, 0, 3), (2, 0, 1), (2, 0, 0), (3, 0, 0), (1, 3, 0),
       (1, 0, 1), (3, 2, 0), (3, 3, 3), (3, 3, 0), (2, 3, 0), (0, 2, 0), (1, 0, 2), (0, 3, 3)]
PAL = [sms_color(*c) for c in RGB]
CM = {'.': 0, 'k': 1, 'P': 2, 'M': 3, 'p': 4, 'c': 5, 'r': 6, 'a': 7, 'd': 8, 'g': 9, 'w': 10,
      'y': 11, 'l': 12, 'G': 13, 'v': 14, 'C': 15, '_': -1}
FLOOR = 18


def I(lines):
    return img(lines, CM)


VOIDT = I(["dddddddd", "dddddddd", "dddddddd", "dddddddd", "dddddddd", "dddddddd", "dddddddd", "dddddddd"])
STAR = I(["dddddddd", "dddddddd", "ddddaddd", "dddaMadd", "ddddaddd", "dddddddd", "dddddddd", "dddddddd"])
STAR2 = I(["dddddddd", "dvdddddd", "dddddddd", "dddddddd", "dddddddd", "ddddddvd", "dddddddd", "dddddddd"])
SWIRL = I(["ddvvvvdddddddddd", "dvddddvvdddddddd", "vddddddvvddddddd", "vddPPdddvvdddddd", "vdPddPdddvdddddd",
           "vdPdddPdddvddddd", "dvdPPPddddvddddd", "ddvdddddddvddddd", "dddvvdddddvddddd", "dddddvvvvvdddddd",
           "dddddddddddddddd", "dddddddddddddddd", "dddddddddddddddd", "dddddddddddddddd", "dddddddddddddddd", "dddddddddddddddd"])
GROUNDT = I(["aaaaaaaa", "llllllll", "PPPPPPPP", "PvPPPvPP", "vPvPvPvP", "PPvPPPvP", "vvvvvvvv", "dddddddd"])
UNDER = I(["vdvvdvvv", "vvvvdvdv", "dvvvvvvv", "vvdvvdvv", "vvvvvvdv", "vdvvvvvv", "vvvdvvvd", "dddddddd"])
TENT = ["____PP__", "___PMMP_", "__PMMMP_", "__PMMP__", "_PMMMP__", "_PMMP___", "PMMMP___", "PMMP____"]
FLOAT = I(["aaaaaaaa", "llllllll", "PPPPPPPP", "PvPPPvPP", "_vPvPvP_", "__vPPv__", "___vv___", "________"])
EDGEL = I(["aaaaaaaa", "lllllll_", "PPPPPP__", "PvPPP___", "vPvP____", "PPv_____", "vv______", "d_______"])
EDGER = I(["aaaaaaaa", "_lllllll", "__PPPPPP", "___PPPvP", "____vPvP", "_____vPP", "______vv", "_______d"])
RING = ["____gggggggg____", "__gg________gg__", "_g__________y_g_", "g______________g", "g______________g",
        "_g____________g_", "__gg________gg__", "____gggggggg____"]


def floor(L, x0, x1):
    for x in range(x0, x1 + 1):
        L.put(x, FLOOR, tile_at(GROUNDT, 0, 0), C_SOLID)
        for y in range(FLOOR + 1, H):
            L.put(x, y, tile_at(UNDER, 0, 0))
    L.put(x0, FLOOR, tile_at(VOIDT, 0, 0))
    over(L, x0, FLOOR, EDGEL, 0, 0, C_SOLID)
    L.put(x1, FLOOR, tile_at(VOIDT, 0, 0))
    over(L, x1, FLOOR, EDGER, 0, 0, C_SOLID)


def floating(L, x0, x1, row):
    for x in range(x0, x1 + 1):
        over(L, x, row, FLOAT, 0, 0, C_ONEWAY)


def tentacle_bg(L, x, y0, y1):
    for y in range(y0, y1 + 1):
        over(L, x, y, I(TENT), 0, 0)


def portal_bg(L, x0, y0):
    """Portal dimensional de fondo (anillo dorado sobre remolino)."""
    im = ring_sprite(32, 15, 12, CM['M'], CM['g'])
    for y in range(32):
        for x in range(32):
            if im[y][x] == CM['M'] and ((x * x + y * 3) // 7) % 3 == 0:
                im[y][x] = CM['P']
    L.stamp(x0, y0, im)


def mask_art():
    """Mascara dimensional (40 x 40): media cara de payaso, media de pulpo."""
    w = h = 40
    im = [[-1] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            dx, dy = (x - 19.5) / 19, (y - 19.5) / 19
            if dx * dx + dy * dy <= 1:
                im[y][x] = CM['w'] if x < 20 else CM['M']
                if dx * dx + dy * dy > 0.82:
                    im[y][x] = CM['g']
    for (ex, col) in ((12, 'P'), (27, 'a')):
        for y in range(12, 20):
            for x in range(ex - 3, ex + 4):
                if (x - ex) ** 2 + (y - 16) ** 2 <= 10:
                    im[y][x] = CM[col]
        im[16][ex] = CM['k']
    for x in range(10, 30):
        im[28 + (1 if 14 < x < 26 else 0)][x] = CM['k']
        im[29 + (1 if 14 < x < 26 else 0)][x] = CM['r']
    for y in range(2, 10):
        im[y][19] = CM['y']
        im[y][20] = CM['g']
    return im


def build():
    L = Level(5, PAL, seed=55)
    for x in range(W):
        for y in range(H):
            t = VOIDT
            h = (x * 13 + y * 7) % 23
            if h == 0:
                t = STAR
            elif h in (5, 11):
                t = STAR2
            L.put(x, y, tile_at(t, 0, 0))
    # remolinos de fondo
    for x0 in range(6, W - 40, 22):
        L.stamp(x0, 3 + (x0 % 3), SWIRL)
    # ---------------- A: portal de entrada y suelo firme
    floor(L, 0, 60)
    portal_bg(L, 2, 7)
    for x in (14, 30, 46):
        tentacle_bg(L, x, 13, 17)
    floating(L, 20, 25, 14)
    floating(L, 36, 41, 13)
    # ---------------- B: plataformas que aparecen (entidades) entre islotes
    floor(L, 66, 70)
    floor(L, 82, 84)          # islote de descanso
    floor(L, 92, 96)
    floor(L, 107, 109)        # islote de descanso
    floor(L, 122, 128)
    # ---------------- C: el desfile (suelo continuo con anillos)
    floor(L, 128, W - 1)
    for x0 in range(132, 190, 14):
        L.stamp(x0, 9, I(RING))
    floating(L, 146, 151, 14)
    floating(L, 170, 175, 13)
    # mascara dimensional colgada en lo alto (minijefe)
    L.stamp(181, 6, mask_art())
    # ---------------- D: silencio y arena
    for x in range(ARENA, W):
        L.put(x, FLOOR, tile_at(GROUNDT, 0, 0), C_SOLID)
    poses = {p: kit.pix('octoking_%s_l' % p) for p in ('idle', 'windup', 'attack', 'rage')}
    L.boss = (243, 8, poses)
    L.boss_late = True
    L.backdrop = 8
    L.erase = (181, 185, 6, 10)
    L.blank = tile_at(VOIDT, 0, 0)
    L.checkpoints = [0, 64, 128, 190, ARENA - 4]
    enemies(L)
    return L


def enemies(L):
    F = feet(FLOOR)
    gen = lambda trig, n, side, y: L.spawn(trig, T_GEN, 0, y, (n << 4) | side)
    pod = lambda trig, y, item: L.spawn(trig, T_POD, EDGE_R, y, item)
    # plataforma que sube y baja: fase 0-3, velocidad 0 lenta / 1 media / 2 rapida, recorrido 0=32 1=16 2=8 px
    plat = lambda col, y, ph, sp=1, amp=0: L.place(col, T_PLAT, y, 0x80 | (amp << 4) | (sp << 2) | ph)
    # ---------------- A: octolings y ruedas
    L.spawn(4, T_OCTO, EDGE_R, 60)
    L.spawn(10, T_WHEEL, EDGE_R, F)
    L.spawn(16, T_OCTO, EDGE_R, 90)
    L.place(24, T_IMP, feet(14))
    L.spawn(22, T_WHEEL, EDGE_R, F)
    L.spawn(28, T_OCTO, EDGE_L, 70)
    L.spawn(34, T_WHEEL, EDGE_R, F)
    L.place(40, T_CLOWN, feet(13))
    L.spawn(40, T_OCTO, EDGE_R, 50)
    L.spawn(46, T_WHEEL, EDGE_L, F)
    gen(48, 3, 0, F)
    pod(30, 50, I_S)
    # ---------------- B: plataformas con portal (fases alternas: siempre hay una por la que pasar)
    plat(74, 120, 0, 0, 0)       # 120..152, lenta
    plat(79, 128, 2, 1, 1)       # 128..144, media
    plat(88, 112, 1, 1, 0)       # 112..144, media
    plat(100, 124, 1, 0, 0)      # 124..156, lenta
    plat(104, 116, 3, 2, 1)      # 116..132, rapida
    plat(113, 116, 0, 1, 0)      # 116..148, media
    plat(117, 128, 2, 0, 1)      # 128..144, lenta
    pod(80, 48, I_L)
    L.spawn(84, T_OCTO, EDGE_R, 60)
    L.spawn(102, T_OCTO, EDGE_R, 50)
    L.spawn(112, T_BAT, EDGE_R, 70)
    # ---------------- C: el desfile
    L.place(136, T_CLOWN, F)
    L.place(140, T_IMP, F)
    L.spawn(140, T_WHEEL, EDGE_R, F)
    L.place(149, T_CANNON, feet(14) - 11)
    L.spawn(146, T_BAT, EDGE_R, 56)
    L.place(156, T_CLOWN, F)
    gen(150, 3, 2, F)
    L.spawn(158, T_OCTO, EDGE_R, 60)
    L.place(173, T_CANNON, feet(13) - 11)
    L.spawn(166, T_WHEEL, EDGE_R, F)
    pod(160, 56, I_B)
    L.spawn(168, T_BAT, EDGE_L, 50)
    # mascara: centro en la columna 181 + 20 px, fila 6 + 20 px
    L.spawn(176, T_MINI, 181 * 8 + 20, 16 + 6 * 8 + 20, 0x43)
    L.spawn(184, T_OCTO, EDGE_R, 70)
    pod(188, 50, I_MEDAL)
