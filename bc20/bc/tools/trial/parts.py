"""The sources in the trial link: compiled as they are checked, and each part's place in BC.EXE.

    objects(rows) -> {source: Part}        rows of link.tsv: [source, place, ...]
    Part: name, raw (the object file), o (as fixups() reads it), at {segment number: (region, offset)}, names {name: address}, notes

The place of the code comes from link.tsv; that of _DATA and _BSS from the original's own instructions: each address that the object takes from
its data says where that data begins, and all must say the same. An object is changed in four things only, each of them counted: the names and
classes of its code segments (a linked program does not show them), the order of its public names in an overlay (which makes the order of
the stub's entries), and outside names that have another name in the source which defines them."""
import collections, glob, hashlib, importlib.util, os, re, shutil, struct, sys
from orig import *
from omfw import record, text, index
from fixups import fixups, target_name
from omf import records, idx
import ideimage
from paths import HOME, TABLES, TOP, table
if TC101: import tc101_program
if BCX:
    import bcx_program
    BCX_HOME = bcx_program.HOME
FLOAT = re.compile(r'^F[IJ][A-Z]RQQ$|^(__SEGTABLE__|__SEGTABEND__|__EXENAME__|__EXEDATE__)$')


class Part:
    def __init__(self, path, raw):
        self.path, self.raw = path, raw; self.o = fixups(raw); self.more, self.home = [], 0; self.drop, self.side = set(), set(); self.at, self.names, self.notes = {}, collections.defaultdict(collections.Counter), []


def _bcc():
    """bc/tools/build.py with a store of objects of our own; what bc/build/obj has already is copied"""
    s = importlib.util.spec_from_file_location('bccbuild', os.path.join(TOOLS, 'build.py')); old = sys.modules.get('image')
    p = importlib.util.spec_from_file_location('image', os.path.join(TOOLS, 'image.py')); m = importlib.util.module_from_spec(p); sys.modules['image'] = m; p.loader.exec_module(m)
    b = importlib.util.module_from_spec(s); s.loader.exec_module(b); sys.modules['image'] = old
    b.STORE, b.WORK = b.WORK, os.path.join(HOME, 'obj'); os.makedirs(b.WORK, exist_ok=True)
    if BCX:
        b.STORE = os.path.join(BCX_HOME, 'build', 'compiler'); plain = b.command
        def command(path, *more):
            cc, line = plain(path, *more)
            return cc, line.replace('-DIDE ', '-DIDE -DBCX ').replace('/dIDE ', '/dIDE /dBCX ')
        b.command = command
    return b


def named(raw, path):
    """the object as if compiled under the source's own name: tools/build.py calls the files S0.C, S1.C ..., and BCC names the code segment after the file"""
    own = os.path.splitext(os.path.basename(path))[0].upper().encode() + b'_TEXT'; out = []
    for t, b, _ in records(raw):
        b = bytes(b)
        if t == 0x96: b = b''.join(text((own if re.fullmatch(rb'S\d+_TEXT', n) else n).decode('latin1')) for n in _names(b))
        out.append(record(t, b))
    return b''.join(out)


def compile_bcc(paths):
    b = _bcc()
    for p in paths:
        cc, cmd = b.command(p); t = b.text(p)
        n = hashlib.sha1(repr((cc, cmd, b.for_ide(p) if ' -DIDE ' in cmd else t, sorted(b.headers(t).items()))).encode('latin1')).hexdigest()[:20] + '.OBJ'
        if not os.path.exists(os.path.join(b.WORK, n)) and os.path.exists(os.path.join(b.STORE, n)): shutil.copy(os.path.join(b.STORE, n), b.WORK)
    r = b.compile_many(paths, jobs=4)
    r = {p: d and named(d, p) for p, d in r.items()}
    for p in paths:
        if not r.get(p): print('NOT compiled:', p, (b.errors.get(p) or '')[-600:])
    return r


def compile_ide(paths, B):
    """as tools/idecheck.py compiles them; kept under the hash of the source and all headers"""
    c = B.im.program.config(); c.build = os.path.join(HOME, 'ideobj'); os.makedirs(c.build, exist_ok=True); c.includes = [os.path.join(TOP, 'patched')] * os.path.isdir(os.path.join(TOP, 'patched')) + list(c.includes) + [os.path.join(ROOT, 'toolchains', 'BC20', 'STARTUP')]; inc = list(c.includes); out, todo = {}, []
    from build import build
    for p in paths:
        d = os.path.dirname(p)
        if d != os.path.join(BC, 'src') and d not in c.includes: c.includes.append(d)
    def key(p):
        h = hashlib.sha1(open(p, 'rb').read())
        for d in inc + [os.path.dirname(p)]:
            for f in sorted(glob.glob(d + '/*.H') + glob.glob(d + '/*.INC')): h.update(open(f, 'rb').read())
        h.update(repr(c.directives(p)).encode()); return os.path.join(c.build, h.hexdigest()[:20] + '.OBJ')
    for p in paths:
        k = key(p)
        if os.path.exists(k): out[p] = open(k, 'rb').read()
        else: todo.append((p, k))
    if todo:
        r = build(c, [p for p, _ in todo], jobs=4)
        for p, k in todo:
            ok, said = r[c.stem(p)]
            if ok: shutil.copy(c.obj(c.stem(p)), k); out[p] = open(k, 'rb').read()
            else: print('NOT compiled:', p, '\n'.join(said)[-600:])
    return out


def word(b, i): return struct.unpack_from('<H', b, i)[0]


def places(p, B, spec):
    """where every segment of the object is. SPEC: 'ovr123:0000' for the only code segment, or 'NAME=ovr123:0000,NAME=...'"""
    o, im = p.o, B.im; full = [i for i, s in enumerate(o['segs']) if s and len(o['data'][i]) and s[0] not in ('_DATA', '_BSS')]
    def where(a):
        r, x = im.index(a.split(':')[0]), int(a.split(':')[1], 16)
        return next(((i, x - s) for i, (s, e) in B.manager.items() if s <= x < e), (r, x)) if r == GROUP else (r, x)
    def region(a):
        if a[:3] == 'DS:': x = int(a[3:], 16); return (B.part(x), x)
        return where(a)
    for a in spec.split(','):
        if '=' in a:
            n, a = a.split('=')
            for i, s in enumerate(o['segs']):
                if s and s[0] == n and a != '-': p.at[i] = region(a)
                elif s and s[0] == n: p.drop.add(i)
        else:
            if len(full) > 1: p.notes.append('code in %s, one place given' % ' '.join(o['segs'][i][0] for i in full))
            p.home = region(a)[0]
            if full: p.at[full[0]] = region(a)
    for i, s in enumerate(o['segs']):                       # an empty code segment goes with the full one
        if s and i not in p.at and (not s[2] or i in p.drop) and s[1].upper().endswith('CODE'): p.side.add(i)
    votes = collections.defaultdict(collections.Counter); have = -1
    while have != len(p.at):
        have = len(p.at); votes.clear(); p.names.clear(); far = {}
        for f in o['fixups']:
            if f['loc'] == 2 and f['target'][0] == 2 and f['seg'] in p.at and isinstance(p.at[f['seg']][0], int):
                r, a = p.at[f['seg']]; x = B.owner(word(B.bytes(r, a + f['off'], a + f['off'] + 2), 0), bool(im.segs[r].flags & 2)) if a + f['off'] + 2 <= B.extent(r)[1] else None
                if x in B.manager: far[o['ext'][f['target'][1]]] = x
        for f in o['fixups']:
            if f['seg'] not in p.at or f['loc'] not in (1, 3, 5): continue
            r, base = p.at[f['seg']]; mine = o['data'][f['seg']]; k = f['off']; a = B.extent(r)
            if base + k + 2 > a[1] or r == 'BSS': continue
            over = isinstance(r, int) and bool(im.segs[r].flags & 2); m, i = f['target']; add = word(mine, k) + f['disp']
            want = word(B.bytes(r, base + k, base + k + 2), 0); d = 'DS'
            if f['loc'] == 3:
                if k and mine[k - 1] == 0x9A and B.bytes(r, base + k - 1, base + k + 2) == b'\x90\x0e\xe8':
                    t = r, (base + k + 4 + word(B.bytes(r, base + k + 2, base + k + 4), 0)) & 0xFFFF
                else:
                    if base + k + 4 > a[1]: continue
                    t = B.pointed(word(B.bytes(r, base + k + 2, base + k + 4), 0), want, over)
                if not t: continue
                d, want = t
            elif not f['rel']:                              # near call or jump
                d, want = r, (want + base + k + 2) & 0xFFFF
            if m == 0 and o['segs'][i][0] in ('_DATA', '_BSS') and d == 'DS': votes[i][(want - add) & 0xFFFF] += 1
            elif m == 2 and not FLOAT.match(o['ext'][i]):
                if f['loc'] in (1, 5) and f['rel']:
                    n = B.names.get(o['ext'][i])
                    if o['ext'][i] in far: d = far[o['ext'][i]]
                    elif n and n[0] != 'DS': d = n[0]
                    elif not n and f['frame'][0] == 0 and f['frame'][1] in p.at: d = p.at[f['frame'][1]][0]
                p.names[o['ext'][i]][d, (want - add) & 0xFFFF] += 1
        for i, v in votes.items():
            if i not in p.at:
                x = v.most_common(1)[0][0]; p.at[i] = (B.part(x), x)
            if len(v) > 1: p.notes.append('%s: its addresses do not agree: %s' % (o['segs'][i][0], ', '.join('%04X (%d)' % z for z in v.most_common(4))))
        p.notes = list(dict.fromkeys(p.notes))
    for i, s in enumerate(o['segs']):                       # a module of data only: by the addresses of its public names
        if s and i not in p.at and s[2] and s[0] in ('_DATA', '_BSS'):
            v = collections.Counter(B.names[n][1] - x for n, (j, x) in o['pubs'].items() if j == i and B.names.get(n, ('',))[0] == 'DS')
            if len(v) == 1: x = next(iter(v)); p.at[i] = (B.part(x), x)
            elif v: p.notes.append('%s: its public names have different beginnings: %s' % (s[0], ', '.join('%04X (%d)' % z for z in v.most_common(4))))
    for i, s in enumerate(o['segs']):
        if not s or i in p.at or not s[2] or i in p.drop: continue
        r = {'_DATA': 'DATA', '_BSS': 'BSS'}.get(s[0]); hit = []
        if r == 'DATA':                                     # not used by its own code: look for its bytes
            d = bytes(o['data'][i]); fix = {f['off'] + k for f in o['fixups'] if f['seg'] == i for k in range({1: 2, 2: 2, 3: 4, 5: 2}.get(f['loc'], 1))}
            whole = B.bytes('DATA', 0, B.bss); hit = [x for x in range(0, len(whole) - len(d) + 1) if all(k in fix or whole[x + k] == d[k] for k in range(len(d)))] if len(d) - len(fix) > 3 else []
        if len(hit) == 1: p.at[i] = r, hit[0]; p.notes.append('%s found at %04X by its bytes only' % (s[0], hit[0]))
        else: p.notes.append('NO PLACE for %s, %d bytes%s' % (s[0], s[2], ' (%d possible)' % len(hit) if hit else ''))
    return p


def differs(p, B):
    """the number of bytes outside the linker's addresses that are not the original's"""
    n = 0
    for i, (r, base) in p.at.items():
        d = p.o['data'][i]; w = B.bytes(r, base, base + len(d))
        if r == 'BSS': continue
        n += 2 * sum(f['seg'] == i and f['loc'] == 2 and f['target'][0] == 1 and r in PARTS and word(w, f['off']) != B.im.dgroup.para for f in p.o['fixups'] if f['off'] + 2 <= len(w))
        fix = {f['off'] + k for f in p.o['fixups'] if f['seg'] == i for k in range({1: 2, 2: 2, 3: 4, 5: 2}.get(f['loc'], 1))}
        fix |= {f['off'] - 1 for f in p.o['fixups'] if f['seg'] == i and f['loc'] == 3 and f['off'] and d[f['off'] - 1] == 0x9A}
        if BCX: fix |= {x + k for n_, (j, x) in p.o['pubs'].items() if j == i and n_ == '__OVRTRAP__' for k in (0, 1)}         # TLINK writes int 3Fh there
        v = B.selectors(r, base, base + len(d)) if BCX else w
        n += sum(k not in fix and (k >= len(w) or d[k] != w[k] and d[k] != v[k]) for k in range(len(d)))
    return n


RENAMED = []


BY_COMPILER = '/symbols/SYMBOLS.C', '/keys/MOUSE.C'          # with assembler lines, which TC.EXE's compiler could assemble itself; the TCC 1.01 that was sold needs TASM for them


def ready(p, segment, order, alias, private=(), address=lambda n: None, inner=lambda n, r: None):
    """the object for the link. SEGMENT(region) -> (name, class); ORDER {region: [function offsets in the order of the stub's entries]}; ALIAS {name: name}"""
    out, names, pubs = [], [''], {}; done = False; stat = collections.Counter(); k = 0; new = []; gone = False
    recs = list(records(p.raw))
    first = next(i for i, x in enumerate(recs) if x[0] == 0x96)     # TASM has names between its segments: all to the front, ours behind them
    recs = recs[:first] + [x for x in recs if x[0] == 0x96] + [x for x in recs[first:] if x[0] != 0x96]
    lname = {i: segment(r) for i, (r, _) in p.at.items() if r not in PARTS}
    for i, (r, _) in p.at.items():
        if r == 'DATA' and p.o['segs'][i][0] == '_BSS': lname[i] = ('_DATA', 'DATA'); KINDS['_BSS that is in _DATA'] += 1; print('%s: its _BSS is in _DATA in the original' % p.path)
    code = [r for r, _ in p.at.values() if r not in PARTS]
    lname.update({i: segment(code[0] if code else p.home) for i in p.side})       # an empty code segment goes with the full one, or is the empty one of the list
    count = sum(1 for t, b, _ in recs if t == 0x96 for _ in _names(b))
    for t, b, _ in recs:
        b = bytes(b)
        if t in (0xA0, 0xA2): gone = idx(b, 0)[0] in p.drop
        if t in (0xA0, 0xA2, 0x9C) and gone: continue
        if t == 0x90 and idx(b, idx(b, 0)[1])[0] in p.drop: continue
        if t in (0xA0, 0xA2): z, i = idx(b, 0); where = z, word(b, i)
        if t == 0x9C and where[0] in p.at: p.fix = [f for f in p.o['fixups'] if f['seg'] == where[0]]; b = frames(p, where[1], b, address, inner)
        if t == 0x9C and '/cdata/' in p.path or TC101 and t == 0x9C and p.path.endswith(BY_COMPILER):
            z = _fixes(b)                                       # data that Borland had in C, and C that 1.01's compiler made without TASM: the compiler lists a record's addresses from the last to the first
            if z: b = b''.join(sorted(z, key=lambda x: -((x[0] & 3) << 8 | x[1]))); stat['relocations of C data turned round'] += len(z)
        if t == 0x9C and TC101 and p.path.endswith('/CGDRIVER.C'):  # the fixup of its last function stood in a record of its own (bcc/tools/tcc101.py has the same)
            z = _fixes(b); b = b''.join(z[1:] + z[:1])
        if t == 0x98 and k + 1 in p.drop: b = b[:1] + b'\0\0' + b[3:]
        if t == 0x98:
            if not done:
                for n in dict.fromkeys(x for v in lname.values() for x in v[:2]): new.append(n)
                if new: out.append(record(0x96, b''.join(text(n) for n in new)))
                done = True
            k += 1; s = p.o['segs'][k]
            if s[0] in ('_DATA', '_BSS') and not s[2] and b[0] >> 5 > 2: b = bytes([b[0] & 0x1F | 0x40]) + b[1:]; KINDS['empty data segment aligned to more than a word'] += 1; print('%s: its empty %s is aligned to more than a word' % (p.path, s[0]))
            if k in lname:
                i = 1 + (3 if b[0] >> 5 == 0 else 0) + 2; h = b[:i]; _, i = idx(b, i); _, i = idx(b, i); n, c = lname[k][:2]
                was = p.o['segs'][k]
                if b[0] >> 5 and tuple(was[:2]) != (n, c):
                    if was[0] != n: KINDS['segment with another name'] += 1; RENAMED.append((p.path, was[0], n, lname[k][1]))
                    if was[1] != c: KINDS['segment with another class: %s for %s' % (c, was[1])] += 1
                    b = h + index(count + 1 + new.index(n)) + index(count + 1 + new.index(c)) + b[i:]
        elif t in (0x8C, 0xB4) and alias:
            q, i = b'', 0
            while i < len(b):
                l = b[i]; n = b[i + 1:i + 1 + l].decode('latin1'); i += 1 + l; j = i; _, i = idx(b, i)
                if any(inner(n, r) is not None for r, _ in p.at.values()): n = '__OVRTRAP__'        # nothing refers to it any more
                if n in alias: stat['outside name replaced'] += 1; n = alias[n]
                q += text(n) + b[j:i]
            b = q
        elif t == 0x90:
            g, i = idx(b, 0); s, i = idx(b, i)
            r = p.at.get(s, (None,))[0]
            if s and r in order:
                while i < len(b):
                    l = b[i]; n = b[i + 1:i + 1 + l].decode('latin1'); j = i; i += 3 + l; _, i = idx(b, i); pubs.setdefault((s, g, r), []).append((n, b[j:i]))
                continue
        out.append(record(t, b))
    for n, s, off in private:                               # a name that others use and the source keeps to itself
        g = next((i for i, x in enumerate(p.o['groups']) if x and s in x[1]), 0); r = p.at[s][0]
        x = text(n) + struct.pack('<H', off) + b'\0'; stat['public name added'] += 1
        if r in order: pubs.setdefault((s, next((k[1] for k in pubs if k[0] == s), g), r), []).append((n, x))
        else: pubs.setdefault((s, g, None), []).append((n, x))
    for (s, g, r), l in pubs.items():
        if r in order:                                      # a public name that has no entry in the original's stub was not public
            has = lambda z: p.at[s][1] + struct.unpack_from('<H', z[1], len(z[1]) - 3)[0] in order[r]
            x = [z for z in l if has(z)]
            if len(x) < len(l): EXTRA[p.path] = [z[0] for z in l if not has(z)]; pubs[s, g, r] = x
    if p.more:                                              # those segments, declared
        l = [segment(r) for r in p.more]; q = [n for v in l for n in v[:2]]; n = count + len(new); i = max(i for i, x in enumerate(out) if x[0] == 0x98) + 1
        out[i:i] = [record(0x96, b''.join(text(x) for x in q))] + [record(0x98, b'\x68\0\0' + index(n + 2 * k + 1) + index(n + 2 * k + 2) + b'\1') for k in range(len(l))]
        stat['segment by its own name'] += len(l)
    if pubs:                                                # in the place of the first record that is neither a declaration nor a comment
        put = []
        for (s, g, r), l in pubs.items():
            m = l
            if r in order:                                  # ORDER has the functions in the order of the entries; TLINK takes the last name first
                body = collections.defaultdict(list); m = []
                for z in l[::-1]: body[p.at[s][1] + struct.unpack_from('<H', z[1], len(z[1]) - 3)[0]].append(z)
                left = collections.Counter(order[r])
                for f in order[r]:
                    left[f] -= 1
                    if body[f]:
                        m.append(body[f].pop(0))
                        while body[f] and not left[f]: m.append(body[f].pop(0))
                m = m[::-1]
            if r in order and [z for z in m if z[0] not in {q[0] for q in private}] != [z for z in l if z[0] not in {q[0] for q in private}]: stat['order of the entries changed'] += 1
            h = index(g) + index(s); q = b''
            for n, x in m:
                if len(q) + len(x) > 900: put.append(record(0x90, h + q)); q = b''
                q += x
            put.append(record(0x90, h + q))
        i = max(i for i, x in enumerate(out) if x[0] in (0x98, 0x9A, 0x8C, 0xB0)) + 1; out[i:i] = put
    return b''.join(out), stat


MANAGER = {'BCC_SEG_46': GROUP, 'BCC_SEG_47': GROUP + 1, 'BCC_SEG_50': GROUP + 4, '__SEGTABLE__': SEGTABLE}       # the compiler part's names for segments of the overlay manager
PLACES = []
KINDS = collections.Counter()                               # what is changed in the objects, and how often: kinds.tsv has the limits
EXTRA, INNER = {}, collections.defaultdict(set)
FRAMES = collections.Counter()


def frames(p, last, b, address, inner):
    """a fixup record in which a near address that counts from the wrong segment counts from its target's own (frame method 5)"""
    out, i = bytearray(), 0; group = {i for i, g in enumerate(p.o['groups']) if g and g[0] == 'DGROUP'}
    while i < len(b):
        c = b[i]; j = i
        if not c & 0x80:
            i += 1
            if (c >> 2) & 7 < 3: _, i = idx(b, i)
            out += b[j:i]; continue
        at = last + ((c & 3) << 8 | b[i + 1]); fd = b[i + 2]; i += 3; k = i
        if not fd & 0x80 and (fd >> 4) & 7 < 3: _, i = idx(b, i)
        z = i
        if not fd & 0x08: _, i = idx(b, i)
        if not fd & 0x04: i += 2
        f = next(f for f in p.fix if f['off'] == at)
        if f['loc'] == 2 and f['target'][0] == 2 and p.o['ext'][f['target'][1]] in MANAGER:
            x = MANAGER[p.o['ext'][f['target'][1]]]
            if x not in p.more: p.more.append(x)
            x = index(len(p.o['segs']) + p.more.index(x)); out += b[j:j + 2] + b'\x04' + x + x; continue
        q = inner(p.o['ext'][f['target'][1]], p.at[f['seg']][0]) if f['target'][0] == 2 else None
        if q is not None:                                   # to another part of one module: from the beginning of this part
            out += b[j:j + 2] + b'\x50' + index(f['seg']) + struct.pack('<H', (q - p.at[f['seg']][1] + f['disp']) & 0xFFFF)
            INNER[p.path].add(p.o['ext'][f['target'][1]]); continue
        if f['loc'] in (1, 5) and f['rel'] and f['frame'][0] in (0, 1):
            t = p.at.get(f['target'][1], (None,))[0] if f['target'][0] == 0 else address(p.o['ext'][f['target'][1]]) if f['target'][0] == 2 else None
            data = t in PARTS + ('DS',); near = f['frame'][0] == 1 and f['frame'][1] in group
            if data and f['target'][0] == 0 and not near: out += b[j:j + 2] + bytes([0x10 | fd & 0x0F]) + index(min(group)) + b[z:i]; FRAMES[p.path] += 1; PLACES.append((p.path, '%s:%04X' % (p.at[f['seg']][0], at + p.at[f['seg']][1]))); continue
            if t is not None and data != near:
                out += b[j:j + 2] + bytes([0x50 | fd & 0x0F]) + b[z:i]; FRAMES[p.path] += 1; PLACES.append((p.path, '%s:%04X' % (p.at[f['seg']][0], at + p.at[f['seg']][1]))); continue
        out += b[j:i]
    return bytes(out)


def _fixes(b):
    """the entries of a fixup record, or None if it has threads"""
    out, i = [], 0
    while i < len(b):
        j = i
        if not b[i] & 0x80: return None
        fd = b[i + 2]; i += 3
        if not fd & 0x80 and (fd >> 4) & 7 < 3: _, i = idx(b, i)
        if not fd & 0x08: _, i = idx(b, i)
        if not fd & 0x04: i += 2
        out.append(b[j:i])
    return out


def _names(b):
    i = 0
    while i < len(b): l = b[i]; yield b[i + 1:i + 1 + l]; i += 1 + l


def rows(path): return [l.rstrip('\n').split('\t') for l in open(path) if l.strip() and l[0] != '#']


def patched(p):
    """a changed copy in patched/ beside tables, to try a change before it is in the sources"""
    q = os.path.join(TOP, 'patched', os.path.basename(p)); return q if os.path.exists(q) and os.sep + 'gather' + os.sep not in p else p


def unit(name):
    """the path of a source; for A+B+... one text of them all in build/, with each header taken once"""
    l = [patched(os.path.normpath(os.path.join(BC, '..', n))) for n in name.split('+')]
    d = os.path.join(HOME, 'units'); os.makedirs(d, exist_ok=True); seen, out = set(), []
    if name.startswith('rtl/'):                             # the run-time library's assembler: its switches are in its own build
        q = os.path.join(d, os.path.basename(name)); open(q, 'w', encoding='latin1', newline='').write('; /* opts: /mu /D__MEDIUM__ */\r\n' + re.sub(r'(?im)^\s*include\s+((?:code)?rules?\.asi)[^\r\n]*', lambda m: open(os.path.join(ROOT, 'toolchains/BC20/STARTUP/RULES.ASI'), encoding='latin1', newline='').read().replace('\x1a', ''), open(l[0], encoding='latin1', newline='').read())); return q
    other = next((r[1:] for r in rows(os.path.join(TABLES, 'units.tsv')) if r[0] == name), [])
    if len(l) == 1 and not other: return l[0]
    for j, p in enumerate(l):
        own = [w for x in other for w in x.split(':', 1)[1].split() if x.split(':')[0] == str(j)]      # names that the files declare differently: renamed for this file
        out += ['#define %s %s_%d\r\n' % (w, w, j) for w in own]
        for z in open(p, encoding='latin1', newline=''):
            m = re.match(r'\s*#\s*include\s+(\S+)', z)
            if m and m[1].upper() in seen and 'again' not in [x.split(':')[0] for x in other]: z = '\r\n' if z.endswith('\r\n') else '\n'
            elif m: seen.add(m[1].upper())
            out.append(z)
        out += ['\r\n#undef %s\r\n' % w for w in own]
    t = ''.join(out); sw = next((x[5:] for x in other if x[:5] == 'opts:'), None)
    if sw: t = re.sub(r'(/\*\s*opts%s:).*?\*/' % ('101' if TC101 and 'opts101:' in t else ''), lambda m: m[1] + ' ' + sw + ' */', t, count=1)       # the switches of the first file are not right for all
    q = os.path.join(d, os.path.basename(l[0])); open(q, 'w', encoding='latin1', newline='').write(t); return q


def objects(rows, B):
    out = _objects(rows, B); more = []
    for r in rows:                                          # parts that cannot be compiled together: one by one
        if r[0] not in out and '+' in r[0]:
            s, o = r[1].split(':'); o = int(o, 16)
            for n in r[0].split('+'):
                p = _objects([[n, '%s:%04X' % (s, o)]], B).get(n)
                if not p: break
                more.append((n, p)); o += max(len(p.o['data'][i]) for i, (q, _) in p.at.items() if isinstance(q, int))
            print('taken one by one:', r[0])
    out.update(more); return out


def _objects(rows, B):
    full = {r[0]: unit(r[0]) for r in rows}
    isbcc = lambda n: n.startswith('bcc/') or '/gather/' in n
    heap = {p: 'pm/' + os.path.basename(n) for n, p in full.items() if n.startswith('xloader/') or BCX and n.startswith('bcc/src/heap/HPDOS')}
    bcc = [p for n, p in full.items() if isbcc(n) and p not in heap]; ide = [p for n, p in full.items() if not isbcc(n)]
    ide = [p for p in ide if p not in heap]
    if TC101: raw = tc101_program.compiled(full)
    else: raw = compile_bcc(bcc); raw.update(compile_ide(ide, B))
    out = {}
    if heap: import compilercheck; made = compilercheck.heap_only(os.environ.get('BCX_XLOADER')); raw.update({p: made.get(k) for p, k in heap.items()})
    for r in rows:
        d = raw.get(full[r[0]])
        if d: out[r[0]] = places(Part(r[0], d), B, r[1])
    return out
