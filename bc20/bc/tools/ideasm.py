"""Check an assembler module of BC.EXE: assemble it, put its segments in their places, apply every fixup as TLINK does, compare every byte.
tools/idecheck.py calls check() for every .ASM file. Nothing is masked, and data between the code is compared too.

A source says in comments among its first lines (4000 bytes) where it belongs:
    /* target: ovr323 */                after a semicolon: the segment of BC.EXE that the module's code is
    /* place: CODE0 ovr323:0000 */      each segment that has bytes, and the offset of this module's part; DS:xxxx for DGROUP
    /* opts: /dIDE */                   switches for TASM besides /ml
A segment that is declared with "at" (the BIOS's data) or has the class __GHOST__ has no place and only gives offsets.
A far call to another module of the same overlay is nop, push cs, call near: TLINK writes it so, and this shows where one module ends and the next begins.
In an overlay, a call goes to an entry of the other overlay's stub, and a segment is its number times 8 until the overlay is loaded; in
resident code it is a paragraph.
The address of an outside name comes from the tables of names. When they do not have the name, the first place that uses it gives the address,
all other places must agree, and -u writes it to ide-symbols.tsv."""
from ideimage import *
from fixups import fixups, target_name
from iced_x86 import Decoder, Formatter, FormatterSyntax


def notes(path, includes=()):
    whole = open(path, encoding='latin1').read(); t = whole[:4000]
    place = {n: (s, int(o, 16)) for n, s, o in re.findall(r'/\* place: (\w+) (\w+):(\w+) \*/', t)}
    m = re.search(r'/\* opts: (.*?) \*/', t)
    absolute = re.findall(r'^(\w+)\s+segment\s+at\s', whole, re.M | re.I)
    for x in re.findall(r'^\s+include\s+(\S+)', whole, re.M | re.I):
        for d in [os.path.dirname(path)] + list(includes):
            q = os.path.join(d, x)
            if os.path.exists(q):
                absolute += re.findall(r'^(\w+)\s+segment\s+at\s', open(q, encoding='latin1').read(), re.M | re.I); break
    return place, m.group(1) if m else '', absolute


def slot(name):
    """where TASM's hash table has a name, spelled as with /ml, when no other name was there first (then 11 further)"""
    h = 0
    for c in name.encode('latin1'):
        h = ((h << 5 | h >> 11) & 0xFFFF) ^ c
    return h & 8191


def listing(code, ip, names=False):
    F, out, p = Formatter(FormatterSyntax.MASM), [], 0
    while p < len(code):
        i = Decoder(16, bytes(code[p:p + 16]), ip=ip + p).decode()
        out.append((ip + p, F.format(i), i.len or 1)); p += max(i.len, 1)
    return out


def compare(o, place, im, show=12, absolute=()):
    """O: the object as fixups() reads it; PLACE: {segment: (name of BC.EXE's segment, offset)}. Returns (differences, {name: address}, messages)"""
    P = im.program; say = []; bad = 0; new = {}
    find = lambda n: im.dgroup if n == 'DS' else im.segs[im.index(n)]
    key = lambda s, own: s.index * 8 if own.flags & 2 else s.para    # what OWN has where the address of the segment S is loaded

    def loaded(n, own):
        """the other way: the segment"""
        if own.flags & 2:
            return im.segs[n // 8] if n % 8 == 0 and n // 8 < len(im.segs) else None
        return next((s for s in im.bypara.get(n, []) if s.code or s.flags & 2), None)
    tables = dict(P.compiler_names()); tables.update({n: a for n, (a, _, _) in P.names().items()})

    def address(name):
        """(segment, offset) as an instruction has them"""
        a = tables.get(name)
        if not a:
            return None
        p, q = P.stub(a).split(':')[-2:]
        if a[:3] == 'DS:':
            return im.dgroup, int(q, 16)
        s = [x for x in im.bypara.get(int(a.split(':')[0], 16), []) if x.code or x.flags & 2]
        return (s[0], int(q, 16)) if s else None
    spots = {i: (find(place[s[0]][0]), place[s[0]][1]) for i, s in enumerate(o['segs']) if s and s[0] in place}
    data = {i: bytearray(o['data'][i]) for i in spots if o['segs'][i][2]}
    for i, s in enumerate(o['segs']):
        if s and s[2] and i not in spots and s[0] not in absolute and s[1] != '__GHOST__':     # TLINK gives that class no place in the program
            say.append('no line "place:" for the segment %s, %d bytes' % (s[0], s[2])); bad += 1
    relocs, seen = {i: set() for i in data}, {}
    segment = {}                                               # of an outside name whose segment is loaded somewhere
    for f in o['fixups']:
        if f['loc'] == 2 and f['target'][0] == 2 and f['seg'] in data:
            own, base = spots[f['seg']]; n = struct.unpack_from('<H', own.code, base + f['off'] - own.start)[0]
            if loaded(n, own):
                segment[target_name(o, f['target'])] = loaded(n, own)
    for f in sorted(o['fixups'], key=lambda f: f['loc'] == 2):
        if f['seg'] not in data:
            continue
        b, at, (own, base) = data[f['seg']], f['off'], spots[f['seg']]
        want = own.code[base + at - own.start:base + at - own.start + 4]
        code = own.code[base + at - own.start - 1:base + at - own.start + 4] if at else b''
        if f['loc'] == 3 and at and b[at - 1] == 0x9A and bytes(code[:3]) == b'\x90\x0e\xe8':    # TLINK: a call to another module of the segment
            name = target_name(o, f['target']); t = address(name); where = (base + at + 4 + struct.unpack_from('<H', code, 3)[0]) & 0xFFFF
            if t is None:
                seen.setdefault(name, {}).setdefault((own.index, where), []).append(base + at)
            elif t[0] is not own or where not in (t[1], own.stubs.get(t[1])):
                say.append('%s is not at %04X' % (name, where)); bad += 1
            b[at - 1:at + 4] = code; continue
        m, i = f['target']; name = target_name(o, f['target']); far = f['loc'] in (2, 3)
        if m == 0:
            t = spots.get(i)
            if t is None and o['segs'][i][0] in absolute and not far:   # "segment at 40h": its offsets are plain numbers
                t = (None, 0)
        elif m == 1:
            t = (im.dgroup, 0) if o['groups'][i][0] == 'DGROUP' else None
        else:
            t = address(name)
            # inside the overlay: the function; an offset too, only a loader-resolved one is the stub's (FIX_OFFSET in ../tlink/src/core/PASS2.ASM)
            if t and (f['loc'] == 1 or f['loc'] == 5 and not f['rel']) and t[0].flags & 2 and t[0].index == own.index:
                t = (t[0], t[0].stubs.get(t[1], t[1]))
            if t is None:                                      # from the bytes
                add = struct.unpack_from('<H', b, at)[0] + f['disp']; w = struct.unpack_from('<H', want)[0]
                if f['loc'] == 3:
                    s = loaded(struct.unpack_from('<H', want, 2)[0], own)
                    if not s:
                        continue
                    v = (s, (w - add) & 0xFFFF)
                elif f['loc'] in (1, 5) and not f['rel']:
                    v = (own, (w - add + base + at + 2) & 0xFFFF)
                elif f['loc'] in (1, 5):
                    k, of = f['frame'][:2]                     # its segment: the one that the offset counts from, else DGROUP
                    v = (segment.get(name) or (spots[of][0] if k == 0 and of in spots else im.dgroup), (w - add) & 0xFFFF)
                elif name in segment:
                    v = None; t = (segment[name], 0)
                else:
                    continue
                if v: seen.setdefault(name, {}).setdefault((v[0].index, v[1]), []).append(base + at)
                if v: t = v
        if m == 0 and f['loc'] == 3 and t and t[0].flags & 2:   # a far address in an overlay is that of the stub's entry
            entry = [k for k, body in t[0].stubs.items() if body == t[1] + f['disp'] + struct.unpack_from('<H', b, at)[0]]
            if entry:
                t = (t[0], entry[0]); struct.pack_into('<H', b, at, 0); f = dict(f, disp=0)
        if t and f['loc'] in (1, 5) and f['rel']:               # the offset must count from the segment that holds the target
            kind, of = f['frame'][:2]; since = o['groups'][of][0] if kind == 1 else o['segs'][of][0] if kind == 0 else None
            from_ = im.dgroup if since == 'DGROUP' else spots[of][0] if kind == 0 and of in spots and spots[of][0] is not im.dgroup else None
            if since and from_ is not t[0] and not (since in absolute and t[0] is None) and not (kind == 1 and from_ is None):   # (another group: not known here)
                say.append('%04X: %s counts from %s: TLINK gives an error or a wrong offset (see ASSUME)' % (base + at, name, since)); bad += 1
        if m == 2 and f['loc'] == 3 and t and t[0].flags & 2:   # two public names for one function are two entries of the stub
            other = struct.unpack_from('<H', want)[0]
            if t[0].stubs.get(other) is not None and t[0].stubs[other] == t[0].stubs.get(t[1]):
                t = (t[0], other)
        if t is None:
            say.append('no address for ' + name); bad += 1; continue
        if f['loc'] in (1, 3, 5):
            v = struct.unpack_from('<H', b, at)[0] + f['disp'] + t[1] - (0 if f['rel'] else base + at + 2)
            struct.pack_into('<H', b, at, v & 0xFFFF)
        if far:
            p = at + (2 if f['loc'] == 3 else 0)
            struct.pack_into('<H', b, p, (struct.unpack_from('<H', b, p)[0] + key(t[0], own)) & 0xFFFF); relocs[f['seg']].add(p)
        elif f['loc'] not in (1, 5):
            say.append('fixup of kind %d' % f['loc']); bad += 1
    for n, where in seen.items():
        if len(where) > 1:
            say.append('%s would have %d addresses: %s' % (n, len(where), ', '.join('seg%d:%04X (at %s)' % (*k, ' '.join('%04X' % x for x in v[:3])) for k, v in where.items()))); bad += 1
        else:
            (x, q), = where; s = im.segs[x]
            new[n] = 'DS:%04X' % q if s is im.dgroup else '%04X:%04X' % (s.para, s.stubs.get(q, q) if s.flags & 2 else q)
    for i, got in data.items():
        s, base = spots[i]; want = bytes(s.code[base - s.start:base - s.start + len(got)])
        n = sum(x != y for x, y in zip(want, got)) + abs(len(want) - len(got))
        # code whose class does not end in CODE (segments 103 to 111) is not in the overlay table: its relocations are only in the program's header
        its = s.relocs if s.flags & 3 else [x - s.base + s.start for x in im.rel]
        have = {r - base for r in its if base <= r < base + len(got)}
        say.append('%-8s %s:%04X %5d bytes  %s' % (o['segs'][i][0], im.name(s.index), base, len(got), 'equal, with %d relocations' % len(have) if not n and have == relocs[i] else
                   '%d bytes DIFFER' % n if n else 'the relocations DIFFER: %s' % ' '.join('%04X' % (x + base) for x in sorted(have ^ relocs[i]))))
        if not n and have == relocs[i]:
            continue
        bad += 1
        lines = [z for z in listing(want, base)]; k = 0; last = None
        for p in range(min(len(want), len(got))):
            if want[p] != got[p]:
                at = max(z[0] for z in lines if z[0] <= base + p)
                if at != last and k < show:
                    k += 1; last = at
                    say += ['    - %04X %s' % listing(want[at - base:at - base + 12], at)[0][:2], '    + %04X %s' % listing(got[at - base:at - base + 12], at)[0][:2]]
    pubs = {}
    for n, (i, q) in o['pubs'].items():
        if i in spots:
            s, base = spots[i]; pubs[n] = 'DS:%04X' % (base + q) if s is im.dgroup else '%04X:%04X' % (s.para, base + q)
    for n, a in sorted(pubs.items()):
        if n in tables and tables[n] != a:
            say.append('the tables have %s at %s, this file at %s' % (n, tables[n], a)); bad += 1
    # an overlay's stub has an entry for each name that is public. TASM writes the publics in the ascending order of its hash table (slot()
    # in tools/ideasm.py), and TLINK makes the entries of a module from the last to the first
    for i in data:
        s, base = spots[i]
        if s.flags & 2:
            entries = {b for b in s.stubs.values() if base <= b < base + len(data[i])}; mine = {base + q for j, q in o['pubs'].values() if j == i}
            if entries != mine and s.stubs:                    # an overlay that is only data has no entries
                say.append('entries of the stub without a public name: %d (%s); public names without an entry: %d (%s)' % (
                    len(entries - mine), ' '.join('%04X' % x for x in sorted(entries - mine)[:8]), len(mine - entries), ' '.join('%04X' % x for x in sorted(mine - entries)[:8])))
                if '-stubs' not in sys.argv: bad += 1
            elif s.stubs:
                entry = [(k, s.stubs[k]) for k in sorted(s.stubs)]; at = [n for n, (k, b) in enumerate(entry) if b in mine]
                theirs = entry[at[0]:at[-1] + 1]; made = [(n, base + q) for n, (j, q) in o['pubs'].items() if j == i][::-1]
                wrong = [(k, b, n) for (k, b), (n, c) in zip(theirs, made) if b != c]
                if len(theirs) != len(made):
                    say.append('the stub has entries of other modules between those of this one'); bad += 1
                elif wrong:
                    say.append('the ORDER of the stub differs in %d of %d entries, the first is %04X: it is for %04X, but %s is there now (slot %d)' % (len(wrong), len(made), *wrong[0], slot(wrong[0][2]))); bad += 1
                else:
                    say.append('%-8s the %d entries of the stub are in the right order' % ('', len(made)))
    new.update({n: a for n, a in pubs.items() if n not in tables})
    im.checked = sum(len(got) for i, got in data.items() if spots[i][0] is not im.dgroup)
    return bad, new, say


BUILT = {}


def configuration(path, im):
    cfg = im.program.config(); d = os.path.dirname(os.path.abspath(path))
    if d != os.path.abspath(im.program.path('src')) and d not in cfg.includes:
        cfg.includes.append(d)                                 # a source of another project has its .INC files beside it
    return cfg


def prepare(paths, im):
    """assembles the files of each directory together, for check()"""
    from build import build
    folders = {}
    for p in paths: folders.setdefault(os.path.dirname(os.path.abspath(p)), []).append(os.path.abspath(p))
    for files in folders.values(): BUILT.update(build(configuration(files[0], im), files))


def check(path, im, update=False):
    cfg = configuration(path, im); place, opts, absolute = notes(path, cfg.includes); stem = cfg.stem(path)
    if stem not in BUILT: prepare([path], im)
    ok, said = BUILT[stem]
    if not ok:
        print('\n'.join(said)); return False
    bad, new, say = compare(fixups(open(cfg.obj(stem), 'rb').read()), place, im, absolute=absolute)
    print('\n'.join(say))
    if update and not bad:
        with open(im.program.path('symbols.tsv'), 'a') as f:
            f.write(''.join('%s\t%s\n' % (n, im.program.stub(a)) for n, a in sorted(new.items())))
    return not bad
