"""Find where each shared source stands in a program of Borland C++ 3.0, and how much of it is equal there.

    ../../.venv/bin/python tools/find.py --tdbc30|--tprofbc30|--tdwbc30|--tprofwbc30 [-v] [--write] [FILE.C ...]

Each source is compiled for the program. A function of the original counts as found when it has the same instructions, and as equal
when also every byte is that the linker does not write; calls are not compared, so only ../../bc20/td/tools/check.py proves a source.
The segment that has most of a source's functions is taken for its own. A list of the sources follows, and what does not compile.
-v also lists the segments that no source was found for. --write puts the line `td bc30: ovrNNN' into sources that have none, when all code segments of the object
were found. For Windows the line has the offset, too, and is written only when the first function was found."""
import collections, glob, os, re, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path[:0] = [os.path.join(R, '..', '..', 'bc20', 'td', 'tools'), os.path.join(R, '..', '..', 'exhume', 'tools')]
import image, targets, build
from omf import module_masked
from iced_x86 import Decoder

FIRST = 3               # so many instructions of a function lead to the places where it can be


def instructions(code):
    """[(offset, length, kind)]; a far call and what TLINK makes of it are of the same kind"""
    raw = [(i.ip, i.len, int(i.code)) for i in Decoder(16, bytes(code), ip=0)]
    out, k = [], 0
    while k < len(raw):
        at, n, kind = raw[k]
        if code[at] == 0x9A:
            out.append((at, n, 'far call'))
        elif bytes(code[at:at + 3]) == b'\x90\x0e\xe8' and k + 2 < len(raw):
            out.append((at, 5, 'far call')); k += 2
        elif bytes(code[at:at + 2]) == b'\x0e\xe8' and k + 1 < len(raw):
            out.append((at, 4, 'near call')); k += 1
        else:
            out.append((at, n, 'call' if code[at] == 0xE8 else kind))
        k += 1
    return out


def compile_all(cfg, files, boxes=7):
    """{file: (object or None, its log)}"""
    groups = collections.defaultdict(list)
    for f in sorted(files, key=os.path.getsize):
        groups[cfg.compiler(f)].append(f)
    jobs = [fs[k::boxes] for fs in groups.values() for k in range(min(boxes, len(fs)))]
    with ThreadPoolExecutor(boxes) as pool:
        logs = [l for l in pool.map(lambda fs: build._session(cfg, fs, 600), jobs)]
    logs = {k: v for l in logs for k, v in l.items()}
    read = lambda p: open(p, 'rb').read() if os.path.exists(p) else None
    return {f: (read(cfg.obj(cfg.stem(f))), logs.get(cfg.stem(f), '')) for f in files}


def main(a):
    program = image.choose(a); verbose, write = '-v' in a, '--write' in a
    if 'bc30' not in program.key or program.key == 'td286bc30':
        sys.exit(__doc__)
    named = [x for x in a if x[0] != '-']
    all_files = [f for d in program.places() for f in image.sources_in(d, '.C') if not open(f, encoding='latin1').read(9) == '/* data: ']
    before = {'tdbc30': ['td'], 'tprofbc30': ['tprof'], 'tdwbc30': ['tdw', 'td'], 'tprofwbc30': ['tprof', 'tdw']}[program.key]     # the programs that it came from
    shared, tdw = os.path.join(image.R, 'src') + os.sep, os.path.join(R, '..', '..', 'bc20', 'tdw', 'src')
    all_files = [f for f in all_files if not f.startswith(shared) or targets.segments(f, program) or any(targets.segments(f, image.PROGRAMS[k]) for k in before)]
    files = [next(f for f in all_files if os.path.basename(f) == os.path.basename(n)) for n in named] or all_files
    im, cfg = image.Image(program), program.config()
    made = compile_all(cfg, files)
    objects, index, bad = {}, collections.defaultdict(list), {}
    for f, (obj, log) in made.items():
        if not obj:
            bad[f] = [re.sub(r'\s+', ' ', l) for l in log.splitlines() if re.search('Error|Fatal|not found', l) and 'None' not in l]
            continue
        _, segs, data, mask, _ = module_masked(obj)
        for i, s in enumerate(segs, 1):
            if s[1].endswith('CODE') and s[2]:
                t = instructions(bytes(data[i])); objects[f, i] = bytes(data[i]), mask[i], t
                for j in range(len(t) - FIRST + 1):
                    index[tuple(x[2] for x in t[j:j + FIRST])].append(((f, i), j))
    votes, equal, first = collections.defaultdict(collections.Counter), collections.defaultdict(collections.Counter), {}
    taken, total = collections.Counter(), 0
    for s in im.codesegs():
        for off, size, _ in im.functions(s):
            total += size
            code = s.code[off - s.start:off - s.start + size]; t = instructions(code)
            if len(t) < FIRST + 1: continue
            kinds, hits = [x[2] for x in t], []
            for key, j in index.get(tuple(kinds[:FIRST]), ()):
                c, m, o = objects[key]
                if [x[2] for x in o[j:j + len(t)]] != kinds: continue
                same = all(k in ('far call', 'near call', 'call') or all(code[x + q] == c[y + q] or m[y + q] for q in range(n))
                           for (x, n, k), (y, _, _) in zip(t, o[j:]))
                hits.append((same, key, j))
            if not hits: continue
            best = [h for h in hits if h[0]] or hits
            for same, key, j in best:
                votes[key][s.index] += size / len(best) ** 2
                if same: equal[key][s.index] += size
                first.setdefault((key, s.index), set()).add(off - o_at(objects[key][2], j))
            taken[s.index] += size if best[0][0] else 0
    # a segment is for one source only where there are overlays; the one with the best claim goes first
    given, theirs = {}, {}
    for v, k, s in sorted(((v, k, s) for k in votes for s, v in votes[k].items()), key=lambda x: -x[0]):
        if k not in given and (program.windows or s not in theirs):
            given[k] = s; theirs[s] = k
    done, where = 0, {}
    for f in sorted(files, key=lambda f: os.path.relpath(f, R)):
        if f in bad: continue
        keys = [k for k in objects if k[0] == f]; line = []
        for k in keys:
            if k not in given: line.append((None, 0, len(objects[k][0]))); continue
            seg = given[k]; e = min(equal[k][seg], len(objects[k][0]))
            line.append((seg, e, len(objects[k][0]))); done += e
        where[f] = line
        name = [im.name(s) if s else '?' for s, _, _ in line]
        if program.windows:
            starts = [collections.Counter(first.get((k, s), ())).most_common(1) for k, (s, _, _) in zip(keys, line)]
            begins = [0 in {x for x in first.get((k, s), ()) } for k, (s, _, _) in zip(keys, line)]
            name = ['%s_%04X' % (n, min(x for x in first[k, s])) if s else n for n, k, (s, _, _) in zip(name, keys, line)]
        own = targets.segments(f, program)
        print('%-34s %3.0f%% of %5d bytes  %s%s' % (f.split('/src/')[-1], 100 * sum(e for _, e, _ in line) / max(1, sum(n for _, _, n in line)), sum(n for _, _, n in line),
                                                  ' '.join(name), '' if not own or own == name else '   its line says ' + ' '.join(own)))
        if write and not own and line and '?' not in name:
            b = open(f, 'rb').read(); nl = b'\r\n' if b'\r\n' in b[:300] else b'\n'
            text = b.split(nl); at = max(i for i, l in enumerate(text[:15]) if re.match(rb'/\* .*(target|part|opts|tdw|tprof|td286)[ \w]*: .*\*/$', l)) + 1 if re.match(rb'/\* .*: ', text[0]) else 0
            text.insert(at, ('/* %s: %s */' % (program.keyword, ' '.join(name))).encode()); open(f, 'wb').write(nl.join(text))
    print('%d sources, %d bytes equal of the %d in functions of the original' % (len(where), done, total))
    for f, why in sorted(bad.items()):
        print('not compiled: %-16s %s' % (os.path.basename(f), '; '.join(why[:2])[:180]))
    if verbose:
        used = {s for l in where.values() for s, _, _ in l}
        for s in im.codesegs():
            if s.index not in used or program.windows and taken[s.index] < .3 * len(s.code):
                print('no source: %s, %d bytes, %d functions, %d equal' % (im.name(s.index), len(s.code), len(im.functions(s)), taken[s.index]))


def o_at(o, j):
    return o[j][0]


if __name__ == '__main__':
    sys.exit(main(arguments))
