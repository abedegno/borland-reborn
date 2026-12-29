"""Compare bcc's sources, compiled as the IDE's copy was, with BC.EXE.

    compare.py                      every source: a table, build/state.json; the last lines count them
    compare.py NAME ...             these sources: each function that differs
    compare.py --dis NAME [FUNC..]  the instructions that differ, with the source line they come from
        [--opts "-O -G-"]           other switches (added) for a trial;  [--drop "-Y"]  switches left out
        [-C N]                      with N lines of source around it
        [--with FILE]               compile FILE in place of the source (a trial copy)
    compare.py --symbols            check the addresses in every exact source and gathered segment against each other
                                    (each name must have one address) and write symbols.tsv

How a source is judged. Its object's code is laid beside each code segment of BC.EXE:
  exact    every byte outside the linker's fixups is the same (TLINK's near form of a far call into
           the same overlay counts as the same), and so is every offset into the source's own code: the
           jump tables of its switches, and the data that the source gives a value, such as its strings.
           --symbols has checked the other fixups, which name something else
  close    the same functions, some of them different; the numbers count functions and bytes
A function is compared by its instructions, with addresses left out, so that one function's
length does not make its neighbours differ."""
import argparse, bisect, collections, difflib, functools, json, os, re, struct, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build as B
from image import BC, Image
from fixups import fixups, target_name
from omf import records
from iced_x86 import Decoder, Formatter, FormatterSyntax, OpKind, Register, Mnemonic

FMT = Formatter(FormatterSyntax.INTEL)
SIZE = {0: 1, 1: 2, 2: 2, 3: 4, 4: 1, 5: 2}
BRANCH = (OpKind.NEAR_BRANCH16,)


class Obj:
    """an object file: code, mask (1 where a fixup writes), publics, functions, line numbers"""
    def __init__(self, data):
        self.o = o = fixups(data)
        ci = [i for i, s in enumerate(o['segs']) if s and s[1].upper().endswith('CODE') and s[2]]
        self.ci = ci[0] if ci else 1
        self.code = bytearray(o['data'].get(self.ci, b''))
        self.fix = [f for f in o['fixups'] if f['seg'] == self.ci]
        self.mask = bytearray(len(self.code))
        self.at = {}
        for f in self.fix:
            for k in range(SIZE[f['loc']]):
                if f['off'] + k < len(self.mask): self.mask[f['off'] + k] = 1
            self.at[f['off']] = f
        self.pubs = {off: n for n, (s, off) in o['pubs'].items() if s == self.ci}
        self.lines = []
        for t, b, p in records(data):
            if t == 0x94:
                for i in range(2, len(b) - 3, 4):
                    ln, off = struct.unpack_from('<HH', b, i); self.lines.append((off, ln))
        self.lines.sort()

    def line(self, off):
        i = bisect.bisect_right(self.lines, (off, 99999)) - 1
        return self.lines[i][1] if i >= 0 else 0


def split(code, extra=()):
    """offsets where functions start: a frame's push bp / mov bp,sp, and the offsets in EXTRA"""
    s = {m.start() for m in re.finditer(b'(?<=[\xc3\xcb\xc2\xca\x00-\xff])\x55\x8b\xec', code)}
    if code[:3] == b'\x55\x8b\xec': s.add(0)
    return sorted(s | {0} | {x for x in extra if x < len(code)})


@functools.lru_cache(None)
def shape(code):
    """[(key, offset, length)]: instructions with addresses left out"""
    r = []
    for i in Decoder(16, code):
        t = [i.mnemonic, i.len if i.is_invalid else 0]
        for k in range(i.op_count):
            kd = i.op_kind(k)
            if kd == OpKind.REGISTER: t.append(('r', i.op_register(k)))
            elif kd == OpKind.MEMORY:
                t += [('m', i.memory_base, i.memory_index, i.segment_prefix), ('d', i.memory_displacement if i.memory_displ_size else 0)]
            elif kd in BRANCH or kd == OpKind.FAR_BRANCH16: t.append(('b',))
            else:
                try: t.append(('i', i.immediate(k)))
                except ValueError: t.append(('s', kd, i.segment_prefix))
        if i.mnemonic == Mnemonic.CALL or i.op_count and i.op_kind(0) in BRANCH: t = t[:1] + [('b',)] if i.op_kind(0) in BRANCH else t
        r.append((tuple(t), i.ip16, i.len))
    # TLINK writes a far call into the caller's own overlay as nop / push cs / near call
    out, k = [], 0
    while k < len(r):
        if r[k][0][0] == Mnemonic.NOP and k + 2 < len(r) and code[r[k][1]:r[k][1] + 3] == b'\x90\x0e\xe8':
            out.append(((Mnemonic.CALL, 'far'), r[k][1], 5)); k += 3; continue
        if code[r[k][1]] == 0x9A: out.append(((Mnemonic.CALL, 'far'), r[k][1], 5)); k += 1; continue
        out.append(r[k]); k += 1
    return out


def masked_shape(code, mask, start, end):
    """shape() of CODE[start:end] where operands under a fixup are wild cards ('*')"""
    r = []
    for key, off, n in shape(bytes(code[start:end])):
        w = any(mask[start + off:start + off + n]) if mask is not None else False
        r.append((key, off + start, n, w))
    return r


def bare(key):
    """an instruction's key without the values of its displacements and immediates"""
    return tuple(('*',) if isinstance(t, tuple) and t[0] in 'di' else t for t in key)


def same(a, b):
    """our instruction A (with its fixup flag) against the IDE's B"""
    return a[0] == b[0] or a[3] and a[2] == b[2] and bare(a[0]) == bare(b[0])


def align(ours, theirs):
    """difflib opcodes of OURS against THEIRS; an operand under a fixup matches any value"""
    ka = [(bare(x[0]), 'w') if x[3] else x[0] for x in ours]
    wild = {k[0] for k in ka if k[-1] == 'w'}; have = {x[0] for x in ours if not x[3]}
    kb = [(bare(y[0]), 'w') if bare(y[0]) in wild and y[0] not in have else y[0] for y in theirs]
    ops = []
    for op, i, j, k, l in difflib.SequenceMatcher(None, ka, kb, autojunk=False).get_opcodes():
        if op == 'equal':
            for t in range(j - i):
                x, y = ours[i + t], theirs[k + t]
                o = 'replace' if not same(x, y) else 'equal' if x[2] == y[2] else 'length'     # a jump, short or near
                if ops and ops[-1][0] == o and ops[-1][2] == i + t and ops[-1][4] == k + t: ops[-1][2] += 1; ops[-1][4] += 1
                else: ops.append([o, i + t, i + t + 1, k + t, k + t + 1])
        else: ops.append([op, i, j, k, l])
    return ops


def own_words(o):
    """[(offset, target)]: the words of the object's code that are an offset into this code, as in a switch's jump table"""
    for f in o.fix:
        if f['target'] == (0, o.ci) and f['loc'] in (1, 5) and f['rel']:
            yield f['off'], (f['disp'] + struct.unpack_from('<H', bytes(o.code), f['off'])[0]) & 0xFFFF


def wrong_words(o, g, at):
    """[(offset, target, G's target)]: those that lead to another place when O lies in segment G at AT"""
    r = []
    for p, t in own_words(o):
        v = (struct.unpack_from('<H', g.code, p + at)[0] - at - g.org) & 0xFFFF
        if v != t: r.append((p, t, v))
    return r


def wrong_data(r, I):
    """[what]: initialised data of the source in R that is not the same in DGROUP, at the place where R's code looks for it"""
    o = r.obj.o; out = []
    for i, s in enumerate(o['segs']):
        d = bytes(o['data'][i]) if s and s[1] == 'DATA' and s[2] else b''
        if not d: continue
        base = {(struct.unpack_from('<H', r.seg.code, f['off'] + r.at)[0] - f['disp'] - struct.unpack_from('<H', bytes(r.obj.code), f['off'])[0]) & 0xFFFF
                for f in r.obj.fix if f['target'] == (0, i) and f['loc'] in (1, 5) and f['rel']}
        if len(base) > 1: out.append('%s at several places' % s[0])
        elif not base: out.append('%s: %d bytes that the code does not use' % (s[0], len(d)))
        else:
            b = base.pop(); q = I.data(b, len(d))
            d = bytearray(d)
            for f in (f for f in o['fixups'] if f['seg'] == i):         # its pointers, as TLINK fills them in
                to = {(0, i): b, (0, r.obj.ci): r.seg.org + r.at}.get(f['target'])
                if to is None or f['loc'] not in (1, 5) or not f['rel']: out.append('%s+%X: a pointer that is not compared' % (s[0], f['off'])); continue
                struct.pack_into('<H', d, f['off'], (struct.unpack_from('<H', d, f['off'])[0] + f['disp'] + to) & 0xFFFF)
            d = bytes(d)
            if q != d: out.append('%s at DS:%04X: %s, in the IDE %s' % (s[0], b, d[:16].hex(' '), q[:16].hex(' ')))
    return out


def masked_equal(o, g, at=0):
    """O's code is the bytes of segment G from AT on, fixups aside, and its jump tables lead to the same places"""
    return bytes_equal(o, g, at) and not wrong_words(o, g, at)


def bytes_equal(o, g, at=0):
    """the same without a look at the jump tables"""
    c, t = o.code, g.code[at:at + len(o.code)]
    if len(t) < len(c) or not c: return False
    i = 0
    m = o.mask
    n = len(c)
    while i < n:
        if c[i] == 0x9A and i + 4 < n and all(m[i + 1:i + 5]) and t[i:i + 3] == b'\x90\x0e\xe8': i += 5; continue
        if not m[i] and c[i] != t[i]: return False
        i += 1
    return True


def functions(path):
    """names of the functions defined in a C source, in order"""
    t = re.sub(r'/\*.*?\*/', lambda m: re.sub(r'[^\n]', ' ', m[0]), B.text(path).replace('\r', ''), flags=re.S)
    r, depth = [], 0
    for m in re.finditer(r'[{}]|\b([A-Za-z_]\w*)\s*\([^(){};]*\)(?=[^;{}()]*(?:;[^{}();]*)*\{)|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'', t):
        s = m[0]
        if s == '{': depth += 1
        elif s == '}': depth -= 1
        elif m[1] and depth == 0 and m[1] not in ('if', 'while', 'for', 'switch'): r.append(m[1])
    return r


class Finder:
    """which segment of BC.EXE holds an object's code"""
    N = 8
    def __init__(self, I):
        self.I = I; self.ix = collections.defaultdict(set)
        self.keys = [[k for k, _, _ in shape(bytes(g.code))] for g in I.code]
        for j, m in enumerate(self.keys):
            for i in range(len(m) - self.N + 1): self.ix[self.key(m, i)].add(j)
        # the offsets in link/link.tsv come first: two routines can have the same bytes (rtl/ULDIV10.ASM, and divideBy10 in NUMTEXT.ASM)
        self.listed = {}
        for line in open(os.path.join(BC, 'link', 'link.tsv')):
            f = line.split('\t')
            if not line.startswith('#') and len(f) > 1:
                self.listed[os.path.realpath(os.path.join(BC, '..', f[0]))] = [int(x, 16) for x in re.findall(r'\bseg\d+:([0-9A-F]{4})\b', f[1])]

    def key(self, m, i): return tuple(bare(x) for x in m[i:i + self.N])

    def find(self, o, path=None):
        for at in self.listed.get(os.path.realpath(path) if path else None, ()):
            for g in self.I.code:
                p = at - g.org
                if len(o.code) > 12 and 0 <= p <= len(g.code) - len(o.code) and masked_equal(o, g, p): return g, p
        for g in self.I.code:
            if len(o.code) == len(g.code) and masked_equal(o, g): return g, 0
        if len(o.code) > 12:
            for g in self.I.code:           # a module among others in one segment
                if len(g.code) > len(o.code):
                    lit = max(re.finditer(b'\0+', bytes(o.mask)), key=lambda m: len(m[0]), default=None)
                    if lit is None or len(lit[0]) < 6: break
                    pat = bytes(o.code[lit.start():lit.end()])
                    if pat[-1:] == b'\x9A': pat = pat[:-1]          # a far call, which TLINK may have made near
                    p = g.code.find(pat)
                    while p >= 0:
                        if p >= lit.start() and masked_equal(o, g, p - lit.start()): return g, p - lit.start()
                        p = g.code.find(pat, p + 1)
        m = [k for k, _, _ in shape(bytes(o.code))]; v = collections.Counter()
        for i in range(len(m) - self.N + 1):
            for j in self.ix.get(self.key(m, i), ()): v[j] += 1
        best = [(n / max(len(m), len(self.keys[j]) if self.I.code[j].overlay else 1), j) for j, n in v.most_common(6)]
        if not best: return None, 0
        s, j = max(best)
        return (self.I.code[j], None) if v[j] >= 0.1 * len(m) else (None, 0)


def pair(o, g, names):
    """[(name, our start, end, IDE start, end or None)]: functions of the object and the segment"""
    a = split(bytes(o.code), o.pubs); b = split(bytes(g.code), g.entries.values())
    ra = list(zip(a, a[1:] + [len(o.code)])); rb = list(zip(b, b[1:] + [len(g.code)]))
    nm = [o.pubs.get(x) for x, _ in ra]
    if len(names) == len(ra) : nm = [n or names[i] for i, n in enumerate(nm)]
    nm = [n or 'static@%X' % ra[i][0] for i, n in enumerate(nm)]
    ca = [collections.Counter(k[0] if k[0] != Mnemonic.CALL else k for k in (q[0] for q in shape(bytes(o.code[x:y])))) for x, y in ra]
    cb = [collections.Counter(k[0] if k[0] != Mnemonic.CALL else k for k in (q[0] for q in shape(bytes(g.code[x:y])))) for x, y in rb]
    def sim(i, j):
        n = sum(ca[i].values()) + sum(cb[j].values())
        return 2 * sum((ca[i] & cb[j]).values()) / max(n, 1)
    S = [[sim(i, j) for j in range(len(rb))] for i in range(len(ra))]
    # in order first (weighted by size), then the rest by likeness
    W = [[0.0] * (len(rb) + 1) for _ in range(len(ra) + 1)]
    for i in range(len(ra) - 1, -1, -1):
        for j in range(len(rb) - 1, -1, -1):
            s = S[i][j]; W[i][j] = max(W[i + 1][j], W[i][j + 1], W[i + 1][j + 1] + (s * s if s > .5 else 0))
    i = j = 0; m = {}
    while i < len(ra) and j < len(rb):
        s = S[i][j]
        if s > .5 and W[i][j] == W[i + 1][j + 1] + s * s: m[i] = j; i += 1; j += 1
        elif W[i][j] == W[i + 1][j]: i += 1
        else: j += 1
    used = set(m.values())
    for s, i, j in sorted(((S[i][j], i, j) for i in range(len(ra)) if i not in m for j in range(len(rb)) if j not in used), reverse=True):
        if s > .6 and i not in m and j not in used: m[i] = j; used.add(j)
    out = [(nm[i], ra[i][0], ra[i][1], *(rb[m[i]] if i in m else (None, None))) for i in range(len(ra))]
    return out, [r for j, r in enumerate(rb) if j not in used]


class Result: pass


def compare(path, data, I, F):
    r = Result(); r.path = path; r.order = False; r.obj = o = Obj(data); r.names = functions(path) if path.endswith('.C') else []
    r.seg, r.at = F.find(o, path); r.exact = r.seg is not None and r.at is not None and masked_equal(o, r.seg, r.at)
    r.whole = r.exact and len(o.code) == len(r.seg.code); r.tables = []
    r.funcs, r.extra = [], []; r.data = wrong_data(r, I) if r.exact else []
    if r.data: r.exact = r.whole = False
    if r.seg is None or r.exact: return r
    fs, r.extra = pair(o, r.seg, r.names)
    for n, s, e, t, u in fs:
        if t is None: r.funcs.append((n, s, e, None, None, None, None, None)); continue
        x = masked_shape(o.code, o.mask, s, e); y = masked_shape(r.seg.code, None, t, u)
        ops = align(x, y); eq = sum(j - i for op, i, j, _, _ in ops if op in ('equal', 'length'))
        r.funcs.append((n, s, e, t, u, 2 * eq / max(len(x) + len(y), 1) if any(q[0] != 'equal' for q in ops) else 1.0, ops, (x, y)))
    r.tables = table_differences(r); wrong = {n for n, _, _ in r.tables}
    r.funcs = [f[:5] + (min(f[5], .9999),) + f[6:] if f[0] in wrong else f for f in r.funcs]
    return r


def table_differences(r):
    """[(function, offset, what)]: the jump table words of a source that is not exact, for functions whose code is as long as the IDE's"""
    o, g = r.obj, r.seg; out = []; place = [f[:5] for f in r.funcs if f[3] is not None and f[2] - f[1] == f[4] - f[3]]
    def there(x): return next(((n, t + x - s) for n, s, e, t, u in place if s <= x < e), (None, None))
    for p, t in own_words(o):
        n, q = there(p); _, w = there(t)
        if q is None or w is None: continue
        v = (struct.unpack_from('<H', g.code, q)[0] - g.org) & 0xFFFF
        if v != w: out.append((n, p, 'the jump table leads to %X (line %d), in the IDE to %X (line %d)' % (t, o.line(t), v + t - w, o.line(v + t - w))))
    return out


def by_order(res, I):
    """places modules too short to be found by their bytes: where TLINK's order leaves room for exactly them.
    A run of such modules must lie between two exact ones that are its neighbours in BCC.EXE as well, fill the
    gap between them in the IDE to the byte, and have the same code. The first modules of a segment have no left
    neighbour: they must end where the next one starts, and a function must end before them. Sets .seg, .at, .order"""
    at = {}
    for r in res:
        f = os.path.join(B.SRC, '..', 'targets', (B.field(B.text(r.path), 'target') or '?') + '.tsv')
        m = re.match(r'# segment \S+ base (0x[0-9A-Fa-f]+) size (0x[0-9A-Fa-f]+)', open(f).readline()) if os.path.exists(f) else None
        if m: at[r] = int(m[1], 16), int(m[2], 16)
    s = sorted(at, key=at.get); i = 0
    while i < len(s):
        j = i
        while j < len(s) and not s[j].exact and len(s[j].obj.code) <= 15: j += 1
        if 0 < i < j < len(s) and s[i - 1].exact and s[j].exact:
            n = [len(r.obj.code) for r in s[i:j]]; g = s[j].seg; p = s[j].at - sum(n); first = s[i - 1].seg is not g
            c = g.code[max(p - 3, 0):max(p, 0)]
            q = [p + sum(n[:k]) for k in range(len(n))]
            near = all(at[a][0] + at[a][1] == at[b][0] for a, b in zip(s[i - 1:j], s[i:j + 1]))
            if near and (c[-1:] in (b'\xc3', b'\xcb') or c[:1] in (b'\xc2', b'\xca') if first else p == s[i - 1].at + len(s[i - 1].obj.code)) and all(masked_equal(r.obj, g, x) for r, x in zip(s[i:j], q)):
                for r, x in zip(s[i:j], q): r.seg, r.at, r.exact, r.order, r.funcs, r.extra = g, x, True, True, [], []
        i = max(j, i + 1)


def ratio(r):
    if r.exact: return 1.0
    if r.seg is None: return 0.0
    return sum((f[5] or 0) * (f[2] - f[1]) for f in r.funcs) / max(len(r.obj.code), len(r.seg.code) if r.seg.overlay else 1)


def show(r, src, only=(), context=0):
    o, g = r.obj, r.seg; st = B.text(src).replace('\r', '').split('\n')
    def ins(code, off, n, fix):
        out = []
        for i in Decoder(16, bytes(code[off:off + n]), ip=off): out.append(FMT.format(i))
        s = '; '.join(out)
        if fix is not None:
            for k in range(off, off + n):
                if k in fix: s += ' <%s%s>' % (target_name(o.o, fix[k]['target']), '%+d' % fix[k]['disp'] if fix[k]['disp'] else '')
        return s
    for n, s, e, t, u, q, ops, xy in r.funcs:
        if q == 1.0 or only and n not in only: continue
        if t is None: print('== %s (%d bytes): not found in the IDE' % (n, e - s)); continue
        print('== %s  %.3f  ours %d bytes, IDE %d (+%X)' % (n, q, e - s, u - t, t))
        x, y = xy
        for op, i, j, k, l in ops:
            if op == 'equal': continue
            if op == 'length':
                print('  line %d: jump at %X is %d bytes, in the IDE (%X) %d' % (o.line(x[i][1]), x[i][1], x[i][2], y[k][1], y[k][2])); continue
            a = x[max(i - 1, 0):j + 1]; b = y[max(k - 1, 0):l + 1]
            ln = o.line(x[min(i, len(x) - 1)][1])
            if ln and not context: print('  line %d: %s' % (ln, st[ln - 1].strip()[:150]))
            for z in range(max(ln - context, 1), min(ln + context, len(st)) + 1) if ln and context else (): print('  %s%4d %s' % ('>' if z == ln else ' ', z, st[z - 1][:170]))
            print('    ours: ' + ' | '.join(ins(o.code, z[1], z[2], o.at) for z in a[:24]))
            print('    IDE : ' + ' | '.join(ins(g.code, z[1], z[2], None) for z in b[:24]))
    for n, p, what in (byte_differences(r) + r.tables)[:40]:
        if not only or n in only: print('  %s, %X: %s' % (n, p, what))
    for what in r.data: print('  ' + what)
    if len(o.code) != len(g.code) and g.overlay: print('== length: ours %d, IDE %d; the IDE ends %s' % (len(o.code), len(g.code), g.code[-8:].hex(' ')))
    for a, b in r.extra: print('== only in the IDE: +%X, %d bytes' % (a, b - a))


def byte_differences(r):
    """what the instruction comparison leaves out: jumps that go to another place, calls of another
    function of the file, and other bytes: [(function, offset, what)]"""
    a, b, m = r.obj.code, r.seg.code, r.obj.mask; out = []
    twin = {f[1]: f[3] for f in r.funcs if f[3] is not None}            # function starts, ours: IDE's
    nm = {f[1]: f[0] for f in r.funcs}
    for n, s, e, t, u, q, ops, xy in r.funcs:
        if t is None: continue
        x, y = xy; at = {}                                              # instruction starts, ours: IDE's
        for op, i, j, k, l in ops:
            if op in ('equal', 'length'): at.update({x[i + z][1]: y[k + z][1] for z in range(j - i)})
            if (op in ('delete', 'replace', 'insert')) and i < len(x) and k < len(y): at.setdefault(x[i][1], y[k][1])
        at[e] = u
        for op, i, j, k, l in ops:
            if op not in ('equal', 'length'): continue
            for z in range(j - i):
                p, w = x[i + z][1], y[k + z][1]
                ia = next(iter(Decoder(16, bytes(a[p:p + x[i + z][2]]), ip=p))); ib = next(iter(Decoder(16, bytes(b[w:w + y[k + z][2]]), ip=w)))
                if ia.op_count and ia.op_kind(0) in BRANCH and not m[p + 1]:
                    ta, tb = ia.near_branch16, ib.near_branch16
                    if ia.mnemonic == Mnemonic.CALL:
                        if ta in twin and twin[ta] != tb: out.append((n, p, 'calls %s, the IDE +%X' % (nm[ta], tb)))
                    elif ta in at and at[ta] != tb: out.append((n, p, 'line %d: jumps to %X (line %d; %X in the IDE), the IDE to %X (line %d)' % (
                        r.obj.line(p), ta, r.obj.line(ta), at[ta], tb, r.obj.line(next((c for c, d in at.items() if d == tb), 0)))))
                elif x[i + z][2] == y[k + z][2] and a[p] != 0x9A and any(not m[p + c] and a[p + c] != b[w + c] for c in range(x[i + z][2])):
                    out.append((n, p, 'line %d: bytes %s, IDE %s' % (r.obj.line(p), bytes(a[p:p + x[i + z][2]]).hex(' '), bytes(b[w:w + y[k + z][2]]).hex(' '))))
    return out


@functools.lru_cache(None)
def cs_operands(code, starts):
    """offsets of the bytes of all instructions that have a cs: prefix"""
    s = set()
    for a, b in zip(starts, starts[1:] + (len(code),)):
        for i in Decoder(16, code[a:b]):
            if not i.is_invalid and code[a + i.ip16] == 0x2E: s.update(range(a + i.ip16, a + i.ip16 + i.len))
    return s


def reads_code(r, off):
    code = bytes(r.obj.code); return off in cs_operands(code, tuple(split(code, r.obj.pubs)))


def addresses(r, I):
    """[(name, kind, address)] an exact source's fixups give: far 'PARA:OFF', near data 'DS:OFF'"""
    o, g = r.obj, r.seg; out = []
    for f in o.fix:
        k, s = f['target']; at = f['off'] + r.at; loc = f['loc']
        if k == 2: name = o.o['ext'][s]
        elif k == 0: name = None if s == o.ci else 'SEG'
        else: name = None
        d = f['disp']
        if loc == 3:
            word = struct.unpack_from('<H', bytes(o.code), f['off'])[0]
            if g.code[at - 1:at + 2] == b'\x90\x0e\xe8':
                own = r.at + d + word; tgt = (at + 4 + struct.unpack_from('<H', g.code, at + 2)[0]) & 0xFFFF; q = (g, tgt)
            else:
                off, _ = struct.unpack_from('<HH', g.code, at); d += word; own = r.at; seg = g.far.get(at + 2)
                if seg is None: out.append((name, 'odd', 'no relocation at %s:%X' % (g, at))); continue
                q = I.resolve(seg, (off - d) & 0xFFFF)
                if q[0] is None: out.append((name, 'far', '%04X:%04X' % (seg, off - d & 0xFFFF))); continue
            if name: out.append((name, 'far', '%04X:%04X' % (q[0].para, q[1] + q[0].org)))
            elif q[0] is not g or q[1] != own: out.append(('(own function)', 'odd', '%s:%X' % q))
        elif loc in (1, 5) and f['rel']:
            v = struct.unpack_from('<H', g.code, at)[0]
            if name == 'SEG': out.append((name + ' ' + o.o['segs'][s][0], 'seg', '%04X' % ((v - d - struct.unpack_from('<H', bytes(o.code), f['off'])[0]) & 0xFFFF)))
            elif name:
                near = (v - d - struct.unpack_from('<H', bytes(o.code), f['off'])[0]) & 0xFFFF
                cs = reads_code(r, f['off'])
                out.append((name, 'code', '%04X:%04X' % (g.para, near)) if cs else (name, 'near', '%04X' % near))   # cs: reads the code segment
        elif loc == 2:
            seg = g.far.get(at)
            if k == 0 and s == o.ci:
                if seg != g.para: out.append(('(own segment)', 'odd', '%s:%X' % (g, at)))
            elif k == 1:
                if seg != I.dgroup: out.append((o.o['groups'][s][0], 'odd', '%s:%X' % (g, at)))
            elif name: out.append((name, 'base', '%04X' % seg if seg is not None else 'none'))
        elif not f['rel'] and name:
            v = struct.unpack_from('<h', g.code, at)[0]; out.append((name, 'code', '%04X:%04X' % (g.para, (at + 2 + v - d + g.org) & 0xFFFF)))
    for off, n in o.pubs.items(): out.append((n, 'def', '%04X:%04X' % (g.para, off + r.at + g.org)))
    return out


def one_address(d, I):
    """how symbols.tsv gives a name's address. A function's offset and segment used by themselves say nothing new when
    its far address is known (in an overlay they are the stub's); together they are the address of data outside DGROUP"""
    if d.get('far'): return sorted(d['far'])
    base = sorted(set(d.get('base', ())) - {'%04X' % I.dgroup})
    if d.get('near'): return ['%s:%s' % (base[0] if base else 'DS', x) for x in sorted(d['near'])]
    return ['SEG ' + x for x in base]


def symbols(results, I, write=True):
    """collect every exact source's addresses; print names with two addresses; write symbols.tsv"""
    m = collections.defaultdict(lambda: collections.defaultdict(set)); odd = []; own = {}
    for r in results:
        if not r.exact: continue
        for n, k, a in addresses(r, I):
            if k == 'odd': odd.append((r.path, n, a)); continue
            if k == 'seg': own.setdefault((r.path, n), set()).add(a); continue
            key = 'far' if k in ('far', 'def', 'code') else k
            m[n][key].add(a); m[n]['by'].add(os.path.basename(r.path))
    bad = [(n, k, sorted(v)) for n, d in m.items() for k, v in d.items() if k != 'by' and len(v) > 1]
    bad += [(p, n, sorted(v)) for (p, n), v in own.items() if len(v) > 1]
    if write:
        with open(os.path.join(BC, 'symbols.tsv'), 'w') as f:
            f.write('# BC.EXE: names of bcc\'s sources and their addresses, from the fixups of the exact sources\n'
                    '# (tools/compare.py --symbols). DS:offset is DGROUP data; PARA:offset is a function, PARA the\n'
                    '# load paragraph of its segment or of its overlay\'s stub, or far data.\n# name\taddress\tseen in\n')
            for n, d in sorted(m.items()):
                for a in one_address(d, I): f.write('%s\t%s\t%d\n' % (n, a, len(d['by'])))
    return m, bad, odd


def main():
    ap = argparse.ArgumentParser(usage=__doc__)
    ap.add_argument('names', nargs='*'); ap.add_argument('--dis'); ap.add_argument('--opts', default='')
    ap.add_argument('--drop', default=''); ap.add_argument('-C', dest='context', type=int, default=0); ap.add_argument('--with', dest='copy'); ap.add_argument('--symbols', action='store_true')
    a = ap.parse_args(); I = Image(); F = Finder(I)
    drop = B.IDE_DROP | set(a.drop.split()) if a.drop else B.IDE_DROP
    if a.dis or a.names:
        for n in [a.dis] if a.dis else a.names:
            p = B.find(n); src = a.copy or p
            c = B.compile_many([src], drop, a.opts + (' -y' if a.dis else ''))[src]
            if c is None: print(p, 'does not compile\n' + B.errors.get(src, '')); continue
            r = compare(src, c, I, F)
            print('%s -> %s  %s  ours %d, IDE %d' % (os.path.relpath(p, B.SRC), r.seg, 'EXACT' if r.exact else '%.4f' % ratio(r), len(r.obj.code), len(r.seg.code) if r.seg else 0))
            if r.exact: continue
            if a.dis: show(r, src, a.names, a.context)
            else:
                for f in r.funcs:
                    if f[5] != 1.0: print('   %-40s %s' % (f[0], '%.3f' % f[5] if f[5] is not None else 'missing'))
                for x in r.data: print('   ' + x)
                for x, y in r.extra: print('   only in the IDE: +%X, %d bytes' % (x, y - x))
        return
    src = B.sources(); objs = B.compile_many(src, drop, a.opts); res = []
    for p in src:
        if objs.get(p) is None: print('does not compile:', p, B.errors.get(p, '')[-300:]); continue
        res.append(compare(p, objs[p], I, F))
    by_order(res, I)
    import gather                               # the segments made of single functions count for the addresses too
    pieces, _ = gather.build(I)
    for e in gather.errors: print('gathered segments:', e)
    m, bad, odd = symbols(res + pieces, I, a.symbols)
    if a.symbols:
        for b in bad: print('TWO ADDRESSES', *b)
        for b in odd: print('ODD', *b)
        print('%d names; %d with two addresses; %d odd fixups' % (len(m), len(bad), len(odd)))
        return
    rows = []
    for r in res:
        ok = sum(f[5] == 1.0 for f in r.funcs); n = len(r.funcs)
        if r.exact: ok = n = max(len(split(bytes(r.obj.code), r.obj.pubs)), 1)
        rows.append(dict(hunks=sum(op[0] not in ('equal', 'length') for f in r.funcs if f[6] for op in f[6]), missing=sum(f[3] is None for f in r.funcs), extra=len(r.extra), file=os.path.relpath(r.path, B.SRC), seg=str(r.seg) if r.seg else None, at=r.at, ratio=ratio(r), exact=r.exact, order=r.order, whole=r.whole,
                         size=len(r.obj.code), ide=len(r.seg.code) if r.seg else 0, ok=ok, n=n, okbytes=len(r.obj.code) if r.exact else sum(f[2] - f[1] for f in r.funcs if f[5] == 1.0)))
    rows.sort(key=lambda x: (-x['exact'], -x['ratio'])); json.dump(rows, open(os.path.join(BC, 'build', 'state.json'), 'w'), indent=0)
    for x in rows: print('%s %.4f %-24s %-5s %6d %6d  %d/%d functions  %d differences%s%s' % ('EXACT' if x['exact'] else '     ', x['ratio'], x['file'], x['seg'], x['size'], x['ide'], x['ok'], x['n'], x['hunks'], ', %d functions not in the IDE' % x['missing'] if x['missing'] else '', ', %d only in the IDE' % x['extra'] if x['extra'] and x['ratio'] > .5 and x['seg'] != '0596' else '') + (', placed by link order' if x['order'] else ''))
    ex = [x for x in rows if x['exact']]
    print('%d of %d sources exact (%d of them a whole segment, %d placed by link order only), %d bytes; %d functions of %d in found sources the same, %d bytes; symbols: %d with two addresses, %d odd' % (
        len(ex), len(rows), sum(x['whole'] for x in ex), sum(x['order'] for x in ex), sum(x['size'] for x in ex), sum(x['ok'] for x in rows if x['seg']), sum(x['n'] for x in rows if x['seg']), sum(x['okbytes'] for x in rows), len(bad), len(odd)))


if __name__ == '__main__': main()
