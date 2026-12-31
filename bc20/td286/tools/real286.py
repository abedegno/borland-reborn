"""Check a source of TD286L, the real-mode program in front of TD286.EXE's protected-mode image: assemble or compile it, put its
code where the program has it, apply every fixup as the linker did, and compare every byte and the places of the relocations.

    ../../.venv/bin/python tools/real286.py [-n] src/real/FILE.ASM src/real/FILE.C ...
    ../../.venv/bin/python tools/real286.py --segments
    ../../.venv/bin/python tools/real286.py --bc30 ...             the same for Borland C++ 3.0's

TD286L is a DOS program of the medium model: the first 57AAh bytes of the file, with a header of 800h bytes. A source names the
segment of its code by the paragraph that far addresses to it hold, and the bytes that it has there, since the linker put the
segments one behind the other without regard to paragraphs:

    ; td286l: 01F9                      /* td286l: 005B */
    ; td286l part: 0000-0D40            /* td286l part: 0002-0125 */

`td286l data: _DATA=0A1C _BSS~1310` says where in DGROUP (paragraph 0499h) its data lie; `td286l opts:` gives the switches:
of the assembler (/ml when there is none; `td286l assembler: 2.51` takes Borland C++ 2.0's instead of 1.01), or of Turbo C 2.01
(-mm when there is none). Names of other modules are in real.tsv, the table of this part; one that is not there is read from the
program where it is first used. Everything else is tools/asm286.py's, which does the work. With no source named, all sources of
src/ that have a line `td286l:` are checked: those of src/real, and those that the protected-mode part shares (the kernel stubs,
modules of the library). --segments lists the paragraphs."""
import collections, glob, os, re, shutil, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import asm286
from asm286 import TOP, TD, image, directive

BC30 = '--bc30' in sys.argv                                # Borland C++ 3.0's TD286.EXE: lines `td286l bc30:', and bc30/td286/real.tsv
if BC30: sys.argv.remove('--bc30')
WORD, PROGRAM = ('td286l bc30', 'td286bc30') if BC30 else ('td286l', 'td286')
asm286.WORD, asm286.TARGET, asm286.TABLE, asm286.NEAR = WORD, r'[0-9A-F]{4}', 'real.tsv', BC30
if BC30: asm286.HOME = os.path.join(TOP, 'bc30', 'td286')
OPTIONS = '-mm'
Seg = collections.namedtuple('Seg', 'index para start code')


class Real:
    """the real-mode program: .segs by the paragraphs that its relocated words name, .dgroup the last of them"""
    def __init__(self):
        d = open(image.PROGRAMS[PROGRAM].exe, 'rb').read()
        last, pages, count, header = struct.unpack_from('<4H', d, 2)
        self.size = (pages - 1) * 512 + last if last else pages * 512
        self.header = header * 16
        self.image = d[self.header:self.size]
        table = struct.unpack_from('<H', d, 0x18)[0]
        self.rel = sorted(s * 16 + o for o, s in (struct.unpack_from('<2H', d, table + 4 * i) for i in range(count)))
        paras = sorted({struct.unpack_from('<H', self.image, r)[0] for r in self.rel})
        ends = [p * 16 for p in paras[1:]] + [len(self.image)]
        # a segment may end up to 15 bytes behind the paragraph that the next one is counted from: those bytes are taken along
        self.segs = [Seg(i, p, 0, (self.image[p * 16:e + 16] + bytes(16))[:e + 16 - p * 16]) for i, (p, e) in enumerate(zip(paras, ends))]
        self.dgroup = self.segs[-1]._replace(code=self.segs[-1].code + bytes(0x10000))      # with the memory behind the file's data

    def index(self, name):
        return next(s.index for s in self.segs if s.para == int(name, 16))

    def relocations(self, seg, first, last):
        """the offsets in a segment, from FIRST to before LAST, of the words that DOS relocates"""
        return {r - seg.para * 16 for r in self.rel if seg.para * 16 + first <= r < seg.para * 16 + last}


def compile(path, out):
    """a C source through Turbo C 2.01, as asm286.assemble() does it for an assembler source"""
    if not path.upper().endswith('.C'):
        return assemble(path, out)
    stem = os.path.basename(path)[:-2].upper()
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(os.path.join(out, 'in'))
    TC = os.path.join(TOP, 'toolchains')
    c = ['node', os.path.join(TOP, 'exhume', 'tools', 'dosrun.mjs'), os.path.join(out, 'box'), '-t', '300']
    for s in (os.path.join(TC, 'TC201', 'BIN', 'TCC.EXE'), os.path.join(TC, 'TC201', 'INCLUDE'), os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')):
        c += ['--stage', s]
    own = [x[2:] for x in directive(path, WORD + ' opts', OPTIONS).split() if x.startswith('-T')]
    if own:
        open(os.path.join(out, 'in', 'TASM.CFG'), 'w', newline='').write(' '.join('/' + x for x in own) + '\r\n')
    for f in glob.glob(os.path.join(TD, 'src', 'include', '*')) + glob.glob(os.path.join(R, 'src', 'include', '*')) + glob.glob(os.path.join(os.path.dirname(path), '*.H')) + [path]:
        copy = os.path.join(out, 'in', os.path.basename(f).upper())
        open(copy, 'wb').write(open(f, 'rb').read().replace(b'\r', b'').replace(b'\n', b'\r\n'))
    # a source of TD.EXE's that this one takes in whole, by a line #include "NAME.C"
    for name in re.findall(r'^#include "(\w+\.C)"', open(path, encoding='latin1').read(), re.M):
        f = glob.glob(os.path.join(TD, 'src', '*', name))[0]
        open(os.path.join(out, 'in', name.upper()), 'wb').write(open(f, 'rb').read().replace(b'\r', b'').replace(b'\n', b'\r\n'))
    for f in os.listdir(os.path.join(out, 'in')):
        c += ['-f', '%s=%s' % (os.path.join(out, 'in', f), f)]
    switches = ' '.join(x for x in directive(path, WORD + ' opts', OPTIONS).split() if not x.startswith('-T'))
    c += ['-c', 'TCC -c %s -DTD286L%s -IC:\\ %s.C > %s.LOG' % (switches, ' -DBC30' if BC30 else '', stem, stem), '-O', stem + '.OBJ', '-O', stem + '.LOG']
    r = subprocess.run(c, capture_output=True, text=True)
    log = os.path.join(out, 'box', stem + '.LOG')
    said = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    made = os.path.join(out, 'box', stem + '.OBJ')
    # asm286.check() takes lines with `Error' for a failure: warnings of the compiler are none
    return (made if os.path.exists(made) else None), '\n'.join(l for l in said.splitlines() if not l.startswith(('Warning', '*Warning*')))


assemble, asm286.assemble = asm286.assemble, compile


def cover(paths):
    """says which bytes of each paragraph's segment the sources have; 1 when two parts overlap. Where a segment ends is not in the
    file, so nothing is said of the bytes behind the last part"""
    parts, bad = collections.defaultdict(list), 0
    for p in paths:
        first, last = (int(x, 16) for x in directive(p, WORD + ' part').split('-'))
        parts[directive(p, WORD)].append((first, last, os.path.basename(p)))
    for para, some in sorted(parts.items()):
        some.sort(); gaps = []
        for (f1, l1, n1), (f2, l2, n2) in zip(some, some[1:]):
            if f2 < l1:
                print('PROBLEM %s begins at %04X, inside %s' % (n2, f2, n1)); bad = 1
            if f2 > l1:
                gaps.append('%04X-%04X' % (l1, f2))
        print('%s: %d sources, %04X-%04X, %d bytes%s' % (para, len(some), some[0][0], some[-1][1], sum(l - f for f, l, _ in some),
                                                        '; not covered between them: ' + ' '.join(gaps) if gaps else ''))
    return bad


def main(a):
    im = Real()
    if '--segments' in a:
        for s in im.segs:
            print('%04X  file %05X  %5d bytes  %3d relocations' % (s.para, im.header + s.para * 16, len(s.code) - 16, len(im.relocations(s, 0, len(s.code) - 16))))
        return 0
    names = '-n' in a
    a = [x for x in a if x != '-n'] or sorted(f for f in image.sources_in(os.path.join(R, 'src')) if directive(f, WORD))
    bad = 0
    for p in a:
        bad |= asm286.check(p, im, names, os.path.join(asm286.HOME, 'build', 'real286', os.path.splitext(os.path.basename(p))[0].upper()))
    return bad | cover(a)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
