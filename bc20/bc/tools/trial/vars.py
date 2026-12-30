"""Where the original has each variable of a source: vars.py [--tc101] SOURCE...    (after a run of run.py)

One line for each place in the source's _DATA and _BSS that code of any source refers to: our offset, the name if it has one, the
original's address, how often; `<` marks a place that has another distance than most of its segment."""
import json, sys
from orig import *; from parts import *; from paths import HOME, table
B = Original(); R = [r for r in rows(table('link.tsv')) if r[1] != '-']; O = objects([r for r in R if '=' not in r[1] or True], B); im = B.im
want = [x.upper() for x in sys.argv[1:]]


def refs(p):
    """(segment of data or name, offset in it, address in DGROUP) for every near address of data in P's code"""
    o = p.o
    for f in o['fixups']:
        if f['seg'] not in p.at or f['loc'] not in (1, 3, 5) or f['loc'] != 3 and not f['rel']: continue
        r, base = p.at[f['seg']]
        if r == 'BSS' or base + f['off'] + 2 > B.extent(r)[1]: continue
        m, i = f['target']; k = base + f['off']; v = word(B.bytes(r, k, k + 2), 0); add = word(o['data'][f['seg']], f['off']) + f['disp']
        if m == 0 and o['segs'][i][0] in ('_DATA', '_BSS'): yield i, add & 0xFFFF, v
        elif m == 2: yield o['ext'][i], add & 0xFFFF, v
outside = collections.defaultdict(collections.Counter)
for p in O.values():
    for n, a, v in refs(p):
        if isinstance(n, str): outside[n][(v - a) & 0xFFFF] += 1
for n, p in O.items():
    if os.path.splitext(os.path.basename(n))[0].upper() not in want: continue
    print(n); own = collections.defaultdict(collections.Counter)
    for i, a, v in refs(p):
        if not isinstance(i, str): own[i, a][v] += 1
    names = {(s, x): m for m, (s, x) in p.o['pubs'].items()}
    for (s, x), m in names.items():
        if p.o['segs'][s][0] in ('_DATA', '_BSS'):
            for v, c in outside.get(m, {}).items(): own[s, x][v] += c
            own[s, x]
    for s in sorted({s for s, _ in own}):
        l = sorted((x, c) for (q, x), c in own.items() if q == s); most = collections.Counter(v - x for x, c in l for v in c); most = most.most_common(1)[0][0] if most else 0
        print('  %s, %d bytes, most at %04X' % (p.o['segs'][s][0], p.o['segs'][s][2], most & 0xFFFF))
        for x, c in l: print('    %04X %-28s %s' % (x, names.get((s, x), ''), '  '.join('%04X (%d)%s' % (v, k, '' if v - x == most else ' <') for v, k in c.most_common(4))))
