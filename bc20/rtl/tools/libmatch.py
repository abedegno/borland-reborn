"""Compile run-time library sources and compare them with Borland C++ 2.0's libraries, or with Turbo
C++ 1.01's or Borland C++ 3.0's, byte for byte.

    ../../.venv/bin/python tools/libmatch.py lib/STRING/STRCPY.C ...   compare these sources
        [--models schml]   only these memory models
        [--dis]            show the first differing model's code, ours beside the library's
        [--opts "..."]     try these switches instead of the source's
        --dump LIBRARY MODULE ...  what the library's modules hold (LIBRARY: C, MATH, EMU ...)
        [--tc101]          compare with Turbo C++ 1.01's libraries
        [--bc30]           compare with Borland C++ 3.0's
        [--windows]        with --bc30: its libraries for Windows, CW and MATHW
        [--dll]            with --bc30: CRTLDLL, for programs that use the DLL BC30RTL
        [-j N]             DOS sessions at once (default 4)
    ../../.venv/bin/python tools/libmatch.py --all        every source under lib/, with a summary

A source gives its build in comments near its top:
    /* module: STRCPY */            the library module (default: the file's name)
    /* opts: -O -Z -G */            BCC's switches besides -c, the memory model and SEGMENTS
    /* library: C */                C (C?.LIB, the default), MATH, OLDSTRM, CWIN, or a library with no
                                    model in its name: EMU, FP87, OVERLAY, GRAPHICS
    /* models: s c m l h */         the models it is in (default: all five; CWIN: s c m l)
    /* windows: -W -O -Z */        the source is in CWIN?.LIB too, compiled with BC 2.0 and these switches
    /* cc: TC101 */                 the compiler's directory in toolchains/: BC20, or TC101 (Turbo
                                    C++ 1.01), which is the default for MATH: Borland took that
                                    library over from Turbo C++ and did not compile it again
    /* opts101: -O -Z */            the switches for Turbo C++ 1.01's library, where they are others
    /* cc101: TC201 */              the compiler for it, if it is not Turbo C++ 1.01's: GRAPHC has Turbo C 2.01's
What is different in Turbo C++ 1.01 is under TC101 in the sources. A directory lib/*/tc101 holds what
only that version has; a file there takes the place of the one with the same name above it. Its
OVERLAY.LIB and GRAPHICS.LIB get Turbo Assembler 1.01, the other libraries 2.51.
What is different in Borland C++ 3.0 is under BC30, and in directories lib/*/bc30. Its library was made with -O1 (MATH with -O -Z) where 2.0's
has -O -Z. A source that had something else says so:
    /* opts30: -O1 -k- */           the switches for Borland C++ 3.0's library
    /* cc30: BC20 */                the compiler, if it is not 3.0's
    /* models30: s c m l h */       the models, where they are others
    /* comments30: utime.c 1991-11-06 17:49:34 */   TLIB keeps the comment records, and they have the source's name and time
    /* versions: BC20 */            the source is not used for the other versions
Its libraries for Windows, CW?.LIB and MATHW?.LIB, are whole libraries, not additions as 2.0's CWIN?.LIB. A
module's source is the first there is of lib/win/bc30, lib/win, lib/*/bc30 and lib/*. C is compiled as for DOS
with -WE, and assembled modules are the same as for DOS, unless the source says so:
    /* windows30: -WE -O1 */        all the switches
    /* winmodule30: NAME */         the module's name in these libraries
    /* winmodels30: s c m l */      the models
CRTLDLL.LIB has the same sources, compiled with -D_RTLDLL -D_BUILDRTLDLL as well, for what is not in the DLL:
    /* dll30: -WDE -O1 */           the other switches, where they are not those for Windows; the module has no
                                    comment records there
The DLL itself, BC30RTL.DLL, has the same sources, too, and those in lib/dll; tools/rtldll.py builds it. C is compiled
with -WD and C++ with -WDE, unless the source says so:
    /* rtldll30: -WDE -O1 */        the switches besides -D_RTLDLL -D_BUILDRTLDLL
An assembler source has the same in `;` comments; TASM gets /MX and /D__SMALL__ and so
on, and can include RULES.ASI (the macros and model symbols Borland ships in STARTUP). lib/include
is searched before Borland's INCLUDE.

Each source is compiled in every model with Borland's own tools and put in a library with TLIB,
as Borland did (TLIB drops the compiler's comment records), and the module read back must be the
library's, every byte: code, data, segments, public and external names, relocations. Where it is
not, the report says which part differs. A module is reported as SAME LINK when only the object
file's own arrangement differs (comment records, where data records are cut, the order of names or
of relocations): TLINK makes the same program from both. OVERLAY.LIB has such modules, because
Borland assembled it with Turbo Assembler 1.01, which is not in Borland C++ 2.0."""
import argparse, os, re, shutil, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ROOT = os.path.abspath(os.path.join(R, '..', '..'))
sys.path[:0] = [os.path.join(R, '..', 'tools'), os.path.join(ROOT, 'scripts')]
import padlib
import interim_rtl as rtl

# the DOS sessions here use DEL, which Exhume's emu2 backend cannot run: leave the choice to it without emu2
os.environ.pop('EXHUME_EMU2', None)
if os.environ.get('EXHUME_DOS') == 'emu2': del os.environ['EXHUME_DOS']

TC = os.path.join(ROOT, 'toolchains', 'BC20')
WORK = os.path.join(R, 'build', 'libmatch')
MODELS = {'s': 'SMALL', 'c': 'COMPACT', 'm': 'MEDIUM', 'l': 'LARGE', 'h': 'HUGE'}
# the library's code is all in _TEXT, and the huge model's data in _DATA, class DATA
SEGMENTS = ('-zC_TEXT', '-zC_TEXT -zR_DATA -zTDATA')
KINDS = {0x80: 'THEADR', 0x88: 'COMENT', 0x8A: 'MODEND', 0x8C: 'EXTDEF', 0x90: 'PUBDEF', 0x96: 'LNAMES', 0x98: 'SEGDEF',
         0x9A: 'GRPDEF', 0x9C: 'FIXUPP', 0xA0: 'LEDATA', 0xA2: 'LIDATA', 0xB0: 'COMDEF', 0xB4: 'LEXTDEF', 0xB6: 'LPUBDEF'}
MODEL_LIBRARIES = ('C', 'MATH', 'OLDSTRM', 'CWIN', 'CW', 'MATHW')       # one for each memory model
COMPILERS = {'BC20': 'BCC', 'BC30': 'BCC', 'TC101': 'TCC', 'TC201': 'TCC'}       # {directory in toolchains/: command}
_libs = {}
OLD = ''                        # 'TC101' when Turbo C++ 1.01's libraries are the ones to match
NEW = ''                        # 'BC30' when Borland C++ 3.0's are
# what 3.0's BCC needs beside it
EXTENDER = ['DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL']


def old_version():
    """from here on, match the libraries of Turbo C++ 1.01"""
    global OLD, TC, WORK
    OLD, TC, WORK = 'TC101', os.path.join(ROOT, 'toolchains', 'TC101'), os.path.join(R, 'build', 'libmatch101')
    if not os.path.isdir(os.path.join(TC, 'LIB')):
        sys.exit('no toolchains/TC101: run scripts/setup-toolchains.py with --tc101 (docs/SETUP.md)')


def new_version():
    """from here on, match the libraries of Borland C++ 3.0"""
    global NEW, TC, WORK
    NEW, TC, WORK = 'BC30', os.path.join(ROOT, 'toolchains', 'BC30'), os.path.join(R, 'build', 'libmatch30')
    if not os.path.isdir(os.path.join(TC, 'LIB')):
        sys.exit('no toolchains/BC30: run scripts/setup-toolchains.py with --bc30 (docs/SETUP.md)')


def switches30(opts, lib):
    """2.0's switches for a module as 3.0's library has them"""
    o = opts.split()
    if '-O' in o and '-Z' in o and lib != 'MATH':
        o = ['-O1' if x == '-O' else x for x in o if x != '-Z']
    if lib == 'MATH' and '-B' in o and '-Tm2' not in o: o.insert(1, '-Tm2')
    return ' '.join(o)


def windows30(opts):
    """the switches of 3.0's library for DOS as its library for Windows has them"""
    return ' '.join(['-WE'] + [x for x in opts.split() if x not in ('-ms', '-WE')])


def imports(d):
    """is this module an import record, for a function in a DLL?"""
    return any(k == 0x88 and b[1:3] == b'\xa0\x01' for k, b in records(d))


def library(name):
    if name not in _libs:
        path = os.path.join(TC, 'LIB', name + '.LIB')
        _libs[name] = dict(rtl.lib_modules(path)) if os.path.exists(path) else {}       # 3.0 has no OLDSTRM
    return _libs[name]


class Source:
    def __init__(self, path, opts=None, windows=False):
        self.path = os.path.abspath(path)
        self.text = None                # a source made here: its text
        self.comments = None
        head = open(path, encoding='latin1').read(4000)
        def field(k, default):
            m = re.search(r'(?:/\*|;|//)\s*%s:\s*(.*?)\s*(?:\*/|$)' % k, head, re.M)
            return m[1].strip() if m else default
        self.stem, self.ext = os.path.splitext(os.path.basename(path).upper())
        self.module = field('module', self.stem)
        self.windows = field('windows', None)
        self.versions = field('versions', 'BC20 BC30 TC101').split()
        own = field('opts101', None) if OLD else None
        self.opts = opts if opts is not None else self.windows if windows else field('opts', '') if own is None else own
        self.lib = 'CWIN' if windows else field('library', 'C')
        self.models = 'scml' if windows else field('models', 's c m l' if self.lib == 'CWIN' else 's c m l h').replace(' ', '')
        self.cc = 'BC20' if windows else field('cc', 'TC101' if self.lib == 'MATH' else 'BC20')
        if OLD: self.cc = field('cc101', OLD)
        self.tasm = 'TASM101' if self.lib in ('GRAPHICS', 'OVERLAY') else 'BC20'         # (for 1.01's libraries)
        if NEW:
            self.models = field('models30', self.models).replace(' ', '')
            self.comments = field('comments30', None)
            if opts is None and not windows: self.opts = field('opts30', None) or (self.opts if self.ext == '.ASM' else switches30(self.opts, self.lib))
            self.cc, self.tasm = field('cc30', 'BC30'), field('tasm30', 'BC30')
            if windows:             # 3.0 has whole libraries for Windows
                self.module = field('winmodule30', self.module)
                if self.module != self.stem and field('winmodule30', None): self.stem = self.module     # two sources of one name can be in a session
                self.lib = 'MATHW' if self.module in library('MATHWS') and self.module not in library('CWS') else 'CW'
                self.models = field('winmodels30', 'scml').replace(' ', '')
                if opts is None:
                    self.opts = field('windows30', None) or (field('opts', '') if self.ext == '.ASM' else
                                                             windows30(field('opts30', None) or switches30(field('opts', ''), field('library', 'C'))))
                if windows == 'rtldll':
                    self.lib, self.models, self.comments = 'BC30RTL', 'l', None
                    if self.ext == '.ASM':
                        if '_BUILDRTLDLL' in head: self.opts = (self.opts + ' /D_BUILDRTLDLL').strip()
                    else:
                        o = self.opts.replace('-WE', '-WDE' if self.ext == '.CPP' else '-WD').replace('-Vs', '')
                        self.opts = (field('opts', '') if field('library', '') == self.lib else field('rtldll30', o)) + ' -D_RTLDLL -D_BUILDRTLDLL'
                        if os.sep + 'iostream' + os.sep in self.path: self.opts += ' -zC_TEXTA'
                if windows == 'dll':
                    self.lib, self.models = 'CRTLDLL', 'l'
                    if field('dll30', None): self.comments = None
                    if self.ext != '.ASM':
                        self.opts = field('dll30', self.opts) + ' -D_RTLDLL -D_BUILDRTLDLL'
                        if os.path.basename(os.path.dirname(path)) == 'iostream': self.opts += ' -zC_TEXTA'
        if self.cc not in COMPILERS: sys.exit('%s: cc: must be one of %s' % (path, ', '.join(COMPILERS)))

    def library(self, model):
        return self.lib + (model.upper() if self.lib in MODEL_LIBRARIES else '')


class Stub(Source):
    """one of the modules made from lib/win/NOTIMP.LST; it is the same in every model"""
    def __init__(self, path, number, function, dll=False):
        self.comments = None
        self.path, self.ext = os.path.abspath(path), '.ASM'
        self.stem = self.module = 'NOTIMP%c%c' % (65 + number // 26, 65 + number % 26)
        self.text = '\tINCLUDE\tNOTIMP.INC\r\n\tNotImp\t%s\r\n\tEND\r\n' % function
        self.opts, self.lib, self.models, self.cc, self.windows = '', 'CW' if NEW else 'CWIN', 'scml', NEW or 'BC20', None
        self.tasm = NEW or 'BC20'
        if dll: self.lib, self.models = 'CRTLDLL', 'l'


def stubs(path, dll=False):
    names = [l.strip() for l in open(path) if l.strip() and l[0] != ';']
    return [Stub(path, i, n, dll) for i, n in enumerate(names)]


def records(d):
    out, p = [], 0
    while p + 3 <= len(d):
        n = d[p + 1] | d[p + 2] << 8
        out.append((d[p], bytes(d[p + 3:p + 2 + n])))
        p += 3 + n
        if out[-1][0] == 0x8A: break
    return out


def code(recs, segment=1):
    """the bytes of one segment, and the offsets fixups write"""
    data, fix, last = bytearray(), set(), 0
    for k, b in recs:
        if k in (0xA0,) and b[0] == segment:
            last = b[1] | b[2] << 8
            data.extend(bytes(max(0, last - len(data))))       # a gap: uninitialized bytes
            data[last:last + len(b) - 3] = b[3:]
        elif k in (0xA0, 0xA2): last = None
        elif k == 0x9C and last is not None:
            i = 0
            while i < len(b):
                if not b[i] & 0x80:
                    method = b[i] >> 2 & 7
                    i += 1
                    if not (b[i - 1] & 0x40 and method >= 4): i += 1 + (b[i] >> 7)
                    continue
                off = last + ((b[i] & 3) << 8 | b[i + 1])
                loc = b[i] >> 2 & 15
                fix.update(range(off, off + {0: 1, 1: 2, 2: 2, 3: 4, 5: 2}.get(loc, 2)))
                fd = b[i + 2]; i += 3
                if not fd & 0x80 and (fd >> 4 & 7) < 3: i += 1 + (b[i] >> 7)
                if not fd & 8: i += 1 + (b[i] >> 7)
                if not fd & 4: i += 2
    return bytes(data), fix


def compare(ours, theirs):
    """'' when the modules are the same, else what differs"""
    a, b = records(ours), records(theirs)
    if a == b: return ''
    ca, cb = code(a), code(b)
    what = []
    if ca[0] != cb[0]:
        n = sum(x != y for x, y in zip(ca[0], cb[0])) + abs(len(ca[0]) - len(cb[0]))
        at = next((i for i, (x, y) in enumerate(zip(ca[0], cb[0])) if x != y), min(len(ca[0]), len(cb[0])))
        what.append('code %d/%d bytes, %d differ from +%X' % (len(ca[0]), len(cb[0]), n, at))
    for k in sorted({k for k, _ in a + b}):
        if [x for x in a if x[0] == k] != [x for x in b if x[0] == k] and not (k == 0xA0 and what):
            what.append(KINDS.get(k, '%02X' % k))
    return ', '.join(what) or 'record order'


def content(recs):
    """what TLINK takes from a module, whatever the arrangement of its records"""
    ln, segs, groups, ext, data, fix, pub, other, th, last = [''], [''], [''], [''], {}, set(), set(), [], {}, None
    def index(b, i): return (b[i], i + 1) if b[i] < 0x80 else ((b[i] & 127) << 8 | b[i + 1], i + 2)
    def block(b, i):
        """a repeated data block: (its bytes, the next one's place)"""
        n, m = b[i] | b[i + 1] << 8, b[i + 2] | b[i + 3] << 8
        i += 4
        if m == 0: return bytes(b[i + 1:i + 1 + b[i]]) * n, i + 1 + b[i]
        out = b''
        for _ in range(m):
            x, i = block(b, i); out += x
        return out * n, i
    for k, b in recs:
        if k == 0x96: ln += names([(k, b)], k)
        elif k == 0x98:
            i = 1 + (3 if b[0] >> 5 == 0 else 0)
            length = b[i] | b[i + 1] << 8
            n, j = index(b, i + 2); c, j = index(b, j); o, j = index(b, j)
            segs.append((ln[n], ln[c], ln[o], b[0], bytes(b[1:i]), length))
        elif k == 0x9A:
            n, i = index(b, 0); g = []
            while i < len(b):
                x, i = index(b, i + 1); g.append(segs[x][0])
            groups.append((ln[n], tuple(g)))
        elif k in (0x8C, 0xB4):
            i = 0
            while i < len(b): ext.append(bytes(b[i + 1:i + 1 + b[i]])); i += 2 + b[i]
        elif k in (0x90, 0xB6):
            g, i = index(b, 0); x, i = index(b, i); frame = b''
            if x == 0: frame = bytes(b[i:i + 2]); i += 2
            while i < len(b):
                n = bytes(b[i + 1:i + 1 + b[i]]); i += 1 + b[i]
                pub.add((k, groups[g], segs[x], frame, n, b[i] | b[i + 1] << 8)); i += 3
        elif k in (0xA0, 0xA2):
            x, i = index(b, 0); at = b[i] | b[i + 1] << 8; i += 2
            last = (x, at)
            if k == 0xA0: d = bytes(b[i:])
            else:
                d = b''
                while i < len(b):
                    y, i = block(b, i); d += y
            data.setdefault(x, {}).update(enumerate(d, at))
        elif k == 0x9C:
            i = 0
            what = lambda m, x: (segs if m == 0 else groups if m == 1 else ext)[x] if m < 3 else x
            while i < len(b):
                c = b[i]
                if not c & 0x80:
                    m, x = c >> 2 & 7, None; i += 1
                    if not c & 0x40 or m < 3: x, i = index(b, i)
                    th[c >> 6 & 1, c & 3] = (m & 3 if not c & 0x40 else m), x
                    continue
                at = last[1] + ((c & 3) << 8 | b[i + 1]); fd = b[i + 2]; i += 3
                if fd & 0x80: fm, fx = th[1, fd >> 4 & 3]
                else:
                    fm, fx = fd >> 4 & 7, None
                    if fm < 3: fx, i = index(b, i)
                if fd & 8: tm, tx = th[0, fd & 3]
                else:
                    tm = fd & 3; tx, i = index(b, i)
                disp = 0
                if not fd & 4: disp = b[i] | b[i + 1] << 8; i += 2
                frame = what(fm, fx) if fm < 3 else segs[last[0]] if fm == 4 else what(tm, tx)
                fix.add((last[0], at, c >> 2 & 31, 0 if fm == 5 else fm, frame, tm, what(tm, tx), disp))
        elif k not in (0x80, 0x88): other.append((k, b))
    return segs, sorted(groups[1:]), sorted(ext[1:]), data, fix, pub, other


def same_link(ours, theirs):
    return content(records(ours)) == content(records(theirs))


def names(recs, kind):
    out = []
    for k, b in recs:
        if k != kind: continue
        i = 0
        while i < len(b): out.append(b[i + 1:i + 1 + b[i]].decode('latin1')); i += 1 + b[i] + (1 if kind == 0x8C else 0)
    return out


def disassemble(d):
    from iced_x86 import Decoder, Formatter, FormatterSyntax
    recs = records(d)
    data, fix = code(recs)
    ext = names(recs, 0x8C)
    f = Formatter(FormatterSyntax.MASM)
    out, full = [], []
    for ins in Decoder(16, data, ip=0):
        full.append((ins.ip, f.format(ins), ins.len))
        mark = ' *' if any(o in fix for o in range(ins.ip, ins.ip + ins.len)) else ''
        out.append((ins.ip, f.format(ins) + mark))
    return out, ext, full


def side_by_side(ours, theirs):
    import difflib
    a, ea, _ = disassemble(ours); b, eb, _ = disassemble(theirs)
    rel = lambda l: [re.sub(r'^(j\w+|loop\w*) .*', r'\1', t) for _, t in l]
    lines = []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, rel(a), rel(b), False).get_opcodes():
        for k in range(max(i2 - i1, j2 - j1)):
            l = '%04X %s' % a[i1 + k] if i1 + k < i2 else ''
            r = '%04X %s' % b[j1 + k] if j1 + k < j2 else ''
            lines.append('%s %-44s| %s' % (' ' if op == 'equal' else '*', l, r))
    lines.append('externals: ours %s | library %s' % (ea, eb))
    return '\n'.join(lines)


def dump(name, lib, models):
    """what the library's module holds, model by model"""
    for m in models:
        d = library(lib + (m.upper() if lib in MODEL_LIBRARIES else '')).get(name)
        if d is None: print('%s: not in model %s' % (name, m)); continue
        r = records(d); ln = [''] ; [ln.extend(names(r[i:i + 1], 0x96)) for i in range(len(r)) if r[i][0] == 0x96]
        ln = ln[1:]
        compiled = any(k == 0x96 and b.startswith(b'\0\5_TEXT\4CODE') for k, b in r)
        print('==== %s, model %s: %s' % (name, m, 'compiled' if compiled else 'assembled'))
        segs = []
        for k, b in r:
            if k == 0x98:
                a, i = b[0], 1 + (3 if b[0] >> 5 == 0 else 0)
                segs.append(ln[b[i + 2] - 1]); print('segment %d %s class %s length %Xh acbp %02X' % (len(segs), segs[-1], ln[b[i + 3] - 1], b[i] | b[i + 1] << 8, a))
            elif k in (0x90, 0xB6):
                g, sg, i = b[0], b[1], 2 + (2 if b[1] == 0 else 0)
                while i < len(b):
                    n = b[i + 1:i + 1 + b[i]].decode('latin1'); i += 1 + b[i]
                    print('%s %s = %s:%04X' % ('public' if k == 0x90 else 'local', n, segs[sg - 1] if sg else 'abs', b[i] | b[i + 1] << 8)); i += 3
            elif k == 0xB0: print('comdef', b)
        for i, n in enumerate(names(r, 0x8C), 1): print('external %d %s' % (i, n))
        for k, b in r:
            if k == 0xA0 and segs[b[0] - 1] != '_TEXT':
                print('data %s:%04X %s  %r' % (segs[b[0] - 1], b[1] | b[2] << 8, b[3:].hex(' '), b[3:]))
            elif k == 0xA2: print('repeated data %s' % b.hex(' '))
            elif k == 0x88: print('comment', b)
        fix = fixups(r)
        for ip, t, nb in disassemble(d)[2]:
            print('  %04X  %-40s%s' % (ip, t, '  ; ' + ', '.join(fix[o] for o in range(ip, ip + nb) if o in fix) if any(o in fix for o in range(ip, ip + nb)) else ''))


def fixups(recs):
    """{offset in _TEXT: what the fixup there refers to}"""
    ln, segs, groups, ext, out, last, th = [], [], [], [], {}, None, {}
    for k, b in recs:
        if k == 0x96:
            i = 0
            while i < len(b): ln.append(b[i + 1:i + 1 + b[i]].decode('latin1')); i += 1 + b[i]
        elif k == 0x98: segs.append(ln[b[(3 if b[0] >> 5 == 0 else 0) + 3] - 1])
        elif k == 0x9A: groups.append(ln[b[0] - 1])
        elif k == 0x8C: ext += names([(k, b)], 0x8C)
        elif k == 0xA0: last = (b[0], b[1] | b[2] << 8)
        elif k == 0xA2: last = None
        elif k == 0x9C and last:
            i = 0
            def index(i): return (b[i], i + 1) if b[i] < 0x80 else ((b[i] & 127) << 8 | b[i + 1], i + 2)
            while i < len(b):
                c = b[i]
                if not c & 0x80:
                    m = c >> 2 & 7; i += 1; x = None
                    if not c & 0x40 or m < 3: x, i = index(i)
                    th[c >> 6 & 1, c & 3] = m, x; continue
                off = last[1] + ((c & 3) << 8 | b[i + 1]); fd = b[i + 2]; i += 3
                if not fd & 0x80 and (fd >> 4 & 7) < 3: _, i = index(i)
                if fd & 8: m, x = th[0, fd & 3]; m &= 3
                else: m = fd & 3; x, i = index(i)
                disp = 0
                if not fd & 4: disp = b[i] | b[i + 1] << 8; i += 2
                t = (segs if m == 0 else groups if m == 1 else ext)[x - 1]
                kind = {0: 'low byte', 1: 'offset', 2: 'seg', 3: 'far'}.get(c >> 2 & 15, '?')
                if last[0] == 1: out[off] = '%s %s%s%s' % (kind, t, '+%X' % disp if disp else '', '' if c & 0x40 else ' (near rel)')
    return out


def session(work, sources, models):
    """compile the sources in one DOS session; {(source, model): module bytes or None}, log"""
    shutil.rmtree(work, ignore_errors=True)
    files = [(os.path.join(TC, 'INCLUDE'), 'INCLUDE'), (os.path.join(ROOT, 'toolchains', NEW or 'BC20', 'STARTUP', 'RULES.ASI'), 'RULES.ASI')]
    if OLD: files.append((os.path.join(TC, 'STARTUP', 'RULES.ASI'), 'RULES101.ASI'))
    inc = os.path.join(R, 'lib', 'include')
    made = tempfile.mkdtemp()
    def dos_lines(path, name=None):
        """a copy with DOS's line ends, which 3.0's BCC needs"""
        p = os.path.join(made, name or os.path.basename(path).upper())
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, 'wb').write(open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n'))
        return p
    files += [(dos_lines(os.path.join(inc, f), 'LIBINC/' + f.upper()) if NEW else os.path.join(inc, f), 'LIBINC/' + f.upper())
              for f in sorted(os.listdir(inc)) if not f.startswith('.')]
    if any(s.text for s in sources): files.append((os.path.join(R, 'lib', 'win', 'NOTIMP.INC'), 'NOTIMP.INC'))
    lines, outs = [], []
    def models_of(s):
        ms = [m for m in s.models if m in models]
        return ms[:1] if s.text else ms
    for i, s in enumerate(sources):
        text = s.text
        if not s.text and (s.cc == 'TC201' or NEW):      # these compilers need DOS's line ends
            text = open(s.path, encoding='latin1', newline='').read().replace('\r\n', '\n').replace('\n', '\r\n')
        if text:
            p = os.path.join(made, s.stem + s.ext)
            open(p, 'w', encoding='latin1', newline='').write(text)
            if s.comments:
                t = time.mktime(time.strptime(s.comments.split(None, 1)[1], '%Y-%m-%d %H:%M:%S'))
                os.utime(p, (t, t))
        files.append((p if text else s.path, '%s%s' % (s.stem, s.ext)))
        if not s.text and os.path.basename(os.path.dirname(s.path)) in ('tc101', 'bc30'):     # it may be a list of 2.0's files
            for f in re.findall(r'^\s*#include\s+"([\w.]+)"', open(s.path, encoding='latin1').read(), re.M):
                here = os.path.dirname(s.path)
                p = next((q for q in (os.path.join(here, f), os.path.join(here, '..', f)) if os.path.exists(q)), None)
                if p: files.append((dos_lines(p) if NEW else p, f.upper()))
        for m in models_of(s):
            lib = 'L%d%s' % (i, m.upper())
            # the object must have the module's name: TLIB names the module after the file
            if s.ext == '.ASM':
                # only for a source that asks for it: one symbol more can change the order of the public names (H_PINA)
                asks = (OLD or NEW) and re.search((OLD or NEW) + '|CODERULE', open(s.path, encoding='latin1').read())
                define = ' /D' + (OLD or NEW) if asks else ''
                lines.append('TASM %s%s%s /D__%s__ /ILIBINC %s.ASM,%s.OBJ' % ('' if OLD and s.lib == 'OVERLAY' else '/MX ', s.opts, define, MODELS[m], s.stem, s.module))
            else:
                # 3.0's library for the small model is made for the tiny one, which has it, too, but for a source that says -ms
                tiny = NEW and m == 's' and '-ms ' not in s.opts and s.lib not in ('CW', 'MATHW')
                lines.append('%s -c -m%s %s %s%s -ILIBINC -IINCLUDE -o%s.OBJ %s%s' % (COMPILERS[s.cc], 't' if tiny else m, SEGMENTS[m == 'h'], s.opts.replace('-ms ', '').replace(' -ml', '').replace('-zR* -zTDATA', '-zR* -zTFAR_DATA') if NEW and m == 'h' else s.opts.replace('-ms ', ''), (OLD or NEW) and ' -D' + (OLD or NEW), s.module, *([s.comments.split()[0], ''] if s.comments else [s.stem, s.ext])))
            lines += ['TLIB %s/C %s.LIB +%s.OBJ' % ('' if s.comments else '/0 ', lib, s.module), 'DEL %s.OBJ' % s.module]
            outs.append(lib + '.LIB')
    files = [f for f in files if os.path.exists(f[0])]
    tools = lambda *path: os.path.join(ROOT, 'toolchains', *path)
    if OLD:         # all sources of one session have the same tools: match() sees to that
        stage = [os.path.join(TC, 'BIN', 'TLIB.EXE'), tools(sources[0].tasm, 'BIN', 'TASM.EXE'), tools(sources[0].cc, 'BIN', 'TCC.EXE')]
    elif NEW:
        stage = [os.path.join(TC, 'BIN', 'TLIB.EXE'), tools(sources[0].tasm, 'BIN', 'TASM.EXE'), tools(sources[0].cc, 'BIN', COMPILERS[sources[0].cc] + '.EXE')]
        stage += [tools('BC30', 'BIN', f) for f in EXTENDER]
    else:
        stage = [os.path.join(TC, 'BIN'), tools('TC101', 'BIN', 'TCC.EXE')]
    rc, log = padlib.dosrun(work, files, lines, outs, stage=stage, timeout=60 + 3 * len(lines), retries=1)
    p = os.path.join(work, 'RUN.LOG')
    log = open(p, encoding='latin1').read() if os.path.exists(p) else log
    res = {}
    for i, s in enumerate(sources):
        for m in models_of(s):
            p = os.path.join(work, 'L%d%s.LIB' % (i, m.upper()))
            mods = list(rtl.lib_modules(p)) if os.path.exists(p) else []
            for x in s.models if s.text else m:
                if x in models: res[s, x] = mods[0][1] if mods else None
    shutil.rmtree(made, ignore_errors=True)
    return res, log


def sources_of(paths, opts=None, windows=None):
    """the sources to build: one that has a `windows:` line is in two libraries. windows: True or False
    for only those of Windows or DOS, 'dll' for those of CRTLDLL.LIB"""
    out = []
    for p in paths:
        if p.upper().endswith('.LST'):
            if windows is not False: out += stubs(p, windows == 'dll')
            continue
        s = Source(p, opts)
        if NEW and windows:
            out.append(Source(p, opts, windows)); continue
        if windows is None or windows == (s.lib == 'CWIN'): out.append(s)
        if s.windows is not None and windows is not False: out.append(Source(p, opts, True))
    return out


def match(sources, models='scmlh', jobs=4, work=WORK):
    """{source: {model: '' or what differs}}, {(source, model): bytes}, logs"""
    size = max(1, min(12, -(-len(sources) // jobs)))
    groups = []
    tools = lambda s: (s.cc, s.tasm) if OLD or NEW else ()
    for kind in sorted({tools(s) for s in sources}):
        part = [s for s in sources if tools(s) == kind]
        groups += [part[i:i + size] for i in range(0, len(part), size)]
    result, built, logs = {s: {} for s in sources}, {}, []
    with ThreadPoolExecutor(jobs) as pool:
        for res, log in pool.map(lambda g: session(os.path.join(work, '%d_%s' % (g[0], g[1][0].stem)), g[1], models),
                                 enumerate(groups)):
            logs.append(log); built.update(res)
            for (s, m), d in res.items():
                want = library(s.library(m)).get(s.module)
                result[s][m] = 'no such module' if want is None else 'did not compile' if d is None else compare(d, want)
    return result, built, logs


def all_sources(windows=False):
    """the sources of the libraries asked for; windows: those of Borland C++ 3.0's for Windows"""
    # (lib/startup is no library's: tools/build.py makes it)
    paths = sorted(os.path.join(d, f) for d, _, fs in os.walk(os.path.join(R, 'lib')) for f in fs
                   if f.upper().endswith(('.C', '.CPP', '.ASM', '.LST')) and os.path.basename(d) not in ('startup', 'dll'))
    if windows:             # a module's source is the first of lib/win/bc30, lib/win, lib/*/bc30, lib/*
        def rank(p):
            d = os.path.relpath(p, os.path.join(R, 'lib')).split(os.sep)[:-1]
            return ('win' not in d) * 2 + ('bc30' not in d)
        first = {}
        for p in sorted((p for p in paths if 'tc101' not in p.split(os.sep)), key=rank):
            if p.upper().endswith('.LST'):
                first.setdefault('.LST', p); continue
            s = Source(p, None, True)
            if s.module in library(s.library('s')) and NEW in s.versions: first.setdefault(s.module, p)
        if windows == 'dll':
            own = {n for n, d in library('CRTLDLL').items() if not imports(d)}
            return sorted(p for n, p in first.items() if n in own or n == '.LST')
        return sorted(first.values())
    # a directory tc101 or bc30 has what is only for that product; its files replace those of the same name
    parent = lambda p: os.path.basename(os.path.dirname(p))
    windows_only = os.path.join(R, 'lib', 'win', 'bc30') + os.sep
    special = [p for p in paths if parent(p) == (OLD or NEW).lower() and not p.startswith(windows_only)]
    paths = [p for p in paths if parent(p) not in ('tc101', 'bc30')]
    if not (OLD or NEW): return paths
    stem = lambda p: os.path.splitext(os.path.basename(p))[0]
    replaced = {stem(p) for p in special}
    return special + [p for p in paths if stem(p) not in replaced and any(
        s.module in library(s.library(m)) for s in sources_of([p], None, False) for m in s.models[:1])]


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('sources', nargs='*')
    ap.add_argument('--all', action='store_true')
    ap.add_argument('--models', default='scmlh')
    ap.add_argument('--tc101', action='store_true', help="compare with Turbo C++ 1.01's libraries")
    ap.add_argument('--bc30', action='store_true', help="compare with Borland C++ 3.0's libraries")
    ap.add_argument('--opts')
    ap.add_argument('--dump', metavar='LIBRARY', help='print the named modules of a library (C, MATH, EMU ...) instead')
    ap.add_argument('--windows', action='store_true', help='only the modules of CWIN?.LIB')
    ap.add_argument('--dll', action='store_true', help='with --bc30: the modules of CRTLDLL.LIB that are not only imports')
    ap.add_argument('--dis', action='store_true')
    ap.add_argument('-j', '--jobs', type=int, default=4)
    ap.add_argument('--work', default=None, help='scratch directory (default: one of its own under build/)')
    a = ap.parse_args()
    if a.tc101: old_version()
    if a.bc30: new_version()
    if a.dll: a.windows, a.models = 'dll', 'l'
    if a.dump:
        for n in a.sources: dump(n.upper(), a.dump, a.models)
        return 0
    paths = all_sources(a.windows if NEW else False) if a.all else a.sources
    if not paths: ap.error('name a source, or --all')
    sources = sources_of(paths, a.opts, a.windows if a.windows else False if OLD or NEW else None)
    work = a.work or os.path.join(WORK, 'p%d' % os.getpid())
    result, built, logs = match(sources, a.models, a.jobs, work)
    bad = alike = 0
    for s in sources:
        r = result[s]
        ok = [m for m in r if not r[m]]
        if len(ok) == len(r):
            if not a.all: print('MATCH  %-10s all %d models' % (s.module, len(ok)))
            continue
        same = all(built[s, m] and s.module in library(s.library(m)) and same_link(built[s, m], library(s.library(m))[s.module]) for m in r if r[m])
        if same: alike += 1
        else: bad += 1
        print('%-6s %-10s %s' % ('SAME LINK' if same else 'DIFF', s.module, '; '.join('%s: %s' % (m, r[m] or 'same') for m in r)))
        m = next(m for m in r if r[m])
        if 'did not compile' in r.values():
            print('\n'.join(l for log in logs for l in log.splitlines() if re.search(r'Error|Fatal|Warning', l))[:3000])
        elif a.dis and not same:
            print('model %s: ours | library' % m)
            print(side_by_side(built[s, m], library(s.library(m))[s.module]))
    print('%d of %d sources match in every model' % (len(sources) - bad - alike, len(sources)) +
          ('; %d more link the same' % alike if alike else ''))
    if not a.work: shutil.rmtree(work, ignore_errors=True)
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
