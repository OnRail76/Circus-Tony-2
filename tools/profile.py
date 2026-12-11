#!/usr/bin/env python3
"""profile.py - reparte por rutinas el perfil del emulador (PROFILE=fichero smsemu ...)."""
import sys, collections
syms = []
for l in open('build/ct2.sym'):
    p = l.split()
    if len(p) >= 2:
        try:
            syms.append((int(p[0], 16), p[1]))
        except ValueError:
            pass
syms = sorted(s for s in syms if s[0] < 0x8000 and '.' not in s[1] and not s[1].isupper())
import bisect
keys = [a for a, _ in syms]
tot = collections.Counter()
for l in open(sys.argv[1]):
    a, c = l.split()
    a = int(a, 16); c = int(c)
    i = bisect.bisect_right(keys, a) - 1
    tot[syms[i][1] if i >= 0 else '?'] += c
s = sum(tot.values())
for k, v in tot.most_common(30):
    print("%-22s %5.1f%%" % (k, 100.0 * v / s))
