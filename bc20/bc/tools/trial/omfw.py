"""Writing of object files (OMF) for the trial links: a small object builder.

    o = Obj('NAME'); s = o.segment('S011', 'CODE', align=1); g = o.group('DGROUP', [s])
    o.public('name', s, offset, group); x = o.extern('name'); o.bytes(s, offset, data)
    o.fixup(s, offset, kind, target)      kind 'ptr' or 'base'; target ('ext', x), ('seg', s) or ('group', g); written with the bytes at that place
    open(path, 'wb').write(o.write())

The records of bytes and fixups come out in the order of the calls."""
import struct


def index(v):
    return bytes([v]) if v < 0x80 else bytes([0x80 | v >> 8, v & 0xFF])


def record(kind, body):
    r = bytes([kind]) + struct.pack('<H', len(body) + 1) + bytes(body)
    return r + bytes([-sum(r) & 0xFF])


def text(s):
    b = s.encode('latin1')
    return bytes([len(b)]) + b


class Obj:
    LIMIT = 1000                    # bytes in one record of data: a fixup's place has 10 bits

    def __init__(self, name):
        self.name, self.names, self.segs, self.groups, self.exts, self.pubs, self.body = name, [], [], [], [], [], []
        self.modend = b'\0'

    def lname(self, s):
        if s not in self.names:
            self.names.append(s)
        return self.names.index(s) + 1

    def segment(self, name, cls, align=1, combine=2, size=0):
        self.segs.append([name, cls, align, combine, size]); self.lname(name); self.lname(cls)
        return len(self.segs)

    def group(self, name, members):
        self.groups.append((name, members)); self.lname(name)
        return len(self.groups)

    def extern(self, name):
        if name not in self.exts:
            self.exts.append(name)
        return self.exts.index(name) + 1

    def public(self, name, seg, off, group=0):
        self.pubs.append((name, seg, off, group))

    def bytes(self, seg, off, data, fixups=()):
        """FIXUPS: [(offset in DATA, kind, target)] of one record"""
        p = 0
        assert not fixups or len(data) <= self.LIMIT
        while p < len(data):
            d = data[p:p + self.LIMIT]
            self.body.append(record(0xA0, index(seg) + struct.pack('<H', off + p) + d)); p += len(d)
        f = b''
        for at, kind, (what, i) in fixups:
            loc = {'ptr': 3, 'base': 2, 'off': 1}[kind]
            f += bytes([0xC0 | loc << 2 | at >> 8, at & 0xFF])
            f += b'\x56' + index(i) if what == 'ext' else (b'\x04' if what == 'seg' else b'\x15') + index(i) + index(i)
        if f:
            self.body.append(record(0x9C, f))

    def start(self, seg, off):
        """the program begins there"""
        self.modend = b'\xC1\x00' + index(seg) + index(seg) + struct.pack('<H', off)

    def write(self):
        out = [record(0x80, text(self.name)), record(0x88, b'\0\xA1\1CV')]      # COMENT A1h, as in every object of BCC 2.0 and TASM: see TLINK's MODULE_COMENT_FLAGS
        def lists(kind, items, limit=900):
            b = b''
            for i in items:
                if len(b) + len(i) > limit:
                    out.append(record(kind, b)); b = b''
                b += i
            if b:
                out.append(record(kind, b))
        lists(0x96, [text(n) for n in self.names])
        for n, c, a, k, z in self.segs:
            big = z == 0x10000
            out.append(record(0x98, bytes([a << 5 | k << 2 | big << 1]) + struct.pack('<H', z & 0xFFFF) + index(self.lname(n)) + index(self.lname(c)) + b'\1'))
        for n, m in self.groups:
            out.append(record(0x9A, index(self.lname(n)) + b''.join(b'\xFF' + index(x) for x in m)))
        lists(0x8C, [text(n) + b'\0' for n in self.exts])
        i = 0
        while i < len(self.pubs):                   # neighbours of one segment share a record
            _, s, _, g = self.pubs[i]; b = head = index(g) + index(s)
            while i < len(self.pubs) and self.pubs[i][1] == s and self.pubs[i][3] == g and len(b) < 900:
                b += text(self.pubs[i][0]) + struct.pack('<H', self.pubs[i][2]) + b'\0'; i += 1
            out.append(record(0x90, b))
        return b''.join(out + self.body + [record(0x8A, self.modend)])
