"""BC.EXE as TLINK wrote it: its code segments (resident and overlaid), overlay stubs, relocations.

    I = Image()                 reads toolchains/BC20/IDE/BC.EXE
    I.code                      [Seg], in link order; I.by_para {load paragraph: Seg}
    I.resolve(para, offset)     (Seg, offset in it) of a far pointer in the resident part; a pointer
                                to an overlay's stub gives the overlay's own function
    Seg.far                     {offset of a segment word in the code: load paragraph it means}

Far addresses are written PARA:OFFSET with load-relative paragraphs; an overlay is named by the
paragraph of its stub, as in TLINK's map."""
import os, struct

HERE = os.path.dirname(os.path.abspath(__file__))
BC = os.path.dirname(HERE)
ROOT = os.path.abspath(os.path.join(BC, '..', '..'))
EXE = os.path.join(ROOT, 'toolchains', 'BC20', 'IDE', 'BC.EXE')


# These segments hold code, but their class is not CODE, so TLINK left the code flag out: string and
# vector functions of the run-time library, and code of the IDE. The ones after them are data.
UNFLAGGED = {0x0E86, 0x0EBC, 0x0ED1, 0x0ED6, 0x0EE6, 0x0F0B, 0x0F10, 0x0F1E, 0x0F93}


class Seg:
    """para: load paragraph; org: offset of the first byte from it; code; overlay: bool;
    entries: {stub offset: code offset}; far: {site: paragraph}"""
    def __init__(self, para, org, code, overlay):
        self.para, self.org, self.code, self.overlay = para, org, code, overlay
        self.entries, self.far = {}, {}

    def __repr__(self): return '%04X' % self.para


class Image:
    def __init__(self, path=EXE):
        d = self.d = open(path, 'rb').read()
        last, pages, nrel, hdr = struct.unpack_from('<4H', d, 2)
        self.base = h = hdr * 16
        end = pages * 512 - (512 - last if last else 0)
        self.load = d[h:end]
        ov = (end + 15) & ~15
        assert d[ov:ov + 4] == b'FBOV'
        size, table, count = struct.unpack_from('<III', d, ov + 4)
        self.table = [struct.unpack_from('<4H', d, table + 8 * i) for i in range(count)]
        self.code = []
        for para, mx, flags, mn in self.table:
            if not flags & 1 and para not in UNFLAGGED: continue
            if flags & 2:
                s = h + para * 16
                pos, ln, fix, jumps = struct.unpack_from('<IHHH', d, s + 4)
                p = ov + 16 + pos
                g = Seg(para, 0, d[p:p + ln], True)
                for i in range(jumps):
                    g.entries[0x20 + 5 * i] = struct.unpack_from('<H', d, s + 0x22 + 5 * i)[0]
                for (site,) in struct.iter_unpack('<H', d[p + ln:p + ln + fix]):
                    v = struct.unpack_from('<H', g.code, site)[0]
                    assert not v & 7, hex(v)
                    g.far[site] = self.table[v >> 3][0]
                self.code.append(g)
            elif mx > mn:
                self.code.append(Seg(para, mn, d[h + para * 16 + mn:h + para * 16 + mx], False))
        self.by_para = {}
        for g in self.code: self.by_para.setdefault(g.para, []).append(g)
        self.dgroup = next(p for p, mx, fl, mn in reversed(self.table) if fl == 0 and mx > 0x4000 and p)
        # the program's own relocations
        rel = struct.unpack_from('<H', d, 0x18)[0]
        res = sorted((g.para * 16 + g.org, g) for g in self.code if not g.overlay)
        import bisect
        starts = [a for a, _ in res]
        self.data_rel = {}
        for i in range(nrel):
            off, seg = struct.unpack_from('<HH', d, rel + 4 * i)
            a = seg * 16 + off; v = struct.unpack_from('<H', self.load, a)[0]
            k = bisect.bisect_right(starts, a) - 1
            if k >= 0 and a < starts[k] + len(res[k][1].code): res[k][1].far[a - starts[k]] = v
            else: self.data_rel[a] = v

    def resolve(self, para, off):
        for g in self.by_para.get(para, ()):
            if g.overlay:
                if off in g.entries: return g, g.entries[off]
            elif g.org <= off < g.org + len(g.code): return g, off - g.org
        return None, off

    def data(self, off, n):
        """n initialised bytes of DGROUP"""
        a = self.dgroup * 16 + off
        return self.load[a:a + n]


if __name__ == '__main__':
    I = Image()
    o = [g for g in I.code if g.overlay]
    print('%d code segments, %d overlaid; %d bytes, %d overlaid; DGROUP %04X' % (
        len(I.code), len(o), sum(len(g.code) for g in I.code), sum(len(g.code) for g in o), I.dgroup))
