"""Check the sources that have no code: the far texts, and the tables of DGROUP that no code file defines.

    ../../.venv/bin/python tools/datacheck.py [--tprof|--tdw|--tdwbc30|--tprofwbc30] [-q] [--new] [--control] [src/FILE.C ...]

Such a source says in its first line where its data lies: `data: seg191-seg304` for far variables, each of which has a
segment of its own, or `data: DS:5700` for near data that starts there. With no file named, every source of src/ with
such a line is checked. --tprof does it for TPROF.EXE: there the line is `tprof data: ...', in the first lines of a source of
src/ that both programs have or of ../tprof/src. --tdw does it for TDW.EXE, with the line `tdw data: ...' and the sources of
../tdw/src; --tdwbc30 and --tprofwbc30 for those of Borland C++ 3.0, with `tdw bc30 data:' and `tprofw bc30 data:'. There the far variables of a source lie one behind the other in one segment, and `seg044_0010' says where they begin (`seg046': at 0).
A source that has code as well is multiseg.py's.

Each is compiled, its segments are put where the program has them, and every fixup is applied as TLINK does. Then all bytes
and the relocations have to be equal, no segment may be missing or left over, and every public name must have the address
of symbols.tsv. The address of an outside name comes from symbols.tsv or from another of these sources. For a name that
neither has it is read from the first pointer that needs it, every other use has to agree, and the name is reported.

--new prints the names that symbols.tsv lacks, as lines for it. --control spoils each object three times: a letter, the
target of a pointer, the order of two variables; each has to be found. -q shows only the total. Exit status 0 when all agree."""
import copy, os, re, struct, sys
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, 'tools'), os.path.join(R, '..', '..', 'exhume', 'tools')]
import config, image
from build import build
from fixups import fixups

LINE = r'/\* %s: (?:DS:([0-9A-F]{4})|seg(\d{3})-seg(\d{3})) \*/'
WINDOWS_LINE = r'/\* %s data: (?:DS:([0-9A-F]{4})|seg(\d{3})(?:_([0-9A-F]{4}))?) \*/'


def where(path, program):
    """('DS', offset) or ('far', first, last), or None for a source with code"""
    with open(path, encoding='latin1') as f:
        if program.key == 'td':
            m = re.match(LINE % 'data', f.readline())
        elif program.windows:
            lines = [f.readline() for _ in range(20)]
            m = next(filter(None, (re.match(WINDOWS_LINE % program.keyword, l) for l in lines)), None)
            if any(l.startswith('/* %s: ' % program.keyword) for l in lines):
                return None                             # it has code, too: multiseg.py
            if m and m.group(2):
                return 'behind', int(m.group(2)), int(m.group(3) or '0', 16)
        else:
            m = next(filter(None, (re.match(LINE % ((program.keyword or 'tprof').rstrip(':') + ' data'), f.readline()) for _ in range(5))), None)
    return m and (('DS', int(m.group(1), 16)) if m.group(1) else ('far', int(m.group(2)), int(m.group(3))))


def flat(im):
    """a New Executable as if its segments lay one behind the other in the file, with every address in place, and the places of segment words"""
    d, segs, rel = bytearray(), [], []
    for s in im.segs:
        segs.append(s._replace(base=len(d))); rel += [len(d) + r for r in s.relocs]; d += s.code
    im.d, im.segs, im.rel, im.dgroup = bytes(d), segs, sorted(rel), segs[im.dgroup.index]
    return im


def symbols(program):
    """{name: (paragraph or 'DS', offset)}"""
    out = {}
    for l in open(program.path('symbols.tsv')):
        p = l.rstrip('\n').split('\t')
        if l[0] != '#' and len(p) > 1 and re.fullmatch(r'(DS|[0-9A-F]{4}):[0-9A-F]{4}', p[1]):
            para, off = p[1].split(':')
            out[p[0]] = (para if para == 'DS' else int(para, 16), int(off, 16))
    return out


class Source:
    """an object, and {segment of the object: (paragraph, offset, file offset, size there)}"""
    def __init__(self, path, raw, im):
        self.name, self.o, self.im = os.path.basename(path), fixups(raw), im
        self.place, self.problems = {}, []
        w, segs = where(path, im.program), self.o['segs']
        used = [i for i in range(1, len(segs)) if segs[i][2]]
        if w[0] == 'DS':
            for i in used:
                if segs[i][0] == '_DATA':
                    self.place[i] = (im.dgroup.para, w[1], im.dgroup.base + w[1], segs[i][2])
                elif segs[i][0] != '_BSS':
                    self.problems.append('%s has %d bytes' % segs[i][::2])
        elif w[0] == 'behind':
            s, at = im.segs[w[1]], w[2]
            for i in used:
                if segs[i][1] == 'FAR_DATA':
                    self.place[i] = (s.para, at, s.base + at, segs[i][2]); at += segs[i][2]
                elif segs[i][0] != '_BSS':
                    self.problems.append('%s has %d bytes' % segs[i][::2])
        else:
            far = [i for i in used if segs[i][1] == 'FAR_DATA']
            self.problems += ['%s has %d bytes' % segs[i][::2] for i in used if i not in far]
            if len(far) != w[2] - w[1] + 1:
                self.problems.append('%d far segments, want %d' % (len(far), w[2] - w[1] + 1))
            for i, s in zip(far, im.segs[w[1]:w[2] + 1]):
                self.place[i] = (s.para, s.start, s.base, len(s.code))
        self.bss = [i for i in used if segs[i][0] == '_BSS']

    def publics(self):
        return {n: (self.place[i][0], self.place[i][1] + off) for n, (i, off) in self.o['pubs'].items() if i in self.place}


def check(s, known, derived):
    """the problems of a source; an address that only a pointer tells is added to DERIVED"""
    im, o, bad = s.im, s.o, list(s.problems)
    dg = im.dgroup.para
    word = lambda p: struct.unpack_from('<H', im.d, p)[0]
    norm = lambda a: (dg if a[0] == 'DS' else a[0], a[1])
    count = 0
    for i, (para, off, base, size) in s.place.items():
        b, rel = bytearray(o['data'][i]), []
        for x in (x for x in o['fixups'] if x['seg'] == i):
            at, (tm, ti) = x['off'], x['target']
            name = o['ext'][ti] if tm == 2 else None
            far = x['loc'] == 3
            if x['loc'] not in (1, 2, 3, 5):
                bad.append('fixup of type %d at %04X' % (x['loc'], off + at)); continue
            if tm == 0:
                to = s.place.get(ti)
            elif tm == 1:
                to = (dg, 0)
            elif name in known:
                to = norm(known[name])
            else:                                       # what the pointer in the program says, less what the object adds
                a = (word(base + at) - struct.unpack_from('<H', b, at)[0] - x['disp']) & 0xFFFF
                to = derived.setdefault(name, (word(base + at + 2) if far else dg, a)) if x['loc'] != 2 else None
            if far and x['frame'][0] == 1 and to and to[0] != dg:       # `extern char far a[], b[]' makes only a[] far
                bad.append('%s is not declared far' % name)
            if not to:
                bad.append('no address for %s at %04X' % (name or o['segs'][ti][0], off + at)); continue
            if x['loc'] == 2:
                struct.pack_into('<H', b, at, to[0]); rel.append(base + at); continue
            struct.pack_into('<H', b, at, (struct.unpack_from('<H', b, at)[0] + to[1] + x['disp']) & 0xFFFF)
            if far:
                struct.pack_into('<H', b, at + 2, (struct.unpack_from('<H', b, at + 2)[0] + to[0]) & 0xFFFF); rel.append(base + at + 2)
        want = im.d[base:base + len(b)]
        if len(b) != size:
            bad.append('%s: %d bytes, want %d' % (o['segs'][i][0], len(b), size))
        n = [k for k in range(len(b)) if b[k] != want[k]]
        if n:
            bad.append('%s: %d bytes differ, the first at %04X:%04X' % (o['segs'][i][0], len(n), para, off + n[0]))
        if sorted(rel) != [r for r in im.rel if base <= r < base + len(b)]:
            bad.append('%s: other relocations' % o['segs'][i][0])
        count += len(b)
    for n, a in s.publics().items():
        if n in known and norm(known[n]) != a:
            bad.append('%s is at %04X, want %04X' % (n, a[1], known[n][1]))
    bases = {n: known[n][1] - off for n, (i, off) in o['pubs'].items() if i in s.bss and n in known}
    if len(set(bases.values())) > 1:
        bad.append('_BSS has several places: ' + ', '.join('%s %04X' % x for x in sorted(bases.items())))
    return bad, count


def spoil(s, how):
    """a copy of S with a mistake in it"""
    s = copy.copy(s); s.o = o = copy.deepcopy(s.o)
    fx = {(x['seg'], x['off'] + k) for x in o['fixups'] for k in range(4)}
    if how == 'letter':
        free = [(i, k) for i in s.place for k in range(len(o['data'][i])) if (i, k) not in fx]
        if not free:
            return None
        i, k = next(((i, k) for i, k in free if chr(o['data'][i][k]).isalpha()), free[0])
        b = bytearray(o['data'][i]); b[k] ^= 1; o['data'][i] = b
    elif how == 'pointer':
        x = [x for x in o['fixups'] if x['seg'] in s.place and x['loc'] in (1, 3, 5)]
        if not x:
            return None
        x = x[len(x) // 2]
        other = next((y for y in o['fixups'] if y['target'][0] == x['target'][0] and y['target'] != x['target']), None)
        if other:
            x['target'] = other['target']
        else:
            x['disp'] += 1
    elif len(s.place) > 1:
        a, b = [i for i in s.place if o['segs'][i][2] < 100][:2]
        s.place = dict(s.place); s.place[a], s.place[b] = s.place[b], s.place[a]
    else:                                               # two neighbours in _DATA that are not the same
        i, = s.place
        b = bytes(o['data'][i]); p = sorted({off for j, off in o['pubs'].values() if j == i} | {len(b)})
        a, m, e = next(t for t in zip(p, p[1:], p[2:]) if b[t[0]:t[1]] != b[t[1]:t[2]])
        o['data'][i] = b[:a] + b[m:e] + b[a:m] + b[e:]
        to = lambda j, off: off + e - m if j == i and a <= off < m else off - m + a if j == i and m <= off < e else off
        o['pubs'] = {n: (j, to(j, off)) for n, (j, off) in o['pubs'].items()}
        for x in o['fixups']:
            x['off'] = to(x['seg'], x['off'])
    return s


def main(a):
    a = list(a); program = image.choose(a)
    some, flags = [x for x in a if x[0] != '-'], {x for x in a if x[0] == '-'}
    if flags - {'-q', '--new', '--control'}:
        sys.exit(__doc__)
    quiet = '-q' in flags or '--new' in flags
    cfg = program.config()
    dirs = program.places()
    every = [f for d in dirs for f in image.sources_in(d, '.C') if where(f, program)]
    chosen = [os.path.abspath(f) for f in some] or every
    for f in chosen:
        if not where(f, program):
            sys.exit(f + ': its first line does not say where its data lies')
    every += [f for f in chosen if f not in every]      # the others are needed for the addresses of their names
    done = build(cfg, every)
    im, known, derived, src, new = image.Image(program), symbols(program), {}, {}, {}
    if program.windows:
        im = flat(im)
    for f in every:
        ok, said = done[cfg.stem(f)]
        if ok:
            src[f] = Source(f, open(cfg.obj(cfg.stem(f)), 'rb').read(), im)
        elif f in chosen:
            print('\n'.join(said))
    for s in src.values():
        for n, v in s.publics().items():
            if n not in known:
                new[n] = v
    listed, known = known, {**new, **known}
    good = total = 0
    for f in chosen:
        if f not in src:
            print('%-18s does not compile' % os.path.relpath(f, R)); continue
        s = src[f]; bad, n = check(s, known, derived); ok = not bad; found = []
        if '--control' in flags and ok:
            for how in ('letter', 'pointer', 'order'):
                t = spoil(s, how)
                r = check(t, known, dict(derived))[0] if t else None
                found.append('%s: %s' % (how, {'letter': 'nothing but pointers', 'pointer': 'no pointers'}[how] if t is None else 'found' if r else 'NOT FOUND'))
                ok = ok and r != []
        good += ok; total += n
        if not quiet or not ok:
            w = where(f, program)
            print('%-18s %-13s %5d bytes  %s' % (os.path.relpath(f, R), 'DS:%04X' % w[1] if w[0] == 'DS' else 'seg%03d_%04X' % w[1:] if w[0] == 'behind' else 'seg%03d-seg%03d' % w[1:], n, 'equal' if ok else 'DIFFERS') + ('   control: ' + ', '.join(found) if found else ''))
            for l in bad:
                print('    ' + l)
    line = lambda n, v: '%s\t%s:%04X\tprovisional' % (n, 'DS' if v[0] == im.dgroup.para else '%04X' % v[0], v[1])
    names = {**new, **derived}
    if '--new' in flags:
        print('\n'.join(line(n, names[n]) for n in sorted(names)))
    elif names and not quiet:
        print('%d names are not in symbols.tsv (--new lists them)%s' % (len(names), '; read from a pointer: ' + ' '.join(sorted(derived)) if derived else ''))
    print('%d of %d sources of data equal: %d bytes' % (good, len(chosen), total), file=sys.stderr if '--new' in flags else sys.stdout)
    return good != len(chosen)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
