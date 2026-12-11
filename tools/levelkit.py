"""levelkit.py - primitivas para construir los niveles de CIRCUS TONY 2.

Un nivel es un mapa de 256 columnas x 22 filas de tiles 8x8 (filas 2..23 de pantalla; las filas 0-1
son el marcador). Cada celda guarda: dibujo del tile, atributo (paleta de sprites para los jefes) y
clase de colision. El exportador deduplica tiles y celdas ("bloques") y escribe un banco de 16 KB:

  $8000 blk_tile[256]  $8100 blk_cls[256]  $8200 blk_attr[256]  $8300 (libre)
  $8400 direccion de cada columna (256 palabras)
  $8600 cabecera (512 bytes, ver export)
  $8800 lista de apariciones (6 bytes por entrada, ordenada por columna de disparo)
  $8A00 mapa 256 x 22 bloques (por columnas)
  $A000 tiles 4bpp (hasta 192)
"""
import random, struct
from smsgfx import encode_tile, tile_key

W, H, GROUND = 256, 22, 18
ARENA = 224                      # primera columna de la arena del jefe (pantalla final)
C_EMPTY, C_SOLID, C_ONEWAY = 0, 1, 2
MAX_TILES = 176                  # la fuente y el marcador empiezan en el tile 176

LV_BLK, LV_COLADDR, LV_HDR, LV_SPAWNS, LV_MAP, LV_TILES = 0x8000, 0x8400, 0x8600, 0x8800, 0x8A00, 0xA000

# tipos de objeto (coinciden con ents.asm)
T_IMP, T_RIFLE, T_LION, T_CANNON, T_HOOP, T_POD, T_ITEM, T_GEN, T_MINI, T_SLION, T_CLOWN, T_BAT, T_STILT, T_POST = range(1, 15)
# actos 3-5 (y proyectiles grandes de los jefes)
(T_PUPPET, T_PLAT, T_TRAP, T_OCTO, T_WHEEL, T_PCORE, T_BLADE, T_MASK, T_GLOVE, T_FBLADE, T_PEND, T_TENT,
 T_BBOMB) = range(15, 28)
TYPE_NAMES = ['T_IMP', 'T_RIFLE', 'T_LION', 'T_CANNON', 'T_HOOP', 'T_POD', 'T_ITEM', 'T_GEN', 'T_MINI', 'T_SLION',
              'T_CLOWN', 'T_BAT', 'T_STILT', 'T_POST', 'T_PUPPET', 'T_PLAT', 'T_TRAP', 'T_OCTO', 'T_WHEEL',
              'T_PCORE', 'T_BLADE', 'T_MASK', 'T_GLOVE', 'T_FBLADE', 'T_PEND', 'T_TENT', 'T_BBOMB']
# objetos de recogida
I_N, I_R, I_S, I_L, I_G, I_B, I_1, I_MEDAL = range(8)
EDGE_R, EDGE_L = 0xFF00, 0xFF01  # x especiales: borde derecho / izquierdo de la camara


def solid(c):
    return [[c] * 8 for _ in range(8)]


def cut(img, wt, ht):
    return [[[img[ty * 8 + y][tx * 8 + x] for x in range(8)] for y in range(8)] for ty in range(ht) for tx in range(wt)]


def img(lines, cmap):
    return [[cmap[ch] for ch in line] for line in lines]


def overlay(base, ov):
    """ov con -1 = transparente."""
    return [[ov[y][x] if ov[y][x] >= 0 else base[y][x] for x in range(8)] for y in range(8)]


class Level:
    def __init__(self, num, pal, seed=1):
        self.num, self.pal = num, pal
        self.rng = random.Random(seed)
        self.bg = [[solid(0) for _ in range(H)] for _ in range(W)]
        self.attr = [[0] * H for _ in range(W)]
        self.cls = [[C_EMPTY] * H for _ in range(W)]
        self.spawns = []
        self.checkpoints = [0]
        self.boss = None          # (col, fila, poses{nombre: matriz w x h})
        self.mini = None
        self.autoscroll = 0       # velocidad de la camara forzada en 1/256 px por tick (0 = sigue al jugador)
        self.sweep_row = 17       # fila del barrido a ras de suelo del jefe
        self.anims = []           # (columna, fila, [fotogramas 8x8], periodo): tiles animados
        self.boss_late = False    # jefe cargado al llegar a la arena (sus tiles pisan los del recorrido)
        self.erase = None         # (col0, col1, fila0, fila1): dibujo del minijefe que se borra al destruirlo
        self.blank = None         # tile con el que se borra
        self.backdrop = 0         # color del fondo (indice de la paleta de la fase) tras los jefes de tiles

    # ---------------------------------------------- pintura
    def put(self, x, y, t, k=None, attr=0):
        if any(c < 0 for r in t for c in r):
            t = [[c if c >= 0 else 0 for c in r] for r in t]
        self.bg[x][y] = t
        self.attr[x][y] = attr
        if k is not None:
            self.cls[x][y] = k

    def stamp(self, x0, y0, image, k=None, transparent=-1):
        """Pinta una imagen (filas de indices; -1 transparente) sobre el fondo, alineada a tiles."""
        h, w = len(image), len(image[0])
        for ty in range(0, h, 8):
            for tx in range(0, w, 8):
                cx, cy = x0 + tx // 8, y0 + ty // 8
                if not (0 <= cx < W and 0 <= cy < H):
                    continue
                ov = [[image[ty + y][tx + x] if ty + y < h and tx + x < w else -1 for x in range(8)] for y in range(8)]
                if all(c < 0 for r in ov for c in r):
                    continue
                self.bg[cx][cy] = overlay(self.bg[cx][cy], ov)
                if k is not None:
                    self.cls[cx][cy] = k

    def set_cls(self, x0, x1, y0, y1, k):
        for x in range(x0, x1 + 1):
            for y in range(y0, y1 + 1):
                self.cls[x][y] = k

    # ---------------------------------------------- objetos
    def spawn(self, trig, typ, x, y, param=0):
        """trig = columna de camara (camx/8) a partir de la cual aparece."""
        self.spawns.append((max(0, trig), typ, x, y, param))

    def place(self, col, typ, y, param=0, dx=0):
        """Objeto fijo en el mundo: aparece cuando su columna esta a punto de entrar por la derecha."""
        self.spawn(col - 33, typ, col * 8 + dx, y, param)

    # ---------------------------------------------- exportacion
    def export(self, path):
        tiles, tindex = [], {}

        def addtile(p):
            k = tile_key(p)
            if k not in tindex:
                tindex[k] = len(tiles)
                tiles.append([list(r) for r in p])
            return tindex[k]

        addtile(solid(0))
        # tiles animados: el primer fotograma tiene que ser unico (si no, animaria otras celdas)
        anim_entries = []
        for (ax, ay, frames, period) in self.anims:
            anim_entries.append((addtile(frames[0]), frames, period))
        # el jefe se pinta con la paleta de sprites (atributo bit 3)
        boss_poses = []
        boss_tiles = []
        bw = bh = 0
        late_base = 0
        if self.boss:
            bc, br, poses = self.boss
            bh, bw = len(poses['idle']) // 8, len(poses['idle'][0]) // 8
            if self.boss_late:
                # primero todo lo que se ve en la arena (y el barrido), para que quede por debajo
                for x in range(ARENA, W):
                    for y in range(H):
                        addtile(self.bg[x][y])
                if getattr(self, 'extra', None):
                    self.extra(self, addtile)
                late_base = len(tiles)
                bidx = {}
                for name in ('idle', 'windup', 'attack', 'rage'):
                    cells = []
                    for t in cut(poses[name], bw, bh):
                        if all(c == 0 for r in t for c in r):
                            cells.append(0)
                            continue
                        k = tile_key(t)
                        if k not in bidx:
                            bidx[k] = late_base + len(boss_tiles)
                            boss_tiles.append(t)
                        cells.append(bidx[k])
                    boss_poses.append(cells)
                assert late_base + len(boss_tiles) <= MAX_TILES, "el jefe no cabe (%d + %d)" % (late_base, len(boss_tiles))
            else:
                for name in ('idle', 'windup', 'attack', 'rage'):
                    cells = [addtile(t) for t in cut(poses[name], bw, bh)]
                    boss_poses.append(cells)
                for i, t in enumerate(boss_poses[0]):
                    self.bg[bc + i % bw][br + i // bw] = tiles[t]
                    self.attr[bc + i % bw][br + i // bw] = 0x08
        blocks, block_list = {}, []
        mapdata = bytearray()
        for x in range(W):
            for y in range(H):
                ti = addtile(self.bg[x][y])
                key = (ti, self.cls[x][y], self.attr[x][y])
                if key not in blocks:
                    blocks[key] = len(block_list)
                    block_list.append(key)
                mapdata.append(blocks[key] & 255)
        extra = self.extra(self, addtile) if getattr(self, 'extra', None) else {}
        blank_idx = addtile(self.blank) if self.blank is not None else 0
        print("fase %d: %d tiles (max %d), %d bloques, %d apariciones%s" %
              (self.num, len(tiles), MAX_TILES, len(block_list), len(self.spawns),
               ", jefe tardio: %d tiles desde el %d" % (len(boss_tiles), late_base) if self.boss_late else ""))
        assert len(tiles) <= MAX_TILES, "fase %d: demasiados tiles (%d)" % (self.num, len(tiles))
        assert len(block_list) <= 256, "demasiados bloques"
        bank = bytearray(16384)
        for i, (ti, k, at) in enumerate(block_list):
            bank[0x000 + i] = ti
            bank[0x100 + i] = k
            bank[0x200 + i] = at
        for x in range(W):
            struct.pack_into('<H', bank, 0x400 + x * 2, LV_MAP + x * H)
        hdr = 0x600
        bank[hdr:hdr + 16] = bytes(self.pal)
        struct.pack_into('<H', bank, hdr + 16, len(tiles))
        cps = sorted(set(self.checkpoints))[:7] + [255]
        bank[hdr + 44] = self.backdrop
        if self.erase:
            bank[hdr + 40:hdr + 44] = bytes(self.erase)
            bank[hdr + 61] = blank_idx
        bank[hdr + 32:hdr + 32 + len(cps)] = bytes(cps)
        if self.boss:
            bank[hdr + 48] = self.boss[0]
            bank[hdr + 49] = self.boss[1]
            bank[hdr + 50] = bw
            bank[hdr + 51] = bh
            n = bw * bh
            if 4 * n <= 288:
                pose_at = hdr + 64
            else:
                pose_at = None           # detras de los tiles del jefe (ver mas abajo)
            if pose_at:
                struct.pack_into('<H', bank, hdr + 62, 0x8000 + pose_at)
                for p, cells in enumerate(boss_poses):
                    bank[pose_at + p * n:pose_at + p * n + n] = bytes(cells)
        bank[hdr + 52] = self.autoscroll
        bank[hdr + 53] = self.sweep_row
        # animaciones: fotogramas detras de los tiles; tabla en la cabecera +416 (8 bytes por entrada)
        assert len(anim_entries) <= 10
        bank[hdr + 54] = len(anim_entries)
        fo = LV_TILES - 0x8000 + len(tiles) * 32
        for i, (idx, frames, period) in enumerate(anim_entries):
            e = hdr + 416 + i * 8
            struct.pack_into('<BBBBH', bank, e, idx, len(frames), period, 0, 0x8000 + fo)
            for fr in frames:
                bank[fo:fo + 32] = encode_tile(fr)
                fo += 32
        if self.boss_late:
            bank[hdr + 55] = 1
            struct.pack_into('<HHB', bank, hdr + 56, len(boss_tiles), 0x8000 + fo, late_base)
            for t in boss_tiles:
                bank[fo:fo + 32] = encode_tile(t)
                fo += 32
        if self.boss and not pose_at:
            struct.pack_into('<H', bank, hdr + 62, 0x8000 + fo)
            for p, cells in enumerate(boss_poses):
                bank[fo:fo + n] = bytes(cells)
                fo += n
        assert fo <= 0x4000, 'no caben las animaciones ni el jefe'
        for off, data in extra.items():
            bank[hdr + off:hdr + off + len(data)] = bytes(data)
        o = LV_SPAWNS - 0x8000
        for (trig, typ, x, y, param) in sorted(self.spawns, key=lambda s: (s[0], s[2])):
            struct.pack_into('<BBHBB', bank, o, trig, typ, x, y, param)
            o += 6
        assert o < LV_MAP - 0x8000 - 1, "demasiadas apariciones"
        bank[o] = 255
        bank[LV_MAP - 0x8000:LV_MAP - 0x8000 + len(mapdata)] = mapdata
        tb = b''.join(encode_tile(t) for t in tiles)
        bank[LV_TILES - 0x8000:LV_TILES - 0x8000 + len(tb)] = tb
        open(path, 'wb').write(bank)
        self.tiles, self.block_list, self.mapdata = tiles, block_list, mapdata
        return len(tiles)

    def preview(self, path, spr_pal=None):
        from PIL import Image
        from smsgfx import color_rgb
        img_ = Image.new('RGB', (W * 8, H * 8))
        px = img_.load()
        for x in range(W):
            for y in range(H):
                ti, k, at = self.block_list[self.mapdata[x * H + y]]
                P = spr_pal if (at & 8 and spr_pal) else self.pal
                t = self.tiles[ti]
                for yy in range(8):
                    for xx in range(8):
                        px[x * 8 + xx, y * 8 + yy] = color_rgb(P[t[yy][xx]])
        # cuatro tiras de 64 columnas
        out = Image.new('RGB', (64 * 8, H * 8 * 4))
        for i in range(4):
            out.paste(img_.crop((i * 512, 0, i * 512 + 512, H * 8)), (0, i * H * 8))
        out.save(path)
