#!/usr/bin/env python3
"""make_sound.py - tabla de musica (banda sonora CT2-PSG v1, bancos NTSC) y efectos de sonido.

La banda sonora viene compuesta y empaquetada en music/ntsc (7 bancos de 16 KB + BANK_MAP.csv).
Aqui solo se genera la tabla pista -> (banco de ROM, direccion en el slot 2, bucle) y los efectos.
"""
import os, csv

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
OUT = os.path.join(ROOT, 'build', 'gen')
MUSIC_BANK0 = 8          # primer banco de ROM de la musica (ver main.asm)

NAMES = {'00_title_jingle': 'JINGLE', '01_title': 'TITLE', '02_stage1': 'STAGE1', '03_boss1': 'BOSS1',
         '04_stage2': 'STAGE2', '05_boss2': 'BOSS2', '06_stage3': 'STAGE3', '07_boss3': 'BOSS3',
         '08_stage4': 'STAGE4', '09_boss4': 'BOSS4', '10_stage5': 'STAGE5', '11_boss5': 'BOSS5',
         '12_boss_warning': 'WARNING', '13_stage_clear': 'CLEAR', '14_next_stage': 'NEXT',
         '15_game_over': 'GAMEOVER', '16_continue': 'CONTINUE', '17_victory': 'VICTORY',
         '18_ending': 'ENDING', '19_secret': 'SECRET'}

# Efectos: canal (2 tono, 3 ruido) y pasos (duracion, volumen 0=max, periodo o control de ruido, delta)
SFX = {
    'shoot':   (2, [(3, 4, 90, 12)]),
    'rapid':   (2, [(2, 5, 70, 14)]),
    'spread':  (2, [(3, 4, 140, 20), (2, 6, 200, 0)]),
    'laser':   (2, [(8, 3, 40, 10)]),
    'gren':    (2, [(6, 5, 300, -20)]),
    'explode': (3, [(4, 5, 6, 0), (6, 9, 6, 0)]),
    'hit':     (2, [(2, 4, 220, 40)]),
    'kill':    (2, [(3, 3, 160, 30), (4, 5, 260, 30)]),
    'pickup':  (2, [(3, 3, 180, -10), (3, 3, 120, -10), (6, 3, 90, 0)]),
    'death':   (2, [(5, 2, 200, 20), (5, 2, 300, 20), (12, 3, 420, 25)]),
    'jump':    (2, [(5, 8, 360, -24)]),
    'whip':    (3, [(3, 3, 4, 0), (2, 8, 4, 0)]),
    'bosshit': (2, [(2, 3, 500, -60), (3, 5, 400, 20)]),
    'extra':   (2, [(4, 3, 254, 0), (4, 3, 190, 0), (4, 3, 127, 0), (12, 3, 95, 0)]),
    'cheat':   (2, [(4, 3, 180, 0), (4, 3, 120, 0), (4, 3, 90, 0), (12, 3, 60, 0)]),
    'deny':    (2, [(6, 3, 700, 0), (8, 3, 760, 0)]),
    'roar':    (2, [(6, 2, 800, 30), (10, 4, 950, 10)]),
    'shield':  (2, [(4, 3, 300, -30), (8, 4, 150, 0)]),
    'ping':    (2, [(3, 4, 60, 4)]),
}

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    rows = list(csv.DictReader(open(os.path.join(ROOT, 'music', 'ntsc', 'BANK_MAP.csv'))))
    with open(os.path.join(OUT, 'music.inc'), 'w') as f:
        f.write("; generado por make_sound.py - no editar\n")
        f.write("MUSIC_BANK0 EQU %d\n" % MUSIC_BANK0)
        f.write("MUSIC_BANKS EQU %d\n" % (1 + max(int(r['bank']) for r in rows)))
        for i, r in enumerate(rows):
            f.write("MUS_%s EQU %d\n" % (NAMES[r['id']], i))
        f.write("music_table:  ; banco, direccion, bucle\n")
        for r in rows:
            f.write("    db %d\n    dw $%04X\n    db %d   ; %s\n" % (MUSIC_BANK0 + int(r['bank']),
                                                                0x8000 + int(r['offset']), int(r['loop']), r['id']))
        for i, name in enumerate(SFX):
            f.write("SFX_%s EQU %d\n" % (name.upper(), i + 1))
        f.write("sfx_table:\n")
        for name in SFX:
            f.write("    dw sfx_%s\n" % name)
        for name, (ch, steps) in SFX.items():
            f.write("sfx_%s:\n    db %d\n" % (name, ch))
            for (dur, vol, per, delta) in steps:
                f.write("    db %d,%d\n    dw %d\n    db %d\n" % (dur, vol, per, delta & 0xFF))
            f.write("    db 0\n")
    print("musica: %d pistas en %d bancos (desde el %d)" % (len(rows), 1 + max(int(r['bank']) for r in rows), MUSIC_BANK0))
