"""A linked BCX.OVY against the original: what differs, by cause.

    ../../.venv/bin/python tools/linkdiff.py FILE [-v]"""
import os, sys, struct, collections
import hashlib
from dosform import *
def main(out):
    a, b = open(OVY, 'rb').read(), open(out, 'rb').read(); o = load_ovy()
    print('BCX.OVY: %d bytes, the original %d' % (len(b), len(a)))
    if a == b: print('IDENTICAL, SHA-256', hashlib.sha256(b).hexdigest()); return 0
    where = []
    for s in o.segs:
        if s.flags & 2: 
            q = s.para; h = o.hdr + ((o.descriptors[2 * (s.index + 1)][0] - 0x100)); where.append((h, h + 32 + 5 * len(s.stubs), 'stubs', s.index))
            where.append((s.base, s.base + len(s.code), 'overlay code', s.index)); where.append((s.base + len(s.code), s.base + len(s.code) + 2 * len(s.relocs), 'overlay relocations', s.index))
        elif s.code: where.append((s.base, s.base + len(s.code), 'data' if s.index == o.dgroup.index else 'overlay manager' if s.index == 112 else 'resident code', s.index))
    where.sort(key=lambda w: w[1] - w[0]); n = collections.defaultdict(collections.Counter); first = {}
    for i in range(min(len(a), len(b))):
        if a[i] != b[i]:
            k = next((w for w in where if w[0] <= i < w[1]), (0, 0, 'header and descriptors' if i < o.hdr else 'elsewhere', 0)); n[k[2]][k[3]] += 1; first.setdefault(k[2:], i - k[0])
    print('%d bytes differ' % sum(sum(c.values()) for c in n.values()))
    for k, c in n.items(): print('  %-22s %6d: %s' % (k, sum(c.values()), ', '.join('%d (%d, first %X)' % (s, v, first[k, s]) for s, v in c.most_common(12 if '-v' not in sys.argv else 999))))
    return 1
if __name__ == '__main__': sys.exit(main(sys.argv[1]) if len(sys.argv) > 1 else __doc__)
