"""Compile sources of CPP.EXE and compare them with Borland's program, function by function.

    ../../.venv/bin/python tools/match.py FILE ...      names in src/, with or without .C
        --all           every source, one line for each
        --dis NAME      the differences in one function ("all": in every one that differs)
        --plain         with --dis: leave out the differences that are only names and addresses
        --list 7:0491   Borland's function there, with the names known so far; 7:0491-08D1 or 7 for more
        --opts "..."    these switches instead of the usual ones
        --update        put the names found into symbols.tsv, when the whole file is equal
        --bcc           compare with the compiler, BCC.EXE, which is made from the same sources: they are compiled with BCC defined,
                        sources are also looked for in ../bcc/src, the names are in ../bcc/symbols.tsv, and a source of both programs
                        says where it is in the compiler with /* in BCC: 20 at 0000 */
        --ide           compare with the compiler inside the IDE, BC.EXE: as --bcc, but with IDE defined, too, and without 3.0's new
                        optimisations. Switches that a source has only there stand in /* opts in the IDE: ... */, instead of its usual ones; the names are in ../bc/symbols.tsv, and the place is /* in the IDE: 126 at 0000 */

An assembler source says it with ; segment: 21 at 0000, and its switches with ; opts: ...; it is assembled by TASM 3.0.  A C source with
/* cc: BC20 */ or /* cc: TC201 */ is compiled by Borland C++ 2.0 or Turbo C 2.01, and its opts are added to OLDER's.  C with -B among
its own switches (/* opts: -B */) is turned into assembler by BCC, and TASM 3.0 makes the object.  Borland did that with some files:
a conditional jump over `jmp short ...; nop`, or `push cs; call near; nop` for a function further down, is TASM's work, not BCC's.
A source says where its code is: /* segment: 7 at 0062 */ is segment 7 of the NE file, offset 62h. Its functions must be in
Borland's order. An address in our object must be the address in the program: for a name, the one in symbols.tsv (segment:offset,
19 is DGROUP), or a new one that has to be the same everywhere in the file. Exit status 0 when all files are equal."""
import argparse, glob, collections, difflib, fcntl, os, re, shutil, struct, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from iced_x86 import Decoder, Formatter, FormatterSyntax, Mnemonic, OpKind, Register

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ROOT = os.path.abspath(os.path.join(R, '..', '..'))
sys.path[:0] = [os.path.join(ROOT, 'exhume', 'tools'), os.path.join(ROOT, 'bc20', 'rtl', 'tools')]
import libmatch as lm
from fixups import fixups
lm.new_version()
BIN = os.path.join(lm.TC, 'BIN')
OPTIONS = '-ml -2 -Y -O2 -p'
# a source with the line /* cc: BC20 */ or /* cc: TC201 */ is for an older compiler: (its command, the switches before the source's own)
OLDER = {'BC20': ('BCC', '-ml -2 -Y -p'), 'TC201': ('TCC', ''), 'TC15': ('TCC', '')}
DGROUP = 19
DATA_IN_CODE = {21: {0x0000: 0x007E, 0x0DE6: 0x0DFE, 0x162C: 0x173E}}          # tables of the assembler, by segment: from and to
WORK = os.path.join(R, 'build', 'match')
SYMBOLS = os.path.join(R, 'symbols.tsv')
SEGMENT = r'^(?:/\*|;) segment: (\d+) at ([0-9A-Fa-f]+)'
PROGRAM, DEFINE, FOLDERS = 'CPP', '', [os.path.join(R, 'src')]


def compiler_itself():
    """from now on everything here is about BCC.EXE"""
    global PROGRAM, DEFINE, DGROUP, DATA_IN_CODE, SYMBOLS, SEGMENT, FOLDERS
    bcc = os.path.join(ROOT, 'bc30', 'bcc')
    PROGRAM, DEFINE, DGROUP, DATA_IN_CODE, SYMBOLS = 'BCC', 'BCC', 8, {}, os.path.join(bcc, 'symbols.tsv')
    SEGMENT, FOLDERS = r'^(?:/\*|;) in BCC: (\d+) at ([0-9A-Fa-f]+)', FOLDERS + [os.path.join(bcc, 'src')]


def the_ide():
    """from now on everything here is about the compiler inside the IDE, BC.EXE: the same sources without the optimisations that are new in 3.0"""
    global PROGRAM, DEFINE, DGROUP, SYMBOLS, SEGMENT, OPTIONS, FOLDERS
    compiler_itself(); FOLDERS = [os.path.join(ROOT, 'bc20', 'bcc', 'src', 'rtl')] + FOLDERS + [os.path.join(ROOT, 'bc30', 'bc', 'src')]; PROGRAM, DEFINE, DGROUP, SYMBOLS = os.path.join('..', 'IDE', 'BC'), 'BCC %sDIDE', 76, os.path.join(ROOT, 'bc30', 'bc', 'symbols.tsv')
    SEGMENT, OPTIONS = r'^(?:/\*|;) in the IDE: (\d+) at ([0-9A-Fa-f]+)', '-ml -2 -Y -O -Z -G -p'


OWN, CC = False, None


def the_ide_itself():
    """from now on everything here is about the IDE's own files: 2.0's sources, compiled for 3.0 with 2.0's compiler"""
    global OWN, DEFINE, FOLDERS, SEGMENT, OPTIONS
    the_ide(); OWN, DEFINE = True, 'IDE %sDBC30'
    FOLDERS = [os.path.join(ROOT, *f.split('/')) for f in ('bc30/tlink/src',                   # the demangler, the heap library's client
               'bc20/bcc/src/float', 'bc30/cpp/src/float', 'bc20/td/src/float', 'bc20/bcc/src/rtl',                   # the library
               'bc20/xloader/src/loader')]                                                     # the debugger's code for real mode was in 2.0's loader BCX.EXE
    FOLDERS += [os.environ.get('IDE_SOURCES') or os.path.join(ROOT, 'bc20', 'bc', 'src'), os.path.join(ROOT, 'bc30', 'bc', 'src')]      # IDE_SOURCES: a copy, to try a change
    SEGMENT, OPTIONS = r'^(?:; )?/\* in 3\.0: (\d+) at ([0-9A-Fa-f]+)', '-ml -2 -Y -O -Z -G -p'
    OLDER['BC20'] = ('BCC', '-ml -p -Y -O -Z -d -y')


def included(path, seen):
    """the headers that a source of the IDE takes, with those that they take: [path]"""
    if not seen: included.new = b'"TREES.H"' in open(path, 'rb').read()            # a source that sees the records of 3.0's compiler
    where = [os.path.join(f, 'include') for f in FOLDERS] + [os.path.join(ROOT, 'bc30', 'cpp', 'src', 'include')] * included.new + [os.path.join(ROOT, 'bc20', 'bcc', 'src', 'include'), os.path.join(ROOT, 'toolchains', 'BC20', 'INCLUDE')]
    for name in re.findall(r'^\s*#?\s*include\s+["<]?([\w.]+)', open(path, encoding='latin1').read(), re.M | re.I):
        f = next((q for d in [os.path.dirname(path)] + where for q in (os.path.join(d, name.upper()), os.path.join(d, name.lower())) if os.path.exists(q)), None)
        if f and name.upper() not in seen: seen[name.upper()] = f; included(f, seen)
    return list(seen.values())


class Program:
    """the segments of an NE file, and where each relocated place points to"""
    def __init__(self, name=None):
        name = name or PROGRAM; b = open(os.path.join(BIN, name + '.EXE'), 'rb').read(); h = b[struct.unpack_from('<H', b, 0x3c)[0]:]
        w = lambda o: struct.unpack_from('<H', h, o)[0]
        entry, o, k = {}, w(4), 1
        while h[o]:
            count, kind = h[o], h[o + 1]; o += 2
            for _ in range(count):
                if kind == 0xff: entry[k] = (h[o + 3], struct.unpack_from('<H', h, o + 4)[0]); o += 6
                elif kind: entry[k] = (kind, struct.unpack_from('<H', h, o + 1)[0]); o += 3
                k += 1
        self.code, self.flags, self.points, self.order = {}, {}, {}, {}
        for i in range(w(0x1c)):
            at, size, flags, _ = struct.unpack_from('<4H', h, w(0x22) + 8 * i); at <<= w(0x32)
            d, m, order = b[at:at + size], {}, []
            if flags & 0x100:
                for r in range(struct.unpack_from('<H', b, at + size)[0]):
                    kind, f, off, t, x = struct.unpack_from('<BBHHH', b, at + size + 2 + 8 * r); order.append(off)
                    where = (entry[x] if t & 0xff == 0xff else (t & 0xff, x)) if f & 3 == 0 else ('import %d' % t, x)
                    while True:
                        m[off] = (kind, where); n = struct.unpack_from('<H', d, off)[0] if off + 1 < size else 0xffff
                        if f & 4 or n == 0xffff or n in m: break
                        off = n
            self.code[i + 1], self.flags[i + 1], self.points[i + 1], self.order[i + 1] = d, flags, m, order
        self.called = collections.defaultdict(set)
        for m in self.points.values():
            for kind, (s, x) in m.values():
                if kind in (3, 5): self.called[s].add(x)

    def functions(self, seg, start=0, end=None):
        d = self.code[seg]; return starts(d[:end], start, {x for x in self.called[seg]}, DATA_IN_CODE.get(seg))


def instructions(d, start, end, data=None):
    """the instructions, without the tables of the switch statements"""
    at, tables, before = start, dict(data or {}), []
    while at < end:
        if at in tables: at = tables[at]; before = []; continue
        a = Decoder(16, bytes(d[at:min(end, at + 16)]), ip=at).decode()
        if a.mnemonic == Mnemonic.INVALID: return
        if a.mnemonic == Mnemonic.JMP and a.op0_kind == OpKind.MEMORY and a.memory_base == Register.BX and a.segment_prefix == Register.CS:
            shown = a.memory_displacement & 0xffff
            for b in before[::-1]:
                if b.mnemonic == Mnemonic.CMP and b.op0_kind == OpKind.REGISTER and b.op0_register == Register.BX: tables[shown] = shown + 2 * b.immediate(1) + 2; break
                if b.mnemonic == Mnemonic.MOV and b.op0_register == Register.BX and b.op1_kind == OpKind.IMMEDIATE16: tables[b.immediate(1)] = b.immediate(1) + 2 * shown; break
        before = (before + [a])[-8:]; yield a; at += a.len


def starts(d, start=0, known=(), data=None):
    """the offsets where functions begin"""
    found, last = {start} | {x for x in known if start <= x < len(d)}, None
    for a in instructions(d, start, len(d), data):
        at = a.ip16
        if a.mnemonic == Mnemonic.CALL and a.op0_kind == OpKind.NEAR_BRANCH16 and d[at] == 0xe8 and start <= a.near_branch16 < len(d): found.add(a.near_branch16)
        if last in (Mnemonic.RET, Mnemonic.RETF, Mnemonic.IRET, Mnemonic.JMP) and (re.match(rb'\x45?\x55\x8b\xec', bytes(d[at:at + 4])) or d[at] == 0xc8 and d[at + 3:at + 4] == b'\0'): found.add(at)
        last = a.mnemonic
    return sorted(found)


def compiler(path):
    if OWN:
        if CC: return None if CC == 'BC30' else CC
        m = re.search(r'^/\* cc in 3\.0: (\w+) \*/', open(path, encoding='latin1').read(), re.M)
        return None if m and m[1] == 'BC30' else m[1] if m else 'BC20'
    if PROGRAM.endswith('IDE' + os.sep + 'BC'): return None             # all of the compiler in the IDE is from 3.0's
    m = re.search(r'^/\* cc: (\w+) \*/', open(path, encoding='latin1').read(), re.M)
    if m and m[1] not in OLDER: sys.exit('%s: no compiler %s' % (path, m[1]))
    return m[1] if m else None


def compile(path, options):
    """the object, or the compiler's messages"""
    name = os.path.splitext(os.path.basename(path))[0]; os.makedirs(WORK, exist_ok=True)
    out = tempfile.mkdtemp(prefix=name + '_', dir=WORK); copy = os.path.join(out, 'src'); os.makedirs(copy)
    files = []
    ext = os.path.splitext(path)[1].upper()
    for p, as_ in [(path, name + ext)] + [(f, os.path.basename(f).upper()) for f in included(path, {})] if OWN else [(path, name + ext)] + [(f, os.path.basename(f)) for folder in FOLDERS for f in
            sorted(glob.glob(os.path.join(folder, 'include', '*'))) + glob.glob(os.path.join(folder, os.path.basename(os.path.dirname(path)), '*.INC')) +
            [f for f in glob.glob(os.path.join(folder, os.path.basename(os.path.dirname(path)), '*.C')) if DEFINE and os.path.basename(f) != os.path.basename(path)]]:     # BCC has files that CPP has in parts
        q = os.path.join(copy, os.path.basename(p)); files.append((q, as_))
        open(q, 'wb').write(open(p, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n'))
    tools = ['TASM.EXE'] if ext == '.ASM' else ['BCC.EXE', 'TASM.EXE'] + lm.EXTENDER
    if DEFINE: options += (' /d' if ext == '.ASM' else ' -D') + DEFINE.replace('%s', '/' if ext == '.ASM' else '-').replace('/D', '/d')
    command = 'TASM %s %s.ASM > BCC.TXT' % (options, name) if ext == '.ASM' else 'BCC -c %s %s.C > BCC.TXT' % (options, name)
    stage, older = [os.path.join(BIN, f) for f in tools], None if ext == '.ASM' else compiler(path)
    if OWN and ext == '.ASM': stage = [os.path.join(os.path.dirname(lm.TC), 'BC20', 'BIN', 'TASM.EXE')]
    if older:
        command = command.replace('BCC', OLDER[older][0], 1)
        stage = [os.path.join(os.path.dirname(lm.TC), older, 'BIN', OLDER[older][0] + '.EXE'), os.path.join(os.path.dirname(lm.TC), 'BC20', 'BIN', 'TASM.EXE')]
    lm.padlib.dosrun(out, files, [command], [name + '.OBJ', 'BCC.TXT'], stage=stage, timeout=90, retries=1)
    result = lm.padlib.read(os.path.join(out, name + '.OBJ')), (lm.padlib.read(os.path.join(out, 'BCC.TXT')) or b'').decode('latin1')
    shutil.rmtree(out, ignore_errors=True)
    return result


def symbols():
    return dict(l.rstrip('\n').split('\t')[:2] for l in open(SYMBOLS) if l.strip() and l[0] != '#') if os.path.exists(SYMBOLS) else {}


place = lambda s, o: '%d:%04X' % (s, o)
FMT = Formatter(FormatterSyntax.MASM)


def align(ours, theirs, a, b):
    """the pairs of functions, in order, that have the most instructions in common: [(ours, theirs or None)]"""
    count = lambda l: collections.Counter(zip(l, l[1:] + ['']))
    x, y = [count(l) for l in a], [count(l) for l in b]
    gain = [[max(0, 2 * sum((p & q).values()) / max(1, len(l) + len(m)) - .35) * min(len(l) + len(m), 60) for q, m in zip(y, b)] for p, l in zip(x, a)]
    best = [[0] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i in range(len(a)):
        for j in range(len(b)): best[i + 1][j + 1] = max(best[i][j + 1], best[i + 1][j], best[i][j] + gain[i][j])
    out, i, j = [], len(a), len(b)
    while i:
        if j and gain[i - 1][j - 1] and best[i][j] == best[i - 1][j - 1] + gain[i - 1][j - 1]: out.append((ours[i - 1], theirs[j - 1])); i -= 1; j -= 1
        elif j and best[i][j] == best[i][j - 1]: j -= 1
        else: out.append((ours[i - 1], None)); i -= 1
    return out[::-1]


class Check:
    def __init__(self, path, program, options, earlier=None):
        self.path, self.P, self.earlier = path, program, earlier; self.name = os.path.splitext(os.path.basename(path))[0]
        text = open(path, encoding='latin1').read()
        m = re.search(SEGMENT, text, re.M)
        if not m: sys.exit(path + ': no line "segment: N at OFFSET", "in BCC: ..." or "in the IDE: ..."')
        self.seg, self.at = int(m[1]), int(m[2], 16); more = re.search(r'^(?:/\*|;) opts: (.*?) *(?:\*/|$)', text, re.M); assembler = path.upper().endswith('.ASM'); self.assembler = assembler and (not OWN or 'with tables in the code */' in text)      # the IDE's assembler files have changed since 2.0: compared as C is, but not those with tables
        if OWN: more = re.search(r'/\* opts in 3\.0: (.*?) *\*/', text) or (re.search(r'/\* opts: (.*?) *\*/', text) if assembler else None)
        elif PROGRAM.endswith('IDE' + os.sep + 'BC'): own = re.search(r'^(?:/\*|;) opts in the IDE: (.*?) *(?:\*/|$)', text, re.M); more = own or more
        if earlier: self.seg, self.at = int(earlier.next[1]), int(earlier.next[2], 16)            # the file's next code segment: /* next segment in the IDE: 163 at 052E */
        self.next = None if earlier else re.search(SEGMENT.replace(r'/\* in 3', r'/\* next segment in 3').replace(') in', ') next segment in'), text, re.M) if OWN or ') in' in SEGMENT else None
        self.object, self.log = (earlier.object, '') if earlier else compile(path, options or ('' if assembler else OLDER[compiler(path)][1] if compiler(path) else OPTIONS) + (' ' + more[1] if more else ''))
        self.names, self.problems, self.places = {}, [], {}
        if self.object: self.compare()

    def compare(self):
        o, P = fixups(self.object), self.P; self.o = o
        codes = [i for i, s in enumerate(o['segs']) if s and s[1].endswith('CODE') and (not self.earlier or s[2])]
        cs = (codes[1] if self.earlier else codes[0] if codes else None) or next(i for i, s in enumerate(o['segs']) if s and o['data'][i]); code = o['data'][cs]; self.code, self.cs = code, cs
        fx = {f['off']: f for f in o['fixups'] if f['seg'] == cs}; self.fx = fx; self.partner = {}
        plain = bytearray(code)                     # a near call of a name in another file has no address yet: not the beginning of a function
        for off in fx:
            if off and code[off - 1] == 0xe8 and fx[off]['loc'] in (1, 5): plain[off:off + 2] = b'\xff\x7f'
        if OWN and self.path.upper().endswith('.ASM') and len(code):           # equal as a whole: no need to look for the functions, and tables may stand between them
            got, want = self.both(0, len(code), self.at, self.at + len(code)); self.assembler = got == want
        ours = starts(bytes(plain), 0, {x for s, x in o['pubs'].values() if s == cs} |
                      {struct.unpack_from('<H', code, f['off'])[0] + f['disp'] for f in fx.values() if f['target'] == (0, cs) and f['loc'] == 3})
        theirs = P.functions(self.seg, self.at); image = P.code[self.seg]
        label = {x: n for n, (s, x) in o['pubs'].items() if s == cs}
        A = [(a, b) for a, b in zip(ours, ours[1:] + [len(code)])]; B = [(a, b) for a, b in zip(theirs, theirs[1:] + [len(image)])]
        # pair them in order: equal length of the lists is the usual case, otherwise by likeness
        if self.assembler:              # tables may stand between the instructions: the same bytes in the same places, cut at our public names
            ours = sorted({0} | {x for s, x in o['pubs'].values() if s == cs}); theirs = [self.at + a for a in ours]; image = image[:self.at + len(code)]
            A = [(a, b) for a, b in zip(ours, ours[1:] + [len(code)])]; B = [(self.at + a, self.at + b) for a, b in A]
        text = lambda d, l: [re.sub(r'[0-9A-F]+h|\b\d+\b', '#', FMT.format(a)) for a in instructions(d, *l)]
        pairs, j = list(zip(A, B)) if self.assembler else [], 0; BT = [] if self.assembler else [text(image, b) for b in B[:len(A) + (120 if DEFINE else 12)]]
        like = lambda t, k: difflib.SequenceMatcher(None, t, BT[k], False).ratio()
        if 'IDE' in DEFINE and not self.assembler: pairs, A = align(A, B[:len(BT)], [text(code, a) for a in A], BT), []        # functions can be missing on both sides
        for a in [] if self.assembler else A:
            t = text(code, a); best = max(range(j, min(j + 6, len(BT))), default=None, key=lambda k: like(t, k) - .05 * (k - j))
            if DEFINE and best is not None and like(t, best) < .8:       # functions that only the compiler has may stand before it
                best = max([best] + [k for k in range(j, len(BT)) if abs(len(BT[k]) - len(t)) < 12 + len(t) / 3], key=lambda k: like(t, k) - .002 * (k - j))
            pairs.append((a, B[best] if best is not None else None)); j = best + 1 if best is not None else j
        self.functions, exact, self.end = [], True, self.at
        self.partner = {x[0]: y[0] for x, y in pairs if y}
        if OWN: self.places['segment of SEGMENT ' + o['segs'][cs][0]] = str(self.seg)        # a word in the code of another file
        self.segments_in_data(cs)
        if self.seg == DGROUP and not len(code):       # only variables: the first segment that is not empty is the one in the line "segment:"
            pairs, i = [], next(i for i, s in enumerate(o['segs']) if s and s[2])
            self.learn('SEGMENT ' + o['segs'][i][0], place(self.seg, self.at)); self.end = self.at + o['segs'][i][2]
            for n, (s, x) in o['pubs'].items():
                if s == i: self.learn(n, place(self.seg, self.at + x))
        for off, f in fx.items() if self.assembler else []:             # the segments first: a function may use a variable whose segment only a later one loads
            if f['loc'] == 2 and f['target'][0] == 0 and self.at + off in P.points[self.seg]: self.learn('segment of SEGMENT ' + o['segs'][f['target'][1]][0], str(P.points[self.seg][self.at + off][1][0]))
        for (a, b), t in pairs:
            n = label.get(a, 'static_%04X' % a)
            if t is None: self.functions.append((n, a, b, None, None, False)); exact = False; continue
            if b == len(code): t = t[0], min(t[1], t[0] + b - a)        # another file may follow the last function
            got, want = self.both(a, b, t[0], t[1]); ok = got == want and (exact is False or t[0] == self.at + a)
            self.functions.append((n, a, b, t[0], t[1], ok)); self.end = max(self.end, t[0] + b - a); exact &= ok
            if ok: self.addresses(a, b, t[0], n)
        self.exact = exact and not self.problems
        if self.exact: self.data()

    def both(self, a, b, x, y):
        """our bytes and Borland's, with the addresses taken out, and a far call made near by TLINK put back"""
        g, w, at, to = bytearray(self.code[a:b]), bytearray(self.P.code[self.seg][x:max(y, x)][:b - a + 2]), 0, self.P.points[self.seg]
        for off in sorted(f for f in self.fx if a <= f < b):
            f, k = self.fx[off], off - a; size = {3: 4, 0: 1}.get(f['loc'], 2)
            if f['loc'] == 3 and w[k - 1:k + 2] == b'\x90\x0e\xe8': w[k - 1] = 0x9a
            elif (f['loc'] in (2, 3)) != (x + k in to) and f['loc'] not in (1, 5): continue          # a real difference
            g[k:k + size] = w[k:k + size] = bytes(size)
        for i in [] if self.assembler or a - x == -self.at else instructions(self.code, a, b):         # a call in the file, when a function before it has another size
            if i.mnemonic != Mnemonic.CALL or i.op0_kind != OpKind.NEAR_BRANCH16 or i.ip16 + 1 in self.fx: continue
            k = i.ip16 - a
            if w[k:k + 1] == b'\xe8' and len(w) >= k + 3 and self.partner.get(i.near_branch16) == (x + k + 3 + struct.unpack_from('<H', w, k + 1)[0]) & 0xffff: g[k + 1:k + 3] = w[k + 1:k + 3]
        for k in range(len(w)):                 # where Borland has a far address and we have none
            if x + k in to and a + k not in self.fx and len(g) > k: g[k] ^= 0xff
        return bytes(g), bytes(w[:b - a]) if len(w) >= b - a and y - x - (b - a) in (0, 1) else bytes(w)

    def segments_in_data(self, cs):
        """words of our data that are the segment of a name say where the name is"""
        image, o = self.P.code[self.seg], self.o; at = {}
        for off, f in self.fx.items():
            kind, i = f['target']
            if kind == 0 and i != cs and f['loc'] != 2 and o['segs'][i][1] == 'DATA' and self.at + off + 2 <= len(image):
                at.setdefault(i, (struct.unpack_from('<H', image, self.at + off)[0] - f['disp'] - struct.unpack_from('<H', self.code, off)[0]) & 0xffff)
        for f in o['fixups']:
            if f['seg'] in at and f['loc'] == 2 and f['target'][0] == 2 and at[f['seg']] + f['off'] in self.P.points[DGROUP]:
                self.learn('segment of ' + o['ext'][f['target'][1]], str(self.P.points[DGROUP][at[f['seg']] + f['off']][1][0]))

    def learn(self, name, where):
        known = symbols().get(name); far = known and int(known.split(':')[0]) != DGROUP
        if far and where == known.replace(known.split(':')[0], str(DGROUP), 1): where = known        # a near address of another segment: only its offset is in the code
        if self.places.setdefault(name, where) != where: self.problems.append('%s is at %s and at %s' % (name, self.places[name], where))

    def addresses(self, a, b, x, name):
        if not name.startswith('static_'): self.learn(name, place(self.seg, x))
        image, to, o = self.P.code[self.seg], self.P.points[self.seg], self.o
        for off in sorted((f for f in self.fx if a <= f < b), key=lambda f: (self.fx[f]['loc'] != 2, f)):       # segments first: they say where a far variable is
            f = self.fx[off]; k = off - a + x; kind, i = f['target']
            add = f['disp'] + (struct.unpack_from('<H', self.code, off)[0] if f['loc'] != 2 else 0)
            if f['loc'] == 3: where = to[k][1] if k in to else (self.seg, (k + 4 + struct.unpack_from('<H', image, k + 2)[0]) & 0xffff)
            elif f['loc'] == 2:
                where = (to[k][1][0], None)
            elif not f['rel']: where = (self.seg, (k + 2 + struct.unpack_from('<H', image, k)[0]) & 0xffff)
            else: where = (to[k][1] if k in to else (None, struct.unpack_from('<H', image, k)[0]))
            n = o['ext'][i] if kind == 2 else ('GROUP ' + o['groups'][i][0] if kind == 1 else 'SEGMENT ' + o['segs'][i][0])
            if where[1] is None: self.learn('segment of ' + n, str(where[0])); continue
            own = 'SEGMENT ' + o['segs'][f['frame'][1]][0] if kind == 2 and f['frame'][0] == 0 else n        # an assembler file says in which segment an external variable is
            s = where[0] if where[0] is not None else int(self.places.get('segment of ' + own, DGROUP)) if kind != 0 or o['segs'][i][1][-4:] != 'CODE' else self.seg
            self.learn(n, place(s, (where[1] - add) & 0xffff))

    def data(self):
        """the file's own variables and texts"""
        for i, s in enumerate(self.o['segs']):
            if not s or s[1].endswith('CODE') or not s[2] or i == self.cs: continue
            if OWN and not s[1] and self.path.upper().endswith('.ASM') and not any(self.o['data'][i]): continue  # SEGMENT AT: the BIOS's memory, not ours
            at = self.places.get('SEGMENT ' + s[0]); self.notes = getattr(self, 'notes', []) + ['%s %Xh bytes at %s' % (s[0], s[2], at)]
            if not at or s[1] == 'BSS': continue
            sg, off = int(at.split(':')[0]), int(at.split(':')[1], 16); d = bytearray(self.o['data'][i]); w = bytearray(self.P.code[sg][off:off + len(d)])
            for f in self.o['fixups']:
                if f['seg'] == i:
                    size = {3: 4, 0: 1}.get(f['loc'], 2); k = f['off']; kind, j = f['target']
                    if f['loc'] == 3 and off + k in self.P.points[sg]:
                        p = self.P.points[sg][off + k][1]; n = self.o['ext'][j] if kind == 2 else 'SEGMENT ' + self.o['segs'][j][0] if kind == 0 else 'GROUP'
                        self.learn(n, place(p[0], (p[1] - struct.unpack_from('<H', self.o['data'][i], k)[0] - f['disp']) & 0xffff))
                    elif f['loc'] in (1, 5) and kind != 1 and k + 2 <= len(w):         # a near address, and its name has one place, too
                        n = self.o['ext'][j] if kind == 2 else 'SEGMENT ' + self.o['segs'][j][0]; code = kind == 0 and self.o['segs'][j][1].endswith('CODE')
                        self.learn(n, place(self.seg if code else int(self.places.get('segment of ' + n, DGROUP)), (struct.unpack_from('<H', w, k)[0] - struct.unpack_from('<H', self.o['data'][i], k)[0] - f['disp']) & 0xffff))
                    d[k:k + size] = w[k:k + size] = bytes(size)
            if d != w: self.problems.append('%s differs at +%X' % (s[0], next((q for q in range(len(d)) if d[q:q + 1] != w[q:q + 1]))))
        self.exact = not self.problems

    plain = False

    def show(self, which):
        for n, a, b, x, y, ok in self.functions:
            if ok or x is None or which not in ('all', n): continue
            by = {w: q for q, w in list(self.places.items()) + list(symbols().items())}; to = self.P.points[self.seg]
            def label(f, off):          # where our address goes, as a name
                kind, i = f['target']; q = self.o['ext'][i] if kind == 2 else self.o['segs'][i][0] if kind == 0 else 'GROUP'; where = symbols().get(q, self.places.get(q))
                add = f['disp'] + (struct.unpack_from('<H', self.code, off)[0] if f['loc'] != 2 else 0)
                return (name_at(by, int(where.split(':')[0]), (int(where.split(':')[1], 16) + add) & 0xffff) if where and add else q + ('+%X' % add if add else ''))
            def listing(d, lo, hi, ours):
                l, tail = [], []
                for i in instructions(d, lo, hi):
                    t = FMT.format(i); at = i.ip16; k = i.len
                    if i.op_count and i.op0_kind == OpKind.NEAR_BRANCH16:
                        t = re.sub(r'(short |near ptr )?[0-9A-F]+h?$', lambda m: 'L%X' % ((i.near_branch16 - lo) & 0xffff) if lo <= i.near_branch16 < hi and i.mnemonic != Mnemonic.CALL else 'near ' + (by.get(place(self.seg, i.near_branch16), place(self.seg, i.near_branch16)) if not ours else 'our %X' % i.near_branch16), t)
                        if ours and i.mnemonic == Mnemonic.CALL:
                            f = self.fx.get(at + 1); m = [x for x in self.functions if x[1] == i.near_branch16]
                            t = 'call near ' + (label(f, at + 1) if f else (by.get(place(self.seg, m[0][3]), place(self.seg, m[0][3])) if m and m[0][3] is not None else '?'))
                    for p in range(at, at + k):
                        if ours and p in self.fx and i.mnemonic != Mnemonic.CALL or ours and p in self.fx and d[at] == 0x9a or ours and p in self.fx and d[at] == 0xff:
                            f = self.fx[p]; kind, x = f['target']
                            if kind == 0 and self.o['segs'][x][1].endswith('CODE'): t = 'call far ' + place(self.seg, self.at + struct.unpack_from('<H', self.code, p)[0]) if d[at] == 0x9a else re.sub(r'\[bx\+[0-9A-F]+h\]', 'table', t); continue
                            t = 'call far ' + label(f, p) if d[at] == 0x9a else re.sub(r'(ds:)?\[(bx|si|di)?\+?([0-9A-F]+h?)?\]' if '[' in t else r'\b[0-9A-F]+h?$', lambda m: '[%s%s]' % (m[2] + '+' if m[2] else '', label(f, p)) if '[' in m[0] else label(f, p), t)
                        elif not ours and p in to: t = ('call far ' if d[at] == 0x9a else t + ' ; ') + name_at(by, *to[p][1])
                    if not ours:
                        m = re.search(r'ds:\[([0-9A-F]+)h?\]|(?<=cs:\[bx\+)[0-9A-F]+h|\[(bx|si|di)\+([0-9A-F]{3,})h\]', t)
                        if m and i.segment_prefix == Register.CS: t = t[:m.start()] + 'table' + t[m.end():]
                        elif m and not t.startswith('call far') and 'es:' not in t: t = t[:m.start()] + '[%s%s]' % (m[2] + '+' if m[2] else '', name_at(by, DGROUP, int(m[1] or m[3], 16))) + t[m.end():]
                        elif l and l[-1] == 'push ds' and re.match(r'push [0-9A-F]+h?$', t) and int(t[5:].rstrip('h'), 16) > 7: t = 'push ' + name_at(by, DGROUP, int(t[5:].rstrip('h'), 16))
                    l.append(t)
                return re.sub(r'nop\npush cs\ncall near', 'call far', '\n'.join(l)).split('\n')
            print('---- %s, Borland\'s at %s' % (n, place(self.seg, x)))
            borland, ours = listing(self.P.code[self.seg], x, y, False), listing(self.code, a, b, True); known = symbols()
            for name in {n for n in self.o['ext'] if n and n not in known}: known.pop(name, None)
            key = lambda l: re.sub(r'\b(%s|\d+:[0-9A-F]{4})(\+[0-9A-F]+)?(?!\w)' % '|'.join(re.escape(n) for n in self.o['ext'] if n and n not in known) if any(n and n not in known for n in self.o['ext']) else r'\d+:[0-9A-F]{4}', '@', re.sub(r'\bL[0-9A-F]+$', 'L', l))
            if self.plain: key = lambda l: re.sub(r'\[((?:bx|si|di)\+)?[^\]]*[A-Z_:]{3}[^\]]*\]|\[((?:bx|si|di)\+)?\d+:[0-9A-F]+(?:\+[0-9A-F]+)?\]|\b\d+:[0-9A-F]{4}\b|\b0?[0-9A-F]{4}h\b|\b_?[A-Z][A-Z_0-9@]{3,}(?:\+[0-9A-F]+)?|(?<=call far ).*|(?<=call near ).*',
                                                   lambda m: '[%s@]' % (m[1] or m[2] or '') if m[0][0] == '[' else '@', re.sub(r'\bL[0-9A-F]+$', 'L', l.replace('SEGMENT ', '')))
            for group in difflib.SequenceMatcher(None, [key(l) for l in borland], [key(l) for l in ours], False).get_grouped_opcodes(3):
                print('@@ %d' % group[0][1])
                for tag, i1, i2, j1, j2 in group:
                    if tag == 'equal': print('\n'.join('  ' + l for l in borland[i1:i2])); continue
                    for l in borland[i1:i2]: print('- ' + l)
                    for l in ours[j1:j2]: print('+ ' + l)


def name_at(symbols_by_place, s, o):
    for back in range(0, 64):
        n = symbols_by_place.get(place(s, o - back))
        if n: return n + ('+%X' % back if back else '')
        if s != DGROUP: break
    return place(s, o)


def borland(P, what):
    """a listing of part of the program, with names, texts and the tables of switch statements"""
    m = re.match(r'(\d+)(?::([0-9A-Fa-f]+)(?:-([0-9A-Fa-f]+))?)?$', what); seg = int(m[1]); d = P.code[seg]; to = P.points[seg]; funcs = P.functions(seg)
    lo = int(m[2] or '0', 16); hi = int(m[3], 16) if m[3] else min([f for f in funcs if f > lo], default=len(d)) if m[2] else len(d)
    by = {w: n for n, w in symbols().items()}; dg = P.code[DGROUP]; ins = list(instructions(d, lo, hi, DATA_IN_CODE.get(seg))); covered = {k for i in ins for k in range(i.ip16, i.ip16 + i.len)}
    targets = {i.near_branch16 for i in ins if i.op_count and i.op0_kind == OpKind.NEAR_BRANCH16}; tables = {}
    for n, i in enumerate(ins):
        if i.mnemonic != Mnemonic.JMP or i.op0_kind != OpKind.MEMORY or i.segment_prefix != Register.CS: continue
        t = i.memory_displacement & 0xffff; values = None
        for b in ins[max(0, n - 8):n][::-1]:
            if b.mnemonic == Mnemonic.MOV and b.op0_register == Register.BX and b.op1_kind == OpKind.IMMEDIATE16:
                at = b.immediate(1); values = [struct.unpack_from('<H', d, at + 2 * k)[0] for k in range(t // 2)]; t += at; break
            if b.mnemonic == Mnemonic.CMP and b.op0_register == Register.BX: values = list(range(b.immediate(1) + 1)); break
        if values is None: continue
        cases = collections.defaultdict(list)
        for k, v in enumerate(values): cases[struct.unpack_from('<H', d, t + 2 * k)[0]].append('%X' % v)
        tables[i.ip16] = '   '.join('%s->%04X' % (','.join(v), x) for x, v in sorted(cases.items())); targets |= set(cases)
    for n, i in enumerate(ins):
        at = i.ip16; t = FMT.format(i)
        if at in funcs: print('\n---- %s %s' % (place(seg, at), by.get(place(seg, at), '')))
        note = [name_at(by, *to[p][1]) for p in range(at, at + i.len) if p in to]
        if d[at] == 0x9a: t, note = 'call far ' + note[0], []
        elif d[at] == 0xe8: t = 'call near ' + by.get(place(seg, i.near_branch16), place(seg, i.near_branch16))
        m = re.search(r'ds:\[([0-9A-F]+)h?\]|\[(?:bx|si|di)\+([0-9A-F]{3,})h\]', t)
        if m and 'es:' not in t and 'cs:' not in t: note.append(name_at(by, DGROUP, int(m[1] or m[2], 16)))
        if n and d[ins[n - 1].ip16] == 0x1e and re.match(r'push [0-9A-F]+h?$', t) and i.immediate(0) & 0xffff > 7:
            v = i.immediate(0) & 0xffff; s = dg[v:v + 40].split(b'\0')[0]; note.append(name_at(by, DGROUP, v) + (' ' + repr(s.decode('latin1')) if s and all(31 < c < 127 or c in (9, 10, 13) for c in s) else ''))
        if at in tables: note.append('index or value in hex, place: ' + tables[at])
        print('%s%04X  %s%s' % ('>' if at in targets else ' ', at, t, '   ; ' + ', '.join(note) if note else ''))


def main():
    p = argparse.ArgumentParser(); p.add_argument('files', nargs='*'); p.add_argument('--all', action='store_true'); p.add_argument('--dis'); p.add_argument('--list'); p.add_argument('--opts'); p.add_argument('--update', action='store_true'); p.add_argument('-j', type=int, default=6); p.add_argument('--bcc', action='store_true'); p.add_argument('--ide', action='store_true'); p.add_argument('--cc', help='with --own: this compiler, BC20 or BC30'); p.add_argument('--own', action='store_true', help="the IDE's own files"); p.add_argument('--plain', action='store_true'); p.add_argument('--parts', action='store_true', help='with --update: also the names from equal functions of a file that is not equal')
    a = p.parse_args()
    if a.bcc: compiler_itself()
    if a.ide: the_ide()
    if a.own: the_ide_itself()
    global CC
    CC = a.cc
    Check.plain = a.plain
    if a.list: borland(Program(), a.list); return 0
    have = {}
    for d, _, fs in [x for folder in FOLDERS for x in os.walk(folder)]:
        for f in fs:
            n, path = os.path.splitext(f)[0].upper(), os.path.join(d, f)
            if f.upper().endswith(('.C', '.ASM')) and (n not in have or not OWN or re.search(SEGMENT, open(path, encoding='latin1').read(), re.M)): have[n] = path       # two programs can have a file of one name: the one with a place in the IDE
    if a.all:                       # not the files that only order the link, and not those with only data: bc30/bc/tools/datacheck.py compares them
        texts = {n: open(f, encoding='latin1').read() for n, f in have.items()}
        have = {n: f for n, f in have.items() for m in [re.search(SEGMENT, texts[n], re.M)] if m and not ('IDE' in PROGRAM and (int(m[1]) == DGROUP or '@OVYDATA' in texts[n][:600] or '; only data' in texts[n][:600]))}
    names = sorted(have) if a.all else [os.path.splitext(os.path.basename(f))[0].upper() for f in a.files]
    for n in names:
        if n not in have: sys.exit('no source ' + n)
    P, bad, known = Program(), 0, symbols()
    def checks(n):
        c = Check(have[n], P, a.opts)
        return [c, Check(have[n], P, a.opts, c)] if c.next and c.object else [c]
    for c in (c for l in ThreadPoolExecutor(a.j).map(checks, names) for c in l):
        if not c.object: print('%-9s does not compile\n%s' % (c.name, c.log)); bad += 1; continue
        if 'Warning' in c.log: print('\n'.join(l for l in c.log.split('\n') if 'Warning' in l))
        places = {n: w for n, w in c.places.items() if not re.match('segment of|SEGMENT|GROUP', n)}
        conflicts = ['%s is at %s here, in symbols.tsv at %s' % (n, w, known[n]) for n, w in sorted(places.items()) if n in known and known[n] != w]
        other = {w: n for n, w in known.items()}; conflicts += ['%s is %s in symbols.tsv' % (n, other[w]) for n, w in sorted(places.items()) if n not in known and w in other]
        good = sum(f[5] for f in c.functions); whole = c.exact and not conflicts; bad += not whole
        print('%-9s %s %d:%04X-%04X  %d of %d functions%s%s' % (c.name, 'EQUAL ' if whole else 'differs', c.seg, c.at, c.end, good, len(c.functions), '' if whole else ', ', '' if whole else
              ' '.join(n if x is not None else n + '(?)' for n, _, _, x, _, ok in c.functions if not ok)))
        for l in c.problems + conflicts: print('   ', l)
        if not a.all: print('   ', '; '.join(getattr(c, 'notes', [])))
        new = {n: w for n, w in places.items() if n not in known}
        if new and not a.all: print('    new names:', ' '.join('%s=%s' % x for x in sorted(new.items(), key=lambda x: x[1])))
        if a.dis: c.show(a.dis)
        if a.update and (whole or a.parts) and not conflicts and new:
            with open(SYMBOLS, 'a+') as f:
                fcntl.flock(f, fcntl.LOCK_EX); f.seek(0); text = f.read(); all_ = dict(l.split('\t')[:2] for l in text.splitlines() if l and l[0] != '#'); all_.update(new); known = all_
                f.seek(0); f.truncate(); f.write('# name\tsegment:offset in %s.EXE (%d is DGROUP)\n' % (os.path.basename(PROGRAM), DGROUP) + ''.join('%s\t%s\n' % x for x in sorted(all_.items(), key=lambda x: (int(x[1].split(':')[0]), x[1], x[0]))))
    return 1 if bad else 0


if __name__ == '__main__': sys.exit(main())
