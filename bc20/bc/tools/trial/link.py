"""The trial link of BC.EXE: sources where there are any, fillers with the original's bytes for the rest.

    link.py [--natural] [--without NAME] [-v]           then a comparison by region (region.py)

link.tsv has one line for each source: its path and the place of its code. Everything else is found: where its data belongs (parts.py), what is left
for fillers, and the order of the modules, from three facts of the original: the parts of each segment lie in the order of the modules, the overlays'
stubs too, and the header's relocations. --natural leaves the order of public names as the compiler wrote it. A source in the list is always used, also when it differs from the original."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from orig import *; from filler import *; from omfw import *; from parts import *; import dos, tlinkrun, region
import parts as parts_module
WORK, OUT = tlinkrun.WORK, tlinkrun.OUT


WORSE, RESULT = 0, {}                                                 # for run.py


def claims(O):
    """{region: [(from, to, source)]} without overlaps; a source that overlaps with one before is left out and said so"""
    c = collections.defaultdict(list); out = set()
    for n, p in O.items():
        mine = [(r, a, a + p.o['segs'][i][2]) for i, (r, a) in p.at.items() if p.o['segs'][i][2]]
        over = [(r, x[2], '%s:%04X-%04X, %04X-%04X' % (r, a, b, x[0], x[1])) for r, a, b in mine for x in c[r] if x[0] < b and a < x[1]]
        if over: print('LEFT OUT %s: its place is taken by %s (%s)' % (n, *over[0][1:])); out.add(n); continue
        for r, a, b in mine: c[r].append((a, b, n))
    for n in out: del O[n]
    for l in c.values(): l.sort()
    return c


def cuts(B):
    """{region: offsets} where the relocation table goes from one part of a segment to another module and comes back later: two modules"""
    runs = collections.defaultdict(list); last = None
    if BCX: return {}
    for r, o, f in B.sites:
        if r != last: runs[r].append([]); last = r
        runs[r][-1].append(o)
    return {r: [(max(a) + 3) & ~1 for a, b in zip(l, l[1:]) if max(a) < min(b)] for r, l in runs.items()}


# _DATA goes on at a paragraph here: in front of EDITCALL.ASM's variables, and in BCX.OVY in front of the linker's names
PARAGRAPH = {('DATA', 0x2E90), ('DATA', 0x8800)} if BCX else {('DATA', 0x8760)}


def gaps(B, c):
    """the fillers' parts [(region, from, to)], and the number of bytes that are only the linker's padding"""
    out, pad = [], 0; cut = cuts(B)
    for r in [s.index for s in B.im.segs if s.index not in (DGROUP, DGROUP + 1, BSS_ROW, END_ROW, STACK, GHOST)] + list(PARTS):
        a, end = B.extent(r)
        if a == end and r not in B.manager:
            if B.im.segs[r].flags & 2: out.append((r, a, end))
            continue
        for x, y, _ in c.get(r, []) + [(end, end, None)]:
            if x == end and x == a + 1 and x % 2 == 0 and B.bytes(r, a, x) == b'\0': out.append((r, x, x)); pad += 1     # another module's empty, word-aligned part
            elif r in B.manager and x > a and x % 16 == 0 and x - a < 16 and not any(B.bytes(r, a, x)) and a: pad += x - a
            elif x == a + 1 and x % 2 == 0 and B.bytes(r, a, x) == b'\0' and a: pad += 1
            elif (r, x) in PARAGRAPH and 0 < x - a < 16 and not any(B.bytes(r, a, x)): pad += x - a
            elif x > a:
                if x == end and isinstance(r, int): pass
                elif a & 1 and r != 'BSS' and B.bytes(r, a, a + 1) == b'\0' or a & 1 and r == 'BSS' and a not in B.data_names: a += 1; pad += 1       # behind a source: the next module's word alignment
                e = [a] + [k for k in cut.get(r, []) if a < k < x] + [x]; out += [(r, *z) for z in zip(e, e[1:])]
            a = y
    return out, pad


def ordered(B, mods):
    """MODS {name: parts} in link order"""
    where = collections.defaultdict(list); after = collections.defaultdict(set); why = {}
    for m, l in mods.items():
        for r, a, b in l: where[r].append((a, b, m))
    def edge(x, y, w):
        if x != y and y not in after[x]: after[x].add(y); why[x, y] = w
    first = []
    for r, l in where.items():
        l.sort()
        for x, y in zip(l, l[1:]): edge(x[2], y[2], '%s %04X, %04X' % (r, x[0], y[0]))
    over = [s.index for s in B.im.segs if s.flags & 2]
    for x, y in zip(over, over[1:]): edge(where[x][0][2], where[y][0][2], 'overlays %d, %d' % (x, y))
    last = None; rank = {}; soft = []
    for r, o, f in () if BCX else B.sites:                  # BCX.OVY has no list
        if r == SEGTABLE: continue
        m = next(z[2] for z in where[r] if z[0] <= o < z[1]); rank.setdefault(m, len(rank))
        if last and m != last: soft.append((last, m, '%s:%04X' % (r, o)))
        last = m
    def reaches(x, y):
        seen, q = {x}, [x]
        while q:
            for z in after[q.pop()]:
                if z == y: return True
                if z not in seen: seen.add(z); q.append(z)
        return False
    against = []
    for x, y, w in soft:                                    # the relocations give way where a segment's parts say otherwise
        if reaches(y, x): against.append((x, y, w))
        else: edge(x, y, 'relocations ' + w)
    if against: print('the order of the relocations contradicts the order of the parts %d times: %s' % (len(against), '; '.join('%s then %s (%s)' % (os.path.basename(x), os.path.basename(y), w) for x, y, w in against[:30])))
    need = collections.Counter(y for l in after.values() for y in l); import heapq
    key = lambda m: (rank.get(m, 9999), m); q = [(key(m), m) for m in mods if not need[m]]; heapq.heapify(q); out = []
    while q:
        m = heapq.heappop(q)[1]; out.append(m)
        for y in after[m]:
            need[y] -= 1
            if not need[y]: heapq.heappush(q, (key(y), y))
    if len(out) < len(mods):                                # show one ring
        left = set(mods) - set(out); m = min(left); path = []
        pre = lambda y: next(x for x in left if y in after[x])
        while m not in path: path.append(m); m = pre(m)
        ring = path[path.index(m):][::-1]; ring.append(ring[0])
        print('NO ORDER: %d modules; a ring:' % len(left)); [print('    %s before %s: %s' % (x, y, why[x, y])) for x, y in zip(ring, ring[1:])]
        raise SystemExit(1)
    return out


def kinds(accept):
    """the corrections in the objects against the limits of kinds.tsv: more of a kind than its limit is an error, run.py lowers the limit when there are fewer (--accept sets it anew)"""
    path = table('kinds.tsv'); old = {r[0]: int(r[1]) for r in rows(path)} if os.path.exists(path) else {}; worse = 0
    print('corrected in the objects, the limit behind:')
    for k in sorted(set(old) | set(KINDS)):
        n, m = KINDS[k], old.get(k, 0)
        each = k.startswith('segment with another') and m > 0      # every overlay brings one, so a new source raises it: only a new kind is an error
        bad = n > m and not accept and not each
        if n or m: print('  %5d %5d  %s%s' % (n, m, k, '   MORE THAN BEFORE' if bad else ''))
        worse += bad; old[k] = n if accept or each else min(n, m)
    RESULT['kinds'] = '# kinds of corrections that tools/link.py makes in the objects, and how many are allowed; make trial lowers a number by itself, only --accept raises it. Names and classes of segments follow the sources\n' + ''.join('%s\t%d\n' % z for z in sorted(old.items()))
    if worse: print('ERROR: %d kinds of corrections have become more' % worse)
    return worse


def main(arguments):
    a = verbose = arguments;     B = Original(open(os.path.join(HOME, 'tree.txt')).read().strip()); im = B.im
    for n, a in rows(table('names.tsv')):
        s, o = a.split(':'); k = ('DS' if s == 'DS' else im.index(s), int(o, 16)); B.names[n] = k
        for l in list(B.data_names.values()) + list(B.code_names.values()):
            if n in l: l.remove(n)
        for d in (B.data_names, B.code_names):
            for z in [z for z, l in d.items() if not l]: del d[z]
        (B.data_names[k[1]] if s == 'DS' else B.code_names[k]).append(n)
    natural = '-natural' in a or '--natural' in a
    skip = [a[i + 1] for i, x in enumerate(a) if x == '--without']
    R = sorted((r for r in rows(table('link.tsv')) if not any(s in r[0] for s in skip)), key=lambda r: r[0].startswith('bcc/'))
    O = objects([r for r in R if r[1] != '-'], B)
    if BCX:
        for n, p in list(O.items()):
            bad = [x for x in p.notes if x[:8] == 'NO PLACE' and 'LINKER_VARIABLES' not in x and 'EDITDATA' not in x and 'BIOS_DATA' not in x]; d = differs(p, B)
            if d or bad: print('FILLER for %s: %s' % (n, '%d bytes are not the original\'s' % d if d else bad[0])); del O[n]
    c = claims(O)
    for n, p in O.items():
        d = differs(p, B)
        if d: print('%s: %d bytes are not the original\'s' % (n, d))
        for x in p.notes:
            if 'EDITDATA' not in x and 'BIOS_DATA' not in x: print('%s: %s' % (n, x))
    # names: what the sources define, at the address where the original has it; what they use, by address
    defined, at = {}, {}; stat = collections.Counter()
    for n, p in O.items():
        for x, (s, off) in p.o['pubs'].items():
            if s in p.drop: continue
            if s not in p.at or p.at[s] is None: print('%s: no place for the public name %s' % (n, x)); continue
            r, base = p.at[s]; k = ('DS' if r in PARTS else r, base + off)
            if x in defined: print('%s is public in %s and %s' % (x, defined[x][1], n))
            defined[x] = k, n; at.setdefault(k, []).append(x)
    used = collections.defaultdict(collections.Counter)
    for p in O.values():
        for x, v in p.names.items(): used[x].update(v)
    for x, v in list(used.items()):
        if x in defined: continue
        if len(v) > 1:
            code = [k for k in v if k[0] != 'DS']
            for k in code:
                v = {z: w for z, w in v.items() if z == k or z[0] != 'DS' or z[1] not in (k[1], next((e for e, b in im.segs[k[0]].stubs.items() if b == k[1]), None))}
            if len(v) > 1: print('%s has %d addresses: %s' % (x, len(v), v))
        k = max(v, key=v.get) if any(z[0] in B.manager for z in v) else B.names.get(x) or max(v, key=v.get); used[x] = k
        if B.names.get(x, k) != k:
            print('%s: the tables have it at %s:%04X, the original uses %s:%04X' % (x, *B.names[x], *k))
            for d in (B.data_names, B.code_names):
                for z in [z for z, l in d.items() if x in l]:
                    d[z].remove(x)
                    if not d[z]: del d[z]
    alias, private, late = {}, collections.defaultdict(list), []
    for x, k in used.items():
        if x in defined or not isinstance(k, tuple): continue
        l = at.get(k)
        if l is None:
            l = at[k] = [x]
        elif x not in l: alias[x] = l[0]
    for (r, off), l in at.items():
        t = B.data_names if r == 'DS' else B.code_names; key = off if r == 'DS' else (r, off)
        t[key] = l + [n for n in t.get(key, []) if n not in l]
    # places inside of a source that others, or the fillers, name although the source has no public name there
    def owner(k):
        r, off = k; r = B.part(off) if r == 'DS' else r
        n = next((n for a, b, n in c.get(r, []) if a <= off < b), None)
        return n and (n, next(i for i, (q, a) in O[n].at.items() if q == r and a <= off < a + O[n].o['segs'][i][2]))
    def keep(x, k):
        w = owner(k)
        if w: private[w[0]].append((x, w[1], k[1] - O[w[0]].at[w[1]][1])); defined[x] = k, w[0]; return True
        if k[0] == 'DS' and k[1] >= B.bss_end: late.append((x, k[1])); defined[x] = k, 'ORDER'
    for x, k in used.items():
        if x not in defined and x not in alias and isinstance(k, tuple): keep(x, k)
    for n, p in O.items():                                  # names of segments: only their paragraph is taken
        for f in p.o['fixups']:
            if f['loc'] == 2 and f['target'][0] == 2 and f['seg'] in p.at:
                x = p.o['ext'][f['target'][1]]; r, a = p.at[f['seg']]
                if x in defined or x in used or x in alias or FLOAT.match(x): continue
                i = B.owner(word(B.bytes(r, a + f['off'], a + f['off'] + 2), 0), isinstance(r, int) and bool(im.segs[r].flags & 2))
                if i in B.manager: used[x] = (i, 0); B.code_names[i, 0].append(x)
                elif B.names.get(x, (None,))[0] == i:
                    l = at.setdefault(B.names[x], [x])      # another name for the function may be in use already
                    if x in l: used[x] = B.names[x]
                    else: alias[x] = l[0]
                else: print('%s: %s, the segment %s' % (n, x, i))
    noname = collections.defaultdict(list)
    for s in im.segs:                                       # an entry of a stub for which the source has no public name
        if s.flags & 2:
            for body in sorted(set(s.stubs.values())):
                w = owner((s.index, body))
                if w and not any(defined.get(x, (None,))[0] == (s.index, body) for x in at.get((s.index, body), [])):
                    x = (B.code_names.get((s.index, body)) or ['f%d_%X' % (s.index, body)])[0]
                    if x in defined: x = 'f%d_%X' % (s.index, body)
                    at.setdefault((s.index, body), []).append(x); keep(x, (s.index, body)); noname[w[0]].append(x)
    for n, l in noname.items(): print('%s: entries of the stub without a public name in the source: %s' % (n, ' '.join(l)))
    probe = Fillers(B, defined, used); hole, pad = gaps(B, c); wanted = set()
    for r, off, f, over in [(r, o, f, False) for r, o, f in B.sites] + [(s.index, x, s.base + x, True) for s in im.segs if s.flags & 2 for x in s.relocs]:
        if r == SEGTABLE or not any(q == r and a <= off < b for q, a, b in hole): continue       # the fillers' own relocations
        t = probe._target(im.d, f, over, r)
        if t[0] == 'ptr' and t[1] != 'DS': wanted.add((t[1], t[2]))
    for k in sorted(wanted):
        if k not in at and owner(k): x = probe.name(*k); at[k] = [x]; keep(x, k)
    for (r, off), l in at.items():
        t = B.data_names if r == 'DS' else B.code_names; key = off if r == 'DS' else (r, off)
        t[key] = l + [n for n in t.get(key, []) if n not in l]
    import filler; mine = collections.defaultdict(set)      # a source's own name for its segment is kept if all parts of the segment have it and no other segment does
    for n, p in O.items():
        for i, (r, _) in p.at.items():
            if isinstance(r, int) and r < DGROUP and r not in B.manager: mine[r].add(p.o['segs'][i][0])
    count = collections.Counter(x for l in mine.values() for x in l); filler.NAMES.update({r: next(iter(l)) for r, l in mine.items() if len(l) == 1 and count[next(iter(l))] == 1})
    F = Fillers(B, defined, [x for x in used if x not in alias])
    mods = {n: [(r, a, a + p.o['segs'][i][2]) for i, (r, a) in p.at.items()if p.o['segs'][i][2]] for n, p in O.items()}
    for r, x, y in hole:
        mods[('MANAGER' if r in range(GROUP, SEGTABLE) else 'EXEINFO') if r in B.manager else '%s%s' % (r if isinstance(r, str) else 'F%03d' % r, '_%04X' % x if x or isinstance(r, str) else '')] = []
    for r, x, y in hole:
        n = ('MANAGER' if r in range(GROUP, SEGTABLE) else 'EXEINFO') if r in B.manager else '%s%s' % (r if isinstance(r, str) else 'F%03d' % r, '_%04X' % x if x or isinstance(r, str) else '')
        if n != 'EXEINFO': mods[n].append((r, x, y))
    mods.pop('EXEINFO', None); order = ordered(B, mods)
    entries = {}
    for s in im.segs:
        if s.flags & 2 and s.stubs:
            entries[s.index] = [b for e, b in sorted(s.stubs.items())]
    where = lambda x: defined[x][0] if x in defined else used[x] if isinstance(used.get(x), tuple) else (None, None)
    def inner(x, r):
        k = where(x)
        return k[1] if k[0] == r and isinstance(r, int) and im.segs[r].flags & 2 and im.segs[r].stubs and k[1] not in im.segs[r].stubs.values() else None
    shutil.rmtree(WORK, ignore_errors=True); os.makedirs(WORK); files, names = {}, ['ORDER']
    def put(n, raw): q = os.path.join(WORK, n); open(q, 'wb').write(raw); files[n] = q
    put('ORDER.OBJ', tlinkrun.order_objects(B, late)); done = {}; changed = []
    with open(os.path.join(WORK, 'MODULES.txt'), 'w') as f:
        for i, n in enumerate(order):
            if n in O:
                raw, st = ready(O[n], lambda r: segment_of(B, r)[:2], {} if natural else entries, alias, private.get(n, ()), lambda x: where(x)[0], inner); stat.update(st)
                if st['order of the entries changed']: changed.append(n)
            else: raw = F.object(n, mods[n])
            m = 'M%03d' % i; names.append(m); put(m + '.OBJ', raw)
            f.write('%s\t%s\t%s\n' % (m, n, ' '.join('%s:%04X-%04X' % z for z in mods[n])))
    if len(names) % 256 == 0: put('MZZZ.OBJ', Obj('MZZZ').write()); names.append('MZZZ')
    put('SETDATE.COM', tlinkrun.SETDATE)
    KINDS.update({'public name without an entry taken back': sum(map(len, EXTRA.values())), 'address counted from another segment': sum(FRAMES.values()), 'near reference to another part of one module': sum(map(len, INNER.values()))}); KINDS.update(stat)
    print('%d modules: %d sources, %d fillers' % (len(order), len(O), len(order) - len(O))); print('changed in the objects:', dict(stat), '; other names for an address:', len(alias))
    for n, l in EXTRA.items(): print('%s: %d public names have no entry in the original, taken back: %s' % (n, len(l), ' '.join(l[:8])))
    if INNER: print('near references between parts of one module: ' + '; '.join('%s to %s' % (os.path.basename(n), ' '.join(sorted(v))) for n, v in INNER.items()))
    open(os.path.join(WORK, 'FRAMES.txt'), 'w').write(''.join('%s\t%s\n' % x for x in PLACES)); open(os.path.join(WORK, 'EXTRA.txt'), 'w').write(''.join('%s\t%s\n' % (n, ' '.join(l)) for n, l in EXTRA.items()))
    if FRAMES: print('wrong frame in the source, corrected in the object: ' + ', '.join('%s %d' % (os.path.basename(n), v) for n, v in FRAMES.items()))
    if private: open(os.path.join(WORK, 'PRIVATE.txt'), 'w').write(''.join('%s\t%s\n' % (n, ' '.join(x[0] for x in l)) for n, l in sorted(private.items())))
    import json; json.dump({'alias': alias, 'late': late, 'private': private, 'modules': [(m, n, mods[n]) for m, n in zip([x for x in names if x[:1] == 'M' and x != 'MZZZ'], order)]},
              open(os.path.join(HOME, 'names.json'), 'w'), indent=0)               # for tools/pad.py
    if changed: open(os.path.join(WORK, 'ORDER.txt'), 'w').write('\n'.join(changed) + '\n')
    if os.path.exists(os.path.join(OUT, tlinkrun.PROGRAM)): os.remove(os.path.join(OUT, tlinkrun.PROGRAM))
    open(os.path.join(WORK, 'RENAMED.txt'), 'w').write(''.join('%s\t%s\t%s\t%s\n' % z for z in parts_module.RENAMED))
    tlinkrun.link(files, names, {'M%03d' % i for i, n in enumerate(order) if any(isinstance(r, int) and im.segs[r].flags & 2 for r, _, _ in mods[n])}); import drift
    kind = lambda r: 'resident code' if isinstance(r, int) and not im.segs[r].flags & 2 else 'overlays' if isinstance(r, int) else '_' + r
    src, fil = collections.Counter(), collections.Counter()
    for r, l in c.items(): src[kind(r)] += sum(y - x for x, y, _ in l)
    for r, x, y in hole:
        if r != SEGTABLE: fil[kind(r)] += y - x
    for k in ('resident code', 'overlays', '_DATA', '_BSS'):
        print('  %-14s %7d bytes from sources, %7d from fillers, %5.1f%%' % (k, src[k], fil[k], 100 * src[k] / (src[k] + fil[k])))
    s, f = sum(src.values()), sum(fil.values()); print('  %-14s %7d bytes from sources, %7d from fillers, %5.1f%%; %d bytes of padding between modules' % ('all', s, f, 100 * s / (s + f), pad))
    drift.drift(B); worse = kinds('--accept' in verbose); globals().update(WORSE=worse)
    RESULT.update({'bytes from sources': s})
    if TC101 and os.path.exists(os.path.join(OUT, tlinkrun.PROGRAM)):
        import tc101_program; q = os.path.join(OUT, tlinkrun.PROGRAM); got = tc101_program.relocated(open(q, 'rb').read()); open(q, 'wb').write(got)
    if os.path.exists(os.path.join(OUT, tlinkrun.PROGRAM)): got = open(os.path.join(OUT, tlinkrun.PROGRAM), 'rb').read(); RESULT['bytes that differ'] = sum(x != y for x, y in zip(B.d, got)) + abs(len(B.d) - len(got)); return 0 if BCX else region.compare(B.d, open(os.path.join(OUT, tlinkrun.PROGRAM), 'rb').read(), B, '-v' in verbose) != 0 or worse
    return 1


def listed(B):
    """a copy of the linked file with the header's relocations of link/relorder.tsv in the listed order: how many bytes differ then. TLINK's file stays as it is"""
    path = os.path.join(TABLES, 'relorder.tsv'); d = bytearray(open(os.path.join(OUT, tlinkrun.PROGRAM), 'rb').read()); x = region.layout(d); at = struct.unpack_from('<H', d, 24)[0]; moved = 0
    if not os.path.exists(path): return
    where = {B.region(B.im.hdr + z[0] * 16 + z[1]): i for i, z in enumerate(x['rel'])}
    for r in rows(path):
        l = [('DATA' if r[0] == 'DATA' else int(r[0]), int(o, 16)) for o in r[1].split()]
        if any(z not in where for z in l): print('relorder.tsv: no relocation at', [z for z in l if z not in where][:3]); continue
        for i, z in zip(sorted(where[z] for z in l), l): moved += x['rel'][i] != x['rel'][where[z]]; struct.pack_into('<2H', d, at + 4 * i, *x['rel'][where[z]][::-1])
    open(os.path.join(OUT, 'LISTED.EXE'), 'wb').write(d); return moved, sum(a != b for a, b in zip(B.d, d))


if __name__ == '__main__': sys.exit(main(sys.argv[1:]))
