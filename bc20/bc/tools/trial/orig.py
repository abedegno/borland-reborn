"""What the trial link needs of the original BC.EXE, read from the user's own copy: segments, relocations in the table's order, names.

    B = Original(home)      B.im is ideimage's image (HOME: the directory whose tables and sources count, by default bc20/bc)
    B.code_names            {(segment index, offset of the body): [names]};  B.data_names {offset in DGROUP: [names]}
    B.sites                 [(region, offset, file offset)] of the header's relocations in the table's order: each the place of a segment word
    B.pointed(value, off, overlaid)  what a far address means: (region, offset of the body) or None

A region is the index of a segment in TLINK's table, or 'DATA' or 'BSS': the parts of segment 384, DGROUP. The overlay manager's data, segments GROUP to
SEGTABLE, are one group; TLINK fills the last."""
import collections, os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from paths import TOOLS
sys.path.insert(0, TOOLS)
import ideimage
from ideimage import ROOT, BC
import idenames
order_key = idenames._order()

from paths import BCX, TC101                                           # BCX.OVY and not BC.EXE; bcx_program.py knows the difference
DGROUP = 370 if TC101 else 385 if BCX else 384                                    # rows of TLINK's table of segments; _BSS and _BSSEND come behind DGROUP
BSS_ROW, END_ROW, STACK, GHOST = (x + DGROUP + BCX for x in (1, 2, 3, 4))
PARTS = ('DATA', 'MID', 'BSS') if BCX else ('DATA', 'BSS')      # of DGROUP; MID is a table of the linker, in BC.EXE in its code
GROUP = 103 if TC101 else 112                                   # the overlay manager's first segment, the one TLINK fills, and TLINK's own stub
SEGTABLE, STUBS = GROUP + 5, GROUP + 6
OVERLAY_GROUP = range(GROUP, STUBS)


class Original:
    def __init__(self, home=BC):
        if BCX: import bcx_program
        if TC101: import tc101_program
        im = self.im = tc101_program.load() if TC101 else bcx_program.load(home) if BCX else ideimage.load(home=home); self.d = d = im.d
        g = self.dgroup = im.dgroup.base
        # where the parts of DGROUP begin: TLINK has an entry for each segment of it but the first
        at = lambda i: im.segs[i].para * 16 + im.segs[i].start - im.dgroup.para * 16
        self.bss, self.bss_end, self.stack = at(BSS_ROW), at(END_ROW), at(STACK)
        self.mid = at(DGROUP + 1) if BCX else self.bss          # and _DATA before it
        self.data_end = self.mid
        self.stack_size = struct.unpack_from('<H', d, 0x10)[0]
        # the segments of the overlay manager's group: [start, end) of each from the group's first byte
        b = [(im.segs[i].para - im.segs[GROUP].para) * 16 + im.segs[i].start for i in OVERLAY_GROUP]
        self.manager = dict(zip(OVERLAY_GROUP, zip(b, b[1:] + [len(im.segs[GROUP].code)])))
        self.code_names, self.data_names = collections.defaultdict(list), collections.defaultdict(list)
        self.names = {}
        p = im.program; self.double = {}; tables = {}
        for l in () if BCX or TC101 else open(os.path.join(ideimage.BC, 'symbols.tsv')):           # a few names stand there twice, in code and with the same offset in DS
            r = l.rstrip('\n').split('\t')
            if len(r) < 2 or ':' not in r[1]: continue
            if r[0] in tables: self.double[r[0]] = tables[r[0]], r[1]
            if r[0] not in tables or tables[r[0]][:3] == 'DS:': tables[r[0]] = r[1]
        if TC101: tables = tc101_program.names()
        elif not BCX: tables.update({n: v[0] for n, v in p.names().items()})
        for n, a in tables.items():
            q, o = a.split(':'); o = int(o, 16)
            if q == 'DS':
                self.data_names[o].append(n); self.names[n] = ('DS', o); continue
            for s in self.im.bypara.get(int(q, 16), []):
                if s.flags & 2 or s.start <= o < s.end:
                    self.code_names[s.index, o].append(n); self.names[n] = (s.index, o); break
        if BCX: bcx_program.names(self)
        n, t = struct.unpack_from('<H', d, 6)[0], struct.unpack_from('<H', d, 0x18)[0]
        self.sites = []
        for k in range(n):
            o, s = struct.unpack_from('<2H', d, t + 4 * k); f = im.hdr + s * 16 + o
            self.sites.append((*self.region(f), f))

    def part(self, o):
        """the part of DGROUP with offset O"""
        return 'BSS' if o >= self.bss else 'DATA' if o < self.mid else 'MID'

    def region(self, f):
        """(region, offset) of a byte of the file in the resident part"""
        im = self.im
        if self.dgroup <= f < im.end:
            o = f - self.dgroup
            return self.part(o), o
        for i, (a, b) in self.manager.items():
            if a <= f - im.segs[GROUP].base < b:
                return i, f - im.segs[GROUP].base - a
        for s in im.segs:
            if not s.flags & 2 and s.index < GROUP and s.base <= f < s.base + len(s.code) or s.index == STUBS and s.base <= f < s.base + 16:
                return s.index, f - s.base + s.start
        return None, f - im.hdr

    def bytes(self, region, a, b):
        """the bytes of a region from offset A to before B (offsets as the segment's own, from its paragraph)"""
        im = self.im
        if region in PARTS:
            return self.d[self.dgroup + a:self.dgroup + b]
        if region in self.manager:
            o = im.segs[GROUP].base + self.manager[region][0]
            return self.d[o + a:o + b]
        s = im.segs[region]
        return s.code[a - s.start:b - s.start]

    def selectors(self, region, a, b):
        """the same as BCX.OVY itself has them"""
        f = {'DATA': self.dgroup, 'MID': self.dgroup, 'BSS': self.dgroup}.get(region)
        if f is None:
            if region in self.manager: f = self.im.segs[GROUP].base + self.manager[region][0]
            elif self.im.segs[region].flags & 2: return self.bytes(region, a, b)
            else: f = self.im.segs[region].base - self.im.segs[region].start
        return self.im.ovy.d[f - self.im.hdr + self.im.ovy.hdr + a:f - self.im.hdr + self.im.ovy.hdr + b]

    def extent(self, region):
        if region == 'DATA': return 0, self.data_end
        if region == 'MID': return self.mid, self.bss
        if region == 'BSS': return self.bss, self.bss_end
        if region in self.manager: return 0, self.manager[region][1] - self.manager[region][0]
        s = self.im.segs[region]
        return s.start, s.end

    def pointed(self, value, off, overlaid):
        im = self.im
        if value == (DGROUP * 8 if overlaid else im.dgroup.para):
            return 'DS', off
        r = im.resolve(value, off, overlaid)
        if r and r[0] in OVERLAY_GROUP:
            return None
        return r

    def owner(self, value, overlaid):
        """the index of the segment a segment word means"""
        im = self.im
        if overlaid:
            return value // 8 if value % 8 == 0 and value // 8 < len(im.segs) else None
        c = [s for s in im.segs if s.para == value and (s.end > s.start or s.flags & 2) and s.index < BSS_ROW]
        return c[0].index if c else None
