"""Segments of BC.EXE that are put together from functions of several of bcc's sources (../gather.tsv).

    gather.py [SEGMENT ...]     compile them, compare every byte, write build/gather.json

BCC.EXE has these functions beside the rest of their source. The IDE has them in segments of their own, so one source has to
serve both. For a segment, each source is compiled with only the listed functions switched on: their `#ifndef IDE` and
`#ifdef IDE_GATHERED` parts are kept, and a function they call that stays in the source's own segment becomes a declaration, so
that it is called far. The functions are then laid one after another in the table's order, as TLINK would do with one
module each. A segment is exact when that gives all its bytes, the linker's fixups aside; compare.py --symbols checks those
fixups together with the other sources'."""
import collections, json, os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build as B
import compare as C
from image import BC, Image

TABLE = os.path.join(BC, 'gather.tsv')
WORK = os.path.join(BC, 'build', 'gather')
errors = []


def rows():
    """{paragraph: [(source, [function], switches)]}"""
    r = collections.OrderedDict()
    for l in open(TABLE):
        if l[0] == '#' or not l.strip(): continue
        f = l.rstrip('\n').split('\t') + ['', '']
        r.setdefault(int(f[0], 16), []).append((f[1], f[2].split(), f[3]))
    return r


def bare(t):
    """the text with comments, strings and character constants blanked"""
    return re.sub(r'/\*.*?\*/|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'', lambda m: re.sub(r'[^\r\n]', ' ', m[0]), t, flags=re.S)


def directives(t):
    """[(position, line, directive or None, its word)]"""
    r, p = [], 0
    for l, b in zip(t.splitlines(True), bare(t).splitlines(True)):
        m = re.match(r'\s*#\s*(ifdef|ifndef|if|else|elif|endif)\b\s*(\w*)', b)
        r.append((p, l, m and m[1], m and m[2])); p += len(l)
    return r


def branches(t, ide):
    """T with one branch of every #if left, so that its braces pair up. IDE: the branches that the IDE's compiler sees; else the first"""
    off, r = [], []
    for _, l, d, w in directives(t):
        if d and d.startswith('if'): off.append(ide and {'ifdefIDE': False, 'ifndefIDE': True, 'if1': False, 'if0': True}.get(d + w, d == 'ifdef'))
        elif d in ('else', 'elif'): off[-1] = not off[-1]
        elif d: off.pop()
        r.append(re.sub(r'[^\r\n]', ' ', l) if any(off) or d else l)
    return ''.join(r)


def definitions(t):
    """[(name, start of the header, position of the brace, end)] of the functions in T"""
    b = bare(t); b = re.sub(r'(?m)^[ \t]*#[^\n]*(?:\\\r?\n[^\n]*)*', lambda m: re.sub(r'[^\r\n]', ' ', m[0]), b)
    r, depth, last, cur = [], 0, 0, None
    for m in re.finditer(r'[{};]', b):
        if m[0] == '{':
            if depth == 0:
                h = b[last:m.start()]; q = re.search(r'([A-Za-z_]\w*)\s*\([^()]*(?:\([^()]*\)[^()]*)*\)\s*$', h)
                cur = (q[1], last + len(h) - len(h.lstrip()), m.start()) if q and '=' not in h else None
            depth += 1
        elif m[0] == '}':
            depth -= 1
            if depth == 0 and cur: r.append((*cur, m.end())); last = m.end()
        elif depth == 0: last = m.end()
    return r


def switched(t, want):
    """the source T with the functions WANT switched on and the ones they call elsewhere made declarations"""
    t = re.sub(r'(?m)^#ifdef IDE_GATHERED\b.*?(?=\r?$)', '#if 1', t); ds = definitions(branches(t, False))
    missing = set(want) - {n for n, *_ in ds}
    if missing: raise SystemExit('gather.tsv: no function ' + ' '.join(sorted(missing)))
    a, open_, spans = list(t), [], [(s, e) for n, s, o, e in ds if n in want]
    on = lambda p, q: any(p < s and e <= q for s, e in spans)
    for p, l, d, w in directives(t):
        if d and d.startswith('if'): open_.append([p, l, d + w, None])
        elif d in ('else', 'elif'): open_[-1][3] = p
        elif d:
            q, m, k, els = open_.pop()
            if k == 'ifndefIDE' and on(q, els or p):
                n = len(m.rstrip('\r\n')); a[q:q + n] = ['#if 1'] + [''] * (n - 1)
    body = {n: bare(t[o:e]) for n, s, o, e in ds}
    away = {n for n in body if n not in want and any(re.search(r'\b%s\b' % n, body[f]) for f in want)}
    for n, s, o, e in ds:
        if n in away: a[o:e] = [';' + re.sub(r'[^\r\n]', '', t[o:e])] + [''] * (e - o - 1)
    t = ''.join(a)
    for n in away:                              # a static one is far in the IDE, since it is called from here
        t = re.sub(r'(?m)^static ([^;{}()#]*?\b%s\s*\([^;{}]*\)\s*;)' % n, lambda m: 'extern ' + re.sub(r'\bnear\b', 'far', m[1]), t)
    return t


class Piece(C.Result):
    """a function (or a whole source) at its place; compare.addresses() reads it as it reads a source's result"""


def starts(o, names):
    """{name in capitals, as pascal functions have it: (start, end)} of the functions of object O; NAMES are the source's functions in order"""
    s = C.split(bytes(o.code), o.pubs)
    s = [x - 1 if x and o.code[x - 1] == 0x45 and x not in o.pubs else x for x in s]        # a near function of -Y starts with inc bp
    s = sorted(set(s) - {x for x in s if x + 1 in s})
    nm = [o.pubs.get(x) for x in s]
    if len(names) == len(s): nm = [n or names[i] for i, n in enumerate(nm)]
    return {n.upper(): (x, y) for n, x, y in zip(nm, s, s[1:] + [len(o.code)]) if n}


def equal(o, s, e, g, at, calls):
    """is O's code from S to E the segment's from AT on? Calls inside the source go to CALLS: [(place, its target)]"""
    class part: pass
    part.code, part.mask = o.code[s:e], bytearray(o.mask[s:e])
    for i in C.Decoder(16, bytes(part.code), ip=0):
        if i.mnemonic == C.Mnemonic.CALL and i.op_kind(0) == C.OpKind.NEAR_BRANCH16 and not part.mask[i.ip + 1]:
            part.mask[i.ip + 1] = part.mask[i.ip + 2] = 1; q = at + i.ip + 1
            calls.append(((i.near_branch16 + s) & 0xFFFF, (q + 2 + int.from_bytes(g.code[q:q + 2], 'little')) & 0xFFFF))
    return C.bytes_equal(part, g, at) and all(int.from_bytes(g.code[p - s + at:p - s + at + 2], 'little') == (t - s + at + g.org) & 0xFFFF
                                             for p, t in C.own_words(o) if s <= p < e)


def build(I, only=()):
    """[Piece] of every segment in the table and {paragraph: (bytes that are the same, sources)}"""
    os.makedirs(WORK, exist_ok=True); jobs, pieces, done = {}, [], {}
    table = {k: v for k, v in rows().items() if not only or k in only}
    for para, rs in table.items():
        for src, names, sw in rs:
            j = jobs.setdefault((para, src), [os.path.normpath(os.path.join(B.SRC, src)), [], sw, None]); j[1] += names
    for (para, src), j in jobs.items():
        if not j[1] and not j[2]: j[3] = j[0]; continue
        t = B.text(j[0]); t = switched(t, j[1]) if j[1] else t
        if j[2]: t = t.replace(B.field(t, 'opts'), j[2], 1)
        j[3] = os.path.join(WORK, '%04X' % para, os.path.basename(src)); os.makedirs(os.path.dirname(j[3]), exist_ok=True)
        with open(j[3], 'w', encoding='latin1', newline='') as f: f.write(t)
    objs = B.compile_many([j[3] for j in jobs.values()])
    for para, rs in table.items():
        g, at, same, where, calls = I.by_para[para][0], 0, 0, {}, []
        for src, names, sw in rs:
            j = jobs[para, src]
            if objs[j[3]] is None: errors.append('%s does not compile\n%s' % (src, B.errors.get(j[3], ''))); continue
            o = C.Obj(objs[j[3]]); fn = starts(o, [n for n, *_ in definitions(branches(B.text(j[3]), True))]) if names else {'': (0, len(o.code))}
            for n in names or ['']:
                if n.upper() not in fn: errors.append('%04X: %s: %s is not found in the object' % (para, src, n)); continue
                s, e = fn[n.upper()]; near = []; at += 1 if g.code[at:at + 1] == b'\x45' and o.code[s] != 0x45 and not equal(o, s, e, g, at, []) else 0
                r = Piece(); r.path, r.seg, r.at, r.obj = j[0], g, at - s, C.Obj(objs[j[3]]); r.exact = equal(o, s, e, g, at, near)
                r.obj.fix = [f for f in o.fix if s <= f['off'] < e]; r.obj.pubs = {x: y for x, y in o.pubs.items() if s <= x < e}
                where[j[3], s] = at; calls += [(j[3], n, x, y) for x, y in near] if names else []
                if r.exact:
                    same += e - s; pieces.append(r)
                    errors.extend('%04X: %s of %s: %s' % (para, n, src, x) for x in C.wrong_data(r, I) if 'does not use' not in x)
                else: errors.append('%04X:%04X: %s of %s is different' % (para, at + g.org, n, src))
                at += e - s
        for p, n, x, y in calls:
            if where.get((p, x), where.get((p, x - 1))) != y: errors.append('%04X: %s calls %04X, which is not the same function' % (para, n, y))
        if at != len(g.code) and not (at == len(g.code) - 1): errors.append('%04X: %d of %d bytes' % (para, at, len(g.code)))
        done[para] = (same, len(g.code), list(collections.OrderedDict.fromkeys(os.path.normpath(r[0]) for r in rs)))
    return pieces, done


def main():
    I = Image(); pieces, done = build(I, [int(a, 16) for a in sys.argv[1:]])
    for e in errors: print(e)
    for p, (same, n, src) in done.items(): print('%04X  %5d of %5d bytes  %s' % (p, same, n, ' '.join(src)))
    if not sys.argv[1:]: json.dump({'%04X' % p: dict(same=s, size=n, sources=src, exact=not any(e.startswith('%04X' % p) or ' compile' in e for e in errors)) for p, (s, n, src) in done.items()},
                                   open(os.path.join(BC, 'build', 'gather.json'), 'w'), indent=0)
    return bool(errors)


if __name__ == '__main__': sys.exit(main())
