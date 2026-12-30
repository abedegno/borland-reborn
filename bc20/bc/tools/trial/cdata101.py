"""The compiler part's data for TC.EXE 1.01, out of TCC.EXE 1.01's data sources (bcc/tc101/data).   python cdata101.py --tc101 [-v]

As cdata.py does for BC.EXE: Borland linked the same modules into both programs, so each module's data lies in one piece in both and only the
distance changes. The code that has its place already says where the variables are; what has no name goes with a neighbour, if TC.EXE has the
same bytes there. One module a piece goes to cdata/, with the source's own lines, and cdata.tsv has the rows for link.tsv.
A word that points to other data is a number in tc101/data; where TC.EXE's number is the same data's address there, a pointer by name is written.
A near address of a function gets TC.EXE's number ('; code NAME')."""
import bisect, collections, os, re, shutil, sys
from orig import *; from parts import objects, rows; from paths import HOME, TOP, table
verbose = '-v' in sys.argv
B = Original(); DATA = os.path.join(ROOT, 'bc20', 'bcc', 'tc101', 'data'); OUT = os.path.join(HOME, 'cdata'); CD = os.path.relpath(OUT, os.path.join(ROOT, 'bc20'))
MINE = B.bytes('DATA', 0, B.bss)
O = objects([r for r in rows(table('link.tsv')) if r[1] != '-' and '/cdata/' not in r[0]], B)
votes = collections.defaultdict(collections.Counter)
for p in O.values():
    for n, c in p.names.items():
        for a, k in c.items():
            if a[0] == 'DS' and isinstance(a[1], int): votes[n][a[1]] += k
taken = sorted((b, b + p.o['segs'][i][2]) for p in O.values() for i, (r, b) in p.at.items() if r in PARTS and p.o['segs'][i][2])


class Item: pass
def values(l):
    """the values of a db, dw or dd line as [text]"""
    out, part, q = [], '', False
    for c in l.split(None, 1)[1]:
        if c == "'": q = not q
        if c == ';' and not q: break
        if c == ',' and not q: out.append(part.strip()); part = ''
        else: part += c
    return out + [part.strip()]
number = lambda s: int(s[:-1], 16) if s[-1] in 'hH' else int(s)
def made(l):
    """(length, bytes or None where the linker writes) of a line"""
    u = {'db': 1, 'dw': 2, 'dd': 4}[l.split()[0]]; n, b = 0, b''
    for x in values(l):
        m = re.match(r'(\w+)\s+dup\s*\((.*)\)', x); k = number(m[1]) if m else 1; x = m[2].strip() if m else x
        if x == '?': v = bytes(u)
        elif x[0] == "'" and u == 1: v = x[1:-1].replace("''", "'").encode('latin1')
        elif re.match(r'\d', x) or x[0] == '-': v = (number(x) % 256 ** u).to_bytes(u, 'little')
        else: v = None
        n += k * (u if v is None else len(v)); b = None if v is None or b is None else b + v * k
    return n, b


def lines(path):
    """[(line, 'tcc' or 'ide' if only one of the programs has it)] of a data source, its macros written out"""
    out, only, macros, name = [], [''], {}, ''
    def line(l, own=None):
        nonlocal name
        w = l.split()
        if name:
            if w[:1] == ['endm']: name = ''
            else: macros[name][1].append(l)
        elif w[1:2] == ['macro']: name = w[0]; macros[name] = (w[2].split(',') if len(w) > 2 else []), []
        elif w[:2] in (['ifdef', 'IDE'], ['ifndef', 'IDE']): only.append('ide' if w[0] == 'ifdef' else 'tcc')
        elif w[:1] == ['else']: only.append({'ide': 'tcc', 'tcc': 'ide'}[only.pop()])
        elif w[:1] == ['endif']: only.pop()
        elif w[1:2] == ['equ'] and w[2] != 'byte': return
        elif w[:1] == ['codeOp']:                           # a mnemonic, its length, flags and 12 bytes that need not all be given
            m = re.match(r'(\w+(?:\+\d+)?),(-?\w+),(\w+),<(.*)>', w[1]); rest = m[4].split(',')
            out.extend([('dw offset DGROUP:' + m[1] if m[1][0] != '0' else 'dw 0', only[-1]), ('db ' + m[2], only[-1]), ('db 0', 'tcc'), ('dd ' + m[3], only[-1]), ('db ' + ','.join(rest + ['0'] * (12 - len(rest))), only[-1])])
        elif w[:1] and w[0] in macros:
            names, body = macros[w[0]]; given = values('x ' + l.split(None, 1)[1]) if len(w) > 1 else []
            for z in body: line(re.sub(r'\b\w+\b', lambda m: given[names.index(m[0])] if m[0] in names else m[0], z))
        else: out.append((l.replace('+2*WORD_PAD', ''), only[-1]))      # the values are the IDE's
    for l in open(path, encoding='latin1'): line(l)
    return out


L = []; EQU = {}; less = 0                                  # LESS: what TC.EXE has not
for f, at in (('DATA0', 0), ('DATA1', 0xB42), ('DATA2', 0x10A6), ('DATA3', 0x2C3E), ('BSS', 0x589A)):
    on, labels = False, []
    for l, only in lines(os.path.join(DATA, f + '.ASM')):
        w = l.split()
        if len(w) > 1 and w[1] == 'equ': EQU[w[0]] = re.match(r'(\w+)([+-]\w+)', w[4].replace('OP_INFO_FLAGS', '3')).groups(); continue
        if len(w) > 1 and w[1] == 'segment': on = w[0] == ('_BSS' if f == 'BSS' else '_DATA')
        elif len(w) > 1 and w[1] == 'ends': on = False
        if not on or not w or w[0][0] == ';' or w[0] in ('public', 'extrn') or len(w) > 1 and w[1] == 'segment': continue
        if len(w) > 1 and w[1] == 'label':
            if only != 'tcc': labels.append(w[0])
            continue
        if w[0] == 'even' or w[0] == 'align': at += at & 1; continue
        if w[0] not in ('db', 'dw', 'dd'): raise SystemExit('unknown line in %s: %r' % (f, l))
        x = Item(); x.sect = 'BSS' if f == 'BSS' else 'DATA'; x.at, x.tcc, x.labels, x.line, x.only = at - less, at, labels, l.strip(), only; x.len, x.bytes = made(x.line); x.shift = None; 
        if only != 'ide': at += x.len
        else: less -= x.len
        if only == 'tcc': less += x.len; continue
        L.append(x); labels = []
    print('%s ends at %04X' % (f, at))
START = {n: x.tcc for x in L for n in x.labels}
for n, a in list(START.items()):                            # what the code says, if it says one thing
    v = votes.get(n)
    if v and len(v) > 1 and v.most_common(2)[0][1] < 3 * v.most_common(2)[1][1]: print('two addresses:', n, {'%04X' % a: k for a, k in v.items()})


def free(a, b):
    i = bisect.bisect_right(taken, (a, 1 << 20)); return b <= B.bss_end and not (i and taken[i - 1][1] > a or i < len(taken) and taken[i][0] < b)
P, K = [], []
def moved(v):
    """TC.EXE's address of TCC.EXE's address V"""
    i = bisect.bisect_right(K, v) - 1
    return v - P[i].tcc + P[i].at + P[i].shift if i >= 0 and P[i].shift is not None and v < P[i].tcc + P[i].len else None
def index(): P[:] = sorted((x for x in L if x.shift is not None and x.only != 'ide'), key=lambda x: x.tcc); K[:] = [x.tcc for x in P]
known = []                                                  # where a variable begins, by the code
def room(a, b):
    """the end of what begins at A: B, or where the next known thing begins"""
    i = bisect.bisect_right(known, a); return min(b, known[i]) if i < len(known) else b
def cut(x, n):
    """the item's first N bytes"""
    x.len = n; x.bytes = x.bytes and x.bytes[:n]; x.line = 'db\t%d dup (?)' % n if x.sect == 'BSS' else 'db\t' + ','.join(map(str, x.bytes))
def same(x, shift):
    """does TC.EXE have the item's bytes at this distance?"""
    a = x.at + shift
    if a < 0 or a in known or room(a, a + x.len) < a + x.len or not free(a, a + x.len) or (x.sect == 'BSS') != (a >= B.bss): return False
    if x.sect == 'BSS' or x.bytes is None or MINE[a:a + x.len] == x.bytes: return True
    k = 0                                                   # or are the differences pointers to data that lies elsewhere now?
    while k < x.len:
        if x.bytes[k:k + 2] == MINE[a + k:a + min(k + 2, x.len)]: k += 1; continue
        if k + 2 <= x.len and moved(int.from_bytes(x.bytes[k:k + 2], 'little')) == int.from_bytes(MINE[a + k:a + k + 2], 'little'): k += 2; continue
        if x.bytes[k] != MINE[a + k]: return False
        k += 1
    return True
for n, e in EQU.items():                                    # a second name of a place in a record
    m, k = e; k = number(k[1:]) * (-1 if k[0] == '-' else 1)
    if n in votes and m not in votes: votes[m][votes[n].most_common(1)[0][0] - k] = 1
for x in L:
    v = {votes[n].most_common(1)[0][0] - x.at for n in x.labels if n in votes}
    if len(v) == 1:
        d = v.pop()
        if free(x.at + d, x.at + d + x.len) and x.at + d >= 0: x.shift = d; x.sure = True
    elif v: print('names disagree:', x.labels)
known = sorted({x.at + x.shift for x in L if x.shift is not None} | {a for a, _ in taken})
for x in L:
    if x.shift is not None:
        a = x.at + x.shift; e = room(a, a + x.len)
        if e < a + x.len:
            if x.sect == 'DATA' and x.bytes is None: print('too long:', x.labels, x.line); continue
            if x.sect == 'DATA':                            # the rest of the line is an item of its own
                y = Item(); y.sect, y.at, y.tcc, y.labels, y.len, y.bytes, y.shift, y.only = x.sect, x.at + e - a, x.tcc + e - a, [], a + x.len - e, x.bytes[e - a:], None, x.only; y.line = 'db\t' + ','.join(map(str, y.bytes)); L.append(y)
            cut(x, e - a)
L.sort(key=lambda x: x.at)
for _ in range(6):                                          # each round knows more places of what pointers point at
    index(); before = len(P)
    for sect in ('DATA', 'BSS'):
        M = [x for x in L if x.sect == sect]
        for step in (1, -1):
            l = M[::step]
            for a, b in zip(l, l[1:]):
                if b.shift is None and a.shift is not None and same(b, a.shift): b.shift = a.shift
        for i, x in enumerate(M):                               # between two neighbours with one distance: another value, or a pointer
            if x.shift is None:
                a = next((y.shift for y in M[i - 1::-1] if y.shift is not None), None) if i else None; b = next((y.shift for y in M[i + 1:] if y.shift is not None), None)
                if a is not None and a == b and free(x.at + a, x.at + a + x.len) and x.at + a not in known and room(x.at + a, x.at + a + x.len) == x.at + a + x.len: x.shift = a
    # a hole takes what has no place yet, if the bytes are there and nowhere else, and neighbours follow in the next round
    here = sorted([(b, e) for b, e in taken] + [(x.at + x.shift, x.at + x.shift + x.len) for x in L if x.shift is not None]) + [(B.bss, B.bss)]; k = 0; holes = []
    for b, e in here:
        if b - k >= 5 and b <= B.bss: holes.append((k, b))
        k = max(k, e)
    for b, e in holes:
        fit = [(x, q) for x in L if x.sect == 'DATA' and x.shift is None and x.bytes and x.len >= 5 and any(x.bytes) for q in range(b, e - x.len + 1) if MINE[q:q + x.len] == x.bytes]
        for x, q in fit:
            if sum(y is x for y, _ in fit) == 1 and sum(r == q for _, r in fit) == 1 and same(x, q - x.at): x.shift = q - x.at; known = sorted(known + [q])
index()
names = sorted((a, n) for n, a in START.items())


def pointers(l):
    """a run of items with numbers that are addresses: rewritten as one item each, with the pointer by name"""
    out = []; i = 0; first = l[0].at; buf = b''.join(x.bytes if x.bytes is not None else b'\0' * x.len for x in l); fixed = [x.bytes is None for x in l for _ in range(x.len)]
    a = first + l[0].shift; ours = MINE[a:a + len(buf)]; ptr = {}
    for k in range(len(buf) - 1):
        if buf[k:k + 2] == ours[k:k + 2] or fixed[k] or k - 1 in ptr: continue
        if buf[k] == ours[k]: 
            if k + 1 < len(buf) and buf[k + 1] == ours[k + 1]: continue
        for j in (k, k - 1):                                # a difference in the high byte alone begins one byte before
            if j < 0 or j - 1 in ptr or j in ptr: continue
            v, w = int.from_bytes(buf[j:j + 2], 'little'), int.from_bytes(ours[j:j + 2], 'little')
            if moved(v) == w: ptr[j] = v; break
    return ptr, ours, buf


pieces = []; OVER = []
for x in sorted((x for x in L if x.shift is not None), key=lambda x: x.at + x.shift):
    a = x.at + x.shift
    if pieces:
        y = pieces[-1][-1]; e = y.at + y.shift + y.len
        if a < e:
            print('overlap at %04X: %s, %s' % (a, y.labels, x.labels)); OVER.append(x); continue
        if a == e and y.shift == x.shift and y.sect == x.sect: pieces[-1].append(x); continue
    pieces.append([x])
for x in OVER: x.shift = None
shutil.rmtree(OUT, ignore_errors=True); os.makedirs(OUT); list_, total, wrong, npt = [], collections.Counter(), [], 0
def near_name(v, own):
    i = bisect.bisect_right(names, (v, '\xff')) - 1; a, n = names[i]; own.add(n); return 'DGROUP:%s%s' % (n, '+%d' % (v - a) if v > a else '')
for l in pieces:
    a = l[0].at + l[0].shift; data = l[0].sect == 'DATA'; used, body, public = set(), [], []; total[l[0].sect] += sum(x.len for x in l)
    ptr, ours, buf = pointers(l) if data else ({}, b'', b''); npt += len(ptr); k = 0
    for x in l:
        body += ['%s\tlabel\tbyte' % n for n in x.labels]; public += x.labels; more = list(x.labels)
        for m in more:
            for n, (of, d) in EQU.items():                  # a name with a distance from this one
                if of == m: body.append('%s\tequ\tbyte ptr %s%s' % (n, of, d)); public.append(n); more.append(n)
        end = k + x.len; inside = [j for j in range(k - 1, end) if j in ptr]
        if inside or x.bytes is not None and data and (k - 1 in ptr or ours[k:end] != x.bytes):
            j = k + 1 if k - 1 in ptr else k; line = []
            def put(z):
                if z: body.append('\t\tdb\t' + ','.join(str(c) for c in z))
            while j < end:
                if j in ptr: put(line); line = []; body.append('\t\tdw\toffset ' + near_name(ptr[j], used)); j += 2
                else:
                    if ours[j] != buf[j]: wrong.append((a + j, x.tcc + j - k, buf[j], ours[j]))
                    line.append(buf[j]); j += 1
            put(line)
        else:
            w = x.line.split()
            if w[0] == 'dw' and re.match(r'[A-Z_]\w+$', w[1]): body.append('\t\tdw\t0%04Xh\t; code %s' % (int.from_bytes(ours[k:k + 2], 'little'), w[1]))
            else: body.append('\t\t' + x.line)
            if x.bytes is None: used |= {m for m in re.findall(r'\b[A-Z_]\w{2,}', x.line) if m != 'DGROUP' and not (w[0] == 'dw' and re.match(r'[A-Z_]\w+$', w[1]))}
        k = end
    text = '\n'.join(body); out = ['; /* opts: /mu */', '; made by tools/trial/cdata101.py from bcc/tc101/data, %04X-%04X' % (l[0].at, l[-1].at + l[-1].len), 'DGROUP\tgroup\t_DATA,_BSS']
    ext = sorted(used - set(public)); far = [n for n in ext if n not in START]; odd = 'byte' if a & 1 else 'word'
    out += ['\textrn\t%s:%s' % (n, 'far' if n != 'PROGRAM_END' else 'byte') for n in far]
    out += ["_DATA\tsegment %s public 'DATA'" % (odd if data else 'byte')] + (['\textrn\t%s:byte' % n for n in ext if n in START] if data else []) + ([] if data else ['_DATA\tends', "_BSS\tsegment %s public 'BSS'" % odd])
    out += ['\tpublic\t%s' % n for n in public] + body + ['_DATA\tends' if data else '_BSS\tends'] + (["_BSS\tsegment byte public 'BSS'", '_BSS\tends'] if data else []) + ['\tend']
    name = 'CD%s%04X.ASM' % ('D' if data else 'B', a); open(os.path.join(OUT, name), 'w', encoding='latin1', newline='').write('\r\n'.join(out) + '\r\n'); list_.append('%s/%s\t%s=DS:%04X\n' % (CD, name, '_DATA' if data else '_BSS', a))
open(os.path.join(HOME, 'cdata.tsv'), 'w').writelines(list_)
lost = [x for x in L if x.shift is None]; print(len(pieces), 'pieces;', dict(total), 'bytes;', npt, 'pointers to data; without a place:', sum(x.len for x in lost), 'bytes in', len(lost), 'items')
print(len(wrong), 'bytes with another value:', ' '.join('%04X(%04X):%02X>%02X' % z for z in wrong[:400]))
if verbose:
    for x in lost: print('  ? %s %04X %d %s %s' % (x.sect, x.at, x.len, ' '.join(x.labels)[:60], x.line[:60]))
    every = sorted(taken + [(l[0].at + l[0].shift, l[-1].at + l[-1].shift + l[-1].len) for l in pieces]) + [(B.bss_end, 0)]; k = 0
    for a, b in every:
        if a - k > 1: print('  hole %04X-%04X %d' % (k, a, a - k))
        k = max(k, b)
    for l in pieces: print('  piece %04X-%04X from %04X, %+d' % (l[0].at + l[0].shift, l[-1].at + l[-1].shift + l[-1].len, l[0].at, l[0].shift))
