"""What the differing addresses of the last link lead to: in the original, and here.   python tools/why.py"""
from parts import *; import region
def main():
    B = Original(open(HOME + "/tree.txt").read().strip()); im = B.im; g = open(HOME + '/out/BC.EXE', 'rb').read(); a, b = region.layout(B.d), region.layout(g)
    if len(g) != len(B.d) or [x[0] for x in a['segs']] != [x[0] for x in b['segs']]: sys.exit('the layout differs')
    mods = collections.defaultdict(list)
    for l in open(HOME + '/work/MODULES.txt'):
        m, n, p = l.rstrip('\n').split('\t')
        for x in p.split(): r, q = x.split(':'); q, w = (int(z, 16) for z in q.split('-')); mods[r].append((q, w, os.path.basename(n)))
    who = lambda r, o: next((n for q, w, n in mods[str(r)] if q <= o < w), '?')
    def lead(d, v, off, over):
        t = B.owner(v, over)
        if t is None or t >= 384: return 'DS:%04X' % off
        s = im.segs[t]
        if s.flags & 2 and s.stubs:
            o = im.hdr + s.para * 16 + off; body = struct.unpack_from('<H', d, o + 2)[0] if d[o:o + 2] == b'\xCD\x3F' else -1
            return '%s entry %02X, body %04X %s' % (im.name(t), off, body & 0xFFFF, '/'.join(B.code_names.get((t, body), [])))
        return '%s:%04X' % (im.name(t), off)
    sites = [(r, o, f, False) for r, o, f in B.sites] + [(s.index, x, s.base + x, True) for s in im.segs if s.flags & 2 for x in s.relocs]
    seen = set(); say = collections.defaultdict(list)
    for r, o, f, over in sites:
        if r == 117: continue
        p, q = B.d[f - 2:f + 2], g[f - 2:f + 2]
        if p != q: seen |= set(range(f - 2, f + 2)); say['%s | %s' % (lead(B.d, word(p, 2), word(p, 0), over), lead(g, word(q, 2), word(q, 0), over))].append('%s %s:%04X' % (who(r, o), r, o - 2))
    for k, l in sorted(say.items()): print(k, '\n      ', ', '.join(l[:8]), '...' * (len(l) > 8))
    rest = [i for i in range(len(g)) if g[i] != B.d[i] and i not in seen]; print(len(rest), 'other bytes'); last = None
    for i in rest:
        s = next((s for s in im.segs if s.code and s.base <= i < s.base + len(s.code) and s.index not in (112,)), None); r, o = B.region(i) if i < im.end else (s.index, i - s.base) if s else (None, i)
        if r is None or r == 117 or (i - 1 == last): last = i; continue
        last = i; print('  %s:%04X %s: %s, here %s' % (r, o, who(r, o), B.d[i:i + 4].hex(' '), g[i:i + 4].hex(' ')))
main()
