"""BCX.OVY in the form that the tools for BC.EXE know: ../bc/tools/ideimage.py's image, with its segments, stubs, relocations and functions.

    from ovyimage import *          first of all imports; it brings everything of ideimage.py
    ovy = load_ovy()                BCX.OVY; ovy.segs, ovy.functions(seg), ovy.resolve(...) as in td/tools/image.py
    bc = load()                     BC.EXE

The file is a YO file (bc20/tools/mz2yo.py has the format): descriptors, the image, and TLINK's block of overlays, FBOV. TLINK's table of the
segments is in the image, and its paragraphs have become selectors. Entry k of the descriptors is a data selector k * 16 + 7 and a code
selector k * 16 + 15. In an overlay a segment is still its number in TLINK's table times 8. The binding tool left no list of the selectors
in the resident code: the ones in far calls and in constants that fit are found by their value (inferred)."""
import collections, hashlib, os, struct, sys
BCX = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(BCX), 'bc', 'tools'))
from ideimage import *
from ideimage import image
from iced_x86 import Code, Decoder, FlowControl, Mnemonic, OpKind, Register

OVY = os.path.join(ROOT, 'toolchains', 'BC20', 'IDE', 'BCX.OVY')
OVY_SHA = '68c403b6707921f3e1391d173f93c8aaf9f730a2ba1d03b62cf98b6424169dc9'
Seg = image.Seg


class OvyImage(image.Image):
    def __init__(self, path=OVY):
        d = self.d = open(path, 'rb').read()
        self.program, self._names, self._funcs = None, {}, None
        magic, _, at, count, where, size = struct.unpack_from('<2sHIIII', d, 0)
        if magic != b'YO':
            sys.exit(path + ': no YO file')
        self.hdr, self.descriptors = where, []
        for k in range(count):
            limit, low, high, kind = struct.unpack_from('<HHBB', d, at + 8 * k)
            self.descriptors.append((low | high << 16, limit, kind))
        self.end = where + size
        if d[self.end:self.end + 4] != b'FBOV':
            sys.exit(path + ': no FBOV block')
        self.ovr = self.end + 16
        self.fbov_size, table, n = struct.unpack_from('<III', d, self.end + 4)
        # the table's offset counts from the header of the DOS program that TLINK wrote. That header is gone; its size is a multiple of 512
        fits = [h for h in range(0x200, 0x4000, 0x200) if self._is_table(where + table - h, n)]
        if len(fits) != 1:
            sys.exit('TLINK\'s table of segments: %d places fit' % len(fits))
        self.dos_header, self.segtab = fits[0], where + table - fits[0]
        self.segs, self.rel = [], []
        for i in range(n):
            sel, mx, fl, mn = struct.unpack_from('<4H', d, self.segtab + 8 * i)
            first = where + self.descriptors[(sel >> 4) * 2][0] - 0x100         # the 100h bytes in front are the PSP's
            stubs, relocs = {}, []
            if fl & 2:
                pos, length, relsize, entries = struct.unpack_from('<IHHH', d, first + 4)
                base = self.ovr + pos
                code = d[base:base + length]
                relocs = list(struct.unpack_from('<%dH' % (relsize // 2), d, base + length))
                stubs = {0x20 + 5 * k: struct.unpack_from('<H', d, first + 0x22 + 5 * k)[0] for k in range(entries)}
                start, stop = 0, length
            else:
                base, start, stop = first + mn, mn, mx
                code = d[base:first + mx] if mx > mn and not fl & 4 and mx != 0xFFFF else b''
            self.segs.append(Seg(i, sel, start, stop, fl, base, code, stubs, relocs))
        # far data that TLINK gave no size: the bytes up to the next segment, with the zeros that fill the paragraph
        for s, after in list(zip(self.segs, self.segs[1:])):
            if s.flags & 4 and s.end == 0xFFFF and after.base > s.base:
                self.segs[s.index] = s._replace(code=d[s.base:after.base])
        self.bypara = collections.defaultdict(list)
        for s in self.segs:
            if s.end > s.start or s.stubs:
                self.bypara[s.para].append(s); self.bypara[s.para - 8].append(s)
        self.dgroup = max((s for s in self.segs if not s.flags & 1 and s.code and s.base < self.end), key=lambda s: len(s.code))
        self._selectors()

    def _is_table(self, at, n):
        if at < self.hdr or at + 8 * n > self.end:
            return False
        rows = [struct.unpack_from('<4H', self.d, at + 8 * i) for i in range(n)]
        return all(r[0] % 16 in (7, 15) and r[0] >> 4 < len(self.descriptors) // 2 and r[2] < 8 for r in rows)

    def _selectors(self):
        """the places in resident code that hold a selector, and in the data pointers to functions"""
        for s in self.segs:
            if s.stubs or not s.code or s.flags & 2 or not (s.flags & 1 or s.index in self.UNFLAGGED):
                continue
            for i in Decoder(16, s.code, ip=s.start):
                p = i.ip - s.start
                if i.is_invalid or i.len < 3:
                    continue
                v = struct.unpack_from('<H', s.code, p + i.len - 2)[0]
                if s.code[p] in (0x9A, 0xEA) and v in self.bypara or v > 15 and v in self.bypara and i.op_count and i.op_kind(i.op_count - 1) == OpKind.IMMEDIATE16 and v % 16 in (7, 15) \
                        and i.mnemonic in (Mnemonic.MOV, Mnemonic.PUSH):
                    s.relocs.append(i.ip + i.len - 2)
        z = self.dgroup
        for p in range(z.base, z.base + len(z.code) - 4):
            o, v = struct.unpack_from('<2H', self.d, p)
            if v % 16 == 15 and v in self.bypara and any((o in t.stubs) if t.stubs else t.start <= o < t.end and t.flags & 1 for t in self.bypara[v]):
                self.rel.append(p + 2)

    # code whose class is not CODE, as segments 103 to 111 of BC.EXE
    UNFLAGGED = set()


def load_ovy(path=OVY):
    return OvyImage(path)
