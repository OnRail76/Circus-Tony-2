"""stage2.py - ACTO 02: EL TREN DE LOS CONDENADOS (scroll forzado a 0,65 px/tick).

Recorrido (256 columnas):
  A   0- 63  dentro de los vagones de pasajeros: payasos con bombas, capsula G
  B  64-127  sobre los techos: saltos entre vagones (huecos <= 32 px), murcielagos, postes con aviso
  C 128-191  vagones de carga y jaulas: cañones, duendes en zancos, capsula L
  D 192-223  tender y locomotora: MINIJEFE TORRETA (24), la camara se para al llegar al puente
  arena 224-255  LOCOMOTORA CARNIVORA, asomando de un tunel sobre el puente
Filas: carriles en la 21, ruedas en 19-20; suelo de los vagones en la 18, techos en la 10.
"""
from levelkit import *
from smsgfx import sms_color
import kit

RGB = [(0, 0, 0), (0, 0, 1), (0, 1, 2), (1, 1, 2), (2, 0, 1), (2, 0, 0), (3, 0, 0), (3, 1, 0),
       (2, 1, 0), (3, 2, 0), (3, 3, 3), (3, 3, 0), (2, 2, 2), (1, 1, 1), (1, 1, 0), (0, 3, 3)]
PAL = [sms_color(*c) for c in RGB]
CM = {'.': 0, 'k': 1, 'B': 2, 's': 3, 'm': 4, 'c': 5, 'r': 6, 'o': 7, 'b': 8, 'g': 9, 'w': 10,
      'y': 11, 'G': 12, 'd': 13, 'n': 14, 'C': 15, '_': -1}
ROOF, FLOOR, DECK = 10, 18, 15


def I(lines):
    return img(lines, CM)


def tile_at(image, px, py):
    h, w = len(image), len(image[0])
    return [[image[(py + y) % h][(px + x) % w] for x in range(8)] for y in range(8)]


def fill(L, x0, x1, y0, y1, image, k=None, ox=0):
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            L.put(x, y, tile_at(image, (x - ox) * 8, (y - y0) * 8), k)


# ------------------------------------------------------------------ motivos
SKY = I(["kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk"] * 8)
STARS = I(["kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk", "kkkkkkkkkkkkkkkkkkkkkwkkkkkkkkkk", "kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk",
           "kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk", "kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk", "kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk",
           "kkkkkykkkkkkkkkkkkkkkkkkkkkkkkkk", "kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk"])
HORIZON = I(["kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk", "kkkkkkkkkkkkkkkkkkksskkkkkkkkkkk", "kkkkkkkkkkkkkkkkksssssskkkkkkkkk",
             "kkkkkkksskkkkkksssssssssskkkkkkk", "kkkkksssssskksssssssssssssskkkkk", "kksssssssssssssssssssssssssssskk",
             "ssssssssssssssssssssssssssssssss", "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"])
MOON = I(["___wwww___", "_wwwwwwww_", "wwwwwwwGww", "wwwwwwGGww", "wwwwwwwwww", "wwGwwwwwww", "_wwwwwwww_", "___wwww___"])
# ruedas: banda de 32 px (dos ruedas y espacio) sobre bajos oscuros; fotogramas de giro
def wheel_band(phase):
    rows = []
    spokes = [(0, -1), (1, 0), (0, 1), (-1, 0)] if phase % 2 == 0 else [(1, -1), (1, 1), (-1, 1), (-1, -1)]
    grid = [['d'] * 32 for _ in range(16)]
    for cx in (8,):
        cy = 8
        for y in range(16):
            for x in range(32):
                dx, dy = x - cx, y - cy
                r2 = dx * dx + dy * dy
                if r2 <= 49:
                    grid[y][x] = 'k' if r2 >= 36 else ('c' if r2 >= 16 else 'n')
        for sx, sy in spokes:
            for t in (1, 2, 3, 4, 5):
                grid[cy + sy * t * 1 // 1 if abs(sy) else cy][cx + sx * t if abs(sx) else cx] = 'G' if t < 5 else 'G'
        grid[cy][cx] = 'y'
    for x in range(32):
        grid[0][x] = 'k'
    return I([''.join(r) for r in grid])
WHEELS = [wheel_band(p) for p in range(2)]
# carriles: traviesas y rail; 4 fotogramas desplazando 2 px (el suelo "corre" hacia la izquierda)
def rail(phase):
    rows = []
    for y in range(8):
        r = ''
        for x in range(8):
            xx = (x + phase * 2) % 8
            if y == 0:
                r += 'G'
            elif y == 1:
                r += 'd'
            elif y in (2, 3):
                r += 'n' if xx < 3 else 'd'
            elif y in (4, 5):
                r += 'n' if xx < 3 else ('s' if (xx + y) % 5 == 0 else 'd')
            else:
                r += 's' if (xx * 3 + y) % 7 == 0 else 'd'
        rows.append(r)
    return I(rows)
RAILS = [rail(p) for p in range(4)]
UNDER = I(["kkkkkkkk", "dddddddd", "dddndddd", "dddddddd", "ddddddnd", "dddddddd", "dndddddd", "dddddddd"])


def bogie_cells(L, x0, x1):
    """Bajos con ruedas (filas 19-20) y carril (21) bajo un vagon que ocupa las columnas x0..x1."""
    for x in range(x0, x1 + 1):
        ph = (x - x0) % 4
        for r in (19, 20):
            L.put(x, r, tile_at(WHEELS[0], ph * 8, (r - 19) * 8))


# ------------------------------------------------------------------ vagones
def passenger_interior(L, x0, x1, open_end=False):
    """Vagon de pasajeros visto por dentro: techo 8-9 (solido), ventanas, asientos, suelo 18."""
    for x in range(x0, x1 + 1):
        lx = x - x0
        L.put(x, 7, tile_at(I(["kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kkkkkkkk", "kmmmmmmm", "mccccccc"]), 0, 0))
        L.put(x, 8, tile_at(I(["cccccccc", "cmcmcmcm", "cccccccc", "mmmmmmmm", "gggggggg", "nnnnnnnn", "bbbbbbbb", "nnnnnnnn"]), 0, 0), C_SOLID)
        L.put(x, 9, tile_at(I(["nnnnnnnn", "bbbbbbbb", "bnbbbnbb", "bbbbbbbb", "nnnnnnnn", "dddddddd", "dddddddd", "dddddddd"]), 0, 0), C_SOLID)
        # paneles de madera con ventanas cada 6 columnas
        for y in range(10, 18):
            wall = tile_at(I(["bbbbbbbn", "bbbbbbbn", "bbnbbbbn", "bbbbbbbn", "bbbbbnbn", "bbbbbbbn", "bnbbbbbn", "bbbbbbbn"]), 0, 0)
            if y == 10:
                wall = tile_at(I(["dddddddd", "dddddddd", "gggggggg", "bbbbbbbb", "bbbbbbbn", "bbbbbbbn", "bbbbbbbn", "bbbbbbbn"]), 0, 0)
            if y == 17:
                wall = tile_at(I(["gggggggg", "nnnnnnnn", "nnnnnnnn", "nnnnnnnn", "nnnnnnnn", "nnnnnnnn", "nnnnnnnn", "nnnnnnnn"]), 0, 0)
            win = lx % 6 in (2, 3, 4) and 11 <= y <= 13
            if win:
                wx = lx % 6 - 2
                glass = []
                for yy in range(8):
                    r = ''
                    for xx in range(8):
                        gx, gy = wx * 8 + xx, (y - 11) * 8 + yy
                        if gx in (0, 23) or gy in (0, 23):
                            r += 'g'
                        elif gx in (1, 22) or gy in (1, 22):
                            r += 'n'
                        elif gx == 12:
                            r += 'n'
                        else:
                            r += 's' if (gx + gy) % 11 == 0 else ('B' if gy > 14 else 'k')
                    glass.append(r)
                wall = I(glass)
            L.put(x, y, wall)
        # lamparas
        if lx % 6 == 0:
            L.stamp(x, 10, I(["___kk___", "___kk___", "__kook__", "_koyyok_", "_koyyok_", "__kook__", "___kk___", "________"]))
        L.put(x, 18, tile_at(I(["gggggggg", "bbbbbbbb", "bnbbbbbn", "bbbbbbbb", "nnnnnnnn", "dddddddd", "dddddddd", "kkkkkkkk"]), 0, 0), C_SOLID)
    bogie_cells(L, x0, x1)
    # asientos (plataformas bajas) y portaequipajes
    for sx in range(x0 + 3, x1 - 2, 6):
        seat = I(["_kkkkkkkkkkkkkk_", "krrrrrrrrrrrrrrk", "krcccccccccccrrk", "kcccccccccccccck", "kkkkkkkkkkkkkkkk",
                  "_kn__________nk_", "_kn__________nk_", "_kn__________nk_", "_kn__________nk_", "_kn__________nk_",
                  "_kn__________nk_", "_kn__________nk_", "_kn__________nk_", "_kn__________nk_", "_kn__________nk_", "_kk__________kk_"])
        L.stamp(sx, 16, seat)
        L.set_cls(sx, sx + 1, 16, 16, C_ONEWAY)
    for rx in range(x0 + 6, x1 - 4, 12):
        rack = I(["kGGGGGGGGGGGGGGGGGGGGGGk", "_d__d__d__d__d__d__d__d_", "_d__d__d__d__d__d__d__d_",
                  "________________________", "________________________", "________________________",
                  "________________________", "________________________"])
        L.stamp(rx, 13, rack)
        L.set_cls(rx, rx + 2, 13, 13, C_ONEWAY)
    if open_end:
        for x in range(x1 - 5, x1 + 1):
            for y in (7, 8, 9):
                L.put(x, y, tile_at(SKY, x * 8, 0), C_EMPTY)
            for y in range(10, 18):
                L.put(x, y, tile_at(SKY, x * 8, 0))
        L.stamp(x1 - 5, 15, I(["kgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkgkg", "_g_____g_____g_____g_____g_____g_____g_____g_____"][:2] + ["_g_____g_____g_____g_____g_____g_____g_____g____"] * 6))


def car_exterior(L, x0, x1, roof=ROOF, kind='pass'):
    """Vagon visto por fuera: techo transitable en 'roof', laterales, bajos y ruedas."""
    for x in range(x0, x1 + 1):
        lx = x - x0
        edge = 'L' if x == x0 else ('R' if x == x1 else '')
        top = I(["_kkkkkkk", "kGGGGGGG", "kddddddd", "kccccccc", "kccccccc", "kccccccc", "kmmmmmmm", "kmmmmmmm"]) if edge == 'L' else \
              I(["kkkkkkk_", "GGGGGGGk", "dddddddk", "ccccccck", "ccccccck", "ccccccck", "mmmmmmmk", "mmmmmmmk"]) if edge == 'R' else \
              I(["kkkkkkkk", "GGGGGGGG", "dddddddd", "cccccccc", "cccccccc", "cccccccc", "mmmmmmmm", "mmmmmmmm"])
        if edge:
            top = overlay(tile_at(SKY, x * 8, 0), top)
        L.put(x, roof, top, C_SOLID)
        for y in range(roof + 1, 19):
            if kind == 'pass':
                body = I(["rrrrrrrc"] * 8)
                if y == roof + 1:
                    body = I(["gggggggg", "rrrrrrrc", "rrrrrrrc", "rrrrrrrc", "rrrrrrrc", "rrrrrrrc", "rrrrrrrc", "rrrrrrrc"])
                elif y in (roof + 2, roof + 3) and lx % 4 in (1, 2):
                    body = I(["kkkkkkkk", "koooooyk", "kooooook", "kooooook", "kooooook", "kooooook", "koooooook"[:8], "kkkkkkkk"])
                elif y == 18:
                    body = I(["gggggggg", "cccccccc", "kkkkkkkk", "dddddddd", "dddddddd", "dddddddd", "dddddddd", "kkkkkkkk"])
            else:   # carga: tablones
                body = I(["bbbbbbbk", "bnbbbbbk", "bbbbbbbk", "nnnnnnnk", "bbbbbbbk", "bbbbnbbk", "bbbbbbbk", "nnnnnnnk"])
                if y == 18:
                    body = I(["gggggggg", "nnnnnnnn", "kkkkkkkk", "dddddddd", "dddddddd", "dddddddd", "dddddddd", "kkkkkkkk"])
            if edge:
                e = [list(r) for r in body]
                for r in e:
                    if edge == 'L':
                        r[0] = CM['k']
                    else:
                        r[7] = CM['k']
                body = e
            L.put(x, y, body)
    bogie_cells(L, x0, x1)


def flatcar(L, x0, x1):
    """Plataforma de carga: cubierta en la fila DECK, bastidor hasta la 18."""
    for x in range(x0, x1 + 1):
        L.put(x, DECK, I(["kkkkkkkk", "gggggggg", "bbbbbbbb", "bnbbbbnb", "nnnnnnnn", "kkkkkkkk", "_d____d_", "_d____d_"][:6] + ["dddddddd", "dddddddd"]), C_SOLID)
        for y in range(DECK + 1, 19):
            L.put(x, y, I(["dddddddd", "dGdddGdd", "dddddddd", "dddddddd", "dddGdddd", "dddddddd", "kkkkkkkk", "dddddddd"]))
    bogie_cells(L, x0, x1)


def crate(L, x0, row):
    L.stamp(x0, row, I(["kkkkkkkkkkkkkkkk", "kbbbbbbbbbbbbbbk", "kbnnnnnnnnnnnnbk", "kbnbbbbbbbbbbnbk", "kbnbnbbbbbbnbnbk", "kbnbbnbbbbnbbnbk",
                        "kbnbbbnbbnbbbnbk", "kbnbbbbnnbbbbnbk", "kbnbbbbnnbbbbnbk", "kbnbbbnbbnbbbnbk", "kbnbbnbbbbnbbnbk", "kbnbnbbbbbbnbnbk",
                        "kbnbbbbbbbbbbnbk", "kbnnnnnnnnnnnnbk", "kbbbbbbbbbbbbbbk", "kkkkkkkkkkkkkkkk"]), C_SOLID)


def cage_car(L, x0, x1):
    """Jaula de animales: techo-plataforma en la fila 11, barrotes con ojos en la oscuridad."""
    car_exterior(L, x0, x1, roof=11, kind='cargo')
    for x in range(x0 + 1, x1):
        for y in range(12, 18):
            t = []
            for yy in range(8):
                r = ''
                for xx in range(8):
                    if xx in (2, 6):
                        r += 'G' if xx == 2 else 'd'
                    else:
                        r += 'k'
                t.append(r)
            if y == 14 and (x - x0) % 3 == 1:
                t[3] = 'kykkyykk'[:8]
            L.put(x, y, I(t))


def locomotive(L, x0):
    """Locomotora propia (mirando a la derecha): cabina x0..x0+4 (techo fila 8), caldera hasta x0+15 (techo
    fila 11), chimenea en x0+11..x0+12 (filas 7-10)."""
    body = I(["kkkkkkkk", "dddddddd", "dGdddddd", "dddddddd", "dddddddd", "ddddddGd", "dddddddd", "dddddddd"])
    for x in range(x0, x0 + 5):
        L.put(x, 8, I(["kkkkkkkk", "rrrrrrrr", "cccccccc", "kkkkkkkk", "dddddddd", "dddddddd", "dddddddd", "dddddddd"]), C_SOLID)
        for y in range(9, 19):
            t = body
            if y in (10, 11) and x in (x0 + 1, x0 + 2):
                t = I(["kkkkkkkk", "koooooyk", "kooooook", "kooooook", "kooooook", "kooooook", "kooooook", "kkkkkkkk"])
            L.put(x, y, t)
    for x in range(x0 + 5, x0 + 16):
        L.put(x, 11, I(["kkkkkkkk", "ssssssss", "GGGGGGGG", "ssssssss", "dddddddd", "dddddddd", "dddddddd", "dddddddd"]), C_SOLID)
        for y in range(12, 19):
            t = body
            if y == 13:
                t = I(["gggggggg", "rrrrrrrr", "rrrrrrrr", "gggggggg", "dddddddd", "dddddddd", "dddddddd", "dddddddd"])
            L.put(x, y, t)
    for x in (x0 + 11, x0 + 12):
        for y in range(7, 11):
            L.put(x, y, I(["kkkkkkkk", "kddddddk", "kdGddddk", "kddddddk", "kddddddk", "kddddddk", "kddddddk", "kddddddk"]) if y > 7 else
                  I(["kkkkkkkk", "kGGGGGGk", "kddddddk", "kkkkkkkk", "kddddddk", "kddddddk", "kddddddk", "kddddddk"]), C_SOLID)
    # faro
    L.stamp(x0 + 15, 12, I(["_kkkk___", "kyyyyk__", "kywwyk__", "kyyyyk__", "_kkkk___", "________", "________", "________"]))
    bogie_cells(L, x0, x0 + 15)


def tender(L, x0, x1):
    for x in range(x0, x1 + 1):
        L.put(x, 12, I(["__k__k__", "_kdkkdk_", "kdddddddk"[:8], "dddddddd", "kkkkkkkk", "dddddddd", "dddddddd", "dddddddd"]) if False else
              overlay(tile_at(SKY, x * 8, 0), I(["__kk_k__", "_kddkdk_", "kddddddk", "dddddddd", "kkkkkkkk", "nnnnnnnn", "dddddddd", "dddddddd"])), C_SOLID)
        for y in range(13, 19):
            L.put(x, y, I(["dddddddd", "dGdddddd", "dddddddd", "gggggggg", "dddddddd", "dddddddG", "dddddddd", "dddddddd"]) if y != 18 else
                  I(["gggggggg", "nnnnnnnn", "kkkkkkkk", "dddddddd", "dddddddd", "dddddddd", "dddddddd", "kkkkkkkk"]))
    bogie_cells(L, x0, x1)


def truss(L, x0, x1, y0, y1):
    """Celosia del puente al fondo."""
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            t = []
            for yy in range(8):
                r = ''
                for xx in range(8):
                    gx, gy = (x * 8 + xx) % 32, (y * 8 + yy) % 32
                    if gy in (0, 1) and y == y0:
                        r += 's'
                    elif gx == gy or gx == 31 - gy or gx in (0, 1):
                        r += 's'
                    else:
                        r += L.bg[x][y][yy][xx] and ['k', 'k', 'B', 's', 'm', 'c', 'r', 'o', 'b', 'g', 'w', 'y', 'G', 'd', 'n', 'C'][L.bg[x][y][yy][xx]] or 'k'
                t.append(r)
            L.put(x, y, I(t))


# ------------------------------------------------------------------ construccion
def build():
    L = Level(2, PAL, seed=22)
    L.autoscroll = 166                  # 0,65 px por tick
    for x in range(W):
        for y in range(H):
            if y < 6:
                t = tile_at(STARS, x * 8, y * 8 % 8 + (y % 2) * 0)
                t = tile_at(STARS if (x + y) % 3 else SKY, x * 8 + y * 13, 0)
            elif y < 8:
                t = tile_at(HORIZON, x * 8, (y - 6) * 8 if y == 7 else 0) if y == 7 else tile_at(SKY, 0, 0)
            elif y < 19:
                t = tile_at(SKY, 0, 0) if y < 18 else tile_at(I(["BBBBBBBB"] * 8), 0, 0)
            elif y < 21:
                t = tile_at(I(["BBBBBBBB", "BBBBBBBB", "BsBBBBBB", "BBBBBsBB", "ssssssss", "dddddddd", "dddddddd", "dddddddd"]) if y == 20 else I(["BBBBBBBB"] * 8), 0, 0)
            else:
                t = RAILS[0]
            L.put(x, y, t)
    # luna
    L.stamp(12, 1, MOON)
    # ---------------- A: vagones de pasajeros (interior)
    passenger_interior(L, 0, 30)
    passenger_interior(L, 31, 62, open_end=True)
    crate(L, 58, 16)
    crate(L, 60, 14)
    crate(L, 62, 12)
    # ---------------- B: techos (huecos de 3-4 columnas)
    car_exterior(L, 64, 79)
    car_exterior(L, 83, 97)
    car_exterior(L, 102, 115)
    car_exterior(L, 119, 129)
    # ---------------- C: carga y jaulas
    flatcar(L, 133, 143)
    crate(L, 136, 13)
    crate(L, 141, 13)
    cage_car(L, 146, 155)
    flatcar(L, 159, 172)
    crate(L, 163, 13)
    crate(L, 165, 11)
    crate(L, 170, 13)
    car_exterior(L, 176, 191, kind='cargo')
    # ---------------- D: tender y locomotora; el puente empieza
    tender(L, 194, 204)
    locomotive(L, 205)
    truss(L, 200, W - 1, 2, 9)
    # ---------------- arena: plataforma delantera, tunel y LOCOMOTORA CARNIVORA sobre el puente
    for x in range(221, 243):
        L.put(x, 18, I(["kkkkkkkk", "gggggggg", "bbbbbbbb", "bnbbbbnb", "nnnnnnnn", "kkkkkkkk", "dddddddd", "dddddddd"]), C_SOLID)
    bogie_cells(L, 221, 242)
    # boca del tunel (arco de piedra) con el interior negro
    for x in range(241, W):
        for y in range(9, 18):
            if x >= 243 and y >= 11:
                L.put(x, y, solid(0))
            else:
                L.put(x, y, I(["ssssssss", "sdssssds", "ssssssss", "dddddddd", "ssssdsss", "ssssssss", "sssdssss", "dddddddd"]))
    for x in range(243, W):
        for y in range(18, 22):
            L.put(x, y, I(["ssssssss", "GGGGGGGG", "ssssssss", "dsdsdsds", "ssssssss", "sdsdsdsd", "ssssssss", "kkkkkkkk"]))
    poses = {p: kit.pix('locomotora_%s_l' % p) for p in ('idle', 'windup', 'attack', 'rage')}
    L.boss = (243, 12, poses)
    L.boss_late = True
    # los carriles y las ruedas giran
    rail_col = 2
    L.anims.append((rail_col, 21, RAILS, 2))
    for ph in range(2):
        pass
    for xx in range(4):
        for r in (19, 20):
            frames = [tile_at(WHEELS[f], xx * 8, (r - 19) * 8) for f in range(2)]
            L.anims.append((0, r, frames, 6))
    L.checkpoints = [0, 64, 128, 190, ARENA - 4]
    L.extra = sweep_tiles
    enemies(L)
    return L


FIRE_OV = I(["________", "__o___o_", "_oyo_oyo", "oyywoyyw", "yywwyyww", "oyyyoyyy", "_ooo_ooo", "________"])
EDGE_OV = I(["________", "______o_", "_____oyo", "____oyyw", "___oyyww", "____oyyy", "_____ooo", "________"])


def sweep_tiles(L, addtile):
    """Barrido bajo de la locomotora: fuego sobre la fila 17 de la arena (+352) y su frente (+384)."""
    a, b = [], []
    for c in range(32):
        base = L.bg[ARENA + min(c, 16)][17]
        a.append(addtile(overlay(base, FIRE_OV)))
        b.append(addtile(overlay(base, EDGE_OV)))
    return {352: a, 384: b}


def feet(row):
    return 16 + row * 8 - 1


def enemies(L):
    F, R, D = feet(FLOOR), feet(ROOF), feet(DECK)
    gen = lambda trig, n, side, y: L.spawn(trig, T_GEN, 0, y, (n << 4) | side)
    pod = lambda trig, y, item: L.spawn(trig, T_POD, EDGE_R, y, item)
    # ---------------- A: payasos con bombas dentro de los vagones
    L.place(30, T_CLOWN, F)
    gen(6, 2, 0, F)
    L.place(44, T_CLOWN, F)
    L.place(52, T_CLOWN, feet(13))
    pod(20, 104, I_G)
    gen(30, 3, 2, F)
    # ---------------- B: techos, murcielagos y postes
    L.spawn(60, T_BAT, EDGE_R, 50)
    L.spawn(66, T_BAT, EDGE_R, 70)
    L.spawn(72, T_POST, EDGE_R, R - 15)
    L.spawn(80, T_BAT, EDGE_R, 40)
    L.spawn(84, T_BAT, EDGE_L, 60)
    L.place(110, T_CLOWN, R)
    L.spawn(92, T_POST, EDGE_R, R - 15)
    pod(88, 48, I_S)
    L.spawn(100, T_BAT, EDGE_R, 56)
    L.spawn(104, T_BAT, EDGE_R, 36)
    L.place(126, T_CLOWN, R)
    # ---------------- C: carga
    L.place(140, T_CANNON, feet(13) - 11)
    L.place(150, T_STILT, feet(11))
    L.place(160, T_STILT, D)
    L.spawn(140, T_BAT, EDGE_R, 50)
    pod(140, 56, I_L)
    L.place(165, T_CANNON, feet(11) - 11)
    L.place(172, T_STILT, D)
    L.place(182, T_STILT, R)
    L.spawn(160, T_BAT, EDGE_L, 44)
    L.place(188, T_CLOWN, R)
    pod(170, 60, I_B)
    # ---------------- D: torreta sobre el tender
    L.spawn(188, T_MINI, 198 * 8, feet(12) - 11, 0x81)    # 1 cañon de 24 de vida
    L.spawn(190, T_BAT, EDGE_R, 40)
    pod(200, 50, I_MEDAL)
