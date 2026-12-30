"""Filler objects: the original's bytes and relocations of what has no source yet, with every known name of it public.

    F = Fillers(B, defined, used)       DEFINED: names that a source gives; USED: names that a source wants from others
    F.object(name, regions)             the object file for regions [(region, start, end)]; region as in orig.py
    F.counts                            what the addresses were written as

Their content is Borland's: these files are made from the user's own copy at each run and stay in build/.
A segment word is always a fixup. When the word in front of it is known to be the offset of the same address (a far call or jump, a pointer in
data), both are one fixup to the name; elsewhere (mov ax,seg X) the offset is a number of the code, as it stands. A near address in DGROUP is
such a number too: a filler does not follow when DGROUP moves."""
import bisect, collections, struct
from omfw import Obj
from orig import BCX, DGROUP, GROUP, PARTS, SEGTABLE, STUBS, order_key

import os
OVERLAID, DATA_OVERLAY = 'CODE', os.environ.get('TRIAL_DATACLASS', '@OVYDATA')
MANAGER_NAMES = dict(enumerate(('_OVRDATA_', '_STUB_', '_EXTSEG_', '_EMSSEG_', '_VDISKSEG_', '_EXEINFO_'), GROUP))


NAMES = {}                                                  # {region: name} that the sources give, set by link.py


def segment_of(B, region):
    """(name, class, alignment, combine type) of a region's segment. The names are ours where the program does not show them"""
    im = B.im
    if region == 'DATA': return '_DATA', 'DATA', 2, 2
    if region == 'MID' or BCX and region == DGROUP + 1: return 'BUILTIN_NAME_TEXT', 'FAR_DATA', 3, 2     # as in tlink/src/core/LINKER.INC
    if region == 'BSS': return '_BSS', 'BSS', 2, 2
    if region in B.manager: return MANAGER_NAMES[region], 'OVRINFO', 3, 2
    if region == STUBS: return '_1STUB_', 'STUBSEG', 3, 2
    s = im.segs[region]; own = NAMES.get(region)
    if s.flags & 2:
        return own or 'O%03d' % region, DATA_OVERLAY if s.code and not s.stubs else OVERLAID, 1, 2
    before = im.segs[region - 1]; end = before.para * 16 + before.end if region else 0; at = s.para * 16 + s.start
    return own or 'S%03d' % region, 'CODE' if s.flags & 1 else 'code', 1 if at == end else 2 if at == end + (end & 1) else 3, 2


class Fillers:
    def __init__(self, B, defined=(), used=()):
        self.B, self.defined, self.used = B, set(defined), set(used)
        self.counts = collections.Counter(); self.targets = collections.defaultdict(set)     # {region: offsets that need a name}
        im = B.im
        for r, o, f in B.sites:
            if r != SEGTABLE:
                self._target(B.d, f, False, r)
        for s in im.segs:
            if s.flags & 2:
                for r in s.relocs:
                    self._target(im.d, s.base + r, True, s.index)

    def _target(self, d, f, overlaid, region):
        """(kind, segment index, offset) of the relocation at F of the file"""
        B = self.B; value, off = struct.unpack_from('<H', d, f)[0], struct.unpack_from('<H', d, f - 2)[0]
        data = region in PARTS or region in B.manager or isinstance(region, int) and segment_of(B, region)[1] == DATA_OVERLAY
        if data or d[f - 3] in (0x9A, 0xEA):
            t = B.pointed(value, off, overlaid)
            if t and t[0] != 'DS' and B.im.segs[t[0]].start <= t[1] < B.im.segs[t[0]].end:
                self.targets[t[0]].add(t[1]); return ('ptr',) + t
        o = B.owner(value, overlaid)
        return 'base', o, None

    def name(self, index, off):
        """the name of a place in a code segment"""
        n = self.B.code_names.get((index, off))
        return self.best(n) if n else 'f%d_%X' % (index, off)

    def best(self, names):
        """of several names for one address the one that a source defines, or else the first that a source uses"""
        for s in (self.defined, self.used):
            for n in names:
                if n in s: return n
        return names[0]

    def anchor(self, index):
        """a name in a segment, for its segment word"""
        s = self.B.im.segs[index]
        if s.stubs:
            return self.name(index, s.stubs[0x20])
        if not s.flags & 2: return None                     # a resident segment: by itself
        n = sorted((o, n) for (i, o), l in self.B.code_names.items() if i == index for n in l if n in self.defined)
        return n[0][1] if n else 'f%d_' % index

    def entries(self, s, a, b):
        """[(name, offset)] for the stub of an overlay, in the order of its entries, for the functions from A to before B"""
        done = collections.Counter(); out = []
        for e, body in sorted(s.stubs.items()):
            n = self.B.code_names.get((s.index, body)) or ['f%d_%X' % (s.index, body)]
            k = done[body]; done[body] += 1
            if a <= body < b:
                if k == 0:
                    n = [self.best(n)] + [x for x in n if x != self.best(n)]; self.B.code_names[s.index, body] = n
                out.append((n[k] if k < len(n) else '%s_%d' % (n[0], k + 1), body))
        return out

    def near_calls(self, o, s, seg, a, b):
        """nop, push cs, call near: TLINK has made it of a far call to a function of the same overlay, and has still counted a relocation for it
        when it made room behind the code"""
        k = -1; e = s.base + len(s.code) + 2 * len(s.relocs)
        room = min((t.base for t in self.B.im.segs if t.flags & 2 and t.base > s.base), default=e + 99) - e
        while (k := s.code.find(b'\x90\x0e\xe8', k + 1)) >= 0:
            if k + 5 > len(s.code): break
            to = (k + 5 + struct.unpack_from('<h', s.code, k + 3)[0]) & 0xFFFF
            if a <= k < b and to in s.stubs.values() and room > 1:
                room -= 2
                o.bytes(seg, k - a, b'\x9A\0\0\0\0', [(1, 'ptr', ('ext', o.extern(self.name(s.index, to))))]); self.counts['far call inside an overlay'] += 1

    def object(self, name, regions, extra=None):
        B, im = self.B, self.B.im; o = Obj(name); seg, dg = {}, 0
        for r, a, b in regions:
            n, c, al, k = segment_of(B, r)
            if a != B.extent(r)[0]: al = 2 if r in PARTS and not a & 1 else 1
            if a == b and a: al = 2
            seg[r] = o.segment(n, c, al, k, b - a)
        ours = [seg[r] for r in PARTS if r in seg]
        def dgroup():
            nonlocal dg
            if not dg:
                if not ours: ours.append(o.segment('_DATA', 'DATA', 2))
                dg = o.group('DGROUP', ours)
            return dg
        if ours: dgroup()
        m = [seg[r] for r in B.manager if r in seg]
        mg = o.group('_OVRGROUP_', m) if m else 0
        start = {r: a for r, a, b in regions}; inside = lambda r, x: r in start and any(q == r and a <= x < b for q, a, b in regions)
        for r, a, b in regions:
            if r in PARTS:
                for off in sorted(x for x in B.data_names if a <= x < b):
                    n = B.data_names[off]
                    for x in {self.best(n)} | (self.used & set(n)):
                        if x not in self.defined: o.public(x, seg[r], off - a, dg)
            elif r in B.manager:
                if r == GROUP + 1: o.public('__OVRTRAP__', seg[r], 0, mg)
                for (i, off), l in B.code_names.items():
                    if i == r and a <= off < b:
                        for x in dict.fromkeys(l):
                            if x in self.used or x == l[0]: o.public(x, seg[r], off - a)
            elif im.segs[r].flags & 2 and im.segs[r].stubs:
                for n, off in self.entries(im.segs[r], a, b)[::-1]:         # TLINK takes the last one first
                    o.public(n, seg[r], off - a)
            elif r != STUBS and not (im.segs[r].flags & 2 and not im.segs[r].code):       # an empty overlay has no public name: that would be an entry
                if a == B.extent(r)[0]: o.public('f%d_' % r, seg[r], 0)
                for off in sorted({x for i, x in B.code_names if i == r} | self.targets[r]):
                    if a <= off < b:
                        n = B.code_names.get((r, off)) or [self.name(r, off)]
                        for x in {self.best(n)} | (self.used & set(n)):
                            if x not in self.defined: o.public(x, seg[r], off - a)
        # the bytes, then each relocation in the order of the original's table
        sites = []
        for r, a, b in regions:
            if r == 'BSS' or r == SEGTABLE or a == b: continue
            s = im.segs[r] if isinstance(r, int) and r not in B.manager else None
            if s and s.flags & 2:
                sites += [(r, x, s.base + x, True) for x in s.relocs if a <= x < b]
            o.bytes(seg[r], 0, B.bytes(r, a, b))
            self.counts['bytes'] += b - a
            if s and s.flags & 2: self.near_calls(o, s, seg[r], a, b)
        sites += [(r, x, f, False) for r, x, f in B.sites if inside(r, x) and r != SEGTABLE]
        for r, x, f, overlaid in sites:
            kind, i, off = self._target(im.d, f, overlaid, r); at = x - start[r]
            if i is None:
                raise SystemExit('no segment for the relocation at %s:%04X' % (r, x))
            if i in B.manager or i == STUBS or kind != 'ptr' and i != DGROUP and not self.anchor(i):      # a segment of the overlay manager's data by itself
                if i not in seg: seg[i] = o.segment(*segment_of(B, i))
                o.bytes(seg[r], at, b'\0\0', [(0, 'base', ('seg', seg[i]))]); self.counts['segment word'] += 1
            elif i == DGROUP:
                o.bytes(seg[r], at, b'\0\0', [(0, 'base', ('group', dgroup()))]); self.counts['DGROUP'] += 1
            elif kind == 'ptr' and at < 2: print('%s begins between the words of the far address at %s:%04X' % (name, r, x - 2)); o.bytes(seg[r], at, b'\0\0', [(0, 'base', ('ext', o.extern(self.anchor(i) or self.name(i, off))))])
            elif kind == 'ptr':
                add = b'\0\0\0\0'
                o.bytes(seg[r], at - 2, add, [(0, 'ptr', ('ext', o.extern(self.name(i, off))))]); self.counts['far address by name'] += 1
            else:
                o.bytes(seg[r], at, b'\0\0', [(0, 'base', ('ext', o.extern(self.anchor(i))))]); self.counts['segment word'] += 1
        if extra: extra(o, seg)
        return o.write()
