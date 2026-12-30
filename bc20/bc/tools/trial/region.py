"""Compare a linked BC.EXE with the original, region by region.

    ../../../.venv/bin/python tools/region.py [FILE] [-v]        FILE: out/BC.EXE

Regions: header, relocations (the set, then the order), each resident segment, DGROUP's parts, the overlays' stubs, the table of segments, name and
date, and in the file behind the program each overlay's place, code, relocations and padding. Exit status 0: identical."""
import sys, os, struct, collections, hashlib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from orig import *
FIELDS = 'signature last pages relocations header min max ss sp checksum ip cs table overlay'.split()


def layout(d):
    h = struct.unpack_from('<14H', d, 0); hdr = h[4] * 16; end = (h[2] - 1) * 512 + h[1] if h[1] else h[2] * 512
    x = dict(h=h, hdr=hdr, end=end, rel=[struct.unpack_from('<2H', d, h[12] + 4 * i)[::-1] for i in range(h[3])], segs=[], tab=0)
    if d[end:end + 4] == b'FBOV':
        x['size'], x['tab'], n = struct.unpack_from('<3I', d, end + 4)
        x['segs'] = [struct.unpack_from('<4H', d, x['tab'] + 8 * i) for i in range(n)]
    return x


def compare(want, got, B, verbose=False, say=print):
    """the number of regions that differ"""
    im = B.im; a, b = layout(want), layout(got); bad = 0; good = 0; ok = []
    def region(name, x, y, base=0):
        nonlocal bad, good
        if x == y: good += len(x); ok.append(name); return True
        bad += 1; n = [i for i in range(min(len(x), len(y))) if x[i] != y[i]]
        say('  %-30s %s' % (name, ('%d of %d bytes differ, first at %04X' % (len(n), len(x), n[0] + base) if n else 'as far as it goes the same') + (', %d bytes instead of %d' % (len(y), len(x)) if len(x) != len(y) else '')))
        if verbose or len(n) <= 6:
            for i in n[:40 if verbose else 6]: say('        %04X: %02X, here %02X' % (i + base, x[i], y[i]))
        return False
    say('%d bytes, the original %d' % (len(got), len(want)))
    for f, x, y in zip(FIELDS, a['h'], b['h']):
        if x != y: say('  header %s: %04X, here %04X' % (f, x, y)); bad += 1
    region('header, rest', want[28:a['h'][12]], got[28:b['h'][12]])
    sa, sb = collections.Counter(a['rel']), collections.Counter(b['rel'])
    if sa != sb:
        bad += 1; say('  relocations: %d missing, %d too many' % (sum((sa - sb).values()), sum((sb - sa).values())))
        name = lambda z: '%s:%04X' % B.region(im.hdr + z[0] * 16 + z[1])
        for t, l in (('missing', sa - sb), ('too many', sb - sa)):
            if l: say('        %s: %s' % (t, ' '.join(name(z) for z in sorted(l)[:12])))
    elif a['rel'] != b['rel']:
        n = [i for i, (x, y) in enumerate(zip(a['rel'], b['rel'])) if x != y]; bad += 1
        where = collections.Counter(B.region(im.hdr + a['rel'][i][0] * 16 + a['rel'][i][1])[0] for i in n)
        say('  relocations: the same set, %d in another place, from entry %d: %s' % (len(n), n[0], ', '.join('%s %d' % z for z in where.items())))
    else: ok.append('relocations'); good += 4 * len(a['rel'])
    region('behind the relocations', want[a['h'][12] + 4 * len(a['rel']):a['hdr']], got[b['h'][12] + 4 * len(b['rel']):b['hdr']])
    t = [i for i, (x, y) in enumerate(zip(a['segs'], b['segs'])) if x != y]
    if t or len(a['segs']) != len(b['segs']):
        bad += 1; say('  table of segments: %d entries, here %d; %d differ' % (len(a['segs']), len(b['segs']), len(t)))
        for i in t[:40 if verbose else 8]: say('        %d: %s, here %s' % (i, '%04X %04X %d %04X' % a['segs'][i], '%04X %04X %d %04X' % b['segs'][i]))
    else: ok.append('table of segments')
    # each resident part where the linked file has it, by its own table
    same = len(a['segs']) == len(b['segs'])
    if not same: say('  the segments cannot be told apart: no further comparison'); return bad
    spot = lambda x, i, o: x['hdr'] + x['segs'][i][0] * 16 + o
    for s in im.segs:
        i = s.index; p, q = a['segs'][i], b['segs'][i]
        if s.flags & 2 or not s.code or i in (GROUP, GHOST): continue
        if i == DGROUP:
            c, d = p[1], q[1]; bs, be = (b['segs'][BSS_ROW][0] - q[0]) * 16 + b['segs'][BSS_ROW][3], (b['segs'][END_ROW][0] - q[0]) * 16 + b['segs'][END_ROW][3]
            region('DGROUP _DATA', want[spot(a, i, 0):spot(a, i, B.bss)], got[spot(b, i, 0):spot(b, i, bs)])                      # with LINKDATA
            region('DGROUP _BSS', want[spot(a, i, B.bss):spot(a, i, B.bss_end)], got[spot(b, i, bs):spot(b, i, be)], B.bss)
            region('stack', want[spot(a, i, B.bss_end):spot(a, i, c)], got[spot(b, i, be):spot(b, i, d)], B.bss_end); continue
        region(im.name(i), want[spot(a, i, p[3]):spot(a, i, p[1])], got[spot(b, i, q[3]):spot(b, i, q[1])], p[3])
    for i, (x, y) in B.manager.items():
        o = lambda z: z['hdr'] + z['segs'][GROUP][0] * 16
        region('manager, segment %d' % i, want[o(a) + x:o(a) + y], got[o(b) + x:o(b) + y])
    fa, fb = want[a['end']:a['end'] + 16], got[b['end']:b['end'] + 16]; region('FBOV header', fa, fb)
    stub = lambda d, x, i: d[spot(x, i, 0):spot(x, i, x['segs'][i][1])]
    kinds = collections.Counter()
    for s in im.segs:
        if not s.flags & 2: continue
        i = s.index; x, y = stub(want, a, i), stub(got, b, i); n = im.name(i)
        if not region('stub of ' + n, x, y):
            ex = {struct.unpack_from('<H', x, k + 2)[0] for k in range(32, len(x), 5)}; ey = {struct.unpack_from('<H', y, k + 2)[0] for k in range(32, len(y) - 4, 5)}
            what = 'the header only' if x[32:] == y[32:] else 'the same entries in another order' if ex == ey else 'other entries: without %s, with %s' % (' '.join('%04X' % z for z in sorted(ex - ey)), ' '.join('%04X' % z for z in sorted(ey - ex)))
            say('        ' + what); kinds[what.split(':')[0]] += 1
        px, sx, rx, _ = struct.unpack_from('<IHHH', x, 4); py, sy, ry, _ = struct.unpack_from('<IHHH', y, 4); u, v = a['end'] + 16 + px, b['end'] + 16 + py
        region('code of ' + n, want[u:u + sx], got[v:v + sy])
        rx, ry = want[u + sx:u + sx + rx], got[v + sy:v + sy + ry]
        if rx != ry and sorted(struct.iter_unpack('<H', rx)) == sorted(struct.iter_unpack('<H', ry)): bad += 1; say('  relocations of %s: the same, in another order' % n)
        else: region('relocations of ' + n, rx, ry)
    if kinds: say('  stubs: ' + ', '.join('%d with %s' % (v, k) for k, v in kinds.items()))
    say('  equal regions: %d, %d bytes%s' % (len(ok), good, ': ' + ', '.join(ok) if verbose else ''))
    if want == got: say('IDENTICAL, SHA-256 ' + hashlib.sha256(got).hexdigest())
    else:
        n = sum(x != y for x, y in zip(want, got)); say('%d regions differ; byte for byte at the same places of the file %d differ' % (bad, n)); bad = bad or 1
        if verbose or len(want) == len(got):
            i = next((i for i, (x, y) in enumerate(zip(want, got)) if x != y), None); say('  the first at %X of the file' % i if i is not None else '')
    return bad


if __name__ == '__main__':
    v = '-v' in sys.argv; f = [x for x in sys.argv[1:] if x != '-v'] or [os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'out', 'TC.EXE' if TC101 else 'BCX.TMP' if BCX else 'BC.EXE')]
    B = Original(); sys.exit(compare(B.d, open(f[0], 'rb').read(), B, v) != 0)
