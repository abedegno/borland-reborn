"""Compile the C library of TD286.EXE with Turbo C 2.01 and compare all of it: segments 130 to 204, their data, and every address.

    ../../.venv/bin/python tools/library.py [-v] [--update] [NAME ...]
    ../../.venv/bin/python tools/library.py --controls

The library is not one that Borland sold, but its code is what Turbo C 2.01 makes with -mm alone; with -O and -k for CRTINIT. The module's
own assembler text wants TASM 1.01: a later one turns `call' of a far function in the same module into `push cs' and a near call, which
INTDOS does not have. A module's source is ../rtl/NAME.C (of td286) or, where that is equal without a change, ../../rtl/lib's, which was
recovered from Borland C++ 2.0. The headers of ../rtl/include come before those of ../../rtl/lib/include.

Compared are the code, the initialised data at the place that the code has them, and the addresses: each module's data have one place, a
name has the same address in all modules, a function is where its module defines it, and the data of two modules do not overlap.
-v shows the differences; --update writes the names that were found into symbols.tsv. --controls makes mistakes that must be found."""
import collections, difflib, glob, os, re, shutil, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TOP = os.path.abspath(os.path.join(R, '..', '..')); TC = os.path.join(TOP, 'toolchains')
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path[:0] = [os.path.join(R, '..', 'td', 'tools'), os.path.join(TOP, 'exhume', 'tools')]
import image
from fixups import fixups
from iced_x86 import Decoder, Formatter, FormatterSyntax

OWN, SHARED = os.path.join(R, 'rtl'), os.path.join(R, '..', 'rtl', 'lib')
FIRST, GROUP = 130, 205                                 # segments: the library's first one, and DGROUP
# in the order of the program. The linker puts what begins in the same paragraph into one segment: OUTPORTB and RENAME
MODULES = [n.split('+') for n in '''IOERROR EXIT ATEXIT OPEN OPENA FSEEK IOCTL ISATTY SETVBUF CLOSE CLOSEA XFFLUSH READ READA WRITE WRITEA LSEEK
LTOA UNLINK STRCAT STRCHR STRLEN STRCMP STRCPY MEMCPY MEMSET MOVMEM CHMODA FFLUSH PRINTF PUTC VPRINTER FREE CREAT FREEMEM ABS ALLOCMEM ATOL
CHDIR DOSCMD DOSENV FINDFIRS FNSPLIT GETCURDI GETDATE GETDTA GETENV GETFTIME GETVECT INPORT INTDOS LOADPROG MEMCMP OUTPORT OUTPORTB+RENAME
SEARCHP SEGREAD SETDTA SETJMP SPAWNL SPRINTF STPCPY STRICMP STRNCAT STRNCMP STRNCPY STRRCHR STRTOK VPRINTF XCLOSE BDOS BDOSPTR BIOSEQU BRK
CRTINIT'''.split()]
NAMES = [n for s in MODULES for n in s]
# the program (RESIDENT.C) has a variable of this name, too, and CREAT sets that one. exit() calls EXIT's own, which stays a dummy
PROGRAM = {'__exitopen'}


def source(n):
    own = os.path.join(OWN, n + '.C')
    return own if os.path.exists(own) else glob.glob(os.path.join(SHARED, '*', n + '.C'))[0]


def switches(f):
    """of ../rtl's sources those of their line `opts:'; the shared ones have there what Borland C++ 2.0's library needs"""
    return re.match(r'/\* opts: (.*?) \*/', open(f, encoding='latin1').read())[1] if f.startswith(OWN) else '-mm'


def compile(names, out, changed={}):
    """{name: the object}; CHANGED: other text for a source"""
    shutil.rmtree(out, ignore_errors=True); os.makedirs(os.path.join(out, 'in'))
    def put(n, d):
        f = os.path.join(out, 'in', n); open(f, 'wb').write(d.replace(b'\r', b'').replace(b'\n', b'\r\n')); return ['-f', f + '=' + n]
    c = ['node', os.path.join(TOP, 'exhume', 'tools', 'dosrun.mjs'), os.path.join(out, 'box'), '-t', '600']
    for s in ('TC201/BIN/TCC.EXE', 'TC201/INCLUDE', 'TASM101/BIN/TASM.EXE'): c += ['--stage', os.path.join(TC, s)]
    heads = {os.path.basename(f).upper(): f for d in (SHARED, OWN) for f in sorted(glob.glob(os.path.join(d, 'include', '*')))}
    for n, f in heads.items(): c += put(n, open(f, 'rb').read())
    for n in names:
        c += put(n + '.C', changed[n].encode('latin1') if n in changed else open(source(n), 'rb').read())
        # NULL: 0 also where a source has it for an int
        c += ['-c', 'TCC -c %s -DNULL=0 -IC:\\ %s.C > %s.LOG' % (switches(source(n)), n, n), '-O', n + '.OBJ', '-O', n + '.LOG']
    p = subprocess.run(c, capture_output=True, text=True); made = {}
    for n in names:
        f = os.path.join(out, 'box', n)
        if os.path.exists(f + '.OBJ'): made[n] = fixups(open(f + '.OBJ', 'rb').read())
        else: print(n, 'not compiled:', (open(f + '.LOG', encoding='latin1').read() if os.path.exists(f + '.LOG') else p.stdout + p.stderr)[-600:])
    return made


def listing(code, ip):
    f = Formatter(FormatterSyntax.NASM)
    return [f.format(i) for i in Decoder(16, bytes(code), ip=ip)]


class Comparison:
    def __init__(self, im, objects):
        self.im, self.said, self.address, self.where, self.blocks = im, [], {}, {}, []
        self.group = im.segs[im.index('seg%03d' % GROUP)]; self.data = bytes(self.group.code)
        self.bad = collections.defaultdict(list); self.names = {}
        self.code = {}                                  # module: (segment, offset in it, how many bytes it has here)
        for k, some in enumerate(MODULES):
            s = im.segs[im.index('seg%03d' % (FIRST + k))]; at = 0
            for j, n in enumerate(some):
                o = objects.get(n)
                if not o:
                    if len(some) > 1: break
                    continue
                size = len(o['data'][self.part(o, 'CODE')]); left = len(s.code) - at
                # the last one is followed by the empty bytes before DGROUP
                here = size if j < len(some) - 1 or k == len(MODULES) - 1 and not any(s.code[at + size:]) and left - size < 16 else left
                self.code[n] = s, at, here; at += size
        for n in self.code: self.compare_code(n, objects[n])
        for n in self.code: self.places(n, objects[n])
        for n in self.code: self.check(n, objects[n])
        self.blocks.sort(); last = {}
        for a, b, n, part in self.blocks:
            for (c, d, m, q) in self.blocks:
                if (c, d, m, q) != (a, b, n, part) and c < b and a < d and (c, m, q) < (a, n, part): self.wrong(n, '%s at %04X lies in %s of %s' % (part, a, q, m))

    def wrong(self, n, text):
        if text not in self.bad[n]: self.bad[n].append(text)

    @staticmethod
    def part(o, kind):
        return next((k for k, s in enumerate(o['segs']) if s and s[1].endswith(kind)), None)

    def compare_code(self, n, o):
        s, at, here = self.code[n]; k = self.part(o, 'CODE'); got, want = bytearray(o['data'][k]), bytearray(s.code[at:at + here])
        for f in o['fixups']:                           # addresses: later
            if f['seg'] == k:
                for q in range({1: 2, 2: 2, 3: 4}[f['loc']]):
                    if f['off'] + q < min(len(got), len(want)): got[f['off'] + q] = want[f['off'] + q]
        if got != want:
            a, b = listing(want, s.start + at), listing(got, s.start + at); out = []
            for tag, i, j, k, l in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
                if tag != 'equal': out += ['    - ' + x for x in a[i:j]] + ['    + ' + x for x in b[k:l]]
            self.wrong(n, 'code: %d bytes, and %d in the program\n%s' % (len(got), len(want), '\n'.join(out[:40])))

    def values(self, n, o, k):
        """(what an address in part K refers to, the offset that this has in the program, its selector or None)"""
        if o['segs'][k][1].endswith('CODE'):
            s, at, _ = self.code[n]; begin = s.start + at; raw = s.code[at:]
        else:
            begin = self.where.get((n, k))
            if begin is None: return
            raw = self.data[begin:]
        for f in o['fixups']:
            if f['seg'] != k: continue
            p = f['off']; word = lambda b, q: struct.unpack_from('<H', bytes(b), q)[0]
            if p + 2 > len(raw): continue
            here, plus = word(raw, p), f['disp'] + (word(o['data'][k], p) if f['loc'] != 2 else 0)
            if f['loc'] == 2: yield f['target'], None, here; continue
            if not f['rel']: here += begin + p + 2        # counted from the next instruction
            yield f['target'], (here - plus) & 0xFFFF, word(raw, p + 2) if f['loc'] == 3 else None

    def places(self, n, o):
        """where the module's data are: from its own references, or from those of others to its names"""
        for (kind, i), offset, _ in self.values(n, o, self.part(o, 'CODE')):
            if kind == 0 and offset is not None and not o['segs'][i][1].endswith('CODE'): self.where.setdefault((n, i), offset)
        for name, (i, offset) in o['pubs'].items():
            if i and o['segs'][i][1].endswith('CODE'): s, at, _ = self.code[n]; self.define(n, name, s.start + at + offset, s.para)
        for (kind, i), offset, selector in self.values(n, o, self.part(o, 'CODE')):
            if kind == 2 and offset is not None: self.address.setdefault(o['ext'][i], (offset, selector, n))

    def define(self, n, name, offset, selector):
        if name in PROGRAM: return
        self.names[name] = selector, offset
        old = self.address.get(name)
        if old and (old[0] != offset or old[1] not in (None, selector)): self.wrong(old[2], '%s is not at %04X' % (name, old[0]))
        self.address[name] = offset, selector, n

    def check(self, n, o):
        for i, s in enumerate(o['segs']):
            if not s or not s[2] or s[1].endswith('CODE'): continue
            if (n, i) not in self.where:                # nothing in the module itself: another one uses its name
                for name, (k, offset) in o['pubs'].items():
                    if k == i and name in self.address: self.where[n, i] = self.address[name][0] - offset; break
                else:
                    self.wrong(n, '%s has no place that is known' % s[0]); continue
            begin = self.where[n, i]; self.blocks.append((begin, begin + s[2], n, s[0]))
            for name, (k, offset) in o['pubs'].items():
                if k == i: self.define(n, name, begin + offset, self.group.para)
            if s[1] == 'BSS': continue
            got, want = bytearray(o['data'][i]), self.data[begin:begin + s[2]]
            for f in o['fixups']:
                if f['seg'] == i: q = f['off']; z = {1: 2, 2: 2, 3: 4}[f['loc']]; got[q:q + z] = want[q:q + z]
            for q in [q for q in range(len(got)) if got[q] != want[q]][:3]:
                self.wrong(n, '%s + %X (%04X): %02X, and %02X in the program' % (s[0], q, begin + q, got[q], want[q]))
        for k, s in enumerate(o['segs']):
            if not s or not s[2] or s[1] == 'BSS': continue
            for (kind, i), offset, selector in self.values(n, o, k):
                if kind == 1:
                    if selector not in (None, self.group.para): self.wrong(n, 'DGROUP is %04X' % selector)
                    continue
                if kind == 0:
                    code = o['segs'][i][1].endswith('CODE'); g, at, _ = self.code[n]
                    place, chosen = (g.start + at, g.para) if code else (self.where.get((n, i)), self.group.para); name = o['segs'][i][0]
                else:
                    name = o['ext'][i]; place, chosen, _ = self.address.setdefault(name, (offset, selector, n))
                if offset is not None and place is not None and offset != place: self.wrong(n, '%s is at %04X, and %04X here' % (name, place, offset))
                if None not in (selector, chosen) and selector != chosen: self.wrong(n, '%s is in %04X, and %04X here' % (name, chosen, selector))
                if kind == 2 and chosen is None and selector is not None: self.address[name] = place, selector, n


def table(im, c):
    """the names of symbols.tsv that have another address there"""
    wrong, data = 0, c.group.para
    for l in open(os.path.join(R, 'symbols.tsv'), encoding='latin1'):
        f = l.split('\t')
        if l[0] != '#' and f[0] in c.address:
            s, o = f[1].split(':'); offset, selector, n = c.address[f[0]]
            s = data if s == 'DS' else int(s, 16); selector = selector or data
            if int(o, 16) != offset or s != selector: print('symbols.tsv has %s at %s, and %s is it at %s:%04X' % (f[0], f[1], n, 'DS' if selector == data else '%04X' % selector, offset)); wrong += 1
    return wrong


def update(c):
    p = os.path.join(R, 'symbols.tsv'); L = open(p, encoding='latin1', newline='').read().splitlines(True); have = {l.split('\t')[0] for l in L}
    head = [l for l in L if l[0] == '#']; rest = [l for l in L if l[0] != '#']
    rest += ['%s\t%s:%04X\tlibrary\n' % (n, 'DS' if s == c.group.para else '%04X' % s, o) for n, (s, o) in c.names.items() if n not in have]
    open(p, 'w', encoding='latin1', newline='').write(''.join(head + sorted(rest)))


def run(im, names, out, changed={}, verbose=False, quiet=False):
    c = Comparison(im, compile(names, out, changed)); size = 0; good = 0
    for n in names:
        missing = n not in c.code
        if missing or c.bad[n]:
            if not quiet: print(n, 'DIFFERENT' if not missing else 'not compared'); print('\n'.join('  ' + x for x in c.bad[n]) if verbose else '', end='\n' if verbose else '')
        else: good += 1; size += c.code[n][2]
    if not quiet: print('%d of %d modules equal, %d bytes of code' % (good, len(names), size))
    return c, good == len(names)


MISTAKES = [('unchanged', 'FNSPLIT', '', ''), ('a constant in the code', 'OPEN', '| 0x20', '| 0x10'), ('a call of another function', 'FNSPLIT', 'else strcpy(', 'else strcat('),
            ('a byte of the data', 'VPRINTER', "'E', 'F' }", "'E', 'f' }"), ('another variable', 'FREE', '__last = lower;', '__first = lower;'),
            ('the same function with another variable', 'LOADPROG', 'free(block)', 'free(cmd)')]


def main():
    a = list(arguments); flag = lambda x: x in a and (a.remove(x) or True)
    verbose, renew, controls = flag('-v'), flag('--update'), flag('--controls')
    im = image.Image(image.PROGRAMS['td286']); out = os.path.join(R, 'build', 'library')
    if controls:
        wrong = 0
        for what, n, old, new in MISTAKES:
            t = open(source(n), encoding='latin1').read(); assert old in t, (n, old)
            c, equal = run(im, NAMES, out, {n: t.replace(old, new, 1)} if old else {}, quiet=True)
            right = equal == (what == 'unchanged') and n in c.code; wrong += not right
            print('%-4s %-52s %-9s %s' % ('ok' if right else 'BAD', what, n, 'equal' if equal else 'differs: ' + ' '.join(k for k in c.bad if c.bad[k])))
        return wrong > 0
    if set(a) - set(NAMES): sys.exit('no such module: ' + ' '.join(set(a) - set(NAMES)))
    c, equal = run(im, a or NAMES, out, verbose=verbose)
    if equal and renew: update(c)
    return table(im, c) > 0 or not equal


if __name__ == '__main__':
    sys.exit(main())
