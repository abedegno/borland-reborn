"""Write tc101/link.tsv: each source that gives code of TC.EXE, with the place of every code segment of it.   (run.py --tc101 calls it)

A source stands in the list when all its code, the linker's addresses aside, is at one place of TC.EXE. tc101/places.tsv has the places by hand:
of sources whose code is at several places (functions that only return) and of data; '-' leaves a source out."""
import re, sys, glob
from orig import *; from parts import rows, unit; from fixups import fixups; from paths import HOME, TABLES, TOP
import tc101_program as T
B = Original(); im = B.im; SRC = os.path.join(ROOT, 'bc20')
hand = {r[0]: r[1:] for r in rows(os.path.join(TABLES, 'places.tsv'))} if os.path.exists(os.path.join(TABLES, 'places.tsv')) else {}
every = [os.path.relpath(p, SRC) for t in ('bc/src', 'bcc/src', 'tlink/src/core') for p in sorted(glob.glob(SRC + '/' + t + '/**/*.*', recursive=True)) if p.endswith(('.C', '.ASM')) and '/include/' not in p and '/data/' not in p]
every += [n for n in hand if n not in every and os.path.exists(os.path.join(SRC, n.split('+')[0]))]
gathered = {r[1].split('/')[-1] for r in rows(os.path.join(TABLES, 'gather.tsv'))}
for r in rows(os.path.join(TABLES, 'units.tsv')): l = r[0].split('+'); every = [r[0] if n == l[0] else n for n in every if n not in l[1:]]
full = {n: unit(n) for n in every if hand.get(n, [''])[0] != '-'}
O = T.compiled(full)
inside = {}                                                 # a source that another one includes is a part of that
for n, p in full.items():
    if p in O and n.endswith('.C'): inside.update((x, n) for x in T._parts(*[T.plan(n, p)[i] for i in (0, 3)]))


def find(code, fix, far):
    """[(segment, offset)] of all places where the bytes that no fixup writes are the original's"""
    n = len(code); free = [k for k in range(n) if k not in fix]; out = []
    if len(free) < 3: return out
    run, best = 0, (0, 0)                                   # the longest piece without an address
    for k in range(n):
        run = 0 if k in fix else run + 1
        if run > best[0]: best = run, k - run + 1
    w = code[best[1]:best[1] + min(best[0], 24)]
    for s in im.segs:
        if s.index >= DGROUP or not s.code: continue
        k = s.code.find(w)
        while k >= 0:
            a = k - best[1]
            if a >= 0 and a + n <= len(s.code):
                c = s.code[a:a + n]
                if all(c[i] == code[i] or i in far and c[i:i + 3] == b'\x90\x0e\xe8' for i in free): out.append((s.index, a + s.start))
            k = s.code.find(w, k + 1)
    return out


out = []; none = []; several = {}; size = {}
whole = {r[0]: r[1] for r in rows(os.path.join(TOP, 'link', 'link.tsv')) if '=' not in r[1]}      # BC.EXE's order of the modules
for n, p in full.items():
    if n.split('/')[-1] in inside and n not in hand: continue
    if p not in O: none.append((n, 'not compiled')); continue
    if n in hand and hand[n][0]: out.append((n, hand[n][0])); continue
    o = fixups(O[p]); l = []; bad = ''
    for i, s in enumerate(o['segs']):
        if not s or not s[2] or s[0] in ('_DATA', '_BSS', 'BIOS_DATA') or s[1].upper() in ('OVRINFO', 'STUBSEG', 'STACK'): continue      # also dialogs, menus and texts, which are data in overlays
        code = bytes(o['data'][i]); fs = [f for f in o['fixups'] if f['seg'] == i]
        fix = {f['off'] + k for f in fs for k in range({1: 2, 2: 2, 3: 4, 5: 2}.get(f['loc'], 1))}; far = {f['off'] - 1 for f in fs if f['loc'] == 3 and f['off'] and code[f['off'] - 1] == 0x9A}
        h = find(code, fix, far)
        size[n] = len(code)
        if len(h) > 1 and n in whole: several[n] = h
        if len(h) == 1: l.append((s[0], '%s:%04X' % (im.name(h[0][0]), h[0][1])))
        else: bad += ' %s, %d bytes: %s' % (s[0], len(code), 'at no place' if not h else 'at %d places: %s' % (len(h), ' '.join('%s:%04X' % (im.name(a), b) for a, b in h[:12])))
    if bad: none.append((n, bad.strip()))
    elif l: out.append((n, l[0][1] if len(l) == 1 and not any(s and s[2] and s[0] not in ('_DATA', '_BSS') and s[0] != l[0][0] for s in o['segs']) else ','.join('%s=%s' % x for x in l)))
    else: none.append((n, 'no code'))
for _ in range(9):                                          # code that stands at several places: behind the source that BC.EXE has in front of it
    at = {n: (im.index(a.split(':')[0]), int(a.split(':')[1], 16)) for n, a in out if '=' not in a}; order = sorted(whole, key=lambda n: whole[n])
    for n, h in list(several.items()):
        k = order.index(n); hit = set()
        for m, d in ((order[k - 1], 1), (order[(k + 1) % len(order)], -1)):
            if m in at and m in size: hit |= {x for x in h if x[0] == at[m][0] and x[1] == (at[m][1] + size[m] if d > 0 else at[m][1] - size[n])}
        if len(hit) == 1: x = hit.pop(); out.append((n, '%s:%04X' % (im.name(x[0]), x[1]))); none = [z for z in none if z[0] != n]; del several[n]
key = lambda x: (int(re.search(r'(?:seg|ovr)(\d+)', x[1] + 'seg999')[1]), x[1])
with open(os.path.join(TABLES, 'link.tsv'), 'w') as f:
    f.write('# the sources of TC.EXE 1.01: source (from bc20/), the place of its code. Written by tools/trial/mktc101.py\n')
    f.writelines('%s\t%s\n' % x for x in sorted(out, key=key))
    for g in sys.argv[1:]: f.write('# from %s\n' % os.path.basename(g)); f.writelines('\t'.join(r[:2]) + '\n' for r in rows(g))
open(os.path.join(HOME, 'tree.txt'), 'w').write(BC + '\n'); print(len(out), 'sources')
for x in none: print('no place:', *x)
