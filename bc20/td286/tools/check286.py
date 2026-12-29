"""Compile the sources shared with ../td for TD286.EXE, with Turbo C 2.01, and compare: whole segments, every address, the data.

    ../../.venv/bin/python tools/check286.py [-q] [--update] [--src DIR] [FILE.C ...]
    ../../.venv/bin/python tools/check286.py --controls

A source names its segments in a line `td286: segNNN ...`, and only those are taken; `td286 opts:` adds switches. With no file named, matched.txt must list
exactly the sources that are equal; --update writes it, and the addresses found into symbols.tsv and dgroup.tsv. --src takes the
sources from a directory other than ../td/src, for a changed copy. --controls makes deliberate mistakes in copies of equal sources,
and each must be found. The keyword `register` is defined away: PLAN.md says why. Two DOS boxes run at once.
Exit status 0 when all agree."""
import contextlib, glob, io, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TD = os.path.join(R, '..', 'td')
TOP = os.path.abspath(os.path.join(R, '..', '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path.insert(0, os.path.join(TD, 'tools'))
import image, multiseg

PROGRAM = image.PROGRAMS['td286']
OPTIONS = '-mm -O -Z -d -Dregister= -DTD286'
BOXES = 2


def switches(f):
    """OPTIONS and those of a line `td286 opts:'"""
    m = re.search(r'/\* td286 opts: (.*?) \*/', open(f, encoding='latin1').read(4000))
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


def compile(files, src, out):
    """OUT/NAME.OBJ and .LOG of each source"""
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(os.path.join(out, 'in'))
    # Turbo C 2.01 wants lines that end with CR and LF
    put = lambda f: open(os.path.join(out, 'in', os.path.basename(f).upper()), 'wb').write(
        open(f, 'rb').read().replace(b'\r', b'').replace(b'\n', b'\r\n'))
    headers = glob.glob(os.path.join(src, 'include', '*'))
    # a source that is a part of another one's module here: `#include "NAME.C"'
    parts = lambda f: [q for n in re.findall(r'^\s*#\s*include "(\w+\.C)"', open(f, encoding='latin1').read(), re.M)
                       for p in [image.find_source(n, src)] if p for q in [p] + parts(p)]
    headers += sorted({q for f in files for q in parts(f)})
    for f in headers + files:
        put(f)
    name = lambda f: os.path.basename(f).upper()
    given = lambda f: ['-f', '%s=%s' % (os.path.join(out, 'in', name(f)), name(f))]
    TC = os.path.join(TOP, 'toolchains')

    def box(k):
        c = ['node', os.path.join(TOP, 'exhume', 'tools', 'dosrun.mjs'), os.path.join(out, 'box%d' % k), '-t', '600']
        for s in (os.path.join(TC, 'TC201', 'BIN', 'TCC.EXE'), os.path.join(TC, 'TC201', 'INCLUDE'), os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')):
            c += ['--stage', s]
        for h in headers:
            c += given(h)
        for f in files[k::BOXES]:
            o = name(f)[:-2]
            c += given(f) + ['-c', 'TCC -c %s -IC:\\ %s > %s.LOG' % (switches(f), name(f), o), '-O', o + '.OBJ', '-O', o + '.LOG']
        subprocess.run(c, capture_output=True, text=True)
        for f in files[k::BOXES]:
            for x in ('.OBJ', '.LOG'):
                p = os.path.join(out, 'box%d' % k, name(f)[:-2] + x)
                if os.path.exists(p):
                    shutil.move(p, os.path.join(out, name(f)[:-2] + x))

    with ThreadPoolExecutor(BOXES) as pool:
        list(pool.map(box, range(min(BOXES, len(files)))))


def check(files, src, out, im, show=(), update=False):
    """{file: (equal, what was said, its segments)}"""
    compile(files, src, out)
    config, result = PROGRAM.config(), {}
    for f in files:
        stem = os.path.basename(f)[:-2].upper()
        segments, made = multiseg.segments(f, PROGRAM), os.path.join(out, stem + '.OBJ')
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
    work, wrong = os.path.join(R, 'build', 'controls'), 0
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
    named = [f if os.path.exists(f) else image.find_source(f, src) or sys.exit('no ' + f) for f in a]
    files = named or sorted(f for f in image.sources_in(src, '.C') if multiseg.segments(f, PROGRAM))
    for f in files:
        if not multiseg.segments(f, PROGRAM):
            sys.exit(os.path.basename(f) + ' has no line td286:')
    result = check(files, src, os.path.join(R, 'build', 'check'), im, ('all',) if named and not quiet else (), update)
    size = 0
    for f, (equal, said, segments) in result.items():
        size += equal * sum(len(im.segs[im.index(s.split('_')[0])].code) for s in segments)
        if not equal or not quiet:
            print(os.path.basename(f), 'equal' if equal else 'DIFFERENT', *segments)
        if not equal and not quiet or 'PROBLEM' in said:
            print(said)
    good = sorted(os.path.relpath(f, src) for f in result if result[f][0])
    print('%d of %d sources equal, %d bytes' % (len(good), len(files), size))
    if named:
        return len(good) < len(files)
    table = os.path.join(R, 'matched.txt')
    listed = sorted(x[len('src/'):] for x in open(table).read().split() if x.endswith('.C'))
    if update:
        open(table, 'w').write(''.join('src/%s\n' % f for f in good))
    elif listed != good:
        print('matched.txt is not right: ' + ' '.join(sorted(set(listed) ^ set(good))))
        return True
    return len(good) < len(files)


if __name__ == '__main__':
    sys.exit(main())
