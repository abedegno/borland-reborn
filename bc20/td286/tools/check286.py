"""Compile the sources shared with ../td for TD286.EXE, with Turbo C 2.01, and compare: whole segments, every address, the data.

    ../../.venv/bin/python tools/check286.py [--bc30] [-q] [--update] [--src DIR] [FILE.C ...]
    ../../.venv/bin/python tools/check286.py --controls

A source names its segments in a line `td286: segNNN ...`, and only those are taken; `td286 opts:` adds switches. An .ASM source is assembled by its line `opts:'. The sources that only this program has are in
../td286/src (OWN), with their headers in its include/, and matched.txt lists them as `own/NAME.C`; an assembler source there is
checked by asm286.py. With no file named, matched.txt must list
exactly the sources that are equal; --update writes it, and the addresses found into symbols.tsv and dgroup.tsv. --src takes the
sources from a directory other than ../td/src, for a changed copy. --controls makes deliberate mistakes in copies of equal sources,
and each must be found. The keyword `register` is defined away: PLAN.md says why. Six DOS boxes run at once; the variable BOXES changes that.
--bc30: the TD286.EXE of Borland C++ 3.0, which is Turbo Debugger 3.0. The lines are `td286 bc30:' and `td286 bc30 opts:', the tables
are in ../../bc30/td286, and the sources that only Turbo Debugger 3.0 has are in ../../bc30/td/src.
Exit status 0 when all agree."""
import contextlib, glob, io, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TD = os.path.join(R, '..', 'td')
TOP = os.path.abspath(os.path.join(R, '..', '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path.insert(0, os.path.join(TD, 'tools'))
import image, multiseg
from build import build

BC30 = '--bc30' in arguments
if BC30: arguments.remove('--bc30')
PROGRAM = image.PROGRAMS['td286bc30' if BC30 else 'td286']
WORD, HOME = PROGRAM.keyword, PROGRAM.home
if BC30:
    import asm286
    asm286.WORD, asm286.HOME, asm286.NEAR = WORD, HOME, True
OWN = os.path.join(R, 'src')                    # the sources that only this program has
NEW = os.path.join(TOP, 'bc30', 'td', 'src')    # and those that came with Turbo Debugger 3.0
PLACES = [OWN] + [NEW] * BC30
TDRF = os.path.join(TOP, 'bc20', 'tdrf', 'src')
SHARED = [os.path.join(TDRF, 'NETBIOS.C')] * BC30             # the network link of TDRF and TDREMOTE
own = lambda f: os.path.abspath(f).startswith(OWN + os.sep)


def listed_as(f, src):
    """a source's name in matched.txt"""
    for start, d in ('own/', OWN), ('new/', NEW), ('src/', src), ('tdrf/', TDRF):
        if os.path.abspath(f).startswith(os.path.abspath(d) + os.sep): return start + os.path.relpath(f, d)


def segments_of(f):
    """the segments that a source names: `/* td286: segNNN */', or `; td286: segNNN' in an assembler source"""
    return multiseg.segments(f, PROGRAM) or re.findall(r'(?m)^; %s: *(\w+)' % WORD, open(f, encoding='latin1').read(4000) if f.endswith('.ASM') else '')
OPTIONS = '-mm -O -Z -d -Dregister= ' + ' '.join('-D' + m for m in PROGRAM.define.split())
BOXES = int(os.environ.get('BOXES', 6))


def switches(f):
    """OPTIONS and those of a line `td286 opts:'"""
    text = open(f, encoding='latin1').read(4000)
    m = re.search(r'/\* %s opts: (.*?) \*/' % WORD, text) or re.search(r'/\* td286 opts: (.*?) \*/', text)       # 3.0's as 2.0's, if it has no line
    return OPTIONS + (' ' + m[1] if m else '')


def join(read_segments, read_fixups):
    """the same two readers of an object, but code segments of one name are one segment, as TLINK makes them. HINTTEXT.C has its data
    (-zR) in such a second segment behind its code"""
    def places(d):
        """{number of a segment: (number of the first one with its name, where it begins there)}"""
        first, end, r = {}, {}, {}
        for i, (name, kind, size) in enumerate(read_segments(d)[1], 1):
            k = first.setdefault(name, i) if kind.endswith('CODE') else i
            at = end.get(k, 0); at += at & 1 if k != i else 0           # on an even address
            r[i] = (k, at); end[k] = at + size
        return r

    def segments(d):
        name, segs, data, mask, rest = read_segments(d)
        for i, (k, at) in places(d).items():
            if k != i:
                pad = bytes(at - len(data[k]))
                data[k] = bytes(data[k]) + pad + bytes(data[i]); mask[k] = bytes(mask[k]) + pad + bytes(mask[i])
                segs[k - 1] = (*segs[k - 1][:2], len(data[k])); segs[i - 1] = (segs[i - 1][0], 'joined', 0)
        return name, segs, data, mask, rest

    def fixups(d):
        o, where = read_fixups(d), places(d)
        for f in o['fixups']:
            f['seg'], at = where[f['seg']]; f['off'] += at
            if f['target'][0] == 0:
                k, at = where[f['target'][1]]
                f['target'] = (0, k)
                if f['loc'] != 2: f['disp'] += at
        o['pubs'] = {n: (where[i][0], at + where[i][1]) if i in where else (i, at) for n, (i, at) in o['pubs'].items()}
        return o
    return segments, fixups


multiseg.module_masked, multiseg.fixups = join(multiseg.module_masked, multiseg.fixups)


def code_size(f, segments, im):
    """the bytes of code that a source answers for: whole segments, or its part of one"""
    if f.endswith('.ASM') and own(f):
        import asm286
        return asm286.code_size(f, im)
    if len(segments) == 1 and '_' in segments[0]:
        return len(multiseg.source.part(im, f)[0].code)
    return sum(len(im.segs[im.index(s.split('_')[0])].code) for s in segments)


def compile(files, src, out):
    """OUT/NAME.OBJ and .LOG of each source"""
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(os.path.join(out, 'in'))
    # Turbo C 2.01 wants lines that end with CR and LF
    put = lambda f: open(os.path.join(out, 'in', os.path.basename(f).upper()), 'wb').write(
        open(f, 'rb').read().replace(b'\r', b'').replace(b'\n', b'\r\n'))
    headers = glob.glob(os.path.join(src, 'include', '*')) + [h for d in PLACES for h in glob.glob(os.path.join(d, 'include', '*'))] + glob.glob(os.path.join(TDRF, 'include', 'NET*.H')) * BC30
    # a source that is a part of another one's module here: `#include "NAME.C"'
    parts = lambda f: [q for n in re.findall(r'^\s*#\s*include "(\w+\.C)"', open(f, encoding='latin1').read(), re.M)
                       for p in [image.find_source(n, src, *PLACES)] if p for q in [p] + parts(p)]
    headers += sorted({q for f in files for q in parts(f)})
    for f in headers + files:
        put(f)
    name = lambda f: os.path.basename(f).upper()
    given = lambda f: ['-f', '%s=%s' % (os.path.join(out, 'in', name(f)), name(f))]
    TC = os.path.join(TOP, 'toolchains')

    # -T is not a switch of Turbo C 2.01, but TASM reads its own switches from a file, too. How Borland gave them is not known
    groups = {}
    for f in files:
        groups.setdefault(tuple(re.findall(r'-T(\S+)', switches(f))), []).append(f)
    jobs = [(own, some[i::n]) for own, some in groups.items() for n in (1 if own else min(len(some), BOXES),) for i in range(n)]

    def box(k):
        own, some = jobs[k]
        c = ['node', os.path.join(TOP, 'exhume', 'tools', 'dosrun.mjs'), os.path.join(out, 'box%d' % k), '-t', '600']
        for s in (os.path.join(TC, 'TC201', 'BIN', 'TCC.EXE'), os.path.join(TC, 'TC201', 'INCLUDE'), os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')):
            c += ['--stage', s]
        for h in headers:
            c += given(h)
        if own:
            config = os.path.join(out, 'in', 'TASM%d.CFG' % k); open(config, 'w', newline='').write(' '.join('/' + x for x in own) + '\r\n')
            c += ['-f', config + '=TASM.CFG']
        for f in some:
            for x in re.findall(r'(?m)^#include "(\w+\.C)"', open(f, encoding='latin1').read()):       # several sources that are one module here
                put(image.find_source(x, src, *PLACES) or image.find_source(x)); c += given(x)
            o = name(f)[:-2]
            c += given(f) + ['-c', 'TCC -c %s -IC:\\ %s > %s.LOG' % (re.sub(r' -T\S+', '', switches(f)), name(f), o), '-O', o + '.OBJ', '-O', o + '.LOG']
        p = subprocess.run(c, capture_output=True, text=True)
        for f in some:
            for x in ('.OBJ', '.LOG'):
                made = os.path.join(out, 'box%d' % k, name(f)[:-2] + x)
                if os.path.exists(made):
                    shutil.move(made, os.path.join(out, name(f)[:-2] + x))
                elif x == '.LOG':
                    open(os.path.join(out, name(f)[:-2] + x), 'w').write(p.stdout + p.stderr)

    with ThreadPoolExecutor(BOXES) as pool:
        list(pool.map(box, range(len(jobs))))


def check(files, src, out, im, show=(), update=False):
    """{file: (equal, what was said, its segments)}"""
    config, result = PROGRAM.config(), {}
    compile([f for f in files if f.endswith('.C')], src, out)
    assembled = build(config, [f for f in files if f.endswith('.ASM') and not own(f)])   # by its own line `opts:', like for the other programs
    for stem in assembled:
        if assembled[stem][0]: shutil.copy(config.obj(stem), os.path.join(out, stem + '.OBJ'))
        else: open(os.path.join(out, stem + '.LOG'), 'w').write('\n'.join(assembled[stem][1]))
    for f in files:
        stem = os.path.splitext(os.path.basename(f))[0].upper()
        segments, made = segments_of(f), os.path.join(out, stem + '.OBJ')
        if f.endswith('.ASM') and own(f):               # with the assembler that its own lines name, every byte and fixup
            import asm286
            said = io.StringIO()
            with contextlib.redirect_stdout(said):
                equal = not asm286.check(f, im, show_names=update)
            result[f] = (equal, said.getvalue(), segments)
            continue
        if not os.path.exists(made):
            log = os.path.join(out, stem + '.LOG')
            result[f] = (False, 'not compiled\n' + (open(log, encoding='latin1').read() if os.path.exists(log) else ''), segments)
            continue
        os.makedirs(os.path.dirname(config.obj(stem)), exist_ok=True)
        shutil.copy(made, config.obj(stem))
        said = io.StringIO()
        with contextlib.redirect_stdout(said):
            equal = multiseg.run(f, segments, show, True, False, im, update)
        result[f] = (bool(equal), said.getvalue(), segments)
    return result


# a source, a piece of it, and the mistake
MISTAKES = [
    ('a constant', 'LIST.C', 'items[n - 1]', 'items[n - 2]'),
    ('a call of another function', 'LIST.C', 'disposeItems(l);\n\t\tdispose(l);', 'dispose(l);\n\t\tdispose(l);'),
    ('another function of the same kind', 'LIST.C', 'if ((n = findItem(l, item))', 'if ((n = addItem(l, item))'),
    ('a comparison turned round', 'MINMAX.C', 'return a > b ? a : b', 'return a < b ? a : b'),
    ('another field', 'LIST.C', 'return l ? l->count : 0', 'return l ? l->room : 0'),
    ('two parameters exchanged', 'MINMAX.C', 'clamp(int *n, int least, int most)', 'clamp(int *n, int most, int least)')]


def controls(src, im):
    work, wrong = os.path.join(HOME, 'build', 'controls'), 0
    shutil.rmtree(work, ignore_errors=True)
    copy = os.path.join(work, 'src')
    os.makedirs(copy)
    shutil.copytree(os.path.join(src, 'include'), os.path.join(copy, 'include'))
    for what, name, old, new in [('unchanged', 'LIST.C', '', ''), ('unchanged', 'MINMAX.C', '', '')] + MISTAKES:
        text = open(image.find_source(name, src), encoding='latin1').read()
        if old and text.count(old) < 1:
            print('BAD  %-36s %s does not have the piece any more' % (what, name)); wrong += 1; continue
        f = os.path.join(copy, name)
        open(f, 'w', encoding='latin1').write(text.replace(old, new, 1) if old else text)
        equal = check([f], copy, os.path.join(work, 'obj'), im)[f][0]
        right = equal == (what == 'unchanged')
        wrong += not right
        print('%-4s %-36s %-9s %s' % ('ok' if right else 'BAD', what, name, 'equal' if equal else 'differs'))
    print('controls: ' + ('%d WRONG' % wrong if wrong else 'all as they must be'))
    return wrong


def main():
    a, src = list(arguments), os.path.join(TD, 'src')
    flag = lambda x: x in a and (a.remove(x) or True)
    quiet, update, control = flag('-q'), flag('--update'), flag('--controls')
    if '--src' in a:
        k = a.index('--src'); src = os.path.abspath(a[k + 1]); del a[k:k + 2]
    im = image.Image(PROGRAM)
    if control:
        return controls(src, im) > 0
    named = [f if os.path.exists(f) else image.find_source(f, src, *PLACES) or next((x for x in SHARED if os.path.basename(x) == f), None) or sys.exit('no ' + f) for f in a]
    files = named or sorted(f for f in [x for d in [src] + PLACES for x in image.sources_in(d)] + SHARED if segments_of(f))
    for f in files:
        if not segments_of(f):
            sys.exit(os.path.basename(f) + ' has no line %s:' % WORD)
    result = check(files, src, os.environ.get('CHECK_OUT') or os.path.join(HOME, 'build', 'check'), im, ('all',) if named and not quiet else (), update)
    size = 0
    for f, (equal, said, segments) in result.items():
        size += equal * code_size(f, segments, im)
        if not equal or not quiet:
            print(os.path.basename(f), 'equal' if equal else 'DIFFERENT', *segments)
        if not equal and not quiet or 'PROBLEM' in said:
            print(said)
    good = sorted(listed_as(f, src) for f in result if result[f][0])
    print('%d of %d sources equal, %d bytes' % (len(good), len(files), size))
    if named:
        return len(good) < len(files)
    table = os.path.join(HOME, 'matched.txt')
    listed = sorted(x for x in open(table).read().split() if x.endswith(('.C', '.ASM')))
    if update:
        open(table, 'w').write(''.join('%s\n' % f for f in good))
    elif listed != good:
        print('matched.txt is not right: ' + ' '.join(sorted(set(listed) ^ set(good))))
        return True
    return len(good) < len(files)


if __name__ == '__main__':
    sys.exit(main())
