"""kit.py - acceso al paquete grafico de CIRCUS TONY 2 (manifest.json + atlas PNG indexados).

Los PNG del kit usan la paleta comun de sprites (indice 0 = transparente), asi que los indices
de pixel se copian tal cual a la paleta de sprites de la Master System.
"""
import json, os
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'kit', 'assets')
M = json.load(open(os.path.join(ROOT, 'manifest.json')))
ASSETS = M['assets']
PAL_CRAM = M['palette_cram']
_ims = {}


def pix(name):
    """Matriz h x w de indices de paleta del recurso del kit."""
    v = ASSETS[name]
    a = v['atlas']
    if a not in _ims:
        _ims[a] = Image.open(os.path.join(ROOT, a))
    im = _ims[a]
    x0, y0, w, h = v['rect']
    return [[im.getpixel((x0 + x, y0 + y)) for x in range(w)] for y in range(h)]


def meta(name):
    return ASSETS[name]


def tiles_of(p):
    """Corta una matriz en tiles 8x8 (orden por filas). Devuelve lista de (tx, ty, tile)."""
    h, w = len(p), len(p[0])
    out = []
    for ty in range(0, h, 8):
        for tx in range(0, w, 8):
            t = [[p[ty + y][tx + x] if ty + y < h and tx + x < w else 0 for x in range(8)] for y in range(8)]
            out.append((tx, ty, t))
    return out


def empty(t):
    return all(c == 0 for r in t for c in r)
