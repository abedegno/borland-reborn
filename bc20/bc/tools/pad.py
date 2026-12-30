"""Build BC.EXE with padding everywhere, so that everything has another address: a program that still runs like Borland's has no address left
that is written as a number, and its parts may change their size.

    ../../.venv/bin/python tools/pad.py [--tc101] [--plain | --only KINDS[:FROM-TO]] [SEED]         make trial comes first: this takes its list of sources and names

With --tc101 it is TC.EXE of Turbo C++ 1.01, after make trial-tc101, in build/padded101.

Two kinds of padding, in amounts that SEED chooses:
- In front of each object of the link an object with the same segments, 1 to 40 bytes of code and a few of data. PLACED lists what keeps its
  place. Overlays of class @OVYDATA (dialogs, menus, texts) get none: TLINK makes the stub entries only for the first object of such an overlay
  (MAKE_STUB_SEGMENTS in tlink/src/core/LINK.ASM), so Borland's had one object each. The padding in their sources moves what is in them.
- In the C sources a function in front of functions, a variable in front of some initialised variables, and variables with names that the
  compiler sorts between the uninitialised ones. Not in front of what TOGETHER names. Assembler sources stay as they are.

--plain adds nothing: the program that TLINK makes of the sources by itself. --only code,data,bss,source:100-200 adds only these kinds (in front
of objects; source: in the sources), and only for these modules, by their numbers in the map: to find the place that a fault comes from.

TLINK places everything. In the objects only things are changed that do not depend on an address: the names of the code segments, for the
sources that share a segment; an outside name that has another name where it is defined; a name that others use and the source keeps to itself.
The program is linked twice: the tables of the compiler's options and pragmas have near addresses of functions in overlays as numbers (lines
with @code), because TLINK would write the address of the stub's entry; the second link has the numbers of the first link's map.

Each padded object, less its padding, must be the unpadded object; each part of the program must be its object; and each address in DGROUP that
TLINK wrote must stand for the same byte as in BC.EXE. An address written as a number shows in none of this: only a run does. The result is in
build/padded/out, exit status 1 when something is wrong."""
import collections, json, os, random, re, shutil, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, 'trial'))
import paths
from orig import *
from parts import Part, FLOAT
from omfw import Obj, record, text
from fixups import fixups
import parts, filler, tlinkrun
HOME = os.path.join(BC, 'build', 'padded101' if paths.TC101 else 'padded'); BASE = paths.HOME
MARK = 0x6B00                                               # a padding function loads MARK and its number
IN_FRONT = {'bcc/src/diag/MESSAGES.C': 'the compiler\'s messages: read as an image from offset 0 of their overlay',
            'tlink/src/core/TLDATA.ASM': 'the linker\'s data segment, an image too'}
PLACED = {'bcc/src/driver/C0.ASM': 'the program begins with it', 'CDD0000': 'the first 32 bytes of DGROUP, which the start-up code and the overlay manager know by number',
          'CIDSTART.ASM': 'the same in 1.01',
          'OVRDATA.ASM': 'the overlay manager\'s data', 'OVRDAT.ASM': 'the same'}
TOGETHER = {                                                # no padding in front of these: other parts take them, with what stands before, as one block
    'SETTINGS.C': r'\b(fileMark|projectVersion|projectFileTitle|contextVersion|contextTitle|configVersion|configTitle|tableVersion|tablePlace|sectionTable)\b',      # BCINST finds these by their distance from the mark
    'SCRCOLRS.C': r'\b(menu|submenu|editor|output|message|watch|helpPane|help|status|spare|project|inspector|dialog)Colours\[',      # setColours() copies one table to all of them
    'LINKOPTS.C': r'^(?!int LINK_PARAMETERS)',               # the linker copies the whole file
    'PROJDATE.C': r'\bprojectChanged\b',                     # the project file takes the overlay's whole size, counted from here
    'IDETEXT.C': r'\b(emptyText|wordLetters)\b'}


CODE = re.compile(r'(\bdw\s+)0([0-9A-F]+)h(?=[,\s])([^\r\n]*;\s*@?code\s+(\w+))')
USED = set()                                                # the names of padding variables: public, and in capitals under -p


def name_of(rnd):
    return ''.join(rnd.choice('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz') for _ in range(rnd.randint(3, 12)))


def names_by_key(rnd, n):
    """N names whose keys lie far apart: the compiler sorts the uninitialised variables by them"""
    out = []
    for i in range(n):
        want = range(1024 * i // n, 1024 * (i + 1) // n)
        while True:
            name = 'pad' + name_of(rnd)
            if order_key(name) in want and name.upper() not in USED: USED.add(name.upper()); out.append(name); break
    return out


def pad_source(text, rnd, share, together=None):
    """TEXT with padding, and the number of its functions"""
    nl = '\r\n' if '\r\n' in text else '\n'
    lines = re.split(r'\r?\n', text); out = []; depth = functions = variables = 0; comment = macro = False; before = ''
    for line in lines:
        if depth == 0 and not comment and not macro and before[-1:] in ('', ';', '}') and re.match(r'[A-Za-z_]', line) \
                and not re.match(r'(typedef|extern|struct \w+;|asm)\b', line):
            if re.match(r'[^;=]*\)\s*(\{|$|/\*)', line) and not line.rstrip().endswith(';'):
                functions += 1; out.append('static void near padCode%d(void) {%s }' % (functions, ' _AX = 0x%X;' % (MARK + functions) * rnd.randint(1, 3)))
            elif re.match(r'[^(;]*=', line) and not re.search(r'\bfar\s+\w+(\[|\s*=)', line) and not (together and re.search(together, line)) and rnd.random() < share:
                variables += 1; out.append('static char padData%d[3] = { 0x6B, 0xA5, 0xB6 };' % variables)
        out.append(line)
        j = 0; code = ''                                    # what the line does to comments and braces
        while j < len(line):
            if comment:
                e = line.find('*/', j)
                if e < 0: break
                comment = False; j = e + 2
            elif line.startswith('/*', j): comment = True; j += 2
            elif line[j] in '"\'':
                q = line[j]; e = j + 1
                while e < len(line) and line[e] != q: e += 2 if line[e] == '\\' else 1
                code += 'x'; j = e + 1
            else: code += line[j]; j += 1
        if macro or code.lstrip().startswith('#'): macro = code.rstrip().endswith('\\')
        else: depth += code.count('{') - code.count('}'); before = code.strip() or before
    if re.search(r'^(?!extern|typedef|return)[A-Za-z_][^\n;=({]*;', text, re.M):
        out += ['char %s[%d];' % (n, rnd.randint(1, 3)) for n in names_by_key(rnd, 6) if rnd.random() < share]
    return nl.join(out + ['']), functions


def pad_object(name, segments):
    """an object of padding: SEGMENTS [(name, class, bytes or a length)]"""
    o = Obj(name); dg = []
    for s, c, d in segments:
        i = o.segment(s, c, 1, 2, d if isinstance(d, int) else len(d))
        if not isinstance(d, int): o.bytes(i, 0, d)
        if s in ('_DATA', '_BSS'): dg.append(i)
    if dg: o.group('DGROUP', dg)
    return o.write()


def covered(o, i):
    return {f['off'] + k for f in o['fixups'] if f['seg'] == i for k in range({1: 2, 2: 2, 3: 4, 5: 2}.get(f['loc'], 1))}


PAD = re.compile(rb'(?:(?:\x45)?\x55\x8B\xEC)?(?:\xB8(.)([\x6B-\x6F])(?:\xB8\1\2)*)(?:\x5D(?:\x4D)?)?\xC3|\x6B\xA5\xB6', re.S)      # -Y may write inc bp, dec bp


def moved(base, new, padded):
    """{segment: [(offset in BASE's object, bytes of padding in front of it)]}, and what is wrong: the new object without its padding must be the old one"""
    out, wrong = {}, []
    for i, s in enumerate(base['segs']):
        if not s or not s[2] or s[0] == '_BSS': continue
        d = bytes(new['data'][i]); cut = [m.span() for m in PAD.finditer(d)] if padded else []
        rest, at, steps, shift = [], 0, [(0, 0)], 0
        for a, b in cut + [(len(d), len(d))]:
            rest += range(at, a); at = b
            if b > a: shift += b - a; steps.append((len(rest), shift))
        old = bytes(base['data'][i]); fo, fn = covered(base, i), covered(new, i)
        if cut and abs(len(rest) - len(old)) == 1:          # the byte 0 in front of a jump table, which -a puts at an even place
            more = len(rest) > len(old); long = [d[q] for q in rest] if more else old
            def put(k): return rest[:k] + rest[k + 1:] if more else rest[:k] + [None] + rest[k:]
            def cost(k): return sum(q is not None and j not in fo and old[j] != d[q] for j, q in enumerate(put(k)))
            at = [k for k in range(1, len(long)) if long[k] == 0 and long[k - 1] in (0xC3, 0xCB, 0xEB)] or [k for k in range(1, len(long)) if long[k] == 0]
            k = min(at, key=cost); rest = put(k); before = [x for x in steps if x[0] <= k]
            steps = before + [(k + (not more), before[-1][1] + (1 if more else -1))] + [(a + (0 if more else 1) - (1 if more else 0), z + (1 if more else -1)) for a, z in steps if a > k]
        out[i] = steps
        if len(rest) != len(old): wrong.append('%s: %d bytes without the padding, %d before' % (s[0], len(rest), len(old))); continue
        def call(k):                                        # push cs, call near inside of the object: the same function?
            for s in (k, k - 1):
                if 0 < s < len(old) - 1 and old[s - 1] in (0xE8, 0xE9):
                    to = (s + 2 + struct.unpack_from('<H', old, s)[0]) & 0xFFFF
                    if rest[s] is not None and (rest[s] + 2 + struct.unpack_from('<H', d, rest[s])[0]) & 0xFFFF == shifted(steps, to): return True
        n = sum(q is not None and ((k in fo) != (q in fn) or k not in fo and old[k] != d[q] and not call(k)) for k, q in enumerate(rest))
        if n: wrong.append('%s: %d bytes are not the unpadded object\'s' % (s[0], n))
    bss = next((i for i, s in enumerate(base['segs']) if s and s[0] == '_BSS' and s[2]), None)
    if padded and bss is not None:                          # no bytes to compare: from the references to it, and its public names
        def refs(o):
            for f in o['fixups']:
                if f['seg'] is not None and f['loc'] in (1, 3, 5) and f['target'] == (0, bss):
                    d = bytes(o['data'][f['seg']]); yield f['seg'], f['off'], struct.unpack_from('<H', d, f['off'])[0] + (f.get('disp') or 0)
        there = {(s, k): v for s, k, v in refs(new)}; to = {0: {0}}
        for s, k, v in refs(base):
            w = there.get((s, shifted_in(out[s], k)))
            if w is None: wrong.append('_BSS: a reference at %s:%04X is missing' % (base['segs'][s][0], k)); continue
            to.setdefault(v, set()).add(w)
        for x, (s, k) in base['pubs'].items():
            if s == bss and x in new['pubs']: to.setdefault(k, set()).add(new['pubs'][x][1])
        for v in to:                                        # up to 3 apart: the end of a variable and the beginning of the next, with padding between
            if v and max(to[v]) - min(to[v]) > 3: wrong.append('_BSS: %04X is at %s' % (v, ' and '.join('%04X' % w for w in sorted(to[v]))))
        steps = [(0, 0)]
        for v in sorted(to):
            z = max(to[v]) - v
            if v > base['segs'][bss][2]: continue           # a name less a constant
            if z < steps[-1][1] - 1: wrong.append('_BSS: %04X comes %d bytes nearer' % (v, steps[-1][1] - z))
            elif z != steps[-1][1]: steps.append((v, z))    # one byte nearer: the byte that made the place even (-a) is not needed any more
        out[bss] = steps
    return out, wrong


def shifted_in(steps, off):
    """where the byte OFF of the unpadded object is in the padded one"""
    return off + [z for a, z in steps if a <= off][-1]


def shifted(steps, off):
    """where offset OFF of the unpadded object is in the padded one; the beginning of a function is behind its padding"""
    return off + [x[1] for x in steps if x[0] <= off][-1]


def compile_all(names, B, content):
    """{source: object}; CONTENT(source, path) gives the text to compile"""
    full = {n: parts.unit(n) for n in names}
    if paths.TC101:                                         # what gets no padding is compiled where it stands
        use = {}
        for k, n in enumerate(names):
            t = content(n, full[n]); use[n] = full[n]
            if t == open(full[n], encoding='latin1', newline='').read(): continue
            use[n] = os.path.join(HOME, 'src', '%03d' % k, os.path.basename(full[n])); os.makedirs(os.path.dirname(use[n]), exist_ok=True)
            open(use[n], 'w', encoding='latin1', newline='').write(t)
        got = parts.tc101_program.compiled(use); bad = [n for n in names if use[n] not in got]
        if bad: raise SystemExit('do not compile: ' + ' '.join(bad))
        return {n: got[use[n]] for n in names}
    isbcc = lambda n: n.startswith('bcc/') or '/gather/' in n; out = {}
    b = parts._bcc(); plain = b.text; b.WORK = os.path.join(HOME, 'obj'); b.STORE = b.WORK; os.makedirs(b.WORK, exist_ok=True)
    mine = {full[n]: content(n, full[n]) for n in names if isbcc(n)}; b.text = lambda p: mine[p] if p in mine else plain(p)
    got = b.compile_many(list(mine), jobs=3)
    for n in names:
        if isbcc(n):
            if not got.get(full[n]): raise SystemExit('%s does not compile:\n%s' % (n, (b.errors.get(full[n]) or '')[-900:]))
            out[n] = parts.named(got[full[n]], full[n])
    d = os.path.join(HOME, 'src'); os.makedirs(d, exist_ok=True); copy = {}
    for n in names:
        if not isbcc(n):
            t = content(n, full[n]); copy[n] = full[n]
            if t == plain(full[n]): continue                # where it stands, with the headers beside it
            copy[n] = os.path.join(d, os.path.basename(full[n]))
            open(copy[n], 'w', encoding='latin1', newline='').write(t)
    got = parts.compile_ide(list(copy.values()), B)
    for n, p in copy.items():
        if p not in got: raise SystemExit(n + ' does not compile')
        out[n] = got[p]
    return out


def map_parts(path):
    """[(paragraph, offset, length, segment, module)] of the detailed map"""
    out = []
    for l in open(path, encoding='latin1'):
        m = re.match(r'\s*([0-9A-F]{4}):([0-9A-F]{4}) ([0-9A-F]{4}) C=(\S*)\s+S=(\S*)\s+G=(.*?)\s+M=(\S+)', l)
        if m: out.append((int(m[1], 16), int(m[2], 16), int(m[3], 16), m[5], os.path.splitext(m[7])[0] if m[4] != 'STUBSEG' else 'STUB'))
    return out


def verify(B, exe, modules, files, where, places, old, steps):
    """the program against the original: each part's bytes are its object's, and each address in DGROUP that the linker wrote stands for the same
    byte as in BC.EXE. The number of what is wrong"""
    d = open(exe, 'rb').read(); h = struct.unpack_from('<14H', d, 0); hdr = h[4] * 16; end = (h[2] - (h[1] > 0)) * 512 + h[1]; wrong = []; seen = collections.Counter()
    if h[3] > (hdr - h[12]) // 4: wrong.append('the relocation table has %d entries, the header room for %d: it lies over the program' % (h[3], (hdr - h[12]) // 4))
    fbov = end + -end % 16 + 16                             # behind the overlays' own header
    data = []; own_at = {}; dgroup = min(w[0][0] for (m, s), w in where.items() if s == '_DATA')
    def begin(m, s, r):
        para, off, size = where[m, s][0]; para = where.get(('STUB', s), [(para,)])[0][0]
        if r in PARTS or not B.im.segs[r].flags & 2: return hdr + para * 16 + off, off
        return fbov + struct.unpack_from('<I', d, hdr + para * 16 + 4)[0] + off, off
    para, off, size = next(w[0] for (m, s), w in where.items() if s == '_STACK'); data.append((off, off + size, B.stack, B.stack + size, [(0, 0)])); todo = []
    for m, n, l in modules:
        if '/' not in n: continue
        o = fixups(open(files[m + '.OBJ'], 'rb').read())
        for i, (r, x) in places[n].items():
            s = o['segs'][i]
            if r in B.manager or (m, s[0]) not in where: continue
            f, off = begin(m, s[0], r); todo.append((n, o, i, r, x, f))
            if r in PARTS: own_at.setdefault(n, {})[i] = off
            if r in PARTS: data.append((off, off + s[2], x, x + old[n].o['segs'][i][2], steps[n].get(i, [(0, 0)])))
    def back(v):
        """the original's offset of a byte of the new DGROUP; both of them at the border of two parts"""
        out = set()
        for a, b, x, y, st in data:
            if a <= v <= b:
                k = v - a; at = [k - z for q, z in st if q <= k - z]; out.add(x + (at[-1] if at else 0))
                out.update(x + q for (q, z), (_, z0) in zip(st[1:], st) if z0 + q <= k < z + q)
        return out
    at = next(w[0][1] for (m, s), w in where.items() if s == '_BSSEND'); data.append((at, at, B.stack - 2, B.stack - 2, [(0, 0)]))
    absolute = {x for m, n, l in modules if '/' in n for x, (s, k) in fixups(open(files[m + '.OBJ'], 'rb').read())['pubs'].items() if not s}
    for n, o, i, r, x, f in todo:
        if r == 'BSS': continue
        mine = bytes(o['data'][i]); fix = covered(o, i); fix |= {q['off'] - 1 for q in o['fixups'] if q['seg'] == i and q['loc'] == 3 and mine[q['off'] - 1] == 0x9A};     # TLINK makes nop, push cs, call near of a far call
        got = d[f:f + len(mine)]
        bad = [k for k in range(len(mine)) if k not in fix and got[k] != mine[k]]
        if '__OVRTRAP__' not in o['pubs'] and bad: wrong.append('%s, %s: %d bytes are not the object\'s, the first at %04X' % (n, o['segs'][i][0], len(bad), bad[0]))
        st = steps[n].get(i, [(0, 0)])
        for q in o['fixups']:
            if q['seg'] != i or q['loc'] not in (1, 3, 5) or q['rel'] is False: continue
            g = q['frame'][0] == 1 and o['groups'][q['frame'][1]][0] == 'DGROUP' or q['target'][0] == 0 and o['segs'][q['target'][1]][0] in ('_DATA', '_BSS')
            if q['loc'] == 3: g = struct.unpack_from('<H', d, f + q['off'] + 2)[0] == dgroup and not (isinstance(r, int) and B.im.segs[r].flags & 2)
            if not g: continue
            k = q['off'] - [z for a, z in st if a + z <= q['off']][-1]; was = struct.unpack_from('<H', B.bytes(r, x + k, x + k + 2))[0]; v = struct.unpack_from('<H', d, f + q['off'])[0]; seen['addresses'] += 1
            if q['target'][0] == 2:                         # the name plus or less a constant: the constant stays the same
                if o['ext'][q['target'][1]] in absolute:
                    if v != was: wrong.append('%s at %s:%04X: %04X, in the original %04X, for %s, which has no segment' % (n[-50:], r, x + k, v, was, o['ext'][q['target'][1]]))
                    continue
                c = struct.unpack_from('<H', mine, q['off'])[0] + (q.get('disp') or 0)
                if (was - c) & 0xFFFF in back((v - c) & 0xFFFF): continue
            elif q['target'][0] == 0:                       # a place in front of the object's own data: a name less a constant
                y = o['segs'][q['target'][1]][0]; c = struct.unpack_from('<H', mine, q['off'])[0] + (q.get('disp') or 0)
                own = [(z, places[n][j][1]) for j, z in own_at.get(n, {}).items() if o['segs'][j][0] == y]
                pads = {z for a, z in steps[n].get(q['target'][1], [(0, 0)])}
                if own and was < own[0][1] and (v - own[0][0] - c) & 0xFFFF == 0 and (c - was + own[0][1]) & 0xFFFF in pads: continue
            if was not in back(v): wrong.append('%s at %s:%04X: %04X, in the original %04X; it means %s' % (n[-50:], r, x + k, v, was, ' '.join('%04X' % z for z in sorted(back(v))) or 'nothing'))
        seen['bytes'] += len(mine)
    print('checked: %d bytes of the objects in the program, %d addresses in DGROUP against BC.EXE; %d differ' % (seen['bytes'], seen['addresses'], len(wrong)))
    for w in wrong[:80]: print('  ' + w)
    return len(wrong)


def main(a):
    seed = next((int(x) for x in a if x.isdigit()), 1); plain = '--plain' in a; rnd = random.Random(seed)
    only, _, span = (a[a.index('--only') + 1] if '--only' in a else 'code,data,bss,source').partition(':'); kinds = set(only.split(','))
    low, high = (int(x) for x in span.split('-')) if span else (0, 9999)
    share, most = 0.2, 3                                   # DGROUP has 1.9 KB left
    B = Original(open(os.path.join(BASE, 'tree.txt')).read().strip()); table = json.load(open(os.path.join(BASE, 'names.json')))
    for d in ('src', 'work', 'out'): shutil.rmtree(os.path.join(HOME, d), ignore_errors=True); os.makedirs(os.path.join(HOME, d))
    sources = [n for _, n, _ in table['modules'] if '/' in n]
    old = {n: Part(n, r) for n, r in compile_all(sources, B, lambda n, p: open(p, encoding='latin1', newline='').read()).items()}
    texts, plain_text, count = {}, {}, {}; inside = {n for k, (m, n, l) in enumerate(table['modules']) if low <= k <= high}
    def padded(n, p):
        t = open(p, encoding='latin1', newline='').read()
        count[n] = 0; plain_text[n] = t
        if not plain and p.endswith('.C') and 'compiler: TC201' not in t[:6000]:
            u, count[n] = pad_source(t, rnd, share, TOGETHER.get(os.path.basename(n)))      # made always: the others stay the same
            if 'source' in kinds and n in inside: t = u
        texts[n] = t; return t
    new = compile_all(sources, B, padded); steps = {}; bad = 0
    for n in sources:
        steps[n], wrong = moved(old[n].o, fixups(new[n]), n in texts and texts[n] != plain_text[n])
        for w in wrong: print('%s: %s' % (n[-60:], w)); bad += 1
    print('%d sources, %d pieces of padding in them; %d objects with something else than padding' % (len(sources), sum(len(x) - 1 for v in steps.values() for x in v.values()), bad))
    # the link
    seg_at = {n: {} for n in sources}
    for _, n, l in table['modules']:
        for r, x, y in l if '/' in n else ():
            for i, s in enumerate(old[n].o['segs']):
                if s and s[2] == y - x and i not in seg_at[n] and ((r in PARTS) == (s[0] in ('_DATA', '_BSS'))) and (r not in PARTS or s[0] == {'DATA': '_DATA', 'BSS': '_BSS'}[r]): seg_at[n][i] = (r, x); break
            else: raise SystemExit('%s: no segment for %s' % (n, (r, x, y)))
    alias = {x: y for x, y in table['alias'].items() if x != 'BSS_START'}
    work = os.path.join(HOME, 'work'); tlinkrun.WORK, tlinkrun.OUT = work, os.path.join(HOME, 'out')
    region = {r[0]: r[1] for r in parts.rows(paths.table('link.tsv'))}
    def objects(raw):
        files, order, over = {}, ['ORDER'], set()
        def put(n, d): files[n + '.OBJ'] = q = os.path.join(work, n + '.OBJ'); open(q, 'wb').write(d)
        put('ORDER', tlinkrun.order_objects(B, [tuple(x) for x in table['late']], ['BSS_START']))
        for k, (m, n, l) in enumerate(table['modules']):
            code = [r for r, _, _ in l if r not in PARTS]
            on = any(isinstance(r, int) and B.im.segs[r].flags & 2 for r in code)
            if '/' not in n:
                if any(r in PARTS and y - x <= 2 for r, x, y in l): continue             # a byte or two between modules
                shutil.copy(os.path.join(BASE, 'work', m + '.OBJ'), os.path.join(work, m + '.OBJ')); files[m + '.OBJ'] = os.path.join(work, m + '.OBJ')
            else:
                p = Part(os.path.basename(n), raw[n]); p.at = {i: (r, 0) for i, (r, x) in seg_at[n].items()}; p.home = code[0] if code else region_of(n)
                p.side, p.drop = sides(p, seg_at[n], region.get(n, ''))
                private = [(x, i, shifted(steps[n].get(i, [(0, 0)]), off)) for x, i, off in table['private'].get(n, ())]
                d, _ = parts.ready(p, lambda r: filler.segment_of(B, r)[:2], {}, alias, private, lambda x: None)
                put(m, record(0x80, text(m)) + d[3 + struct.unpack_from('<H', d, 1)[0]:])         # the map names a module after the name inside of the object
                here = next((w for w in (*PLACED, *IN_FRONT) if w in n), None)
                if not plain and not here:
                    s = [(*filler.segment_of(B, r)[:2], b'\x90' * rnd2.randint(1, 40)) for r in dict.fromkeys(code) if r not in B.manager and filler.segment_of(B, r)[1] != filler.DATA_OVERLAY]
                    s += [('_DATA', 'DATA', b'\xA5' * rnd2.randint(1, most))] * any(r == 'DATA' for r, _, _ in l) + [('_BSS', 'BSS', rnd2.randint(1, most))] * any(r == 'BSS' for r, _, _ in l)
                    s = [x for x in s if {'_DATA': 'data', '_BSS': 'bss'}.get(x[0], 'code') in kinds] if low <= k <= high else []
                    if s:
                        q = 'P%03d' % k; put(q, pad_object(q, s)); order.append(q)
                        if on: over.add(q)
            order.append(m)
            if on: over.add(m)
        if len(order) % 256 == 0: put('PZZZ', Obj('PZZZ').write()); order.append('PZZZ')
        return files, order, over
    def region_of(n):
        s = region.get(n, '').split('=')[-1].split(',')[0]
        return 0 if s[:2] in ('DS', '', '-') else B.im.index(s.split(':')[0])
    def sides(p, at, spec):
        drop = {i for a in spec.split(',') if a.endswith('=-') for i, s in enumerate(p.o['segs']) if s and s[0] == a[:-2]}
        return {i for i, s in enumerate(p.o['segs']) if s and i not in at and (not s[2] or i in drop) and s[1].upper().endswith('CODE')}, drop
    code_lines = {n for n, t in texts.items() if CODE.search(t)}; number = {}
    static = {}                                             # the functions of the lines with @code: {name: (source, segment, offset in the unpadded object)}
    for n in code_lines:
        for m in CODE.finditer(texts[n]):
            x, v = m[4], int(m[2], 16)
            for z in sources:
                if not z.endswith('.C') or not re.search(r'(?m)^\w[^;=\n(]*\b%s\s*\(' % x, plain_text[z]): continue
                for i, (r, a) in seg_at[z].items():
                    if r not in PARTS and a <= v < a + old[z].o['segs'][i][2] and re.match(rb'\x45?\x55\x8B\xEC', bytes(old[z].o['data'][i][v - a:v - a + 4])): static[x] = z, i, v - a
            if x not in static: raise SystemExit('%s: no function %s at %04X' % (n, x, v))
    near = {x: v[:2] for x, v in static.items()}
    for step in (1, 2):
        rnd2 = random.Random(seed + 1)
        if number:
            near_at = {x: shifted(steps[n].get(i, [(0, 0)]), off) for x, (n, i, off) in static.items()}
            def corrected(n, p):
                return CODE.sub(lambda m: '%s0%04Xh%s' % (m[1], number[near[m[4]]] + near_at[m[4]], m[3]), texts[n])
            new.update(compile_all(sorted(code_lines), B, corrected))
        files, order, over = objects(new); tlinkrun.link(files, order, over)
        where = {}; exe = os.path.join(tlinkrun.OUT, tlinkrun.PROGRAM)
        if not os.path.exists(exe): raise SystemExit('no program')
        for para, off, size, s, m in map_parts(os.path.join(tlinkrun.OUT, tlinkrun.MAP.split('\\')[-1])): where.setdefault((m, s), []).append((para, off, size))
        was, number = number, {}
        for m, n, l in table['modules']:
            if '/' not in n: continue
            o = fixups(open(files[m + '.OBJ'], 'rb').read())
            for i in seg_at[n]:
                if (m, o['segs'][i][0]) in where: number[n, i] = where[m, o['segs'][i][0]][0][1]
        if step == 2 and any(number[x] != was.get(x) for x in number): raise SystemExit('the second link has other addresses')
    if not number: raise SystemExit('nothing read from the map')
    json.dump({'order': order, 'modules': table['modules']}, open(os.path.join(HOME, 'order.json'), 'w'))
    bad += verify(B, exe, table['modules'], files, where, seg_at, old, steps)
    log = open(os.path.join(tlinkrun.OUT, 'TLINK.LOG'), encoding='latin1').read()
    if re.search(r'(?i)error|fatal|warning', log): print(log[-2000:]); bad += 1
    d = open(exe, 'rb').read(); h = struct.unpack_from('<14H', d, 0)
    print('%s: %d bytes, the original %d; seed %d; %d bytes left in DGROUP' % (exe, len(d), len(B.d), seed, 0x10000 - h[8] - next(w[0][1] for (m, s), w in where.items() if s == '_STACK')))
    return int(bad != 0)


if __name__ == '__main__': sys.exit(main(sys.argv[1:]))
