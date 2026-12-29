"""TDW.EXE as TLINK laid it out: a New Executable with 47 segments.

NeImage(path) has the parts of ../../td/tools/image.py's Image that the checking needs, for a Windows program:

.segs       list of Seg; index n is the NE segment n (index 0 is empty). `code` has every relocation carried out as far as a file
            allows it: a place that holds an address has the target's offset, and its segment word is the target's NE number
            (an imported function has segment 0F000h + the module's number, and the ordinal as the offset)
.fix        {segment: {offset in it: (kind, target segment, target offset)}}: kind 2 a segment word, 3 a far pointer, 5 an offset
.modules    the names of the imported libraries
.dgroup     the automatic data segment, with the bytes that the file has
.resolve(value, off)    (segment, offset) of a far address as `code` has it
.functions(seg)         [(offset, size, near?)] as in image.py

Every chain of relocations is followed to its end, and a chain that leaves its segment, meets another, or does not end is an error."""
import collections, os, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
TD = os.path.abspath(os.path.join(HERE, '..', '..', 'td'))
TOOLCHAINS = os.path.abspath(os.path.join(TD, '..', '..', 'toolchains'))
TDW = os.path.join(TOOLCHAINS, 'BC20', 'IDE', 'TDW.EXE')
SHA = '75b2194c975590b6a788b40699224a8d08697d97ecf1f67a801f33f71acd4501'
if 'image' not in sys.modules:
    sys.path.append(os.path.join(TD, 'tools'))
import image

Seg = collections.namedtuple('Seg', 'index para start end flags base code stubs relocs')
IMPORT = 0xF000


class NeImage(image.Image):
    def __init__(self, path=TDW):
        self.program = path if isinstance(path, image.Program) else None
        if self.program:
            path = self.program.exe
        d = self.d = open(path, 'rb').read()
        w = lambda o: struct.unpack_from('<H', d, o)[0]
        ne = struct.unpack_from('<I', d, 0x3C)[0]
        if d[:2] != b'MZ' or d[ne:ne + 2] != b'NE':
            sys.exit(path + ': not a New Executable')
        self.ne, self.shift = ne, w(ne + 0x32)
        table, refs, names = ne + w(ne + 0x22), ne + w(ne + 0x28), ne + w(ne + 0x2A)
        text = lambda o: d[o + 1:o + 1 + d[o]].decode('latin1')
        self.modules = [text(names + w(refs + 2 * i)) for i in range(w(ne + 0x1E))]
        self.segs, self.fix, self.records = [Seg(0, 0, 0, 0, 0, 0, b'', {}, [])], {}, {}
        self.need = {}
        for n in range(1, w(ne + 0x1C) + 1):
            at, size, flags, need = struct.unpack_from('<4H', d, table + 8 * (n - 1))
            base = at << self.shift
            code, fix, rec = bytearray(d[base:base + size]), {}, []
            if flags & 0x100:
                p = base + size
                for k in range(w(p)):
                    kind, how, off, a, b = struct.unpack_from('<BBHHH', d, p + 2 + 8 * k)
                    rec.append((kind, how, off, a, b))
                    if how & 3 == 0:
                        if a & 0xFF == 0xFF:
                            sys.exit('segment %d: a movable entry' % n)
                        to = a & 0xFF, b
                    elif how & 3 == 1:
                        to = IMPORT + a, b
                    else:
                        sys.exit('segment %d: a relocation of kind %d' % (n, how))
                    while True:
                        if off in fix or off + 2 > size:
                            sys.exit('segment %d: bad chain at %04X' % (n, off))
                        nxt = struct.unpack_from('<H', code, off)[0]
                        plus = nxt if how & 4 else 0
                        fix[off] = kind, to[0], to[1] + (plus if kind != 2 else 0)
                        if kind == 2:
                            struct.pack_into('<H', code, off, to[0] + plus & 0xFFFF)
                        else:
                            struct.pack_into('<H', code, off, to[1] + plus & 0xFFFF)
                        if kind == 3:
                            struct.pack_into('<H', code, off + 2, to[0])
                        if how & 4 or nxt == 0xFFFF:
                            break
                        off = nxt
            self.fix[n], self.records[n], self.need[n] = fix, rec, need
            self.segs.append(Seg(n, n, 0, size, 0 if flags & 1 else 1, base, bytes(code), {},
                                 sorted(o + (2 if k == 3 else 0) for o, (k, _, _) in fix.items() if k != 5)))
        self.dgroup = self.segs[w(ne + 0x0E)]
        self.bypara = {s.index: [s] for s in self.segs[1:]}
        self._names, self._funcs = {}, None

    def name(self, i):
        return 'seg%03d' % i

    def ds(self, off, n):
        return self.dgroup.code[off:off + n]

    def resolve(self, value, off, overlaid=False):
        return (value, off) if value > IMPORT or 0 < value < len(self.segs) else None

    def far_targets(self):
        out = collections.defaultdict(set)
        for n, fix in self.fix.items():
            code = self.segs[n].code
            offsets = [o for o, (k, _, _) in fix.items() if k == 5]
            for o, (kind, seg, off) in fix.items():
                if kind == 3 and seg < len(self.segs) and self.segs[seg].flags & 1:
                    out[seg].add(off)
        return out


if __name__ == '__main__':
    im = NeImage()
    n = collections.Counter(k for f in im.fix.values() for k, _, _ in f.values())
    print(len(im.segs) - 1, 'segments,', sum(len(s.code) for s in im.codesegs()), 'bytes of code;',
          sum(n.values()), 'places with an address', dict(n), im.modules)
    for s in im.codesegs():
        f = im.functions(s)
        print(im.name(s.index), len(s.code), len(f), 'functions,', sum(x[1] for x in f), 'bytes in them')
