#!/usr/bin/env python3
"""make_assets.py - genera los recursos de CIRCUS TONY 2 (Master System) a partir del kit grafico.

Salida en build/gen/:
  pal.inc         paletas (sprites del kit, texto)
  font_game.bin   fuente + iconos del marcador (tiles 192-255)
  fontmap.inc     traduccion latin-1 -> tile
  sprites.bin     tiles de sprites fijos (a partir del tile de sprite 18)
  sprdefs.inc     definiciones de sprite: n, (dx, dy, tile) * n  relativas al ancla del kit
  heroes.inc      tabla de fotogramas de Tony y Zak (banco, direccion, definicion, boca del arma)
  heroes0..2.bin  fotogramas de los heroes, 9 tiles (288 bytes) cada uno, 56 por banco
  level1.bin      banco de la fase 1 (ver levelkit.py)
  defs.inc        constantes
"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from smsgfx import sms_color, encode_tile, tile_key, color_rgb
import kit
import levelkit
from art_font import G as FONT, FONT_ORDER
import stage1

OUT = os.path.join(os.path.dirname(__file__), '..', 'build', 'gen')
os.makedirs(OUT, exist_ok=True)
defs = []


def D(name, val):
    defs.append("%s EQU %d" % (name, val))


def pal(*cols):
    return [sms_color(*c) for c in cols]


def pal_db(name, p):
    return "%s:\n    db %s\n" % (name, ','.join('$%02X' % c for c in p))


PAL_SPR = list(kit.PAL_CRAM)
PAL_TEXT = pal((0, 0, 0), (0, 0, 1), (1, 0, 1), (1, 0, 2), (2, 0, 1), (2, 0, 0), (3, 0, 0), (3, 1, 0),
               (2, 1, 0), (3, 2, 0), (3, 3, 3), (3, 3, 0), (3, 3, 2), (2, 2, 1), (1, 1, 0), (0, 3, 3))
with open(os.path.join(OUT, 'pal.inc'), 'w') as f:
    f.write(pal_db('pal_spr', PAL_SPR))
    f.write(pal_db('pal_text', PAL_TEXT))

# =================================================================== FUENTE Y MARCADOR
FONT_BASE = 176
font_tiles, font_index = [], {}
for ch in FONT_ORDER:
    font_index[ch] = FONT_BASE + len(font_tiles)
    font_tiles.append([[10 if c == '#' else 1 for c in row] for row in FONT[ch]])
# iconos (colores de la paleta de fondo: 6 rojo, 15 cian, 11 amarillo, 10 blanco, 1 marino, 9 oro, 4 ciruela)
ICONS = {
    'HAT1': (["...rr...", "..rrrr..", "..rrrr..", "..yyyy..", ".rrrrrr.", "rrrrrrrr", "........", "........"], {'r': 6, 'y': 11}),
    'HAT2': (["...cc...", "..cccc..", "..cccc..", "..wwww..", ".cccccc.", "cccccccc", "........", "........"], {'c': 15, 'w': 10}),
    'X': (["........", "........", ".#...#..", "..#.#...", "...#....", "..#.#...", ".#...#..", "........"], {'#': 10}),
    'BAR_F': (["........", "rrrrrrrr", "yyyyyyyy", "rrrrrrrr", "rrrrrrrr", "cccccccc", "........", "........"], {'r': 6, 'y': 11, 'c': 5}),
    'BAR_H': (["........", "rrrr....", "yyyy....", "rrrr....", "rrrr....", "cccc....", "........", "........"], {'r': 6, 'y': 11, 'c': 5}),
    'BAR_E': (["........", "........", "........", "pppppppp", "........", "........", "........", "........"], {'p': 4}),
    'SKULL': ([".######.", "########", "#..##..#", "#..##..#", "########", ".##..##.", ".#.##.#.", "........"], {'#': 10}),
}
icon_index = {}
for name, (g, cm) in ICONS.items():
    icon_index[name] = FONT_BASE + len(font_tiles)
    font_tiles.append([[cm.get(c, 1) for c in row] for row in g])
# letras de colores para el marcador: 1P en rojo, 2P en cian, armas en amarillo
color_letters = {}
for tag, chars, col in [('R', '1P', 6), ('C', '2P', 15), ('Y', 'NRSLG', 11)]:
    for ch in chars:
        color_letters[tag + ch] = FONT_BASE + len(font_tiles)
        font_tiles.append([[col if c == '#' else 1 for c in row] for row in FONT[ch]])
assert FONT_BASE + len(font_tiles) <= 256, len(font_tiles)
with open(os.path.join(OUT, 'font_game.bin'), 'wb') as f:
    for t in font_tiles:
        f.write(encode_tile(t))
D('FONT_BASE', FONT_BASE)
D('FONT_COUNT', len(font_tiles))
for k, v in icon_index.items():
    D('T_' + k, v)
for k, v in color_letters.items():
    D('T_' + k, v)
fmap = [font_index[' ']] * 256
for ch, idx in font_index.items():
    if ord(ch) < 256:
        fmap[ord(ch)] = idx
for lc in 'abcdefghijklmnopqrstuvwxyz':
    fmap[ord(lc)] = font_index[lc.upper()]
for a, b in [('á', 'Á'), ('é', 'É'), ('í', 'Í'), ('ó', 'Ó'), ('ú', 'Ú'), ('ñ', 'Ñ'), ('ü', 'Ü')]:
    fmap[ord(a)] = font_index[b]
for code, name in {1: 'HAT1', 2: 'HAT2', 3: 'X', 4: 'SKULL'}.items():
    fmap[code] = icon_index[name]
with open(os.path.join(OUT, 'fontmap.inc'), 'w') as f:
    f.write("font_map:\n")
    for i in range(0, 256, 16):
        f.write("    db %s\n" % ','.join(str(x) for x in fmap[i:i + 16]))
print("fuente: %d tiles" % len(font_tiles))

# =================================================================== HEROES
COMBO10 = ['e_r', 'ne_r', 'n_r', 'n_l', 'nw_l', 'w_l', 'sw_l', 's_r', 's_l', 'se_r']
GROUND8 = ['e_r', 'ne_r', 'n_r', 'n_l', 'nw_l', 'w_l', 'sw_l', 'se_r']
HERO_FRAMES = ([('stand', c) for c in GROUND8] +
               [('run%d' % k, c) for k in (1, 2, 3) for c in GROUND8] +
               [('air_rise', c) for c in COMBO10] + [('air_fall', c) for c in COMBO10] +
               [('prone', 'r'), ('prone', 'l'), ('prone_fire', 'e_r'), ('prone_fire', 'w_l'),
                ('hurt', 'r'), ('hurt', 'l'), ('death', 'r'), ('death', 'l')] +
               [('hang', c) for c in COMBO10])
assert len(HERO_FRAMES) == 70
D('HF_STAND', 0)
D('HF_RUN', 8)
D('HF_RISE', 32)
D('HF_FALL', 42)
D('HF_PRONE', 52)
D('HF_PRONEFIRE', 54)
D('HF_HURT', 56)
D('HF_DEATH', 58)
D('HF_HANG', 60)
D('HF_N', 70)
HERO_BANK0 = 3


def prone_long(hero, st, c):
    """Cuerpo a tierra con el cañon tan largo como de pie: lienzo de 32 x 24 (8 tiles utiles)."""
    name = '%s_%s_%s' % (hero, st, 'r' if st == 'prone' else 'e_r')
    src = kit.pix(name)
    ax, ay = kit.meta(name)['anchor']
    im = [list(r) + [0] * 8 for r in src]
    for x in range(23, 31):
        im[16][x] = 1
        im[19][x] = 1
    for x in range(23, 29):
        im[17][x] = 15
    im[17][29] = 7
    im[17][30] = 1
    for x in range(23, 30):
        im[18][x] = 8
    im[18][30] = 1
    mz = [30, 17]
    if c.endswith('l'):
        im = [list(reversed(r)) for r in im]
        ax = 31 - ax
        mz = [1, 17]
    return im, ax, ay, mz
PER_BANK = 56
hero_bin = bytearray()
hero_inc = []
hero_defs = {}
nframe = 0
for hero in ('tony', 'lola'):
    hero_inc.append("%s_frames:" % hero)
    for (st, c) in HERO_FRAMES:
        name = '%s_%s_%s' % (hero, st, c)
        m = kit.meta(name)
        p = kit.pix(name)
        ax, ay = m['anchor']
        if st == 'hang':
            ax, ay = 12, 23     # colgado: ancla en los pies como el resto (las manos quedan 22 px arriba)
        assert m['width'] == 24 and m['height'] == 24, name
        mz = m.get('muzzle', [ax + (8 if c.endswith('r') else -8), 10])
        if st.startswith('prone'):
            p, ax, ay, mz = prone_long(hero, st, c)
        parts = []
        slots = []
        for tx, ty, t in kit.tiles_of(p):
            if not kit.empty(t):
                parts.append((tx - ax, ty - ay, len(slots)))
                slots.append(t)
        assert len(slots) <= 9, name
        for t in slots:
            hero_bin += encode_tile(t)
        hero_bin += bytes(32 * (9 - len(slots)))
        key = tuple(parts)
        if key not in hero_defs:
            hero_defs[key] = 'hd%d' % len(hero_defs)
        bank = HERO_BANK0 + nframe // PER_BANK
        addr = 0x8000 + (nframe % PER_BANK) * 288
        hero_inc.append("    db %d\n    dw $%04X,%s\n    db %d,%d,0" % (bank, addr, hero_defs[key],
                                                                         (mz[0] - ax) & 255, (mz[1] - ay) & 255))
        nframe += 1
for i in range(0, len(hero_bin), PER_BANK * 288):
    open(os.path.join(OUT, 'heroes%d.bin' % (i // (PER_BANK * 288))), 'wb').write(hero_bin[i:i + PER_BANK * 288])
NHERO_BANKS = (len(hero_bin) + PER_BANK * 288 - 1) // (PER_BANK * 288)
D('HERO_BANK0', HERO_BANK0)
D('HERO_BANKS', NHERO_BANKS)
with open(os.path.join(OUT, 'heroes.inc'), 'w') as f:
    f.write("; generado por make_assets.py - fotogramas: banco, direccion, definicion, boca dx, boca dy, 0\n")
    f.write('\n'.join(hero_inc) + '\n')
    for key, lab in hero_defs.items():
        f.write("%s: db %d%s\n" % (lab, len(key), ''.join(',%d,%d,%d' % (dx & 255, dy & 255, t) for dx, dy, t in key)))
print("heroes: %d fotogramas, %d definiciones, %d bancos" % (nframe, len(hero_defs), NHERO_BANKS))

# =================================================================== SPRITES
# Comun (banco fijo, siempre en VRAM a partir del tile 18): balas, explosiones, capsulas, globo, avisos.
# Juego del acto (banco SPRSET_BANK, se carga al empezar cada acto a partir de SPR_ACT_BASE): primero
# duende y cañon (mismo orden en todos los actos, asi sus definiciones valen para todos), luego lo propio.
HERO_SLOTS = 18
SPRSET_BANK = 15
SPRSET_BANK2 = 19


class SprSet:
    def __init__(self, base):
        self.base, self.tiles, self.index = base, [], {}

    def add(self, t):
        k = tile_key(t)
        if k not in self.index:
            self.index[k] = self.base + len(self.tiles)
            self.tiles.append(t)
        return self.index[k]


sprdefs = []
cur = None


def add_def(label, p, ax, ay):
    parts = []
    for tx, ty, t in kit.tiles_of(p):
        if not kit.empty(t):
            parts.append((tx - ax, ty - ay, cur.add(t)))
    sprdefs.append((label, parts))
    return parts


def add_kit(label, name, anchor=None):
    m = kit.meta(name)
    ax, ay = anchor if anchor else m['anchor']
    return add_def(label, kit.pix(name), ax, ay)


def P(rows):
    return [[int(c, 16) if c != '.' else 0 for c in r] for r in rows]


# ---------------- comun
common = cur = SprSet(HERO_SLOTS)
for tag, base in [('BUL', 'bullet'), ('SPR', 'spread_bullet'), ('LAS', 'laser')]:
    for d in ('e', 'ne', 'n', 'nw'):
        add_kit('S_%s_%s' % (tag, d.upper()), '%s_%s' % (base, d), (4, 4))
add_kit('S_GREN', 'grenade', (4, 4))
add_kit('S_EBUL', 'enemy_bullet', (4, 4))
add_kit('S_SPARK', 'spark', (4, 4))
add_kit('S_WARN', 'warning', (4, 7))
for i in (1, 2, 3):
    add_kit('S_EXPL%d' % i, 'explosion%d' % i, (8, 8))
for it in ('normal', 'rapid', 'spread', 'laser', 'grenade', 'shield', 'life', 'medal'):
    add_kit('S_ITEM_%s' % it.upper(), 'item_' + it)
add_kit('S_BALLOON1', 'balloon_1')
SPR_ACT_BASE = HERO_SLOTS + len(common.tiles)


def act_common():
    for d in ('e', 'w'):
        for k in (1, 2):
            add_kit('S_IMP_%s%d' % (d.upper(), k), 'imp_move%d_%s' % (k, d))
    for d in ('e', 'ne', 'n', 'nw', 'w'):
        add_kit('S_CANNON_%s' % d.upper(), 'cannon_floor_' + d)


# ---------------- acto 1
act1 = cur = SprSet(SPR_ACT_BASE)
act_common()
shared_defs = list(sprdefs[-9:])
for d in ('e', 'w'):
    for k in (1, 2):
        add_kit('S_LION_%s%d' % (d.upper(), k), 'lion_move%d_%s' % (k, d))
for c in COMBO10:
    add_kit('S_RIFLE_%s' % c.upper(), 'rifle_imp_walk1_' + c)
# aro de fuego (16x40) con la paleta de sprites (3 rojo, 4 naranja, 5 amarillo, 7 blanco, 1 marino)
HOOP = (["....11111111....", "..113344443311..", ".13445555554431.", "1345571111755431", "1345711..117543."] +
        [".134511..115431."] * 3 + ["1345311..1135431", ".13451....15431."] + [".13451....15431."] * 20 +
        [".13451....15431.", "1345311..1135431"] + [".134511..115431."] * 3 +
        ["1345711..117543.", "1345571111755431", ".13445555554431.", "..113344443311..", "....11111111...."])[:40]
add_def('S_HOOP', P(HOOP), 8, 39)

# ---------------- acto 2
act2 = cur = SprSet(SPR_ACT_BASE)
nd = len(sprdefs)
act_common()
for (l1, p1), (l2, p2) in zip(shared_defs, sprdefs[nd:nd + 9]):
    assert l1 == l2 and p1 == p2, "duende y cañon deben coincidir en todos los actos"
del sprdefs[nd:nd + 9]
for d in ('e', 'w'):
    for k in (1, 2):
        add_kit('S_CLOWN_%s%d' % (d.upper(), k), 'clown_move%d_%s' % (k, d))
        add_kit('S_BAT_%s%d' % (d.upper(), k), 'bat_fly%d_%s' % (k, d), (8, 8))
        add_kit('S_STILT_%s%d' % (d.upper(), k), 'stilt_move%d_%s' % (k, d))
add_kit('S_CLOWN_THROW_E', 'clown_1')
add_kit('S_CLOWN_THROW_W', 'clown_1_l')
add_kit('S_BOMB', 'bomb_1', (8, 8))
# humo de la locomotora (16x16, grises)
add_def('S_SMOKE', P(["................", ".....8888.......", "....8FFFF8......", "...8FF77FF8.888.", "..8FF7777F88FF8.",
                      "..8F77777FFF77F8", ".8FF7777FFF777F8", ".8FFF77FFFF77FF8", "8FFFFFFFFFFFFF8.", "8FF88FFFFF88F8..",
                      ".88..8FFFF8.88..", ".....888888.....", "................", "................",
                      "................", "................"]), 8, 8)
# poste de señales: brazo a la altura de la cabeza (ancla en el centro del brazo) y mastil hasta arriba
post = []
for i in range(64):
    post.append(".......1881.............")
for r in ["111111111111111111111111", "155115511551155115511551", "155115511551155115511551", "111111111111111111111111"]:
    post.append(r)
for i in range(4):
    post.append("........................")
add_def('S_POST', P(post), 12, 66)



def new_act():
    global cur
    cur = SprSet(SPR_ACT_BASE)
    nd = len(sprdefs)
    act_common()
    del sprdefs[nd:nd + 9]
    return cur


def clown_set(n):
    for d in ('e', 'w'):
        for k in (1, 2):
            add_kit('S_CLOWN%d_%s%d' % (n, d.upper(), k), 'clown_move%d_%s' % (k, d))
    add_kit('S_CLOWN%d_THROW_E' % n, 'clown_1')
    add_kit('S_CLOWN%d_THROW_W' % n, 'clown_1_l')
    add_kit('S_BOMB%d' % n, 'bomb_1', (8, 8))


def bat_set(n):
    for d in ('e', 'w'):
        for k in (1, 2):
            add_kit('S_BAT%d_%s%d' % (n, d.upper(), k), 'bat_fly%d_%s' % (k, d), (8, 8))


# plataformas (24x8, ancla en el centro de la superficie)
CAROUSEL = P(["555555555555555555555555", "533333333333333333333335", "534443344433444334443335",
              "533333333333333333333335", "555555555555555555555555", ".1111111111111111111111.",
              "..33.....5.....5.....33.", "...3.....5.....5.....3.."])
DIMPLAT = P(["cccccccccccccccccccccccccccccccc", "cbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbc",
             "cbdbbbdbbbdbbbdbbbdbbbdbbbdbbbbc", "cbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbc",
             "22222222222222222222222222222222", ".2dd2dd2dd2dd2dd2dd2dd2dd2dd2d2.",
             "..22..2...22..2...22..2...22.2..", "...2.......2.......2.......2...."])
PORTAL = P([".....dddddd.....", "...dd222222dd...", "..d22ddddd222d..", ".d22d22222dd22d.",
            ".d2d22dddd22d2d.", "d22d2d7777d2d22d", "d2d2d777777d2d2d", "d2d2d77cc77d2d2d",
            "d2d2d77cc77d2d2d", "d2d2d777777d2d2d", "d22d2d7777d2d22d", ".d2d22dddd22d2d.",
            ".d22dd22222d22d.", "..d222ddddd22d..", "...dd222222dd...", ".....dddddd....."])
STRING = P(["...7....", "...7....", "...7....", "...7....", "...8....", "...8....", "...7....", "...7...."])
ROPE = P(["4.....................4.", "3.....................3.", "4.....................4.", "3.....................3.",
          "4.....................4.", "3.....................3.", "4.....................4.", "3.....................3."])
BAR = P(["4.....................4.", "3.....................3.", "888888888888888888888888", "877777777777777777777778",
         "888888888888888888888888", "........................", "........................", "........................"])
CHAIN = P(["...88...", "..8..8..", "..8..8..", "...88...", "...88...", "..8..8..", "..8..8..", "...88..."])
SHADOW = P(["....11111111....", "..111111111111..", ".11111111111111.", "..111111111111.."])


def plat_defs(kind):
    add_def('S_PLAT%d' % kind, CAROUSEL if kind == 3 else DIMPLAT, 12 if kind == 3 else 16, 0)


# ---------------- acto 3: payasos, marionetas, fusileros, guantes y globos bomba de Grin
act3 = new_act()
clown_set(3)
for d in ('e', 'w'):
    for k in (1, 2):
        add_kit('S_PUPPET_%s%d' % (d.upper(), k), 'puppet_move%d_%s' % (k, d))
for c in ('e_r', 'ne_r', 'n_r', 'nw_l', 'w_l'):
    add_kit('S_RIFLE3_%s' % c.upper(), 'rifle_imp_walk1_' + c)
add_kit('S_GLOVE_W', 'boss_glove_w')
add_kit('S_GLOVE_E', 'boss_glove_e')
add_def('S_STRING', STRING, 3, 0)
plat_defs(3)

# ---------------- acto 4: zancudos, murcielagos, trapecios, cuchillas del Gran Verdugo
act4 = new_act()
for d in ('e', 'w'):
    for k in (1, 2):
        add_kit('S_STILT4_%s%d' % (d.upper(), k), 'stilt_move%d_%s' % (k, d))
bat_set(4)
# cuchilla pendular: media luna de acero (24x16), ancla en el centro del ojo de la cadena
add_def('S_BLADE_S', P(["..........88............", ".........8778...........", ".........8778...........",
                        "..........88............", "..........88............", "....8888888888888888....",
                        "..887777777777777777788.", ".87777FFFFFFFFFFFF77778.", "877FFFFFFFFFFFFFFFFFF778",
                        "87FFFFF888888888FFFFFF78", "7FFF888........888FFFF77", "7FF88.............88FF77",
                        "7F8.................8F7.", "78...................87.", "7.....................7.",
                        "........................"]), 11, 2)
add_kit('S_BLADE_SW', 'boss_blade_sw')
add_kit('S_BLADE_SE', 'boss_blade_se')
add_def('S_ROPE', ROPE, 12, 0)
add_def('S_BAR', BAR, 12, 2)
add_def('S_CHAIN', CHAIN, 4, 4)
add_def('S_SHADOW', SHADOW, 8, 2)

# ---------------- acto 5: octolings, ruedas de fuego, portales, desfile final y tentaculos
act5 = new_act()
for d in ('e', 'w'):
    for k in (1, 2):
        add_kit('S_OCTO_%s%d' % (d.upper(), k), 'octoling_fly%d_%s' % (k, d))
        add_kit('S_WHEEL_%s%d' % (d.upper(), k), 'firewheel_move%d_%s' % (k, d))
clown_set(5)
bat_set(5)
add_kit('S_TENT', 'boss_tentacle_n', (12, 0))
plat_defs(5)

ACTSETS = (act1, act2, act3, act4, act5)
for name, st in [('comun', common)] + [('acto %d' % (i + 1), a) for i, a in enumerate(ACTSETS)]:
    print("sprites %s: %d tiles (del %d al %d)" % (name, len(st.tiles), st.base, st.base + len(st.tiles) - 1))
for a in ACTSETS:
    assert a.base + len(a.tiles) <= 192
with open(os.path.join(OUT, 'sprites.bin'), 'wb') as f:
    for t in common.tiles:
        f.write(encode_tile(t))
sprset = bytearray()
sets = []
for st in ACTSETS:
    data = b''.join(encode_tile(t) for t in st.tiles)
    bank = SPRSET_BANK if len(sprset) + len(data) <= 16384 or len(sprset) > 16384 else None
    if len(sprset) + len(data) > 16384 and len(sprset) <= 16384:
        sprset += bytes(16384 - len(sprset))      # el resto, al banco siguiente
    bank = SPRSET_BANK if len(sprset) < 16384 else SPRSET_BANK2
    sets.append((0x8000 + len(sprset) % 16384, len(st.tiles), bank))
    sprset += data
assert len(sprset) <= 32768
open(os.path.join(OUT, 'sprsets.bin'), 'wb').write(sprset[:16384])
open(os.path.join(OUT, 'sprsets2.bin'), 'wb').write(sprset[16384:] or b'\0')
D('SPR_STATIC_FIRST', HERO_SLOTS)
D('SPR_STATIC_COUNT', len(common.tiles))
D('SPR_ACT_BASE', SPR_ACT_BASE)
D('SPRSET_BANK', SPRSET_BANK)
with open(os.path.join(OUT, 'sprdefs.inc'), 'w') as f:
    f.write("; generado por make_assets.py - definiciones: n, (dx, dy, tile)*n\n")
    for label, parts in sprdefs:
        f.write("%s: db %d%s\n" % (label, len(parts), ''.join(',%d,%d,%d' % (dx & 255, dy & 255, t) for dx, dy, t in parts)))
    dd = dict(sprdefs)
    row = lambda tag: ','.join(str(dd['S_%s_%s' % (tag, d)][0][2]) for d in ('E', 'NE', 'N', 'NW'))
    f.write("bul_tiles: db %s,%s,%s,%s\n" % (row('BUL'), row('BUL'), row('SPR'), row('LAS')))
    f.write("sprset_tbl:  ; direccion en el banco, numero de tiles, banco (por acto)\n")
    for addr, n, bank in sets:
        f.write("    dw $%04X\n    db %d,%d\n" % (addr, n, bank))

# =================================================================== NIVELES
import stage2, stage3, stage4, stage5
for n, mk in enumerate([stage1.build, stage2.build, stage3.build, stage4.build, stage5.build], 1):
    L = mk()
    L.export(os.path.join(OUT, 'level%d.bin' % n))
    if '--preview' in sys.argv:
        L.preview(os.path.join(OUT, 'pv_l%d.png' % n), PAL_SPR)
for name, val in [('LV_BLK_TILE', 0x8000), ('LV_BLK_CLS', 0x8100), ('LV_BLK_ATTR', 0x8200),
                  ('LV_COLADDR', 0x8400), ('LV_HDR', 0x8600), ('LV_SPAWNS', 0x8800), ('LV_MAP', 0x8A00),
                  ('LV_TILES', 0xA000)]:
    D(name, val)
D('LV_W', levelkit.W)
D('ARENA_COL', levelkit.ARENA)
for n in ['C_EMPTY', 'C_SOLID', 'C_ONEWAY'] + levelkit.TYPE_NAMES + ['I_N', 'I_R', 'I_S', 'I_L', 'I_G', 'I_B', 'I_1', 'I_MEDAL']:
    D(n, getattr(levelkit, n))

with open(os.path.join(OUT, 'outi.inc'), 'w') as f:
    f.write("; generado por make_assets.py: 127 OUTI desenrollados (16 ciclos por byte en vez de 21)\n")
    f.write("outi_blk:\n" + "    outi\n" * 127 + "outi_end:\n    ret\n")
with open(os.path.join(OUT, 'defs.inc'), 'w') as f:
    f.write("; generado por make_assets.py - no editar\n")
    f.write('\n'.join(defs) + '\n')
