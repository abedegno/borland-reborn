"""TC.EXE, the IDE of Turbo C++ 1.01, for the trial link: its image and its compile step.

    load()              the image
    relocated(d)        the linked program with the relocations in the original's order
    names()             {name: address} of tc101/symbols.tsv, if there is one
    compiled({name: path})  the objects, {path: bytes}; kept in build/tc101/obj under the hash of all that went into them

A source is compiled as its lines say (TC101, and for the compiler's part IDE, are defined):
    opts101ide:     the compiler's part: switches in TC.EXE; without it  -mm -p -Y -O -Z -y -d
    opts101:        the IDE's own code: switches in 1.01, when they are not those of the opts: line
    compiler101:    TC201 for Turbo C 2.0; Turbo C++ 1.01's own TCC compiles the others"""
import glob, hashlib, importlib.util, os, re, shutil, struct, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import ideimage
from ideimage import ROOT
from paths import HOME, TABLES
EXE = os.path.join(ROOT, 'toolchains', 'TC101', 'IDE', 'TC.EXE')
SHA = '16a2fee8ac511f81b7cc20988aa57e54dddaad9c286503bc1232471a8155b869'
TC, DOSRUN = os.path.join(ROOT, 'toolchains'), os.path.join(ROOT, 'exhume', 'tools', 'dosrun.mjs')
BC20 = os.path.join(ROOT, 'bc20'); BCC, IDE, TLINK, RTL = (os.path.join(BC20, *p.split('/')) for p in ('bcc/src', 'bc/src', 'tlink/src', 'rtl/lib'))
OBJ = os.path.join(HOME, 'obj')
INCLUDE = {'bcc': [BCC + '/include'], 'ide': [IDE + '/include', BCC + '/include', IDE + '/editor', IDE + '/overlay'], 'tlink': [TLINK + '/include', TLINK + '/core', TLINK + '/data'], 'rtl': [RTL + '/include']}


def relocated(d):
    """the relocations in the original's order where our objects do not give it (tc101/relocations.tsv: segment, offsets); a run that is not in this link stays"""
    d = bytearray(d); word = lambda a: struct.unpack_from('<H', d, a)[0]; end = (word(4) - (word(2) > 0)) * 512 + word(2); image = word(8) * 16
    table = struct.unpack_from('<4sIII', d, end)[2]; first, n = word(0x18), word(6)
    for l in open(os.path.join(TABLES, 'relocations.tsv')):
        if l[0] == '#' or not l.strip(): continue
        s, offsets = l.split('\t')[:2]; want = [int(x, 16) for x in offsets.split()]; para, _, flags, _ = struct.unpack_from('<4H', d, table + 8 * int(s))
        if flags & 2: at, size, fix = struct.unpack_from('<IHH', d, image + 16 * para + 4); at += end + 16 + size; form, step, n_ = '<H', 2, fix // 2; key = lambda x: (x,)
        else: at, form, step, n_ = first, '<HH', 4, n; key = lambda x: (x, para)
        have = [struct.unpack_from(form, d, at + step * k) for k in range(n_)]; want = [key(x) for x in want]
        i = min((have.index(x) for x in want if x in have), default=0)
        if sorted(have[i:i + len(want)]) != sorted(want): print('relocations.tsv: the run at %s:%s is not in this link' % (s, offsets.split()[0])); continue
        for k, x in enumerate(want): struct.pack_into(form, d, at + step * (i + k), *x)
    return bytes(d)


def original(): return open(EXE, 'rb').read()


def load():
    if hashlib.sha256(original()).hexdigest() != SHA: raise SystemExit('toolchains/TC101/IDE/TC.EXE is not the one of Turbo C++ 1.01')
    return ideimage.load(EXE)


def names():
    p = os.path.join(TABLES, 'symbols.tsv')
    return {r[0]: r[1] for r in (l.rstrip('\n').split('\t') for l in open(p) if l[0] != '#')} if os.path.exists(p) else {}


# ---- the compile step

def _switching():
    """bc/tools/build.py: text(), field(), own(), for_ide()"""
    s = importlib.util.spec_from_file_location('switching', os.path.join(ideimage.TOOLS, 'build.py')); old = sys.modules.get('image')
    p = importlib.util.spec_from_file_location('image', os.path.join(ideimage.TOOLS, 'image.py')); m = importlib.util.module_from_spec(p); sys.modules['image'] = m; p.loader.exec_module(m)
    b = importlib.util.module_from_spec(s); s.loader.exec_module(b)
    if old: sys.modules['image'] = old
    return b
S = _switching()


def plan(name, path):
    """(group of headers, compiler or TASM, switches, text)"""
    t = S.text(path); f = S.field; asm = path.endswith('.ASM')
    compiler = f(t, 'compiler101') or f(t, 'compiler') or 'TC101'; compiler = 'TC20' if compiler == 'TC201' else compiler
    if name.startswith('rtl/'): return 'rtl', 'TASM', f(t, 'opts') or '/ml', t
    if name.startswith('tlink/') and asm: return 'tlink', 'TASM', '/ml /m2 /dTC101 /dIDE', t
    if name.startswith('bcc/') or '/gather/' in name or '/cdata/' in name:
        if asm: return 'bcc', 'TASM', '/ml /dTC101 /dIDE', t
        own = f(t, 'opts101ide')
        if S.own(os.path.join(BC20, name.split('+')[0]) if '/build/' not in name else path): return 'bcc', compiler, '-DTC101 -DIDE ' + (own or f(t, 'opts101') or '-a ' + (f(t, 'opts') or S.DEFAULT)), t
        return 'bcc', compiler, '-DTC101 -DIDE ' + (own or '-mm -p -Y -O -Z -y -d'), S.for_ide(path)
    o = f(t, 'opts101') or f(t, 'opts')
    if asm: return 'ide', 'TASM', '/dTC101 /dIDE ' + (o or '/ml'), t
    o = (o or '-mm -p -Y -O -Z -d -y').split()
    if not f(t, 'opts101'):                                 # 2.0 left -O out for some files and had -rd for others; 1.01 did neither
        o = [x for x in o if x[:2] != '-T' and (x[:2] != '-z' or '-zA@OVYDATA' in o) and x not in ('-B', '-rd')] + ['-O'] * ('-O' not in o)
    return 'ide', compiler, '-DTC101 ' + ' '.join(x for x in o if x != '-B'), t


def for_101(t, given=('TC101', 'IDE')):
    """the text without what the conditions that name TC101 leave out in TC.EXE (given=(): in the programs of 2.0); other conditions stay"""
    def true(e):
        e = re.sub(r'\bdefined\s*\(?\s*(\w+)\s*\)?', lambda x: str(int(x[1] in given)), e)
        return bool(eval(re.sub(r'!(?!=)', ' not ', e).replace('||', ' or ').replace('&&', ' and ')))
    out, stack = [], []                                     # for each open #if: [is it one of ours, is this branch taken, was one taken before]
    bare = re.sub(r'/\*.*?\*/', lambda m: re.sub(r'[^\r\n]', ' ', m[0]), t, flags=re.S)
    for l, b in zip(t.splitlines(True), bare.splitlines(True)):
        m = re.match(r'\s*#\s*(ifdef|ifndef|if|else|elif|endif)\b\s*([^\r\n]*)', b); gone = re.sub(r'[^\r\n]', '', l); off = any(mine and not on for mine, on, _ in stack); d = m and m[1]
        if d in ('if', 'ifdef', 'ifndef'):
            w = m[2].strip(); mine = 'TC101' in w; v = mine and true(w if d == 'if' else 'defined(%s)' % w); v = not v if d == 'ifndef' else v
            stack.append([mine, v, v]); out.append(gone if off or mine else l)
        elif d == 'endif': mine = stack.pop()[0]; out.append(gone if mine or any(q and not on for q, on, _ in stack) else l)
        elif d and stack[-1][0]:
            q = stack[-1]; q[1] = not q[2] and (d == 'else' or true(m[2].strip())); q[2] = q[2] or q[1]; out.append(gone)
        else: out.append(gone if off else l)
    return ''.join(out)


def dos(t): return t.replace('\r\n', '\n').replace('\n', '\r\n').encode('latin1')


def _headers(group):
    out = {}
    for d in INCLUDE[group]:
        for p in sorted(glob.glob(d + '/*.*')):
            n = os.path.basename(p).upper()
            if n.endswith(('.H', '.INC')): out.setdefault(n, dos(S.text(p)))
    return out


def _parts(group, text):
    """the sources that a source includes"""
    out = {}
    for n in re.findall(r'(?mi)^#include "(\w+\.C)"', text):
        for p in glob.glob((BCC if group == 'bcc' else IDE) + '/*/' + n.upper())[:1]:
            t = S.for_ide(p) if group == 'bcc' else S.text(p); out[n.upper()] = dos(t); out.update(_parts(group, t))
    return out


def _run(job):
    (group, compiler), files = job; w = tempfile.mkdtemp(prefix='tc101-'); o = os.path.join(w, 'out'); have = {}
    cmd = ['node', DOSRUN, o, '-t', '200', '-f', os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')]
    if compiler != 'TASM': cmd += ['--stage', os.path.join(TC, compiler, 'BIN'), '-f', os.path.join(TC, compiler, 'INCLUDE') + '=INCLUDE']
    have.update(_headers(group))
    for name, path, sw, text, key in files: have.update(_parts(group, text))
    for name, path, sw, text, key in files: have[os.path.basename(path).upper()] = dos(text)
    for n, t in have.items(): p = os.path.join(w, n); open(p, 'wb').write(t); cmd += ['-f', p]
    for name, path, sw, text, key in files:
        n = os.path.basename(path).upper(); b = n.rsplit('.', 1)[0]
        cmd += ['-c', ('TASM %s %s >%s.LOG' % (sw, n, b)) if compiler == 'TASM' else '%s -c %s -IINCLUDE -IC:\\ %s >%s.LOG' % ('BCC' if compiler == 'BC20' else 'TCC', sw, n, b), '-o', b + '.OBJ', '-O', b + '.LOG']
    subprocess.run(cmd, capture_output=True, env=dict(os.environ, **{'EXHUME_DOS': 'emu2'} if 'EXHUME_EMU2' in os.environ else {})); out = []
    for name, path, sw, text, key in files:
        b = os.path.join(o, os.path.basename(path).upper().rsplit('.', 1)[0])
        if os.path.exists(b + '.OBJ'): shutil.copy(b + '.OBJ', os.path.join(OBJ, key))
        else: out.append('NOT compiled: %s\n%s' % (name, '\n'.join(l for l in open(b + '.LOG', errors='replace').read().splitlines() if re.search('rror|Fatal', l))[:600] if os.path.exists(b + '.LOG') else ''))
    shutil.rmtree(w, ignore_errors=True); return out


def compiled(paths):
    os.makedirs(OBJ, exist_ok=True); todo = {}; keys = {}; heads = {g: hashlib.sha1(repr(sorted(_headers(g).items())).encode()).hexdigest() for g in INCLUDE}
    for name, path in paths.items():
        group, compiler, sw, text = plan(name, path)
        key = hashlib.sha1(repr(('alone', compiler, sw, dos(text), sorted(_parts(group, text).items()), heads[group], os.path.basename(path))).encode()).hexdigest()[:20] + '.OBJ'; keys[path] = key
        if not os.path.exists(os.path.join(OBJ, key)): todo.setdefault((group, compiler), []).append((name, path, sw, text, key))
    jobs = []
    for k, l in todo.items():
        while l:                                            # two files of one name go into different runs
            run, rest, seen = [], [], set()               # one source for each DOS session: TCC 1.01's code for bit fields depends on what the program before it left in memory
            for f in l:
                n = os.path.basename(f[1]).upper().rsplit('.', 1)[0]
                if len(run) < (15 if k[1] == 'TASM' else 1) and n not in seen: seen.add(n); run.append(f)
                else: rest.append(f)
            jobs.append((k, run)); l = rest
    with ThreadPoolExecutor(10) as e:
        for bad in e.map(_run, jobs): [print(x) for x in bad]
    return {p: open(os.path.join(OBJ, k), 'rb').read() for p, k in keys.items() if os.path.exists(os.path.join(OBJ, k))}
