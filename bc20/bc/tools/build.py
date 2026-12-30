"""Compile bcc's sources with the switches Borland compiled BC.EXE's copy of the compiler with.

    obj = compile_many(sources)     {source path: object bytes, or None and the reason in errors}

A source's switches are its own `/* opts: */` line without -O, -Z, -G, -B and -k- (IDE_DROP) and with
-DIDE, which leaves -mm -p -Y: BC.EXE's copy was compiled without optimisation.
The heap (heap/, a library of its own) and the run-time library keep their switches: both programs
hold the same compiled modules of them (OWN). Objects are kept in
build/obj under the hash of the source, its headers and the command, so nothing is compiled twice."""
import glob, hashlib, os, re, sys
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from image import BC, ROOT
sys.path[:0] = [os.path.join(ROOT, 'bc20', 'tools'), os.path.join(ROOT, 'exhume', 'tools')]
import padlib

SRC = os.path.join(ROOT, 'bc20', 'bcc', 'src')
INC = os.path.join(SRC, 'include')
WORK = os.path.join(BC, 'build', 'obj')
TC = os.path.join(ROOT, 'toolchains')
IDE_DROP = {'-O', '-Z', '-G', '-B', '-k-', '-TjNOSMART', '-Tm2'}
STAGE = {'BC20': [TC + '/BC20/BIN', TC + '/BC20/INCLUDE'],
         'TC201': [TC + '/TC201/BIN', TC + '/TC201/INCLUDE', TC + '/BC20/BIN/TASM.EXE']}
OWN = re.compile(r'^(heap/(?!POOLS\.C)|rtl/(?!RFILEIO\.C))')
DEFAULT = '-mm -G -O -Z -p -Y'
# Compiled in a DOS session of their own. BCC 2.0 gives other code for INITDATA.C (683 bytes, not 679) when it compiled
# FRAME.C just before: it seems to read memory that it did not set. BC.EXE has the code of a fresh session.
ALONE = {'INITDATA.C'}
errors = {}


def text(p): return open(p, encoding='latin1', newline='').read()


def field(t, name):
    m = re.search(r'(?:/\*|;)\s*%s:\s*(.*?)\s*(?:\*/|$)' % name, t[:4000], re.M)
    return m[1] if m else None


def sources():
    return [p for p in sorted(glob.glob(SRC + '/**/*', recursive=True)) if re.search(r'\.(C|ASM)$', p)
            and '/include/' not in p and '/data/' not in p]


def find(name):
    """a source by its bare name (names are unique in bcc's tree)"""
    n = os.path.basename(name).upper()
    r = [p for p in sources() if os.path.basename(p) in (n, n + '.C', n + '.ASM')]
    if not r: sys.exit('no source named ' + name)
    return r[0]


def for_ide(path):
    """the source as the IDE's copy is compiled: `#pragma option` lines left out, because they choose
    -G, -O or -y for single functions of BCC.EXE. Not for the modules both programs share (OWN), nor
    in an #ifdef IDE part, where the line is meant for the IDE's copy"""
    t = text(path)
    if OWN.match(os.path.relpath(path, SRC)): return t
    r, on = [], []                              # on: for each open #if, True in a part only the IDE has
    bare = re.sub(r'/\*.*?\*/', lambda m: re.sub(r'[^\r\n]', ' ', m[0]), t, flags=re.S)   # comments blanked
    for l, b in zip(t.splitlines(True), bare.splitlines(True)):
        m = re.match(r'\s*#\s*(ifdef|ifndef|if|else|elif|endif)\b\s*(\w*)', b)
        if m and m[1] in ('if', 'ifdef', 'ifndef'): on.append(True if re.match(r'\s*#\s*if\s+defined\(IDE\)(\s*\|\||\s*$)', b)
            else {'ifdefIDE': True, 'ifndefIDE': False}.get(m[1] + m[2]))
        elif m and m[1] == 'elif' and on[-1] is not None: on[-1] = False if on[-1] else None
        elif m and m[1] == 'elif' and re.match(r'\s*#\s*elif\s+defined\(IDE\)\s*$', b): on[-1] = True
        elif m and m[1] == 'else' and on[-1] is not None: on[-1] = not on[-1]
        elif m and m[1] == 'endif': on.pop()
        elif False in on: l = re.sub(r'[^\r\n]', '', l)        # BCC.EXE's own part
        elif True not in on: l = re.sub(r'^#pragma option[^\r\n]*', '', l)
        r.append(l)
    return ''.join(r)


def own(path):
    """heap/ and rtl/: compiled with BCC's switches in the IDE too; a copy elsewhere counts as its original"""
    r = os.path.relpath(path, SRC)
    if r.startswith('..'): r = next((os.path.relpath(p, SRC) for p in sources() if os.path.basename(p) == os.path.basename(path)), r)
    return OWN.match(r)


def headers(t, seen=None):
    seen = {} if seen is None else seen
    for n in re.findall(r'^\s*#\s*include\s+"([^"]+)"', t, re.M):
        n = n.upper(); p = os.path.join(INC, n)
        if n not in seen and os.path.exists(p):
            seen[n] = text(p); headers(seen[n], seen)
    return seen


def command(path, drop=IDE_DROP, add=''):
    """DROP None: the command that builds BCC.EXE's copy"""
    if drop is None: return _command(path, (), add, '')
    return _command(path, drop, add, '-DIDE ')


def _command(path, drop, add, define):
    """(toolchain, command line with %s for the DOS name)"""
    t = text(path)
    if path.endswith('.ASM'):
        ide = '/dIDE ' if define and not own(path) else ''
        return 'BC20', 'TASM %s%s %%s.ASM' % (ide, field(t, 'opts') or '/ml')
    cc = 'TC201' if 'compiler: TC201' in t[:6000] else 'BC20'
    o = (field(t, 'opts') or DEFAULT).split()
    if cc == 'TC201': return cc, 'TCC -c %s -IC:\\ %%s.C' % ' '.join(o)
    if own(path) and drop is IDE_DROP: drop = ()
    elif define: define += '-d '         # the IDE's copy has equal strings merged (INITPOOL, SYMSCANC)
    if drop is IDE_DROP and 'DGROUP:' in for_ide(path): drop = IDE_DROP - {'-B'}     # inline asm that needs TASM
    return cc, 'BCC -c ' + define + '%s -IC:\\ %%s.C' % ' '.join([x for x in o if x not in drop] + add.split())


def compile_many(paths, drop=IDE_DROP, add='', jobs=4, batch=12):
    os.makedirs(WORK, exist_ok=True)
    out, todo = {}, {}
    for p in paths:
        cc, cmd = command(p, drop, add); t = text(p)
        h = hashlib.sha1(repr((cc, cmd, for_ide(p) if ' -DIDE ' in cmd else t, sorted(headers(t).items()))).encode('latin1')).hexdigest()[:20]
        k = os.path.join(WORK, h + '.OBJ')
        if os.path.exists(k): out[p] = open(k, 'rb').read()
        else: todo.setdefault((cc, os.path.basename(p) if os.path.basename(p) in ALONE else ''), []).append((p, cmd, k))
    groups = [(cc, v[i:i + batch]) for (cc, _), v in todo.items() for i in range(0, len(v), batch)]

    def run(g):
        cc, js = g; w = os.path.join(WORK, 'w_%s' % os.path.basename(js[0][2])[:12]); os.makedirs(w, exist_ok=True)
        files = [(p, None) for p in glob.glob(INC + '/*.H')]
        lines, names = [], []
        for i, (p, cmd, k) in enumerate(js):
            n = 'S%d' % i; names.append(n); f = p
            if ' -DIDE ' in cmd:
                f = os.path.join(w, n + '.SRC'); open(f, 'w', encoding='latin1', newline='').write(for_ide(p))
            files.append((f, n + os.path.splitext(p)[1])); lines.append(cmd % n + ' > %s.LOG' % n)
        for n in names:
            for e in ('.OBJ', '.LOG'):
                if os.path.exists(os.path.join(w, n + e)): os.remove(os.path.join(w, n + e))
        padlib.dosrun(w, files, lines, [n + e for n in names for e in ('.OBJ', '.LOG')], stage=STAGE[cc], timeout=300, retries=1)
        for n, (p, cmd, k) in zip(names, js):
            o = padlib.read(os.path.join(w, n + '.OBJ')); log = (padlib.read(os.path.join(w, n + '.LOG')) or b'').decode('latin1')
            if o and not re.search(r'^(Error (?!messages)|Fatal |\*+(Error|Fatal))', log.replace('\r', ''), re.M): open(k, 'wb').write(o); out[p] = o
            else: out[p] = None; errors[p] = log
    with ThreadPoolExecutor(jobs) as e: list(e.map(run, groups))
    return out
