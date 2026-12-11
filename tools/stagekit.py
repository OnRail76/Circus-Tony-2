"""stagekit.py - utilidades comunes para dibujar los actos 3-5 (motivos repetibles por tiles)."""
from levelkit import *


def tile_at(image, px, py):
    h, w = len(image), len(image[0])
    return [[image[(py + y) % h][(px + x) % w] for x in range(8)] for y in range(8)]


def fill(L, x0, x1, y0, y1, image, k=None, ox=0, oy=None):
    oy = y0 if oy is None else oy
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            L.put(x, y, tile_at(image, (x - ox) * 8, (y - oy) * 8), k)


def feet(row):
    return 16 + row * 8 - 1


def over(L, x, y, image, px=0, py=0, k=None):
    """Superpone un motivo con transparencia (-1) sobre el tile ya pintado."""
    L.put(x, y, overlay(L.bg[x][y], tile_at(image, px, py)), k if k is not None else L.cls[x][y])


def stamp_over(L, x0, y0, image, k=None):
    h, w = len(image), len(image[0])
    for ty in range(0, h, 8):
        for tx in range(0, w, 8):
            sub = [[image[ty + y][tx + x] if ty + y < h and tx + x < w else -1 for x in range(8)] for y in range(8)]
            if all(c < 0 for r in sub for c in r):
                continue
            x, y = x0 + tx // 8, y0 + ty // 8
            if 0 <= x < W and 0 <= y < H:
                L.put(x, y, overlay(L.bg[x][y], sub), k if k is not None else L.cls[x][y])


def ring_sprite(n, r_out, r_in, col, ring_col, bg=-1):
    """Imagen n x n con un anillo (para portales, focos, bombillas)."""
    c = (n - 1) / 2
    out = []
    for y in range(n):
        row = []
        for x in range(n):
            d = ((x - c) ** 2 + (y - c) ** 2) ** 0.5
            row.append(ring_col if r_in <= d <= r_out else (col if d < r_in else bg))
        out.append(row)
    return out
