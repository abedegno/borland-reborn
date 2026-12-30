"""The compiler part's data for BC.EXE, out of BCC.EXE's data source (bcc/src/data/DGROUP.ASM).   python tools/cdata.py [-v]

Borland linked the same modules into both programs, so each module's data lies in one piece in both: between the pieces only the distance changes.
This cuts DGROUP.ASM where the distance changes (names of the two symbols.tsv) and writes one module a piece to cdata/, with the source's own lines, and
cdata.tsv, rows for link.tsv. Values come from DGROUP.ASM only. BC.EXE's bytes decide where a piece without names belongs, and are compared; an
item that is not equal stays in and is listed in cdata/DIFFERENT.txt. Places that another source has are left to it.
A near address of a function, a number in DGROUP.ASM ('@code NAME'), gets BC.EXE's offset from symbols.tsv."""
from orig import *
import bisect, re
from paths import BCX, HOME, TABLES, table as listed; BCC = os.path.join(ROOT, 'bc20', 'bcc'); OUT = os.path.join(HOME, 'cdata'); CD = os.path.relpath(OUT, os.path.join(ROOT, 'bc20'))
sys.path.insert(0, os.path.join(BCC, 'tools'))
import modlink
if BCX: import bcx_program
verbose = '-v' in sys.argv
B = Original(open(HOME + '/tree.txt').read().strip()); BC_BSS, BC_END = B.bss, B.bss_end
bcc = modlink.Original() if not hasattr(modlink.Original, '__dataclass_fields__') else None


def table(path):
    d = {}
    for l in open(path):
        r = l.rstrip('\n').split('\t')
        if l[0] != '#' and len(r) > 1: d.setdefault(r[0], []).append(r[1])
    return d
old, new = table(os.path.join(BCC, 'symbols.tsv')), bcx_program.table(B) if BCX else table(os.path.join(BC, 'symbols.tsv'))
ds = lambda d, n: next((int(a[3:], 16) for a in d.get(n, []) if a[:3] == 'DS:'), None)


class Item: pass
def items():
    out, sect, skip, at, cur = [], None, 0, 0, None; branch = False
    for l in open(os.path.join(BCC, 'src/data/DGROUP.ASM'), encoding='latin1'):
        l = l.rstrip('\r\n'); w = l.split()
        if l.startswith('ifdef BCCX'): skip = 1; continue
        if skip and l.startswith('else'): skip = 2; continue
        if skip and l.startswith('endif'): skip = 0; continue
        if skip == 1: continue
        if len(w) > 1 and w[1] == 'segment': sect = w[0]; cur = None; continue
        if len(w) > 1 and w[1] == 'ends': sect = None; continue
        if sect not in ('_DATA', '_BSS'): continue
        m = re.match(r'; @([0-9A-F]{4})', l)
        if m: at = int(m[1], 16)
        lab = re.match(r'(\w+)\s+label\s+(\w+)', l)
        if m or lab and (cur is None or cur.lines):
            cur = Item(); cur.sect, cur.at, cur.labels, cur.lines = sect, at if sect == '_DATA' else None, [], []; out.append(cur)
        if lab: cur.labels.append((lab[1], lab[2]))
        elif not m and l.strip() and l.strip()[0] != ';' and w[0] not in ('public', 'extrn', 'even'):
            if cur is None: cur = Item(); cur.sect, cur.at, cur.labels, cur.lines = sect, None, [], []; out.append(cur)
            cur.lines.append(l)
    return out


def size(l):
    """bytes of one db, dw or dd line"""
    if re.match(r'\w+\s+equ\s', l): return 0
    s = l.split(';')[0] if "'" not in l else l
    if not re.match(r"\s+(db|dw|dd)\s", s): raise SystemExit('unknown line: ' + repr(l))
    m = re.match(r"\s+(db|dw|dd)\s+(.*)$", s); u = {'db': 1, 'dw': 2, 'dd': 4}[m[1]]; q = m[2].strip(); k = re.match(r'(\w+)\s+dup', q)
    if k: return u * (int(k[1][:-1], 16) if k[1][-1] in 'hH' else int(k[1]))
    n = 0; i = 0; part = ''
    parts, inq = [], False
    for c in q:
        if c == "'": inq = not inq
        if c == ';' and not inq: break
        if c == ',' and not inq: parts.append(part.strip()); part = ''
        else: part += c
    parts.append(part.strip())
    for x in parts: n += len(x[1:-1].replace("''", "'")) if x[0] == "'" and u == 1 else u
    return n
def split(l):
    """one item for each line: what follows a name in BCC.EXE may belong to the next module already"""
    for x in l:
        for k, z in enumerate(x.lines or [None]):
            y = Item(); y.sect, y.at, y.labels, y.lines = x.sect, x.at if not k else None, x.labels if not k else [], [z] if z else []; yield y
L = list(split(items()))
pos = 0
for i, x in enumerate(L):                                   # addresses: counted, and checked with the marks and the tables
    if x.at is not None and x.at != pos and x.sect == '_DATA': print('mark %04X, counted %04X' % (x.at, pos)); pos = x.at
    if x.sect == '_BSS' and L[i - 1].sect == '_DATA': pos += pos & 1
    x.at = pos; x.len = sum(size(l) for l in x.lines); pos += x.len
    for n, _ in x.labels:
        if ds(old, n) not in (None, x.at): print('%s counted at %04X, the table has %04X' % (n, x.at, ds(old, n)))

O = modlink.Original(); image, base = O.image, O.dgroup
def loose(l):
    """the bytes of a line that are addresses"""
    return size(l) if re.match(r'\s+(dw|dd)\s+(offset|[A-Z_]\w*[A-Z_]\w*)', l) or '@code' in l else 0
def same(x, shift):
    """is the item, addresses aside, in BC.EXE at this distance? the number of equal bytes that say so, or None"""
    p, n = x.at, 0
    if p + shift < 0 or p + shift + x.len > BC_BSS: return None
    for l in x.lines:
        k = size(l)
        if not loose(l):
            if image[base + p:base + p + k] != B.bytes('DATA', p + shift, p + shift + k): return None
            n += k
        p += k
    return n
taken = []
import parts
for n, p in parts.objects([r for r in parts.rows(listed('link.tsv')) if r[1] != '-' and '/cdata/' not in r[0]], B).items():      # compiled already, or compiled now
    taken += [(a, a + p.o['segs'][i][2]) for i, (r, a) in p.at.items() if r in PARTS]
def free(a, b): return b <= BC_END and not any(x < b and a < y for x, y in taken)
far = lambda d, n: next(((int(a.split(':')[0], 16), int(a.split(':')[1], 16)) for a in d.get(n, []) if a[:3] != 'DS:' and a.count(':') == 1), None)
both = collections.defaultdict(dict)                        # {segment of BCC.EXE: {offset: distance to BC.EXE}} of the functions in both tables
for n in old:
    a, b = far(old, n), far(new, n)
    if a and b: both[a[0]][a[1]] = b[1] - a[1]
deduced, SEG = {}, []
for l in open(listed('near.tsv')):
    if l[0] != '#': r = l.rstrip('\n').split('\t'); deduced[r[0]] = int(r[1], 16), r[2], r[3]
VALUE = [l.rstrip('\n').split('\t') for l in open(TABLES + '/idevalue.tsv') if l[0] != '#']
import tc101_program
TEXT = {f: tc101_program.for_101(open(f, encoding='latin1').read(), ()) for f in __import__('glob').glob(BCC + '/src/*/*.C')}
DEF = r'^\w[^;=\n(]*\b%s\s*\([^;{]*\)\s*\{'
def segment(n):
    """the segment in BCC.EXE of a function without a public name: that of the public functions in its source"""
    f = [t for t in TEXT.values() if n in t and re.search(DEF % n, t, re.M)]
    if len(f) != 1: return None
    v = {far(old, m)[0] for m in set(re.findall(r'\b[A-Z_]\w{3,}(?=\s*\()', f[0])) if far(old, m) and far(new, m) and re.search(DEF % m, f[0], re.M)}
    return v.pop() if len(v) == 1 else None
EXE = open(modlink.ORIGINAL, 'rb').read(); END = (int.from_bytes(EXE[4:6], 'little') - (EXE[2] + EXE[3] * 256 > 0)) * 512 + int.from_bytes(EXE[2:4], 'little')
def original(para, at, n):
    """code of BCC.EXE; an overlay's is behind the program, its stub says where"""
    h = int.from_bytes(EXE[8:10], 'little') * 16 + para * 16
    if EXE[h:h + 2] != b'\xcd\x3f': return EXE[h + at:h + at + n]
    o = END + 16 + int.from_bytes(EXE[h + 4:h + 8], 'little'); return EXE[o + at:o + at + n]
def code(n, at):
    """the offset of a near function in BC.EXE: the place whose code is most like BCC.EXE's, if no other place comes near"""
    if n in deduced: return deduced[n][0]
    if far(new, n): return far(new, n)[1]
    p = far(old, n) or next(((int(z.split(':')[1], 16), int(z.split(':')[2], 16)) for z in old.get(n, []) if z[:4] == 'OVL:'), None)
    p = p[0] if p else segment(n) or (SEG and SEG[-1])
    if not p: return None
    SEG.append(p); w = original(p, at, 48); hit = []
    for s in B.im.segs:
        c = s.code
        if s.index >= DGROUP or not c: continue
        k = c.find(w[:3])
        while k >= 0: hit.append((sum(x == y for x, y in zip(w, c[k:k + 48])), k + s.start, s.index)); k = c.find(w[:3], k + 1)
    hit.sort(reverse=True)
    if not hit or hit[0][0] < 30 or len(hit) > 1 and hit[1][0] > hit[0][0] - 6: return None
    deduced[n] = hit[0][1], B.im.name(hit[0][2]), '%d of 48, the next %d' % (hit[0][0], hit[1][0] if len(hit) > 1 else 0); return hit[0][1]
def between():
    """the functions that are not certain alone: a segment's functions keep their order, so the best place between two certain ones"""
    all_ = {}; para = {}
    for x in L:
        for z in x.lines:
            m = re.search(r'dw\s+(\w+)h\s*;\s*@code (\w+)', z)
            if m:
                all_[m[2]] = int(m[1], 16)
                if code(m[2], all_[m[2]]) is not None or segment(m[2]): para[m[2]] = segment(m[2]) or SEG[-1]
                else: para[m[2]] = SEG[-1]
    for _ in range(3):
        for p in set(para.values()):
            l = sorted((a, n) for n, a in all_.items() if para[n] == p); sure = [(a, deduced[n]) for a, n in l if n in deduced]
            if not sure: continue
            name = sure[0][1][1]; s = next(s for s in B.im.segs if B.im.name(s.index) == name)
            for i, (a, n) in enumerate(l):
                if n in deduced or far(new, n): continue
                lo = max([d[0] for b, d in sure if b < a], default=0); hi = min([d[0] for b, d in sure if b > a], default=s.end); nxt = min([b for b, _ in l if b > a], default=a + 48)
                w = original(p, a, min(48, max(8, nxt - a))); hit = []
                for k in range(lo + 1, hi):
                    c = s.code[k - s.start:k - s.start + len(w)]
                    if c[:1] == w[:1]: hit.append((sum(x == y for x, y in zip(w, c)), k))
                hit.sort(reverse=True)
                if hit and hit[0][0] * 2 >= len(w) and (len(hit) == 1 or hit[1][0] <= hit[0][0] - 3): deduced[n] = hit[0][1], name, '%d of %d, the next %d, between its neighbours' % (hit[0][0], len(w), hit[1][0] if len(hit) > 1 else 0)
    for p in set(para.values()):                            # what is left: all at once, in rising order, with the most equal bytes
        l = sorted((a, n) for n, a in all_.items() if para[n] == p); sure = [deduced[n] for a, n in l if n in deduced]
        if not sure: continue
        s = next(s for s in B.im.segs if B.im.name(s.index) == sure[0][1]); best = {0: (0, [])}
        for i, (a, n) in enumerate(l):
            w = original(p, a, min(48, max(8, (l[i + 1][0] if i + 1 < len(l) else a + 48) - a))); c = []
            if n in deduced: c = [(1000, deduced[n][0])]
            elif not far(new, n):
                for k in range(s.start, s.end - 8):
                    q = s.code[k - s.start:k - s.start + len(w)]; v = sum(x == y for x, y in zip(w, q)) if q[:1] == w[:1] else 0
                    if v * 3 >= len(w): c.append((v, k))
            step = dict(best)
            for v, k in c:
                e = max((best[x][0] + v, x) for x in best if x <= k)
                if k + 1 not in step or step[k + 1][0] < e[0]: step[k + 1] = e[0], best[e[1]][1] + [(n, k, v, len(w))]
            best = step
        for n, k, v, w in max(best.values(), key=lambda x: x[0])[1]:
            if n not in deduced: deduced[n] = k, B.im.name(s.index), '%d of %d, by the order of the functions' % (v, w)
between()
for x in L:                                                 # names in both tables say the place
    v = {ds(new, n) - x.at for n, _ in x.labels if ds(new, n) is not None and n != 'BSS_START'}; x.said = v; x.shift = v.pop() if len(v) == 1 else None
    if len(x.said): print('names disagree', [n for n, _ in x.labels])
def by_table():
    """places that no table of names tells; a name that is known to be somewhere else stays there"""
    for l in open(listed('places.tsv')) if os.path.exists(listed('places.tsv')) else []:
        if l[0] == '#': continue
        a, z, to = (int(v, 16) for v in l.split('\t')[:3])
        for x in L:
            if a <= x.at < z: x.shift = to - a; x.said = {x.shift}; x.labels = [y for y in x.labels if ds(new, y[0]) in (None, x.at + x.shift)]
by_table()
def elements(l):
    """a db line, one line for each value"""
    out, part, q = [], '', False
    for c in l.split('db', 1)[1].strip():
        if c == "'": q = not q
        if c == ',' and not q: out.append(part); part = ''
        else: part += c
    return ['\t\tdb\t' + p.strip() for p in out + [part]]
def cut(l, n):
    """the first N bytes of a db line"""
    out = []
    for z in elements(l):
        if size(z) <= n: out.append(z.split('\t')[-1]); n -= size(z)
        else: break
    if n: raise SystemExit('cannot cut ' + l)
    return '\t\tdb\t' + ','.join(out)
fine = []
for x in L:                                                 # a line that is only equal in part: value by value, for the next module may begin in it
    if x.sect == '_DATA' and x.len > 1 and x.lines and x.shift is not None and same(x, x.shift) is None and re.match(r'\s+db\s', x.lines[0]) and 'dup' not in x.lines[0]:
        p = x.at; first = True
        for z in elements(x.lines[0]):
            y = Item(); y.sect, y.lines, y.at, y.len, y.labels, y.said, y.shift = x.sect, [z], p, size(z), x.labels if first else [], set(), x.shift if first else None; first = False; p += y.len; fine.append(y)
    else: fine.append(x)
L = fine; doubt = {}; by_table()
for x in L:                                                 # an item that is not equal where the table says: first the neighbours are asked
    if x.sect == '_DATA' and x.len and x.shift is not None and same(x, x.shift) is None: doubt[id(x)] = x.shift; x.shift = None
bad, unknown = [], []
for sect in ('_DATA', '_BSS'):
    M = [x for x in L if x.sect == sect and x.len]
    for x in M: x.known = x.shift is not None
    for step in (1, -1):                                    # what has no name goes with its neighbour, if it is equal there (_DATA) or fits (_BSS)
        l = M[::step]
        for a, b in zip(l, l[1:]):
            if b.shift is None and a.shift is not None:
                p = b.at + a.shift; nxt = [y.at + y.shift for y in M if y.known]
                if sect == '_DATA' and same(b, a.shift) is not None and free(p, p + b.len) and not any(p <= q < p + b.len for q in nxt): b.shift = a.shift
                elif sect == '_BSS' and BC_BSS <= p and free(p, p + b.len) and not any(p - 0 <= q < p + b.len for q in nxt): b.shift = a.shift
    for k, x in enumerate(M):                               # between neighbours that agree with the table it is another value; otherwise the table is wrong
        if x.shift is None and id(x) in doubt:
            n = ' '.join(n for n, _ in x.labels); d = doubt[id(x)]
            if (M[k - 1].shift == d) + (M[(k + 1) % len(M)].shift == d) and free(x.at + d, x.at + d + x.len): x.shift = d; print('another value in BC.EXE: %s at %04X' % (n, x.at + d))
            else: print('no data at the place of %s, %04X' % (n, x.at + d))
        elif id(x) in doubt:                                # the code counts from a place before the table (its first index is not 0): the name stays there, the data goes with its neighbours
            print('data moved away from its name: %s at %04X, data at %04X' % (' '.join(n for n, _ in x.labels), x.at + doubt[id(x)], x.at + x.shift)); x.labels = []
    known = sorted(x.at + x.shift for x in M if x.known)
    for x in M:                                             # a variable whose length in BCC.EXE includes the next module's first
        if x.shift is not None and (sect == '_BSS' or re.match(r'\s+db\s', (x.lines or [''])[0]) and 'dup' not in x.lines[0]):
            k = bisect.bisect_right(known, x.at + x.shift); room = known[k] - x.at - x.shift if k < len(known) else x.len
            if room < x.len: print('%s: %d bytes, room for %d' % (x.labels, x.len, room)); x.len = room; x.lines = ['\t\tdb\t%d dup (?)' % room] if sect == '_BSS' else [cut(x.lines[0], room)]
    unknown += [x for x in M if x.shift is None]
shutil = __import__('shutil'); shutil.rmtree(OUT, ignore_errors=True); os.makedirs(OUT)
# pieces: neighbours in BCC.EXE with one distance, or neighbours in BC.EXE
for x in L:
    for n, line, why in VALUE:
        if n in [m for m, _ in x.labels]: x.lines = ['\t\t' + line]; x.len = size(x.lines[0]); print('start value or size of the IDE:', n, line)
MODULES = parts.rows(TABLES + '/datamodules.tsv') if os.path.exists(TABLES + '/datamodules.tsv') else []; CUT = [r[1] for r in MODULES if r[0] == 'cut']; JOIN = [r[1].split() for r in MODULES if r[0] == 'join' and not BCX]      # the places are BC.EXE's
place = sorted((x for x in L if x.len and x.shift is not None), key=lambda x: x.at + x.shift); pieces = []; last = None; dropped = []
for x in place:
    a = x.at + x.shift; e = a + x.len; r = 'DATA' if a < BC_BSS else 'BSS'
    if not free(a, e): dropped.append(x); continue
    if last and a < last[1]:
        print('overlap at %04X: %s' % (a, ' '.join(n for n, _ in x.labels))); dropped.append(x); continue
    if last and last[0] == r and last[1] == a and last[2] == x.shift and not any(n in CUT for n, _ in x.labels): pieces[-1].append(x)
    else: pieces.append([x])
    last = r, e, x.shift
EQU = lambda x: [z.split()[0] for z in x.lines if re.match(r'\w+\s+equ\s', z)]
PLACE = {n: x.at + x.shift for x in L if x.shift is not None for n, _ in x.labels}
home = {n: i for i, l in enumerate(pieces) for x in l for n, _ in x.labels}
OWN = []; rows_, total = [], collections.Counter(); different = open(OUT + '/DIFFERENT.txt', 'w')
for i, l in enumerate(pieces):
    a = l[0].at + l[0].shift; r = '_DATA' if a < BC_BSS else '_BSS'; out, body, use = [], [], collections.OrderedDict()
    for x in l:
        total[r] += x.len
        if r == '_DATA' and l[0].sect == '_DATA' and same(x, x.shift) is None: different.write('%04X\t%04X\t%d\t%s\n' % (x.at + x.shift, x.at, x.len, ' '.join(n for n, _ in x.labels)))
        for n, t in x.labels: body.append('%s\tlabel\t%s' % (n, t))
        for z in x.lines:
            m = re.search(r'@code (\w+)', z)
            if m:
                k = code(m[1], int(re.search(r'dw\s+(\w+)h', z)[1], 16))
                if k is None: print('no address for', m[1])
                else: z = re.sub(r'dw\s+\w+', 'dw\t0%04Xh' % k, z, count=1)
            else:
                q = re.match(r'(\s+dw\s+offset DGROUP:)(\w+)(,DGROUP_SEG)?\s*$', z)
                if q:                                       # a pointer with another start value in the IDE: by name, and only if a name begins there
                    k = x.at + x.shift + sum(size(y) for y in x.lines[:x.lines.index(z)]); v = int.from_bytes(B.bytes('DATA', k, k + 2), 'little'); w = B.data_names.get(v); u = ds(new, q[2]) or PLACE.get(q[2])
                    if u is not None and u != v and w: OWN.append((k, ' '.join(n for n, _ in x.labels), q[2], w[0])); z = q[1] + w[0] + (q[3] or '')
                for n in re.findall(r'offset DGROUP:(\w+)', z): use[n] = 'byte'
                for n in re.findall(r'^\s+dd\s+(.*)', z.split(';')[0]):
                    for q in n.split(','):
                        if re.match(r'[A-Z_]', q.strip()) : use[re.match(r'\w+', q.strip())[0]] = 'far'
                z = z.replace('DGROUP_SEG', 'DGROUP')
            body.append(z)
    mine = {n for x in l for n in [n for n, _ in x.labels] + EQU(x)}
    out = ['; /* opts: /mu */', '; made by tools/cdata.py from bcc/src/data/DGROUP.ASM, %04X-%04X' % (l[0].at, l[-1].at + l[-1].len), 'DGROUP\tgroup\t_DATA,_BSS']
    out += ['\textrn\t%s:%s' % (n, t) for n, t in use.items() if n not in mine and t == 'far']
    w = 'byte' if a & 1 else 'word'                         # an odd beginning: this piece is not the first of its module
    out += ["_DATA\tsegment %s public 'DATA'" % (w if r == '_DATA' else 'byte')] + ['\textrn\t%s:byte' % n for n, t in use.items() if n not in mine and t == 'byte'] + (['_DATA\tends', "_BSS\tsegment %s public 'BSS'" % w] if r == '_BSS' else [])
    if r == '_DATA': out.insert(-1 - sum(1 for n, t in use.items() if n not in mine and t == 'byte'), "_BSS\tsegment byte public 'BSS'\r\n_BSS\tends")
    out += ['\tpublic\t%s' % n for x in l for n in [n for n, _ in x.labels] + EQU(x)] + body + ['%s\tends' % r, '\tend']
    name = 'CD%s%04X.ASM' % (r[1], a); open(os.path.join(OUT, name), 'w', encoding='latin1', newline='').write('\r\n'.join(out) + '\r\n')
    rows_.append(CD + '/%s\t%s=DS:%04X\n' % (name, r, a))
def joined(texts):
    """one module of several: the first one's head, each name declared once, the data one behind the other"""
    ext, pub, body, head = collections.OrderedDict(), [], [], None
    for t in texts:
        l = t.replace('\r', '').split('\n'); k = next(i for i, z in enumerate(l) if re.match(r'_DATA\s+segment', z)); e = max(i for i, z in enumerate(l) if re.match(r'_DATA\s+ends', z))
        far = [z for z in l[:k] if re.match(r'\s+extrn', z)]
        if head is None: head = [z for z in l[:k] if z not in far] + [l[k]]
        for z in far + l[k + 1:e]:
            m = re.match(r'\s+(extrn|public)\s+(\w+)(.*)', z)
            if not m: body.append(z)
            elif m[1] == 'public': pub.append(m[2])
            else: ext.setdefault(m[2], (z, z in far))
    ext = {n: v for n, v in ext.items() if n not in pub}
    return '\r\n'.join(head[:-1] + [z for z, f in ext.values() if f] + head[-1:] + [z for z, f in ext.values() if not f] + ['\tpublic\t' + n for n in pub] + body + ['_DATA\tends', '\tend']) + '\r\n'
gone = []
for l in JOIN:                                              # pieces, or sources of src/data, that were one module
    have = {r.rstrip('\n').split('=DS:')[-1]: r.split('\t')[0] for r in rows_ + ['\t'.join(z[:2]) for z in parts.rows(listed('link.tsv')) if '/cdata/' not in z[0] and z[1].startswith('_DATA=DS:')]}
    if any(z not in have for z in l): print('not joined, no piece at', [z for z in l if z not in have]); continue
    t = joined([open(os.path.join(ROOT, 'bc20', have[z]), encoding='latin1', newline='').read() for z in l]); name = 'CDJ%s.ASM' % l[0]
    open(os.path.join(OUT, name), 'w', encoding='latin1', newline='').write(t); gone += [have[z] for z in l]; rows_ = [r for r in rows_ if r.split('\t')[0] not in gone] + [CD + '/%s\t_DATA=DS:%s\n' % (name, l[0])]
open(HOME + '/cdata.tsv', 'w').writelines(rows_); different.close(); open(HOME + '/joined.txt', 'w').write('\n'.join(gone))
print(len(pieces), 'pieces;', dict(total), 'bytes; without a place:', sum(x.len for x in unknown), 'bytes in', len(unknown), '; places of other sources:', sum(x.len for x in dropped))
for o in OWN: print('%04X %s: %s in BCC.EXE, %s in BC.EXE' % o)
print('near functions found by their code:', deduced)
if verbose:
    for x in unknown: print('  ?', '%04X' % x.at, x.len, ' '.join(n for n, _ in x.labels)[:60], (x.lines or [''])[0].strip()[:60])
print(open(OUT + '/DIFFERENT.txt').read())
