"""What of Borland C++ 3.0's IDE, BC.EXE, is known already: each of its functions against those of the sources that are here, compiled with the
switches that fit best.

    ../../.venv/bin/python tools/survey.py              a line for each segment, and the sums
    ../../.venv/bin/python tools/survey.py --list 24    the functions of a segment (or of all: --list all) and what each is like
    ../../.venv/bin/python tools/survey.py --errors     the sources that do not compile this way

    compiler   ../bcc/src and ../cpp/src, by 3.0's BCC with -ml -2 -Y -O -Z -G -p: no optimisation that is new in 3.0
    IDE 2.0    ../../bc20/bc/src, by 2.0's BCC with -ml -p -Y -O -Z -d: for the 8086. 2.0 itself was a medium-model program,
               and about ten of its files compile only that way; their functions look less alike than they are
    TLIB       ../../bc20/tlib/src, by the same
    TLINK      the program, TLINK.EXE 3.0

The shares are those of equal instructions, in order, without addresses and constants: `same` is 1.00, `near` 0.75 or more, `alike` 0.60 or more.
Below that a name is only the least unlikely one. The objects are kept in build/survey."""
import argparse, collections, difflib, glob, os, re, shutil, sys
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ROOT = os.path.abspath(os.path.join(R, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'bc30', 'bcc', 'tools'))
import survey as S
M = S.M
OBJECTS = os.path.join(R, 'build', 'survey')
AT = lambda *p: os.path.join(ROOT, *p)
TOOLS = {'BC20': AT('toolchains', 'BC20', 'INCLUDE'), None: None}
dosrun, MORE = M.lm.padlib.dosrun, []


def with_headers(out, files, *a, **k):
    """the sources of 2.0 also take Borland's headers and those of the compiler"""
    have = {name.upper() for _, name in files}; more = {}
    for f in MORE:
        if os.path.isfile(f) and os.path.basename(f).upper() not in have: more.setdefault(os.path.basename(f).upper(), f)
    return dosrun(out, files + [(f, n) for n, f in more.items()], *a, **k)


def group(kind, paths, options, folders, compiler, define, more):
    """the functions of the sources PATHS: [((kind, 'FILE function'), Function)], and the files that do not compile"""
    M.FOLDERS, M.DEFINE, M.PROGRAM, MORE[:] = folders, define, 'BCC' if define else 'CPP', more
    usual = M.compiler if compiler is None else lambda p: compiler
    original, M.compiler = M.compiler, usual
    M.lm.padlib.dosrun = with_headers; M.WORK = os.path.join(OBJECTS, 'work')
    folder = os.path.join(OBJECTS, kind.replace(' ', '')); os.makedirs(folder, exist_ok=True)

    def one(p):
        name = os.path.basename(p)[:-2]; path = os.path.join(folder, name + '.OBJ')
        if not os.path.exists(path):
            obj, log = M.compile(p, options)
            if not obj and compiler: obj = M.compile(p, options.replace('-ml', '-mm'))[0]       # sources that need near data
            if not obj: return name, None, next((l for l in log.splitlines() if 'rror ' in l), log[:80])
            open(path, 'wb').write(obj)
        return name, open(path, 'rb').read(), ''
    with ThreadPoolExecutor(12) as pool: results = list(pool.map(one, paths))
    M.compiler = original
    out, bad = [], []
    for name, obj, error in results:
        if obj is None: bad.append((name, error)); continue
        x = M.fixups(obj); public = collections.defaultdict(dict)
        for n, (s, a) in x['pubs'].items(): public[s][a] = n
        for s in public:
            if not re.search('_TEXT|CODE', x['segs'][s][0]): continue
            d = bytes(x['data'][s]); at = sorted(set(M.starts(d)) | set(public[s]))
            out += [((kind, '%s %s' % (name, public[s].get(a, 'static at %X' % a))), S.function(0, '', d, a, b, set())) for a, b in zip(at, at[1:] + [len(d)])]
    return [x for x in out if len(x[1].codes) >= 8], bad


def program(name):
    P = M.Program(name); M.DATA_IN_CODE.clear(); out = []
    for s, d in sorted(P.code.items()):
        if P.flags[s] & 1: continue
        f = P.functions(s); out += [((s, a), S.function((s, a), '', d, a, b, P.points[s])) for a, b in zip(f, f[1:] + [len(d)])]
    return out, P


def setup(functions):
    global KNOWN, PAIRS
    KNOWN, PAIRS = functions, [S.pairs(f.codes) for _, f in functions]


def nearest(f):
    if len(f.codes) < 8: return 'small', 0, ''
    p = S.pairs(f.codes)
    best = sorted(range(len(KNOWN)), key=lambda i: -S.common(p, PAIRS[i]) if .4 < KNOWN[i][1].size / f.size < 2.5 else 1)[:8]
    share, i = max((difflib.SequenceMatcher(None, f.codes, KNOWN[i][1].codes, False).ratio(), i) for i in best)
    return KNOWN[i][0][0], share, KNOWN[i][0][1]


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('--list', metavar='SEGMENT'); p.add_argument('--errors', action='store_true')
    a = p.parse_args()
    c = lambda *d: sorted(glob.glob(AT(*d, '*', '*.C')) + glob.glob(AT(*d, '*.C')))
    shared, own = AT('bc30', 'cpp', 'src'), AT('bc30', 'bcc', 'src')
    theirs = [f for d in ('toolchains/BC20/INCLUDE', 'bc20/rtl/lib/include', 'bc20/bcc/src/include') for f in glob.glob(AT(d, '*'))]
    compiler = [f for f in c('bc30/cpp/src') + c('bc30/bcc/src') if '/* cc: ' not in open(f, encoding='latin1').read() and os.sep + 'rtl' + os.sep not in f]
    known, bad = group('compiler', compiler, '-ml -2 -Y -O -Z -G -p', [shared, own], None, 'BCC', [])
    for kind, src in (('IDE 2.0', 'bc20/bc/src'), ('TLIB', 'bc20/tlib/src')):
        k, b = group(kind, c(src), '-ml -p -Y -O -Z -d -DIDE', [AT(src)], 'BC20', '', theirs); known += k; bad += b
    known += [(('TLINK', '%d:%04X' % w), f) for w, f in program('TLINK')[0] if len(f.codes) >= 8]
    if a.errors:
        for x in bad: print('%-10s %s' % x)
        return
    new, P = program(os.path.join('..', 'IDE', 'BC'))
    with ProcessPoolExecutor(12, initializer=setup, initargs=(known,)) as pool: found = list(pool.map(nearest, [f for _, f in new], chunksize=16))
    word = lambda kind, share: kind if kind == 'small' else 'none' if share < .6 else 'same' if share == 1 else 'near' if share >= .75 else 'alike'
    if a.list:
        for (w, f), (kind, share, name) in zip(new, found):
            if a.list in ('all', str(w[0])): print('%d:%04X %5d  %-5s %s' % (w + (f.size, word(kind, share), '%.2f %s %s' % (share, kind, name) if name else '')))
        return
    sums, segments, files = collections.defaultdict(collections.Counter), collections.defaultdict(collections.Counter), collections.defaultdict(collections.Counter)
    for (w, f), (kind, share, name) in zip(new, found):
        k = word(kind, share); segments[w[0]][k] += f.size
        sums['' if k in ('small', 'none') else kind][k] += f.size
        if k in ('same', 'near'): files[w[0]][kind + ' ' + name.split()[0]] += f.size
    print('segment  bytes  same  near  the files with the most')
    for s, x in sorted(segments.items()):
        n = sum(x.values()); print('%7d %6d %4d%% %4d%%  %s' % (s, n, 100 * x['same'] / n, 100 * x['near'] / n, ', '.join('%s %d' % y for y in files[s].most_common(3) if y[1] > n / 20)))
    print('%d functions, %d bytes of code; %d bytes in segments of data' % (len(new), sum(f.size for _, f in new), sum(len(d) for s, d in P.code.items() if P.flags[s] & 1)))
    for kind, x in sums.items(): print('%-9s %s' % (kind or 'new', ', '.join('%s %d' % y for y in x.most_common())))


if __name__ == '__main__': main()
