#!/bin/sh
# Construye CIRCUS TONY 2 para Master System: recursos -> ensamblado -> cabecera
set -e
cd "$(dirname "$0")"
python3 tools/make_assets.py
python3 tools/make_title.py
python3 tools/make_sound.py
python3 tools/z80asm.py src/main.asm build/ct2.sms --size 524288 --sym build/ct2.sym
python3 tools/fix_header.py build/ct2.sms
