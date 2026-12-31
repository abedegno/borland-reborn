"""Give the prototypes in the headers the order that they had in Borland's.

    ../../.venv/bin/python tools/declared.py --tdbc30|--tprofbc30 [--write] [FILE.C ...]

Borland C++ 3.0 lists the public names of a module in the reverse of the order in which they were first declared, and TLINK gives the
entries of an overlay's stub from the end of that list. So the stubs of TD.EXE and TPROF.EXE have the functions in the order of their first
declarations: first those with a prototype in a header, as they stand there, then the others as the source comes to them.

For each source with a segment of its own the order wanted is compared with that of its last object (../../bc20/td/tools/check.py makes it). --write
exchanges prototypes within a header, with their comments; only those under the same #if change places. What that does not settle is listed:
functions that need a prototype, and those whose prototypes are in several headers."""
import collections, os, re, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path[:0] = [os.path.join(R, '..', '..', 'bc20', 'td', 'tools'), os.path.join(R, '..', '..', 'exhume', 'tools')]
import image, targets
from fixups import fixups

Item = collections.namedtuple('Item', 'name first last where')          # lines first to last - 1 of a header; the #ifs around it


def items(lines):
    """the prototypes of a header, each with the comment that belongs to it"""
    out, stack, k = [], [], 0
    while k < len(lines):
        l, start = lines[k], k
        if l.startswith('#if') and k + 3 < len(lines) and lines[k + 2].startswith('#endif') and re.match(r'static\b(?!.*;)|#define\s+[a-z]\w*\s+[a-z]\w*\s*(/\*.*)?$', lines[k + 1]) \
                and re.match(r'[a-z][^;=/]*\(', lines[k + 3]):
            k += 3; l = lines[k]                # a `static' for one program, or another name, belongs to the prototype behind it
        m = re.match(r'\s*#\s*(if|else|elif|endif)', l)
        if m:
            if m[1] == 'if': stack.append(l.strip())
            elif m[1] == 'endif': stack.pop()
            else: stack[-1] += l.strip()
            k += 1; continue
        if l.startswith('/*') and '*/' not in l:
            while '*/' not in lines[k]: k += 1
            k += 1; continue
        m = re.match(r'(?!typedef|extern|#|/|\s|\})[^;=]*?\b(\w+)\(', l)
        if not m:
            k += 1; continue
        n = k
        while ';' not in re.sub(r'/\*.*?(\*/|$)', '', lines[n]): n += 1
        while lines[n].count('/*') > lines[n].count('*/') or n > k and '/*' not in lines[n] and '*/' not in lines[n] and ';' not in lines[n]: n += 1
        whole = ' '.join(lines[k:n + 1])
        if whole.count('/*') > whole.count('*/'):
            while '*/' not in lines[n]: n += 1
        name = m[1].upper() if re.search(r'\bpascal\b', l[:m.start(1)]) else '_' + m[1]
        while n + 1 < len(lines) and re.match(r'#define\s|\s+\S', lines[n + 1]) and not re.match(r'#define\s+[a-z]\w*\s+[a-z]\w*\s*(/\*.*)?$', lines[n + 1]): n += 1        # the values that it takes or gives
        out.append(Item(name, start, n + 1, tuple(stack))); k = n + 1
    return out


def names_first(text):
    """a `#define name otherName', which gives a function a name that the linker sorts elsewhere, has to stand before its prototype: with its #if"""
    nl = '\r\n' if '\r\n' in text else '\n'; lines = text.split(nl)
    for k in range(1, len(lines) - 1):
        m = re.match(r'#define\s+([a-z]\w*)\s+[a-z]\w*\s*(/\*.*)?$', lines[k])
        if m and lines[k - 1].startswith('#if') and lines[k + 1].startswith('#endif'):
            at = next((i.first for i in items(lines) if i.name in ('_' + m[1], m[1].upper()) and i.first < k), None)
            if at is not None:
                block = lines[k - 1:k + 2]; del lines[k - 1:k + 2]; lines[at:at] = block
    return nl.join(lines)


def orders(program, im, path):
    """(the functions in the order wanted, in the order of the object), or None when they cannot be compared"""
    segs = targets.segments(path, program); cfg = program.config()
    obj = cfg.obj(cfg.stem(path))
    if not segs or not os.path.exists(obj): return None
    o = fixups(open(obj, 'rb').read())
    codes = [i for i, s in enumerate(o['segs']) if s and s[1].endswith('CODE')]
    if len(codes) != len(segs): return None
    found = []
    for c, name in zip(codes, segs):
        s = im.segs[im.index(name)]
        if not s.stubs: continue
        ours = sorted((off, n) for n, (si, off) in o['pubs'].items() if si == c)
        theirs = sorted(s.stubs.values())
        have = [n for n, (si, _) in o['pubs'].items() if si == c][::-1]
        if len(ours) != len(theirs):
            print('%-14s %s: %d public functions, the original has %d' % (os.path.basename(path), name, len(ours), len(theirs))); continue
        at = dict(zip(theirs, (n for _, n in ours)))
        found.append((name, [at[b] for _, b in sorted(s.stubs.items())], have))
    return found


def main(a):
    program = image.choose(a); write = '--write' in a; named = [os.path.basename(x) for x in a if x[0] != '-']
    im = image.Image(program)
    dirs = [d for d in program.config().includes if os.path.join('src', 'include') in d and os.path.isdir(d)]
    headers = {}
    for d in dirs[::-1]:
        for h in os.listdir(d):
            headers[os.path.join(d, h)] = open(os.path.join(d, h), encoding='latin1', newline='').read()
    counts = collections.Counter()
    for f in targets.sources(program, '.C'):
        if named and os.path.basename(f) not in named: continue
        for seg, want, have in orders(program, im, f) or []:
            if want == have:
                counts['right'] += 1; continue
            counts['wrong'] += 1
            place = {n: k for k, n in enumerate(want)}; homes = collections.defaultdict(list)
            for h, text in headers.items():
                nl = '\r\n' if '\r\n' in text else '\n'
                lines = text.split(nl); mine = [i for i in items(lines) if i.name in place]
                for i in mine: homes[i.name].append(os.path.basename(h))
                groups = collections.defaultdict(list)
                for i in mine: groups[i.where].append(i)
                new = list(lines); moves = []
                for g in groups.values():
                    for slot, item in zip(g, sorted(g, key=lambda i: place[i.name])):
                        if slot.name != item.name: moves.append((slot, item))
                for slot, item in sorted(moves, key=lambda m: -m[0].first):
                    new[slot.first:slot.last] = lines[item.first:item.last]
                headers[h] = nl.join(new)
            last = max([place[n] for n in homes] or [-1])
            missing = [n for n in want[:last + 1] if n not in homes]
            said = []
            if missing: said.append('no prototype, but the original had one before others: ' + ' '.join(missing))
            files = sorted({h for l in homes.values() for h in l})
            if len(files) > 1: said.append('prototypes in ' + ' '.join(files))
            behind = [n for n in want if n not in homes]
            if behind != [n for n in have if n not in homes]: said.append('without prototype, wanted: ' + ' '.join(behind))
            print('%-14s %s%s' % (os.path.basename(f), seg, ': ' + '; '.join(said) if said else ': headers alone'))
    print('%d segments in the right order, %d not' % (counts['right'], counts['wrong']))
    if write:
        for h, text in headers.items():
            text = names_first(text)
            if open(h, encoding='latin1', newline='').read() != text:
                open(h, 'w', encoding='latin1', newline='').write(text); print('written: ' + os.path.basename(h))


if __name__ == '__main__':
    sys.exit(main(arguments))
