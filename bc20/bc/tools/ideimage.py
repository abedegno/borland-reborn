"""BC.EXE for the tools of the IDE's own code (ide*.py): the program's image, the names, the places of the tables.

    from ideimage import *          first of all imports: it makes td/tools' image, multiseg and targets the ones that are found
    im = load()                     the image; im.program is the Ide record
    load(home=DIR)                  the same with the sources and tables of a private mirror (tools/idemirror.py)

The reading and comparing is done by ../td/tools/image.py, targets.py and multiseg.py. They are for TD.EXE and TPROF.EXE; the few lines that do
not fit BC.EXE are replaced here in memory, and an assertion fails when td's text has changed.

An address in ide-symbols.tsv is DS:OFFSET, or PARAGRAPH:OFFSET with the offset of the function's body, also in an overlay; bc/symbols.tsv
has the same form. multiseg wants the entry in the overlay's stub instead: table() makes a list in that form, of the names of both files."""
import atexit, os, re, shutil, struct, sys, tempfile, types

sys.dont_write_bytecode = True
os.environ.setdefault('EXHUME_DOS_SESSIONS', '2')
TOOLS = os.path.dirname(os.path.abspath(__file__))
BC = os.path.dirname(TOOLS)
ROOT = os.path.abspath(os.path.join(BC, '..', '..'))
TD = os.path.join(ROOT, 'bc20', 'td', 'tools')
EXE = os.path.join(ROOT, 'toolchains', 'BC20', 'IDE', 'BC.EXE')
SHA = '9b3de33862fc8e1796fe810a04d7dec1f8d51e9738174d513779cf4ee55a3493'
sys.path[:0] = [TD, os.path.join(ROOT, 'exhume', 'tools')]      # before bc/tools, whose image.py, compare.py and build.py are other ones


def _module(name, *changes):
    path = os.path.join(TD, name + '.py')
    text = open(path).read()
    for old, new in changes:
        assert text.count(old) == 1, '%s has changed; tools/ideimage.py replaces this line: %s' % (path, old)
        text = text.replace(old, new)
    m = types.ModuleType(name); m.__file__ = path; sys.modules[name] = m
    exec(compile(text, path, 'exec'), m.__dict__)
    return m


# BC.EXE has no banner of Turbo C: DGROUP is the largest segment of data
image = _module('image', ("self.dgroup = next(s for s in self.segs if not s.flags & 1 and s.base <= banner < s.base + len(s.code))",
                          "self.dgroup = max((s for s in self.segs if not s.flags & 1 and s.para and s.code), key=lambda s: len(s.code))"))
targets = _module('targets')
# a source for a part of a segment has only the stubs of its part
multiseg = _module('multiseg', ("items[0],tuple) else items\n", "items[0],tuple) else items\n        offs=[x for x in offs if s.start<=x<s.end]\n"),
    # a far name of which only the offset is taken, as in FP_OFF(a) - FP_OFF(b): there is no segment to compare
    ("if n in kb and kb[n]!=v and", "if n in kb and kb[n]!=v and not (v[0]=='D' and kb[n] and kb[n][0]=='F' and kb[n][2]==v[1]) and"))


def segments(path, program=None):
    """the segments of the lines `target:` and `also target:`"""
    t = open(path, encoding='latin1').read(4000)
    m, a = re.search(r'target:\s*(\w+)', t), re.search(r'/\* also target: ([\w ]+) \*/', t)
    return ([m.group(1)] if m else []) + (a.group(1).split() if a else [])


def part(im, path):
    """the segment of a source, cut to the offsets of its line `part:`, and the functions there"""
    seg = segments(path)[0]; s = im.segs[im.index(seg)]; f = im.functions(s)
    m = re.search(r'/\* part: (\w+)-(\w+) \*/', open(path, encoding='latin1').read(4000))
    if not m:
        return s, f
    a, b = int(m.group(1), 16), int(m.group(2), 16)
    if not s.start <= a < b <= s.end or seg != '%s_%04X' % (im.name(s.index), a):
        sys.exit('%s: the lines target: and part: do not agree with the segment (%s, %04X-%04X)' % (path, im.name(s.index), s.start, s.end))
    return s._replace(start=a, end=b, base=s.base + a - s.start, code=s.code[a - s.start:b - s.start]), [x for x in f if a <= x[0] < b]


targets.segments = multiseg.segments = segments
targets.part = part


def rows(path):
    """the lines of a table without its comments, split"""
    return [l.rstrip('\n').split('\t') for l in open(path) if l.strip() and l[0] != '#'] if os.path.exists(path) else []


class Ide(image.Program):
    """BC.EXE with the sources and tables of a directory: bc20/bc itself or a mirror of it"""
    def __init__(self, home=BC):
        super().__init__('ide', 'BC.EXE', EXE, SHA, os.path.abspath(home), 'target', None)
        self.live = self.home == BC
        self.work = tempfile.mkdtemp(prefix='bcide'); atexit.register(shutil.rmtree, self.work, True)
        self.image = None

    def path(self, *names):
        # multiseg reads and writes these two; keep() brings what is new into the real tables
        if names in (('symbols.tsv',), ('dgroup.tsv',)):
            return os.path.join(self.work, names[0])
        return os.path.join(self.home, *names)

    def config(self):
        if self._cfg is None:
            import config
            c = config.Config(os.path.join(BC, 'ide.toml'))
            c.src = self.path('src')
            c.includes = [self.path('src', 'include')] + [os.path.join(BC, 'src', 'include')] * (not self.live) + [os.path.join(ROOT, 'bc20', 'bcc', 'src', 'include')]
            c.build = os.path.join(BC, 'build', 'ide', 'obj') if self.live else self.path('obj')
            c.profile.setdefault('log', {})['fatal'] = r'^\*{0,2}(Error|Fatal)'      # not a warning that names a function with Error in it
            self._cfg = c
        return self._cfg

    # ---- names
    def names(self):
        """{name: (address, who, the compiler's name)} of ide-symbols.tsv"""
        return {r[0]: (r[1], r[2] if len(r) > 2 else '', r[3] if len(r) > 3 else '') for r in rows(self.path('ide-symbols.tsv'))}

    def compiler_names(self):
        return {r[0]: r[1] for r in rows(os.path.join(BC, 'symbols.tsv')) if ':' in r[1]}

    def stub(self, address):
        """PARAGRAPH:BODY as PARAGRAPH:ENTRY of the stub; OVL:INDEX:BODY when the function has none"""
        p, o = address.split(':')
        if p == 'DS':
            return address
        for s in self.image.bypara.get(int(p, 16), []):
            if s.flags & 2 and s.stubs:                     # an overlay that holds only data has none
                e = [k for k, b in s.stubs.items() if b == int(o, 16)]
                return '%s:%04X' % (p, e[0]) if e else 'OVL:%04X:%s' % (s.index, o)
        return address

    def body(self, address):
        p, o = address.split(':')
        if p != 'DS':
            for s in self.image.bypara.get(int(p, 16), []):
                if s.flags & 2 and int(o, 16) in s.stubs:
                    return '%s:%04X' % (p, s.stubs[int(o, 16)])
        return address

    def table(self):
        """write the names of both tables, and the claimed places of DGROUP, where multiseg looks for them"""
        mine = self.names(); have = {a for a, _, _ in mine.values()}
        every = {n: a for n, (a, _, _) in mine.items()}
        for n, a in self.compiler_names().items():
            if n not in every and a not in have:            # an address that the IDE names has only that name
                every[n] = a
        with open(self.path('symbols.tsv'), 'w') as f:
            f.write(''.join('%s\t%s\n' % (n, self.stub(a)) for n, a in sorted(every.items())))
        if os.path.exists(self.path('ide-dgroup.tsv')):
            shutil.copy(self.path('ide-dgroup.tsv'), self.path('dgroup.tsv'))
        self._before = set(every)

    def keep(self, who):
        """after an update by multiseg: its new names and places into ide-symbols.tsv and ide-dgroup.tsv"""
        new = {r[0]: self.body(r[1]) for r in rows(self.path('symbols.tsv')) if r[0] not in self._before}
        p = self.path('ide-symbols.tsv')
        if new:
            head = [l for l in open(p) if l[0] == '#']; every = self.names()
            every.update({n: (a, who, '') for n, a in new.items()})
            with open(p, 'w') as f:
                f.write(''.join(head) + ''.join('\t'.join((n,) + every[n]).rstrip('\t') + '\n' for n in sorted(every)))
        if os.path.exists(self.path('dgroup.tsv')):
            shutil.copy(self.path('dgroup.tsv'), self.path('ide-dgroup.tsv'))
        self.table()
        return new


def load(path=None, home=BC):
    """BC.EXE with its names; or any other program with overlays"""
    if path:
        return image.Image(path)
    p = Ide(home)
    im = image.Image(p); im.program = p; p.image = im
    p.table(); im.symbols(p.path('symbols.tsv'))
    return im


def take_home(arguments):
    """take --home DIR out of a list of arguments"""
    if '--home' in arguments:
        i = arguments.index('--home'); h = arguments[i + 1]; del arguments[i:i + 2]
        return h
    return BC
