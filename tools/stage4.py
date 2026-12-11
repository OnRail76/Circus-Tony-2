"""stage4.py - ACTO 04: EL CIRCO DE LAS ALTURAS (camara que sigue al jugador).

Recorrido (256 columnas). El GDD pide un tramo de scroll vertical en B; esta version lo resuelve en
horizontal: el ascenso se hace por tramos escalonados y los trapecios cruzan el vacio.
  A   0- 63  subida por plataformas escalonadas (andamios y gradas) con duendes zancudos
  B  64-127  trapecios sobre la red: barras moviles (agarrar con 2, soltar con 2), capsula R
  C 128-191  pasarelas sobre el abismo: cañones y murcielagos, capsula B
  D 192-223  la cupula: MINIJEFE DOS CUCHILLAS (30 entre las dos), la camara se para
  arena 224-255  EL GRAN VERDUGO sobre la plataforma superior de la cupula
"""
from stagekit import *
from smsgfx import sms_color
import kit

RGB = [(0, 0, 0), (0, 0, 1), (1, 1, 2), (2, 2, 2), (2, 0, 1), (2, 0, 0), (3, 0, 0), (2, 2, 3),
       (0, 0, 2), (3, 2, 0), (3, 3, 3), (3, 3, 0), (1, 1, 1), (3, 3, 2), (1, 0, 2), (0, 3, 3)]
PAL = [sms_color(*c) for c in RGB]
CM = {'.': 0, 'k': 1, 's': 2, 'S': 3, 'p': 4, 'c': 5, 'r': 6, 'L': 7, 'B': 8, 'g': 9, 'w': 10,
      'y': 11, 'd': 12, 'l': 13, 'v': 14, 'C': 15, '_': -1}
FLOOR = 18


def I(lines):
    return img(lines, CM)


NIGHT = I(["BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB"])
NIGHT2 = I(["BBBBBBBB", "BBBBBBBB", "BBBBBLBB", "BBBBBBBB", "BBBBBBBB", "BBBBBBBB", "BLBBBBBB", "BBBBBBBB"])
DEEP = I(["kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk"])
# lona de la cupula: franjas lavanda y azul en lo alto
DOME = I(["LLLLvvvvLLLLvvvv", "LLLLvvvvLLLLvvvv", "LLLLvvvvLLLLvvvv", "LLLLvvvvLLLLvvvv", "LLLLvvvvLLLLvvvv",
          "LLLLvvvvLLLLvvvv", "LLLLvvvvLLLLvvvv", "LLLLvvvvLLLLvvvv"])
DOME_EDGE = I(["LLLLvvvvLLLLvvvv", "LLLLvvvvLLLLvvvv", "LLLLvvvvLLLLvvvv", "yyyyyyyyyyyyyyyy", "gggggggggggggggg",
               "_L___v___L___v__", "_L___v___L___v__", "______________v_"])
# cerchas de acero (fondo)
TRUSS = I(["SSSSSSSSSSSSSSSS", "sB_____ss_____Bs", "s_s___s__s___s_s", "s__s_s____s_s__s", "s___s______s___s",
           "s__s_s____s_s__s", "s_s___s__s___s_s", "sB_____ss_____Bs"])
ROPEV = I(["___gy___", "___yg___", "___gy___", "___yg___", "___gy___", "___yg___", "___gy___", "___yg___"])
# plataformas de acero (solidas por arriba: una via)
GIRDER = I(["wwwwwwww", "SSSSSSSS", "ssBssBss", "sBsBsBsB", "BsssBsss", "ssssssss", "dddddddd", "________"])
GIRDER_S = I(["wwwwwwww", "SSSSSSSS", "ssBssBss", "sBsBsBsB", "BsssBsss", "ssssssss", "dddddddd", "kkkkkkkk"])
STRUT = I(["___ss___", "___sS___", "___ss___", "___Ss___", "___ss___", "___sS___", "___ss___", "___Ss___"])
# suelo de la pista (abajo del todo, solo en A) y red de seguridad
SAWDUST = I(["gggggggg", "yyyyyyyy", "gggpgggg", "pggggpgg", "gggggggg", "ggpggggg", "gggggpgg", "pppppppp"])
NET = I(["L_L_L_L_", "_L_L_L_L", "L_L_L_L_", "________", "________", "________", "________", "________"])
LAMP = ["___SS___", "__SSSS__", "_SSSSSS_", "SlllllllS"[:8], "_llllll_", "__llll__", "___ll___", "________"]
SPOT = I(["________llll________"[:16], "______llllll____", "_____llllllll___", "____llllllllll__", "___llllllllllll_",
          "__llllllllllllll", "_lllllllllllllll", "llllllllllllllll"])


def girder(L, x0, x1, row, support=True):
    for x in range(x0, x1 + 1):
        over(L, x, row, GIRDER, 0, 0, C_ONEWAY)
    if support:
        for x in (x0, x1):
            for y in range(row + 1, FLOOR):
                over(L, x, y, STRUT)


def build():
    L = Level(4, PAL, seed=44)
    for x in range(W):
        for y in range(H):
            if y < 2:
                L.put(x, y, tile_at(DOME, x * 8, y * 8))
            elif y == 2:
                L.put(x, y, tile_at(NIGHT, 0, 0))
                over(L, x, y, DOME_EDGE, x * 8, 0)
            elif y < 12:
                L.put(x, y, tile_at(NIGHT2 if (x * 5 + y * 3) % 11 == 0 else NIGHT, 0, 0))
            else:
                L.put(x, y, tile_at(DEEP if y > 15 else NIGHT, 0, 0))
    # cerchas de fondo cada 16 columnas
    for x0 in range(0, W, 16):
        for x in range(x0, x0 + 2):
            for y in range(3, 12):
                over(L, x, y, TRUSS, (x - x0) * 8, (y - 3) * 8)
    # cuerdas verticales decorativas
    for x in range(5, W, 13):
        for y in range(3, 16):
            over(L, x, y, ROPEV)
    # ---------------- A: la pista (suelo) y subida escalonada
    for x in range(0, 30):
        L.put(x, FLOOR, tile_at(SAWDUST, 0, 0), C_SOLID)
        for y in range(FLOOR + 1, H):
            L.put(x, y, tile_at(I(["pppppppp", "pkpppppp", "pppppkpp", "pppppppp", "ppkppppp", "pppppppp", "pppppppk", "pppppppp"]), 0, 0))
    girder(L, 10, 15, 15)
    girder(L, 18, 23, 13)
    girder(L, 26, 33, 11)
    girder(L, 36, 41, 13)
    girder(L, 44, 50, 11)
    girder(L, 53, 58, 9)
    girder(L, 60, 67, 11)
    # red de seguridad bajo el tramo de los trapecios: rebota (se pinta en la fila 20)
    # ---------------- B: trapecios entre plataformas
    girder(L, 80, 84, 11)
    girder(L, 98, 102, 10)
    girder(L, 116, 120, 11)
    girder(L, 124, 131, 12)
    # ---------------- C: pasarelas sobre el abismo
    girder(L, 136, 145, 13)
    girder(L, 149, 156, 11)
    girder(L, 160, 170, 13)
    girder(L, 174, 180, 11)
    girder(L, 183, 191, 13)
    # ---------------- D: la cupula (piso firme de acero)
    for x in range(192, W):
        L.put(x, FLOOR, tile_at(GIRDER_S, 0, 0), C_SOLID)
        for y in range(FLOOR + 1, H):
            L.put(x, y, tile_at(DEEP, 0, 0))
            over(L, x, y, TRUSS, (x % 2) * 8, (y - FLOOR - 1) * 8)
    girder(L, 194, 199, 14, support=False)
    girder(L, 216, 221, 14, support=False)
    for x in range(192, W):
        for y in range(3, 5):
            L.put(x, y, tile_at(DOME, x * 8, y * 8))
        over(L, x, 5, DOME_EDGE, x * 8, 0)
    # focos colgados
    for fx in (200, 212, 232):
        L.stamp(fx, 6, I(LAMP))
    # ---------------- arena
    poses = {p: kit.pix('verdugo_%s_l' % p) for p in ('idle', 'windup', 'attack', 'rage')}
    L.boss = (247, 10, poses)
    L.boss_late = True
    L.backdrop = 8
    L.checkpoints = [0, 64, 132, 190, ARENA - 4]
    L.extra = sweep_tiles
    enemies(L)
    return L


WING_OV = I(["________", "_LL__LL_", "LvvLLvvL", "vvLvvLvv", "LvvLLvvL", "_LL__LL_", "________", "________"])
WTIP_OV = I(["________", "_____LL_", "____LvvL", "___vvLvv", "____LvvL", "_____LL_", "________", "________"])


def sweep_tiles(L, addtile):
    """Barrido de las alas del Verdugo sobre la fila 17 de la arena (+352) y su punta (+384)."""
    a, b = [], []
    for c in range(32):
        base = L.bg[ARENA + min(c, 16)][17]
        a.append(addtile(overlay(base, WING_OV)))
        b.append(addtile(overlay(base, WTIP_OV)))
    return {352: a, 384: b}


def enemies(L):
    F = feet(FLOOR)
    gen = lambda trig, n, side, y: L.spawn(trig, T_GEN, 0, y, (n << 4) | side)
    pod = lambda trig, y, item: L.spawn(trig, T_POD, EDGE_R, y, item)
    trap = lambda col, y: L.place(col, T_TRAP, y)
    # ---------------- A
    L.place(14, T_STILT, F)
    L.place(22, T_STILT, feet(13))
    L.place(30, T_IMP, feet(11))
    L.place(40, T_STILT, feet(13))
    L.place(48, T_IMP, feet(11))
    L.place(56, T_STILT, feet(9))
    L.place(64, T_IMP, feet(11))
    L.spawn(40, T_BAT, EDGE_R, 60)
    # ---------------- B: trapecios (barra a la altura y)
    trap(72, 88)
    trap(91, 80)
    trap(109, 88)
    pod(76, 48, I_R)
    L.spawn(86, T_BAT, EDGE_R, 50)
    L.spawn(100, T_BAT, EDGE_R, 70)
    L.place(102, T_IMP, feet(10))
    L.place(128, T_STILT, feet(12))
    # ---------------- C: pasarelas
    L.place(142, T_CANNON, feet(13) - 11)
    L.spawn(136, T_BAT, EDGE_R, 56)
    L.place(154, T_STILT, feet(11))
    L.place(166, T_CANNON, feet(13) - 11)
    pod(150, 50, I_B)
    L.spawn(156, T_BAT, EDGE_L, 48)
    L.spawn(166, T_BAT, EDGE_R, 64)
    L.place(178, T_IMP, feet(11))
    L.place(188, T_STILT, feet(13))
    L.spawn(176, T_BAT, EDGE_R, 40)
    # ---------------- D: minijefe de las dos cuchillas (pivotes a 64 px por debajo de la cupula)
    L.spawn(188, T_MINI, 207 * 8, 48, 0x42)
    pod(196, 50, I_MEDAL)
