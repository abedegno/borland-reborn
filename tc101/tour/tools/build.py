"""Build TCTOUR.EXE from src/ and compare it with Borland's.

    ../../.venv/bin/python tools/build.py

Borland used a Turbo Pascal between 5.5 and 6.0 that was not released: the program's own code follows two
rules that 5.5 does not have and 6.0 has, and the library is 5.5's. So TCTOUR.PAS is compiled with both, and
join() takes the program's code from 6.0's file and everything else from 5.5's. It changes only
addresses. Exit status 0 when the files are identical."""
import hashlib, os, re, shutil, struct, sys

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(os.path.dirname(R))
sys.path.insert(0, os.path.join(ROOT, 'bc20', 'tdmem', 'tools'))
import tpbuild

NAME = 'TCTOUR'
ORIGINAL = os.path.join(ROOT, 'toolchains', 'TC101', 'TOUR', NAME + '.EXE')
SHA = '4931019db1924b1f635f35662714a448e2d7bc1c70f493bf2eb38b43b0d34454'
DATA_ADDRESS = re.compile(rb'\xBF(..)\x1E\x57|\x83\x3E(..)\x00', re.S)     # mov di, x; push ds; push di / cmp x, 0


class Exe:
    """an .EXE file: header fields, relocations [(offset, segment)], and the image"""
    def __init__(self, data):
        self.header = list(struct.unpack_from('<14H', data))
        count, paragraphs, table = self.header[3], self.header[4], self.header[12]
        self.relocations = [struct.unpack_from('<HH', data, table + 4 * i) for i in range(count)]
        self.image = bytearray(data[paragraphs * 16:])

    def word(self, at): return struct.unpack_from('<H', self.image, at)[0]
    def put(self, at, value): struct.pack_into('<H', self.image, at, value)

    def library(self):
        """the segment after the program's own: the lowest one that a far call goes to"""
        return min(self.word(o) for o, s in self.relocations if s == 0)

    def data_addresses(self):
        """where the program's own code has addresses of variables"""
        return [m.start(1 if m[1] else 2) for m in DATA_ADDRESS.finditer(self.image[:self.library() * 16])]


def join(own, rest):
    """the program with its own code from OWN and the library, the data and the header from REST"""
    size, old = own.library() * 16, rest.library() * 16
    down = (old - size) // 16
    calls = [[o for o, s in e.relocations if s == 0] for e in (own, rest)]
    addresses = [e.data_addresses() for e in (own, rest)]
    if len(calls[0]) != len(calls[1]) or len(addresses[0]) != len(addresses[1]):
        sys.exit('the two compilers made different calls')
    for a, b in zip(*calls):            # the same source, so the calls are in the same order
        own.put(a - 2, rest.word(b - 2))
        own.put(a, rest.word(b) - down)
    for a, b in zip(*addresses):
        own.put(a, rest.word(b))
    for o, s in rest.relocations:
        if s: rest.put(s * 16 + o, rest.word(s * 16 + o) - down)
    image = own.image[:size] + rest.image[old:]
    relocations = [(o, 0) for o in calls[0]] + [(o, s - down) for o, s in rest.relocations if s]
    h = rest.header
    length = h[4] * 16 + len(image)
    h[1], h[2] = length % 512, (length + 511) // 512
    h[7] -= down                        # SS
    h[10] = own.header[10]              # IP
    table = b''.join(struct.pack('<HH', *r) for r in relocations)
    return (struct.pack('<14H', *h) + table).ljust(h[4] * 16, b'\0') + bytes(image)


def compile(version):
    b = os.path.join(R, 'build', version)
    shutil.rmtree(b, ignore_errors=True)
    os.makedirs(b)
    source = os.path.join(b, NAME + '.PAS')
    open(source, 'wb').write(re.sub(rb'\r?\n', b'\r\n', open(os.path.join(R, 'src', NAME + '.PAS'), 'rb').read()))
    out = os.path.join(b, 'out')
    _, text = tpbuild.padlib.dosrun(out, [(p, '') for p in tpbuild.compiler(version)] + [(source, '')], ['TPC /M ' + NAME], [NAME + '.EXE'])
    exe = tpbuild.padlib.read(os.path.join(out, NAME + '.EXE'))
    if exe is None: sys.exit('%s: Turbo Pascal made nothing\n%s' % (NAME, text))
    return Exe(exe)


def main():
    if not os.path.exists(ORIGINAL):
        sys.exit('no toolchains/TC101/TOUR: run scripts/setup-toolchains.py with --tc101 (docs/SETUP.md)')
    exe = join(compile('TP60'), compile('TP55'))
    path = os.path.join(R, 'build', NAME + '.EXE')
    open(path, 'wb').write(exe)
    if tpbuild.digest(ORIGINAL) != SHA: print('note: %s is not the expected file' % ORIGINAL)
    if exe == open(ORIGINAL, 'rb').read():
        print('%s.EXE: byte-identical to the original (SHA-256 %s)' % (NAME, tpbuild.digest(path)))
        return 0
    print('%s.EXE: differs from the original (cmp %s %s)' % (NAME, path, ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main())
