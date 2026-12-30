"""The bytes in which the sources in the trial link differ from the original, no fixup counted: diffs.py [--tc101] [SOURCE...]"""
import sys
from orig import *; from parts import *; from paths import table
B = Original(); O = objects([r for r in rows(table('link.tsv')) if r[1] != '-'], B); want = [x.upper() for x in sys.argv[1:] if x[0] != '-']
for n, p in O.items():
    if want and os.path.splitext(os.path.basename(n))[0].upper() not in want: continue
    o = p.o; skip = set()
    for f in o['fixups']: skip |= {(f['seg'], f['off'] + i) for i in range({0: 1, 4: 1, 1: 2, 2: 2, 5: 2}.get(f['loc'], 4))}
    for s, (r, b) in p.at.items():
        d = o['data'][s]
        if r == 'BSS' or not o['segs'][s][2] or d is None: continue
        q = B.bytes(r, b, b + o['segs'][s][2]); bad = [i for i in range(min(len(d), len(q))) if d[i] != q[i] and (s, i) not in skip and (d[i], q[i]) != (0x9A, 0x90)]       # TLINK makes such a far call a near one
        if bad: print('%s %s: %s' % (n, o['segs'][s][0], ' '.join('%04X (%s:%04X) %02X, there %02X;' % (i, r, b + i, d[i], q[i]) for i in bad[:12])))
