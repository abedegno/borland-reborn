"""Compile sources of CPP.EXE and compare them with Borland's program, function by function.

    ../../.venv/bin/python tools/match.py FILE ...      names in src/, with or without .C
        --all           every source, one line for each
        --dis NAME      the differences in one function ("all": in every one that differs)
        --opts "..."    these switches instead of the usual ones
        --update        put the names found into symbols.tsv, when the whole file is equal

A source says where its code is: /* segment: 7 at 0062 */ is segment 7 of the NE file, offset 62h. Its functions must be in
Borland's order. An address in our object must be the address in the program: for a name, the one in symbols.tsv (segment:offset,
19 is DGROUP), or a new one that has to be the same everywhere in the file. Exit status 0 when all files are equal."""
import argparse, collections, difflib, fcntl, os, re, shutil, struct, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from iced_x86 import Decoder, Formatter, FormatterSyntax, Mnemonic, OpKind, Register

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ROOT = os.path.abspath(os.path.join(R, '..', '..'))
sys.path[:0] = [os.path.join(ROOT, 'exhume', 'tools'), os.path.join(ROOT, 'bc20', 'rtl', 'tools')]
import libmatch as lm
from fixups import fixups
lm.new_version()
BIN = os.path.join(lm.TC, 'BIN')
OPTIONS = '-ml -2 -Y -O2 -p'
DGROUP = 19
WORK = os.path.join(R, 'build', 'match')
SYMBOLS = os.path.join(R, 'symbols.tsv')


class Program:
    """the segments of an NE file, and where each relocated place points to"""
    def __init__(self, name='CPP'):
        b = open(os.path.join(BIN, name + '.EXE'), 'rb').read(); h = b[struct.unpack_from('<H', b, 0x3c)[0]:]
        w = lambda o: struct.unpack_from('<H', h, o)[0]
        entry, o, k = {}, w(4), 1
        while h[o]:
            count, kind = h[o], h[o + 1]; o += 2
            for _ in range(count):
                if kind == 0xff: entry[k] = (h[o + 3], struct.unpack_from('<H', h, o + 4)[0]); o += 6
                elif kind: entry[k] = (kind, struct.unpack_from('<H', h, o + 1)[0]); o += 3
                k += 1
        self.code, self.flags, self.points, self.order = {}, {}, {}, {}
        for i in range(w(0x1c)):
            at, size, flags, _ = struct.unpack_from('<4H', h, w(0x22) + 8 * i); at <<= w(0x32)
            d, m, order = b[at:at + size], {}, []
            if flags & 0x100:
                for r in range(struct.unpack_from('<H', b, at + size)[0]):
                    kind, f, off, t, x = struct.unpack_from('<BBHHH', b, at + size + 2 + 8 * r); order.append(off)
                    where = (entry[x] if t & 0xff == 0xff else (t & 0xff, x)) if f & 3 == 0 else ('import %d' % t, x)
                    while True:
                        m[off] = (kind, where); n = struct.unpack_from('<H', d, off)[0] if off + 1 < size else 0xffff
                        if f & 4 or n == 0xffff or n in m: break
                        off = n
            self.code[i + 1], self.flags[i + 1], self.points[i + 1], self.order[i + 1] = d, flags, m, order
        self.called = collections.defaultdict(set)
        for m in self.points.values():
            for kind, (s, x) in m.values():
                if kind in (3, 5): self.called[s].add(x)

    def functions(self, seg, start=0, end=None):
        d = self.code[seg]; return starts(d[:end], start, {x for x in self.called[seg]})


def instructions(d, start, end):
    """the instructions, without the tables of the switch statements"""
    at, tables, before = start, {}, []
    while at < end:
        if at in tables: at = tables[at]; before = []; continue
        a = Decoder(16, bytes(d[at:min(end, at + 16)]), ip=at).decode()
        if a.mnemonic == Mnemonic.INVALID: return
        if a.mnemonic == Mnemonic.JMP and a.op0_kind == OpKind.MEMORY and a.memory_base == Register.BX and a.segment_prefix == Register.CS:
            shown = a.memory_displacement & 0xffff
            for b in before[::-1]:
                if b.mnemonic == Mnemonic.CMP and b.op0_kind == OpKind.REGISTER and b.op0_register == Register.BX: tables[shown] = shown + 2 * b.immediate(1) + 2; break
                if b.mnemonic == Mnemonic.MOV and b.op0_register == Register.BX and b.op1_kind == OpKind.IMMEDIATE16: tables[b.immediate(1)] = b.immediate(1) + 2 * shown; break
        before = (before + [a])[-8:]; yield a; at += a.len


def starts(d, start=0, known=()):
    """the offsets where functions begin"""
    found, last = {start} | {x for x in known if start <= x < len(d)}, None
    for a in instructions(d, start, len(d)):
        at = a.ip16
        if a.mnemonic == Mnemonic.CALL and a.op0_kind == OpKind.NEAR_BRANCH16 and d[at] == 0xe8 and start <= a.near_branch16 < len(d): found.add(a.near_branch16)
        if last in (Mnemonic.RET, Mnemonic.RETF, Mnemonic.JMP) and re.match(rb'\x45?\x55\x8b\xec', bytes(d[at:at + 4])): found.add(at)
        last = a.mnemonic
    return sorted(found)


def compile(path, options):
    """the object, or the compiler's messages"""
    name = os.path.splitext(os.path.basename(path))[0]; os.makedirs(WORK, exist_ok=True)
    out = tempfile.mkdtemp(prefix=name + '_', dir=WORK); copy = os.path.join(out, 'src'); os.makedirs(copy)
    inc, files = os.path.join(R, 'src', 'include'), []
    for p, as_ in [(path, name + '.C')] + [(os.path.join(inc, f), f) for f in sorted(os.listdir(inc))]:
        q = os.path.join(copy, os.path.basename(p)); files.append((q, as_))
        open(q, 'wb').write(open(p, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n'))
    lm.padlib.dosrun(out, files, ['BCC -c %s %s.C > BCC.TXT' % (options, name)], [name + '.OBJ', 'BCC.TXT'],
                     stage=[os.path.join(BIN, f) for f in ['BCC.EXE'] + lm.EXTENDER], timeout=90, retries=1)
    result = lm.padlib.read(os.path.join(out, name + '.OBJ')), (lm.padlib.read(os.path.join(out, 'BCC.TXT')) or b'').decode('latin1')
    shutil.rmtree(out, ignore_errors=True)
    return result


def symbols():
    return dict(l.rstrip('\n').split('\t')[:2] for l in open(SYMBOLS) if l.strip() and l[0] != '#') if os.path.exists(SYMBOLS) else {}


place = lambda s, o: '%d:%04X' % (s, o)
FMT = Formatter(FormatterSyntax.MASM)


class Check:
    def __init__(self, path, program, options):
        self.path, self.P = path, program; self.name = os.path.splitext(os.path.basename(path))[0]
        text = open(path, encoding='latin1').read()
        m = re.search(r'/\* segment: (\d+) at ([0-9A-Fa-f]+) \*/', text)
        if not m: sys.exit(path + ': no line "segment: N at OFFSET"')
        self.seg, self.at = int(m[1]), int(m[2], 16); more = re.search(r'/\* opts: (.*?) \*/', text)
        self.object, self.log = compile(path, options or OPTIONS + (' ' + more[1] if more else ''))
        self.names, self.problems, self.places = {}, [], {}
        if self.object: self.compare()

    def compare(self):
        o, P = fixups(self.object), self.P; self.o = o
        cs = next(i for i, s in enumerate(o['segs']) if s and s[1] == 'CODE'); code = o['data'][cs]; self.code = code
        fx = {f['off']: f for f in o['fixups'] if f['seg'] == cs}; self.fx = fx
        ours = starts(code, 0, {x for s, x in o['pubs'].values() if s == cs} |
                      {struct.unpack_from('<H', code, f['off'])[0] + f['disp'] for f in fx.values() if f['target'] == (0, cs) and f['loc'] == 3})
        theirs = P.functions(self.seg, self.at); image = P.code[self.seg]
        label = {x: n for n, (s, x) in o['pubs'].items() if s == cs}
        A = [(a, b) for a, b in zip(ours, ours[1:] + [len(code)])]; B = [(a, b) for a, b in zip(theirs, theirs[1:] + [len(image)])]
        # pair them in order: equal length of the lists is the usual case, otherwise by likeness
        text = lambda d, l: [re.sub(r'[0-9A-F]+h|\b\d+\b', '#', FMT.format(a)) for a in instructions(d, *l)]
        pairs, j = [], 0; BT = [text(image, b) for b in B[:len(A) + 12]]
        for a in A:
            t = text(code, a); best = max(range(j, min(j + 6, len(BT))), default=None, key=lambda k: difflib.SequenceMatcher(None, t, BT[k], False).ratio() - .05 * (k - j))
            pairs.append((a, B[best] if best is not None else None)); j = best + 1 if best is not None else j
        self.functions, exact, self.end = [], True, self.at
        for (a, b), t in pairs:
            n = label.get(a, 'static_%04X' % a)
            if t is None: self.functions.append((n, a, b, None, None, False)); exact = False; continue
            got, want = self.both(a, b, t[0], t[1]); ok = got == want and (exact is False or t[0] == self.at + a)
            self.functions.append((n, a, b, t[0], t[1], ok)); self.end = max(self.end, t[0] + b - a); exact &= ok
            if ok: self.addresses(a, b, t[0], n)
        self.exact = exact and not self.problems
        if self.exact: self.data()

    def both(self, a, b, x, y):
        """our bytes and Borland's, with the addresses taken out, and a far call made near by TLINK put back"""
        g, w, at, to = bytearray(self.code[a:b]), bytearray(self.P.code[self.seg][x:max(y, x)][:b - a + 2]), 0, self.P.points[self.seg]
        for off in sorted(f for f in self.fx if a <= f < b):
            f, k = self.fx[off], off - a; size = {3: 4, 0: 1}.get(f['loc'], 2)
            if f['loc'] == 3 and w[k - 1:k + 2] == b'\x90\x0e\xe8': w[k - 1] = 0x9a
            elif (f['loc'] in (2, 3)) != (x + k in to) and not f['loc'] == 1: continue          # a real difference
            g[k:k + size] = w[k:k + size] = bytes(size)
        for k in range(len(w)):                 # where Borland has a far address and we have none
            if x + k in to and a + k not in self.fx and len(g) > k: g[k] ^= 0xff
        return bytes(g), bytes(w[:b - a]) if len(w) >= b - a and y - x - (b - a) in (0, 1) else bytes(w)

    def learn(self, name, where):
        if self.places.setdefault(name, where) != where: self.problems.append('%s is at %s and at %s' % (name, self.places[name], where))

    def addresses(self, a, b, x, name):
        if not name.startswith('static_'): self.learn(name, place(self.seg, x))
        image, to, o = self.P.code[self.seg], self.P.points[self.seg], self.o
        for off in sorted(f for f in self.fx if a <= f < b):
            f = self.fx[off]; k = off - a + x; kind, i = f['target']
            add = f['disp'] + (struct.unpack_from('<H', self.code, off)[0] if f['loc'] != 2 else 0)
            if f['loc'] == 3: where = to[k][1] if k in to else (self.seg, (k + 4 + struct.unpack_from('<H', image, k + 2)[0]) & 0xffff)
            elif f['loc'] == 2:
                where = (to[k][1][0], None)
            elif not f['rel']: where = (self.seg, (k + 2 + struct.unpack_from('<H', image, k)[0]) & 0xffff)
            else: where = (to[k][1] if k in to else (None, struct.unpack_from('<H', image, k)[0]))
            n = o['ext'][i] if kind == 2 else ('GROUP ' + o['groups'][i][0] if kind == 1 else 'SEGMENT ' + o['segs'][i][0])
            if where[1] is None: self.learn('segment of ' + n, str(where[0])); continue
            s = where[0] if where[0] is not None else int(self.places.get('segment of ' + n, DGROUP)) if kind != 0 or o['segs'][i][1] != 'CODE' else self.seg
            self.learn(n, place(s, (where[1] - add) & 0xffff))

    def data(self):
        """the file's own variables and texts"""
        for i, s in enumerate(self.o['segs']):
            if not s or s[1] == 'CODE' or not s[2]: continue
            at = self.places.get('SEGMENT ' + s[0]); self.notes = getattr(self, 'notes', []) + ['%s %Xh bytes at %s' % (s[0], s[2], at)]
            if not at or s[1] == 'BSS': continue
            sg, off = int(at.split(':')[0]), int(at.split(':')[1], 16); d = bytearray(self.o['data'][i]); w = bytearray(self.P.code[sg][off:off + len(d)])
            for f in self.o['fixups']:
                if f['seg'] == i:
                    size = {3: 4, 0: 1}.get(f['loc'], 2); k = f['off']; kind, j = f['target']
                    if f['loc'] == 3 and off + k in self.P.points[sg]:
                        p = self.P.points[sg][off + k][1]; n = self.o['ext'][j] if kind == 2 else 'SEGMENT ' + self.o['segs'][j][0] if kind == 0 else 'GROUP'
                        self.learn(n, place(p[0], (p[1] - struct.unpack_from('<H', self.o['data'][i], k)[0] - f['disp']) & 0xffff))
                    d[k:k + size] = w[k:k + size] = bytes(size)
            if d != w: self.problems.append('%s differs at +%X' % (s[0], next((q for q in range(len(d)) if d[q:q + 1] != w[q:q + 1]))))
        self.exact = not self.problems

    def show(self, which):
        for n, a, b, x, y, ok in self.functions:
            if ok or x is None or which not in ('all', n): continue
            by = {w: q for q, w in list(self.places.items()) + list(symbols().items())}; to = self.P.points[self.seg]
            def label(f, off):          # where our address goes, as a name
                kind, i = f['target']; q = self.o['ext'][i] if kind == 2 else self.o['segs'][i][0] if kind == 0 else 'GROUP'; where = symbols().get(q, self.places.get(q))
                add = f['disp'] + (struct.unpack_from('<H', self.code, off)[0] if f['loc'] != 2 else 0)
                return (name_at(by, int(where.split(':')[0]), (int(where.split(':')[1], 16) + add) & 0xffff) if where and add else q + ('+%X' % add if add else ''))
            def listing(d, lo, hi, ours):
                l, tail = [], []
                for i in instructions(d, lo, hi):
                    t = FMT.format(i); at = i.ip16; k = i.len
                    if i.op_count and i.op0_kind == OpKind.NEAR_BRANCH16:
                        t = re.sub(r'(short |near ptr )?[0-9A-F]+h?$', lambda m: 'L%X' % ((i.near_branch16 - lo) & 0xffff) if lo <= i.near_branch16 < hi and i.mnemonic != Mnemonic.CALL else 'near ' + (by.get(place(self.seg, i.near_branch16), place(self.seg, i.near_branch16)) if not ours else 'our %X' % i.near_branch16), t)
                        if ours and i.mnemonic == Mnemonic.CALL:
                            f = self.fx.get(at + 1); m = [x for x in self.functions if x[1] == i.near_branch16]
                            t = 'call near ' + (label(f, at + 1) if f else (by.get(place(self.seg, m[0][3]), place(self.seg, m[0][3])) if m and m[0][3] is not None else '?'))
                    for p in range(at, at + k):
                        if ours and p in self.fx and i.mnemonic != Mnemonic.CALL or ours and p in self.fx and d[at] == 0x9a or ours and p in self.fx and d[at] == 0xff:
                            f = self.fx[p]; kind, x = f['target']
                            if kind == 0 and self.o['segs'][x][1] == 'CODE': t = 'call far ' + place(self.seg, self.at + struct.unpack_from('<H', self.code, p)[0]) if d[at] == 0x9a else re.sub(r'\[bx\+[0-9A-F]+h\]', 'table', t); continue
                            t = 'call far ' + label(f, p) if d[at] == 0x9a else re.sub(r'(ds:)?\[(bx|si|di)?\+?([0-9A-F]+h?)?\]' if '[' in t else r'\b[0-9A-F]+h?$', lambda m: '[%s%s]' % (m[2] + '+' if m[2] else '', label(f, p)) if '[' in m[0] else label(f, p), t)
                        elif not ours and p in to: t = ('call far ' if d[at] == 0x9a else t + ' ; ') + name_at(by, *to[p][1])
                    if not ours:
                        m = re.search(r'ds:\[([0-9A-F]+)h?\]|(?<=cs:\[bx\+)[0-9A-F]+h|\[(bx|si|di)\+([0-9A-F]{3,})h\]', t)
                        if m and i.segment_prefix == Register.CS: t = t[:m.start()] + 'table' + t[m.end():]
                        elif m and not t.startswith('call far') and 'es:' not in t: t = t[:m.start()] + '[%s%s]' % (m[2] + '+' if m[2] else '', name_at(by, DGROUP, int(m[1] or m[3], 16))) + t[m.end():]
                        elif l and l[-1] == 'push ds' and re.match(r'push [0-9A-F]+h?$', t) and int(t[5:].rstrip('h'), 16) > 7: t = 'push ' + name_at(by, DGROUP, int(t[5:].rstrip('h'), 16))
                    l.append(t)
                return re.sub(r'nop\npush cs\ncall near', 'call far', '\n'.join(l)).split('\n')
            print('---- %s, Borland\'s at %s' % (n, place(self.seg, x)))
            borland, ours = listing(self.P.code[self.seg], x, y, False), listing(self.code, a, b, True); known = symbols()
            for name in {n for n in self.o['ext'] if n and n not in known}: known.pop(name, None)
            key = lambda l: re.sub(r'\b(%s|\d+:[0-9A-F]{4})(\+[0-9A-F]+)?(?!\w)' % '|'.join(re.escape(n) for n in self.o['ext'] if n and n not in known) if any(n and n not in known for n in self.o['ext']) else r'\d+:[0-9A-F]{4}', '@', re.sub(r'\bL[0-9A-F]+$', 'L', l))
            for group in difflib.SequenceMatcher(None, [key(l) for l in borland], [key(l) for l in ours], False).get_grouped_opcodes(3):
                print('@@ %d' % group[0][1])
                for tag, i1, i2, j1, j2 in group:
                    if tag == 'equal': print('\n'.join('  ' + l for l in borland[i1:i2])); continue
                    for l in borland[i1:i2]: print('- ' + l)
                    for l in ours[j1:j2]: print('+ ' + l)


def name_at(symbols_by_place, s, o):
    for back in range(0, 64):
        n = symbols_by_place.get(place(s, o - back))
        if n: return n + ('+%X' % back if back else '')
        if s != DGROUP: break
    return place(s, o)


def main():
    p = argparse.ArgumentParser(); p.add_argument('files', nargs='*'); p.add_argument('--all', action='store_true'); p.add_argument('--dis'); p.add_argument('--opts'); p.add_argument('--update', action='store_true'); p.add_argument('-j', type=int, default=6)
    a = p.parse_args(); src = os.path.join(R, 'src'); have = {}
    for d, _, fs in os.walk(src):
        for f in fs:
            if f.upper().endswith('.C'): have[os.path.splitext(f)[0].upper()] = os.path.join(d, f)
    names = sorted(have) if a.all else [os.path.splitext(os.path.basename(f))[0].upper() for f in a.files]
    for n in names:
        if n not in have: sys.exit('no source ' + n)
    P, bad, known = Program(), 0, symbols()
    for c in ThreadPoolExecutor(a.j).map(lambda n: Check(have[n], P, a.opts), names):
        if not c.object: print('%-9s does not compile\n%s' % (c.name, c.log)); bad += 1; continue
        if 'Warning' in c.log: print('\n'.join(l for l in c.log.split('\n') if 'Warning' in l))
        places = {n: w for n, w in c.places.items() if not re.match('segment of|SEGMENT|GROUP', n)}
        conflicts = ['%s is at %s here, in symbols.tsv at %s' % (n, w, known[n]) for n, w in sorted(places.items()) if n in known and known[n] != w]
        other = {w: n for n, w in known.items()}; conflicts += ['%s is %s in symbols.tsv' % (n, other[w]) for n, w in sorted(places.items()) if n not in known and w in other]
        good = sum(f[5] for f in c.functions); whole = c.exact and not conflicts; bad += not whole
        print('%-9s %s %d:%04X-%04X  %d of %d functions%s%s' % (c.name, 'EQUAL ' if whole else 'differs', c.seg, c.at, c.end, good, len(c.functions), '' if whole else ', ', '' if whole else
              ' '.join(n if x is not None else n + '(?)' for n, _, _, x, _, ok in c.functions if not ok)))
        for l in c.problems + conflicts: print('   ', l)
        if not a.all: print('   ', '; '.join(getattr(c, 'notes', [])))
        new = {n: w for n, w in places.items() if n not in known}
        if new and not a.all: print('    new names:', ' '.join('%s=%s' % x for x in sorted(new.items(), key=lambda x: x[1])))
        if a.dis: c.show(a.dis)
        if a.update and whole and new:
            with open(SYMBOLS, 'a+') as f:
                fcntl.flock(f, fcntl.LOCK_EX); f.seek(0); text = f.read(); all_ = dict(l.split('\t')[:2] for l in text.splitlines() if l and l[0] != '#'); all_.update(new); known = all_
                f.seek(0); f.truncate(); f.write('# name\tsegment:offset in CPP.EXE (19 is DGROUP)\n' + ''.join('%s\t%s\n' % x for x in sorted(all_.items(), key=lambda x: (int(x[1].split(':')[0]), x[1], x[0]))))
    return 1 if bad else 0


if __name__ == '__main__': sys.exit(main())
