"""What of Borland C++ 3.0's BCC.EXE is known already: compare each of its functions with those of CPP.EXE 3.0, which ../cpp has as
source, and with those of BCC 2.0 (../../bc20/bcc), compiled again with 3.0's compiler.

    ../../.venv/bin/python tools/survey.py              a line for each segment, and the sums
    ../../.venv/bin/python tools/survey.py --list 54    the functions of a segment (or of all: --list all) and what each is like

The numbers after the names are shares of equal instructions, in order. Against CPP, addresses and constants are left out. Against
2.0 constants count, since the messages, tokens and kinds are numbers, and two functions that have nothing to do with each other get 0.3 to
0.4. Below 0.45 a name is only the least unlikely one. The objects of 2.0's sources are kept in build/survey."""
import argparse, collections, difflib, glob, math, os, re, shutil, sys, tempfile
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ROOT = os.path.abspath(os.path.join(R, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'bc30', 'cpp', 'tools'))
import match as M
from iced_x86 import Mnemonic, OpKind

lm = M.lm
SOURCE = os.path.join(ROOT, 'bc20', 'bcc', 'src')
OBJECTS = os.path.join(R, 'build', 'survey')
OPTIONS = '-mm -2 -Y -O2 -p'                                # 2.0's compiler is a medium-model program
MESSAGES = {'BCC': 6, 'CPP': 14}                            # the segment that has only texts
IMMEDIATE = {getattr(OpKind, n) for n in dir(OpKind) if 'IMMEDIATE' in n}
WITH_CONSTANT = {Mnemonic.CMP, Mnemonic.PUSH, Mnemonic.MOV, Mnemonic.TEST, Mnemonic.AND, Mnemonic.OR, Mnemonic.SUB}
CPP_LIKE, OLD_LIKE = .6, .45
Function = collections.namedtuple('Function', 'where name size shape codes constants')     # shape: with the constants


def function(where, name, d, a, b, relocated):
    shape, constants = [], collections.Counter()
    for i in M.instructions(d, a, b):
        code = int(i.mnemonic); shape.append(code)
        if i.mnemonic not in WITH_CONSTANT or any(p in relocated for p in range(i.ip16, i.ip16 + i.len)): continue
        for j in range(i.op_count):
            v = i.immediate(j) & 0xffff if i.op_kind(j) in IMMEDIATE else 0
            if v > 2: constants[v] += 1; shape[-1] = code, v
    return Function(where, name, b - a, shape, [x if isinstance(x, int) else x[0] for x in shape], constants)


def program(name, symbols):
    P, out = M.Program(name), []
    for s, d in sorted(P.code.items()):
        if P.flags[s] & 1 or s == MESSAGES[name]: continue
        f = P.functions(s)
        out += [function((s, a), symbols.get('%d:%04X' % (s, a), '%d:%04X' % (s, a)), d, a, b, P.points[s]) for a, b in zip(f, f[1:] + [len(d)])]
    return out


def compile_old(path):
    """a source of 2.0 with 3.0's compiler; through the assembler when its own does not take the source"""
    name = os.path.basename(path)[:-2]; obj = os.path.join(OBJECTS, name + '.OBJ')
    if os.path.exists(obj): return
    dos = lambda b: b.replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
    out = tempfile.mkdtemp(dir=OBJECTS); files = []
    for p in [path] + sorted(glob.glob(os.path.join(SOURCE, 'include', '*'))):
        q = os.path.join(out, 'x' + os.path.basename(p)); open(q, 'wb').write(dos(open(p, 'rb').read())); files.append((q, os.path.basename(p)))
    files.append((os.path.join(lm.TC, 'INCLUDE'), 'INCLUDE'))
    for more in ('', ' -B'):
        lm.padlib.dosrun(out, files, ['BCC -c -IINCLUDE %s%s %s.C' % (OPTIONS, more, name)], [name + '.OBJ'],
                         stage=[os.path.join(M.BIN, x) for x in ['BCC.EXE', 'TASM.EXE'] + lm.EXTENDER], timeout=60, retries=1)
        if os.path.exists(os.path.join(out, name + '.OBJ')): os.replace(os.path.join(out, name + '.OBJ'), obj); break
    shutil.rmtree(out, ignore_errors=True)


def old_functions():
    paths = [p for p in sorted(glob.glob(os.path.join(SOURCE, '*', '*.C'))) if p.split(os.sep)[-2] not in ('heap', 'rtl', 'overlay', 'float')]
    os.makedirs(OBJECTS, exist_ok=True)
    with ThreadPoolExecutor(10) as pool: list(pool.map(compile_old, paths))
    out, missing = [], []
    for p in paths:
        name = os.path.basename(p)[:-2]; obj = os.path.join(OBJECTS, name + '.OBJ')
        if not os.path.exists(obj): missing.append(name); continue
        x = M.fixups(open(obj, 'rb').read()); public = collections.defaultdict(dict)
        for n, (s, a) in x['pubs'].items(): public[s][a] = n
        for s in public:
            if not x['segs'][s][0].endswith('_TEXT'): continue
            d = bytes(x['data'][s]); relocated = {q['off'] + k for q in x['fixups'] if q['seg'] == s for k in (0, 1)}
            at = sorted(set(M.starts(d)) | set(public[s]))
            out += [function(name, public[s].get(a, 'static at %X' % a), d, a, b, relocated) for a, b in zip(at, at[1:] + [len(d)])]
    return out, missing


pairs = lambda codes: collections.Counter(zip(codes, codes[1:]))


def common(a, b): return 2 * sum((a & b).values()) / (sum(a.values()) + sum(b.values()) or 1)


def setup(cpp, old):
    global CPP, OLD, CPP_PAIRS, OLD_PAIRS, weight
    CPP, OLD = cpp, old; CPP_PAIRS, OLD_PAIRS = [pairs(f.codes) for f in cpp], [pairs(f.codes) for f in old]
    seen = collections.Counter(v for f in old for v in f.constants)
    weight = lambda c: sum(math.log(1 + len(old) / (1 + seen[v])) * n for v, n in c.items())


def nearest(f, in_cpp=True):
    """(share, function) of CPP, and of 2.0 when CPP has none"""
    if not in_cpp: return nearest_old(f)
    p = pairs(f.codes)
    i = sorted(range(len(CPP)), key=lambda i: -common(p, CPP_PAIRS[i]))[:6]
    share, k = max((difflib.SequenceMatcher(None, CPP[i].codes, f.codes, False).ratio(), i) for i in i)
    if share >= CPP_LIKE and (f.size >= 40 or share > .95): return 'CPP', share, CPP[k].name
    return nearest_old(f)


def nearest_old(f):
    if f.size < 60: return 'small', 0, ''
    score, w, p = [], weight(f.constants), pairs(f.codes)
    for i, o in enumerate(OLD):
        if .3 < o.size / f.size < 3: score.append((common(p, OLD_PAIRS[i]) + 2 * weight(f.constants & o.constants) / (w + weight(o.constants) or 1), i))
    if not score: return 'none', 0, ''
    share, k = max((difflib.SequenceMatcher(None, f.shape, OLD[i].shape, False).ratio(), i) for _, i in sorted(score, reverse=True)[:8])
    return '2.0' if share >= OLD_LIKE else 'none', share, '%s %s' % (OLD[k].where, OLD[k].name)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); p.add_argument('--list', metavar='SEGMENT')
    a = p.parse_args()
    names = {w: n for n, w in M.symbols().items()}
    cpp = program('CPP', names); M.DATA_IN_CODE.clear(); new = program('BCC', {}); old, missing = old_functions()
    if missing: print('2.0\'s files that do not compile here:', ' '.join(missing))
    with ProcessPoolExecutor(10, initializer=setup, initargs=(cpp, old)) as pool: 
        found = list(pool.map(nearest, new, chunksize=8))
        # a function of CPP is that of one function here, the most similar; the others that are like it are looked for in 2.0
        best = {}
        for i, (kind, share, name) in enumerate(found):
            if kind == 'CPP' and share > best.get(name, (0, 0))[0]: best[name] = share, i
        again = [i for i, x in enumerate(found) if x[0] == 'CPP' and best[x[2]][1] != i]
        for i, x in zip(again, pool.map(nearest, [new[i] for i in again], [False] * len(again), chunksize=8)): found[i] = x
    if a.list:
        for f, (kind, share, name) in zip(new, found):
            if a.list in ('all', str(f.where[0])): print('%d:%04X %5d  %-5s %s' % (f.where + (f.size, kind, '%.2f %s' % (share, name) if name else '')))
        return
    total, sums, files = collections.Counter(), collections.defaultdict(collections.Counter), collections.defaultdict(collections.Counter)
    for f, (kind, share, name) in zip(new, found):
        total[kind] += f.size; sums[f.where[0]][kind] += f.size
        if kind == '2.0':
            files[f.where[0]][name.split()[0]] += f.size
            if share >= .6: total['clear'] += f.size
    print('segment  bytes  CPP  2.0  the files of 2.0 with the most')
    for s, c in sorted(sums.items()):
        n = sum(c.values()); print('%7d %6d %3d%% %3d%%  %s' % (s, n, 100 * c['CPP'] / n, 100 * c['2.0'] / n, ' '.join('%s %d' % x for x in files[s].most_common(3) if x[1] > n / 20)))
    print('%d functions, %d bytes: %d like CPP\'s; %d like 2.0\'s, of them %d with a share of 0.6 or more; %d like neither; %d in small ones'
          % (len(new), sum(f.size for f in new), total['CPP'], total['2.0'], total['clear'], total['none'], total['small']))


if __name__ == '__main__': main()
