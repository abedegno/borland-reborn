"""Put the whole of seg001 together from the modules of map/library.tsv, in that order, and compare all 14,165 bytes; or
that of Turbo Profiler, 18,697 bytes, from those of ../tprof/map/library.tsv.

    ../../.venv/bin/python tools/seg001.py [--tprof] [-v] [--need] [--spoil OFFSET]

The code comes from the object files: the start-up module and the library that tools/setup.py builds ("old"),
../tdconvrt/rtl's NEARHEAP, Turbo C++ 1.00's CM.LIB, and the five sources of src/ (for the profiler one is in ../tprof/src)
that are built here.
Each module's code is laid behind the one before it with the alignment that its object file asks for. Every fixup is
then applied as TLINK does. An address in seg001 comes from this layout, never from the program. The library's data lies among
the program's, which is not linked here; so the place of each module's data segment is read from the first
address that needs it and every other use has to agree with it, and so has the data itself, byte for byte. The addresses of names
that no module here defines come from symbols.tsv, or in the same way from their first use. Then the relocations are compared.
--need lists what is needed; --spoil changes one byte that a module supplies, which must be found."""
import collections, os, struct, sys
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, 'tools'), os.path.join(R, '..', '..', 'exhume', 'tools'), os.path.join(R, '..', 'tools')]
import config, image, libscan
from build import build
from fixups import fixups

T = image.TOOLCHAINS
FROM = {'old': 'build/lib/lib/CM.LIB', 'tdconvrt': 'build/lib/near/NEARHEAP.OBJ', 'TC100': T + '/TC100/LIB/CM.LIB', 'BC20': T + '/BC20/LIB/CM.LIB'}
TD_OWN = {'OVERLAY?': 'src/lib/OVRHALT.ASM', 'SETARGV': 'src/lib/SETARGV.ASM', 'XCVT': 'src/lib/XCVT.C', 'REALCVT': 'src/lib/REALCVT.C', 'EXEC': 'src/lib/EXEC.ASM'}
# the profiler has the library's own SETARGV, and an old STIME
TPROF_OWN = {'OVERLAY?': 'src/lib/OVRHALT.ASM', 'XCVT': 'src/lib/XCVT.C', 'REALCVT': 'src/lib/REALCVT.C', 'STIME': '../tprof/src/lib/STIME.C', 'EXEC': 'src/lib/EXEC.ASM'}
# defined by the program itself and by a library module that is in the link too: TLINK takes the first, the program's
# modules of tables alone: library.tsv lists code, so it does not have them
TABLES = ('CTYPE', 'FILES', 'FILES2', 'FMODE')
PROGRAMS_OWN = {'td': ('__exitopen', '_setvect'), 'tprof': ('__exitopen',)}


def records(raw):
    p = 0
    while p < len(raw):
        n = struct.unpack_from('<H', raw, p + 1)[0]
        yield raw[p], raw[p + 3:p + 2 + n]; p += 3 + n


def alignment(raw, i):
    a = [b[0] >> 5 for k, b in records(raw) if k == 0x98][i - 1]
    return {1: 1, 2: 2, 3: 16, 4: 256}[a]


def objects(program):
    """[(name, where from, raw object)] in the order of library.tsv, a place once"""
    libs, out, seen = {}, [], set()
    cfg, OWN = program.config(), TD_OWN if program.key == 'td' else TPROF_OWN
    done = {}
    for f in OWN.values():                          # they do not all have the same compiler
        done.update(build(cfg, [os.path.abspath(os.path.join(R, f))]))
    for l in open(program.path('map', 'library.tsv')):
        if l[0] == '#':
            continue
        off, size, name, equal = l.rstrip('\n').split('\t')
        if off in seen or name == 'REMOVE':         # the same bytes as UNLINK
            continue
        seen.add(off)
        if name in OWN:
            stem = cfg.stem(OWN[name])
            if not done[stem][0]:
                sys.exit('\n'.join(done[stem][1]))
            out.append((name, OWN[name], open(cfg.obj(stem), 'rb').read())); continue
        tag = next(t for t in ('tdconvrt', 'old', 'TC100', 'BC20') if t in equal.split())
        path = os.path.join(R, FROM[tag] if name != 'C0' else 'build/lib/lib/C0M.OBJ')
        if path not in libs:
            libs[path] = {os.path.splitext(n)[0].upper(): raw for n, _, _, _, raw in libscan.modules(path)}
        lib = libs[path]
        out.append((name, os.path.relpath(path, os.path.join(R, '..', '..')), bytes(lib[name] if name in lib else next(iter(lib.values())))))
    lib = libs[os.path.join(R, FROM['old'])]
    return out + [(n, 'tables of the library', bytes(lib[n])) for n in TABLES]


def main(a):
    a = list(a); program = image.choose(a); im = image.Image(program); d = im.d[im.hdr:]; verbose = '-v' in a
    SIZE, DG, PROGRAMS = len(im.segs[im.index('seg001')].code), im.dgroup.para, PROGRAMS_OWN[program.key]
    mods, at, ends, start = [], 0, [], {}
    for name, src, raw in objects(program):
        o = fixups(raw)
        code = next(i for i, s in enumerate(o['segs']) if s and s[0] == '_TEXT')
        if name in TABLES:
            mods.append((name, src, o, code, at)); continue
        al = alignment(raw, code); at += -at % al
        mods.append((name, src, o, code, at)); start[name] = at
        at += o['segs'][code][2]
    got, filler = bytearray(SIZE + 64), bytearray(b'\1' * (SIZE + 64))
    syms, base, derived, bad = {}, {}, {}, []
    for name, src, o, code, org in mods:
        for n, (s, off) in o['pubs'].items():
            if s == 0:
                syms[n] = ('abs', off)
            elif s == code:
                syms.setdefault(n, ('code', org + off))
            else:
                syms.setdefault(n, ('data', name, o['segs'][s][0], off))
    known = {}
    for l in open(program.path('symbols.tsv')):
        f = l.split('\t')
        if l[0] != '#' and ':' in f[1] and f[1].count(':') == 1:
            p, q = f[1].split(':'); known[f[0]] = (DG if p == 'DS' else int(p, 16), int(q, 16))
    data, relocs, uses = {}, [], collections.Counter()
    para = lambda m, s: 0 if o['segs'][s][0] == '_TEXT' else DG
    for name, src, o, code, org in mods:
        segs = {i: bytearray(b) for i, b in o['data'].items()}
        for i, b in segs.items():
            data[name, i] = [o['segs'][i], b, bytearray(len(b))]
        got[org:org + len(segs[code])] = segs[code]; filler[org:org + len(segs[code])] = bytes(len(segs[code]))
    if '--spoil' in a:
        got[int(a[a.index('--spoil') + 1], 16)] ^= 1

    def place(key, want):
        """the base of a data segment, or a name's offset: read once, compared afterwards"""
        uses[key] += 1
        return base.setdefault(key, want & 0xFFFF)

    def fix(name, o, code, org, f, buf, pos, here):
        """here: linear address of the place in the program"""
        m, i = f['target']; far = f['loc'] in (2, 3)
        want = lambda: struct.unpack_from('<H', d, here)[0]
        have = struct.unpack_from('<H', buf, pos)[0] if f['loc'] != 2 else 0
        fseg = None
        ext = None
        if m == 0:
            s = i; kind = o['segs'][s][0]
            t = ('code', org) if s == code else ('data', name, kind, 0)
        elif m == 1:
            t = ('group', o['groups'][i][0])
        else:
            ext = o['ext'][i]; t = syms.get(ext) if ext not in PROGRAMS else None
            if t is None and ext in known:
                t = ('fixed',) + known[ext]; uses['symbols.tsv', ext] += 1
            if t is None:
                t = ('unknown', ext)
        if t[0] == 'code':
            seg, off = 0, t[1]
        elif t[0] == 'abs':
            seg, off = 0, t[1]
        elif t[0] == 'group':
            seg, off = DG, 0
            if t[1] != 'DGROUP':                   # C0's tables of start-up and exit functions
                k = ('para', t[1]); uses[k] += 1; seg = base.setdefault(k, want())
        elif t[0] == 'fixed':
            seg, off = t[1], t[2]
        else:
            key = t[1:3]; add = t[3] if t[0] == 'data' else 0
            if f['loc'] == 2:
                k = ('para',) + key; uses[k] += 1; seg, off = base.setdefault(k, want()), 0
            else:
                seg = DG; off = place(key, want() - have - f['disp'] - add) + add
                if f['loc'] == 3:
                    k = ('para',) + key; uses[k] += 1; seg = base.setdefault(k, struct.unpack_from('<H', d, here + 2)[0])
        if f['loc'] in (1, 3, 5):
            v = have + f['disp'] + off
            if not f['rel']:                       # relative to the place: both must be in one segment
                if seg:
                    bad.append('%s: near call of another segment at %04X' % (name, here))
                v -= here + 2
            struct.pack_into('<H', buf, pos, v & 0xFFFF)
        if far:
            q = pos + (2 if f['loc'] == 3 else 0)
            struct.pack_into('<H', buf, q, (struct.unpack_from('<H', buf, q)[0] + seg) & 0xFFFF); relocs.append(here + q - pos)
        if f['loc'] not in (1, 2, 3, 5):
            bad.append('%s: fixup kind %d' % (name, f['loc']))

    count = 0
    for name, src, o, code, org in mods:
        for f in o['fixups']:
            if f['seg'] == code:
                fix(name, o, code, org, f, got, org + f['off'], org + f['off']); count += 1
    n = [k for k in range(SIZE) if got[k] != d[k]]
    want_rel = sorted(r - im.hdr for r in im.rel if im.hdr <= r < im.hdr + SIZE)
    print('%d modules, %d bytes (%d of them filled between modules), %d fixups: %s' % (len(mods) - len(TABLES), at, sum(filler[:SIZE]), count, 'all equal' if not n and at == SIZE else 'DIFFERENT: ' + ' '.join('%04X' % k for k in n[:20])))
    print('relocations: %d of %d, %s' % (len(relocs), len(want_rel), 'the same places' if sorted(relocs) == want_rel else 'DIFFERENT'))
    same = sorted(relocs) == want_rel
    if n and '--spoil' in a:
        return 1
    # the data of the modules whose place is now known
    ok, unk, late, areas, count = 0, [], [], [], 0
    data_end = base['C0', '_BSS']                  # the initialised data ends where C0 begins to clear memory
    for again in range(2):                          # a pointer in the data can be what tells the place of other data
        for name, src, o, code, org in mods:
            for i, s in enumerate(o['segs']):
                p = base.get((name, s[0])) if s and i != code and s[2] else None
                if p is None or (name, i) in areas or p + s[2] > data_end or s[0] != '_DATA':
                    continue
                areas.append((name, i)); relocs = []
                b = bytearray(bytes(o['data'].get(i, b'')).ljust(s[2], b'\0')); lin = DG * 16 + p
                for x in o['fixups']:
                    if x['seg'] == i:
                        fix(name, o, code, org, x, b, x['off'], lin + x['off']); count += 1
                if b != d[lin:lin + s[2]]:
                    bad.append('%s %s: data differs' % (name, s[0]))
                elif sorted(relocs) != sorted(q - im.hdr for q in im.rel if lin <= q - im.hdr < lin + s[2]):
                    bad.append('%s %s: other relocations' % (name, s[0]))
                else:
                    ok += s[2]; data[name, i].append((p, p + s[2]))
    for name, src, o, code, org in mods:
        for i, s in enumerate(o['segs']):
            if s and i != code and s[2] and (name, i) not in areas:
                (late if (name, s[0]) in base else unk).append('%s %s' % (name, s[0]) + ('' if (name, s[0]) in base else ' %d' % s[2]))
    print('data at the places the code gives: %d bytes and %d pointers in them equal%s' % (ok, count, ''.join('\n  PROBLEM ' + b for b in bad)))
    spans = sorted(v[3] for k, v in data.items() if len(v) > 3 and k[0] not in ('C0', 'NEARHEAP', *(TD_OWN if program.key == 'td' else TPROF_OWN)))
    p, left = spans[0][0], []
    for u, v in spans + [(data_end, data_end)]:
        if u > p and any(d[DG * 16 + p:DG * 16 + u]) or u > p + 1:
            left.append('%04X-%04X' % (p, u))
        p = max(p, v)
    print('the initialised data from DS:%04X to its end at %04X is the library\'s; not explained: %s' % (spans[0][0], data_end, ' '.join(left) or 'nothing'))
    other = []
    both = [n for n in syms if n in known and syms[n][0] != 'abs' and n not in PROGRAMS]
    for x in both:
        t = syms[x]
        q = (0, t[1]) if t[0] == 'code' else (DG, base[t[1:3]] + t[3]) if t[1:3] in base else None
        if q and q != known[x]:
            other.append('  note: %s is %04X:%04X in symbols.tsv, %04X:%04X here' % ((x,) + known[x] + q))
    print('%d names are in symbols.tsv too, %d with the same address' % (len(both), len(both) - len(other)))
    print('\n'.join(other))
    pairs = [k for k in base if k[0] != 'para']
    print('%d places in the data taken from their first use; %d of them used again, %d more uses, all equal' % (len(pairs), sum(uses[k] > 1 for k in pairs), sum(uses[k] - 1 for k in pairs)))
    print('uninitialised, only the place checked:', ', '.join(late) or 'none'); print('never named by the code here:', ', '.join(unk) or 'none')
    by = {k[0]: v for k, v in base.items() if len(k) == 1}
    print('names that no module here defines, taken from their first use:', ', '.join('%s=%04X (%d)' % (k, v, uses[k,]) for k, v in sorted(by.items())) or 'none')
    print('names from symbols.tsv:', ', '.join(sorted(k[1] for k in uses if k[0] == 'symbols.tsv')))
    if '--need' in a or verbose:
        for s in dict.fromkeys(m[1] for m in mods):
            print('%-34s %s' % (s, ' '.join(m[0] for m in mods if m[1] == s)))
    if verbose:
        for k, v in sorted(base.items(), key=str):
            print('  ', k, '%04X' % v, uses[k])
    return int(bool(n or bad or left or at != SIZE or not same))


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
