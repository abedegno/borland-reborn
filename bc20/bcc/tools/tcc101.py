"""Build TCC.EXE of Turbo C++ 1.01 from src/ (with TC101 defined) and tc101/, and compare it with
Borland's.

    python3 tools/tcc101.py              build into build/tc101, compare
    python3 tools/tcc101.py --no-compile link the objects of the last build again

The sources can be changed: the result is then another program, in build/tc101/link/out/TCC.EXE. Code can
grow. In the data (tc101/data), pointers to functions are names, but a near pointer to other data can still
be a number, so add new data at the end of DATA3.ASM or BSS.ASM.

1. Compile and assemble the sources of tc101/modules.tsv. Turbo C++ 1.01's own TCC compiles the C;
   a file with a compiler: or compiler101: line that says TC201 is for Turbo C 2.0. An opts101: line
   gives a file's switches; else they are those of its opts: line and -a (word alignment). TASM
   assembles the .ASM files; driver/C0.ASM twice, because 1.01 has its last part in another place.
2. Prepare the objects (tools/omfedit.py): segment names by number, the names of tc101/names.tsv, the
   overlay entries' order (tc101/entries.tsv), and the fixups of the data (tc101/datarecords.tsv) and
   of CGDRIVER in Turbo C's order. No byte of code or data changes here.
3. Turbo C++ 1.01's TLINK 3.01 links them with /oFCODE.
4. Four things in the finished file are not TLINK 3.01's:
   - bit 2 of the segment number in each far call of an overlay. TLINK 3.01 still tests the flag for
     it and then does nothing, so a slightly different TLINK made this file;
   - SS:SP counted from DGROUP. Borland wrote it after the link (CPP.EXE has the same);
   - the order of a few relocations (tc101/relocations.tsv);
   - the date of the link.
5. SHA-256 against toolchains/TC101/BIN/TCC.EXE. Exit status 0 when they are identical."""
import glob, hashlib, os, re, shutil, struct, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
sys.path.insert(0, os.path.join(R, 'tools'))
import interim_rtl
import omfedit
TC = interim_rtl.toolchains(R)
DOSRUN = os.path.join(interim_rtl.EXHUME, 'tools', 'dosrun.mjs')
T = os.path.join(R, 'tc101')
B = os.path.join(R, 'build', 'tc101')
ORIGINAL = os.path.join(TC, 'TC101', 'BIN', 'TCC.EXE')
STACK_SIZE = 0x1800
LINK_DATE = bytes.fromhex('1209c607')           # 18 September 1990: day, month, year
# These files' static functions are also reached by near pointers in the data; -y gives their objects line numbers.
NEAR_CODE = {'OPTIONS': 'driver/OPTIONS.C', 'PREPROC': 'preproc/PREPROC.C'}
DATA_PIECES = {'DATA0': 0, 'DATA1': 0xB42, 'DATA2': 0x10A6, 'DATA3': 0x2C3E}
FILES_PER_RUN = 24
THEADR, MODEND, LINNUM = 0x80, 0x8A, 0x94
LEDATA, FIXUPP, PUBDEF, EXTDEF = 0xA0, 0x9C, 0x90, 0x8C


def table(name):
    """the rows of a tc101 table, without its comments"""
    return [l.rstrip('\n').split('\t') for l in open(os.path.join(T, name)) if l.strip() and l[0] != '#']


# ---- 1. compile and assemble

def header(text, key):
    m = re.search(r'/\*\s*%s:\s*(.*?)\s*\*/' % key, text)
    return m[1] if m else None


def dos_text(path, folder):
    """a copy of a source file with DOS line ends"""
    copy = os.path.join(folder, os.path.basename(path).upper())
    text = open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
    open(copy, 'wb').write(text)
    return copy


def compiler(text):
    k = header(text, 'compiler101') or header(text, 'compiler')
    return 'TC20' if k == 'TC201' else k or 'TC101'


def run_batch(job):
    """one DOS session: compile or assemble some files into FOLDER; returns the log"""
    kind, folder, files = job
    text = folder + '_text'
    os.makedirs(text)
    cmd = ['node', DOSRUN, folder, '-t', '300', '-f', os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')]
    if kind != 'TASM':
        cmd += ['--stage', os.path.join(TC, kind, 'BIN'), '-f', os.path.join(TC, kind, 'INCLUDE') + '=INCLUDE']
    include = glob.glob(os.path.join(R, 'src', 'include', '*.H')) + glob.glob(os.path.join(R, 'src', '**', '*.INC'), recursive=True)
    if kind != 'TASM':          # the files that others include
        parts = {i for _, p, _ in files for i in re.findall(r'(?m)^#include "(\w+\.C)"', open(p, encoding='latin1').read())}
        include += [q for i in parts for q in glob.glob(os.path.join(R, 'src', '*', i))]
    for h in include:
        cmd += ['-f', dos_text(h, text)]
    for stem, path, define in files:
        copy = dos_text(path, text)
        if kind == 'TASM':
            name = stem + '.ASM'
            cmd += ['-f', copy + '=' + name, '-c', 'TASM /ml /dTC101 %s%s >> RUN.LOG' % (define + ' ' if define else '', name)]
        else:
            s = open(path, encoding='latin1').read()
            opts = header(s, 'opts101') or ' '.join(['-a'] + [w for w in header(s, 'opts').split()
                                                              if not w.startswith(('-T', '-z')) and w != '-B'])
            cmd += ['-f', copy, '-c', 'TCC -c -DTC101 %s -IINCLUDE -IC:\\ %s' % (opts, os.path.basename(copy))]
        cmd += ['-o', stem + '.OBJ']
    r = subprocess.run(cmd, capture_output=True, text=True)
    return r.stdout + r.stderr


def build_objects(modules):
    shutil.rmtree(os.path.join(B, 'obj'), ignore_errors=True)
    for old in glob.glob(os.path.join(B, 'run*')): shutil.rmtree(old)
    groups = {}
    for m in modules:
        source, _, define = m[1].partition(' ')
        path = os.path.join(T if source.startswith('data/') else os.path.join(R, 'src'), source)
        kind = 'TASM' if source.endswith('.ASM') else compiler(open(path, encoding='latin1').read())
        groups.setdefault(kind, []).append((m[0], path, define))
    jobs = []
    for kind, files in sorted(groups.items()):
        for i in range(0, len(files), FILES_PER_RUN):
            jobs.append((kind, os.path.join(B, 'run%02d' % len(jobs)), files[i:i + FILES_PER_RUN]))
    with ThreadPoolExecutor(4) as pool: logs = list(pool.map(run_batch, jobs))
    os.makedirs(os.path.join(B, 'obj'))
    for (kind, folder, files), log in zip(jobs, logs):
        for stem, path, _ in files:
            obj = os.path.join(folder, stem + '.OBJ')
            if not os.path.exists(obj): sys.exit('%s: no object (%s)\n%s' % (os.path.relpath(path, R), kind, log[-2000:]))
            shutil.copy(obj, os.path.join(B, 'obj'))


# ---- 2. prepare the objects

def rename_externs(records, same):
    out = []
    for t, b in records:
        if t == EXTDEF:
            j = 0; n = b''
            while j < len(b):
                name = b[j + 1:j + 1 + b[j]].decode('latin1'); j += 1 + b[j]
                q = j + (2 if b[j] & 0x80 else 1)
                name = same.get(name, name).encode('latin1')
                n += bytes([len(name)]) + name + bytes(b[j:q]); j = q
            b = n
        out.append((t, b))
    return out


def order_publics(records, code, entries):
    """the publics of the overlaid segment so that TLINK, which numbers them from the last, gives ENTRIES' order"""
    pubs = omfedit.publics(records)
    mine = [p for p in pubs if p[1] == code]; rest = [p for p in pubs if p[1] != code]
    place = {n: i for i, n in enumerate(entries)}          # a new function comes after the others
    mine.sort(key=lambda p: -place.get(p[0], len(place)))
    records = [x for x in records if x[0] != PUBDEF]
    if rest: records = omfedit.add_publics(records, rest)
    return omfedit.add_publics(records, mine)


def split_fixups(body, start):
    """a FIXUPP record as (offset in the segment, first byte, the rest)"""
    return [(start + ((body[a] & 3) << 8 | body[a + 1]), body[a], bytes(body[a + 2:z]))
            for a, z in (s[:2] for s in omfedit._fixups(body))]


def data_records(records, base, cuts):
    """_DATA's records written again, cut where Turbo C cut them, each one's fixups last to first"""
    segments = omfedit.segments(records)
    ix = next(i for i, x in enumerate(segments, 1) if x[0] == '_DATA')
    data = bytearray(segments[ix - 1][2]); fixups = []; out = []; place = None
    for t, b in records:
        if t == LEDATA:
            start = b[1] | b[2] << 8; data[start:start + len(b) - 3] = b[3:]
            if place is None: place = len(out)
        elif t == FIXUPP: fixups += split_fixups(b, start)
        else: out.append((t, b))
    ends = sorted({0, len(data)} | {c - base for c in cuts if 0 < c - base < len(data)}); new = []; at = 0
    for a, z in zip(ends, ends[1:]):
        for p in range(a, z, 1000):
            q = min(p + 1000, z)
            if q != z:                      # not in the middle of a fixup
                q = min([f[0] for f in fixups if f[0] < q < f[0] + 4], default=q)
            if q <= at: continue
            new.append((LEDATA, bytes([ix, at & 255, at >> 8]) + bytes(data[at:q])))
            f = b''.join(bytes([lo & 0xFC | (o - at) >> 8, (o - at) & 255]) + x
                         for o, lo, x in sorted((f for f in fixups if at <= f[0] < q), reverse=True))
            if f: new.append((FIXUPP, f))
            at = q
    return out[:place] + new + out[place:]


def last_fixup_after(records):
    """CGDRIVER: the original has the fixups of its last function in a second record. What ended the first
    is not known (perhaps a variable defined between the functions), so its one fixup is moved"""
    n = max(i for i, x in enumerate(records) if x[0] == FIXUPP); b = records[n][1]
    spans = [s[:2] for s in omfedit._fixups(b)]
    a, z = spans[0]
    return records[:n] + [(FIXUPP, bytes(b[:a]) + bytes(b[z:]) + bytes(b[a:z]))] + records[n + 1:]


def static_functions(name, source):
    """{function: offset in the code} of an object compiled with -y, by the line numbers"""
    lines = sorted(struct.unpack_from('<HH', b, i) for t, b in omfedit.read(os.path.join(B, 'obj', name + '.OBJ'))
                   if t == LINNUM for i in range(2, len(b) - 3, 4))
    text = open(os.path.join(R, 'src', source), encoding='latin1').read(); offset = {}
    for m in re.finditer(r'(?m)^[A-Za-z][^\n;{}()]*?\b(\w+)\([^;{}]*\)[^;{}]*?\{', text):
        first, last = (text.count('\n', 0, p) + 1 for p in m.span())
        here = [o for n, o in lines if first <= n <= last]
        if here: offset[m[1]] = here[0]
    return offset


def near_code(out):
    """NEARCODE.OBJ: the offsets of the static functions that the data points at, as absolute names"""
    names = {n for f in glob.glob(os.path.join(T, 'data', '*.ASM')) for n in re.findall(r'(\w+):abs', open(f).read())}
    offset = {}
    for name, source in NEAR_CODE.items(): offset.update(static_functions(name, source))
    if names - set(offset): sys.exit('no line number for ' + ' '.join(sorted(names - set(offset))))
    body = b'\0\0\0\0' + b''.join(bytes([len(n)]) + n.encode() + struct.pack('<HB', offset[n], 0) for n in sorted(names))
    if len(body) > 1000: sys.exit('NEARCODE.OBJ: too many names for one record')
    omfedit.write([(THEADR, b'\x08nearcode'), (PUBDEF, body), (MODEND, b'\0')], os.path.join(out, 'NEARCODE.OBJ'))


def prepare(modules):
    out = os.path.join(B, 'link', 'O')
    shutil.rmtree(os.path.join(B, 'link'), ignore_errors=True); os.makedirs(out)
    same = {}; static = {}
    for kind, name, *rest in table('names.tsv'):
        if kind == 'same': same[name] = rest[0]
        else: static.setdefault(rest[0], []).append((name, rest[1]))
    entries = {r[0]: r[1].split() for r in table('entries.tsv')}
    cuts = [int(r[0], 16) for r in table('datarecords.tsv')]
    near_code(out)
    for m in modules:
        name = m[0]; r = omfedit.read(os.path.join(B, 'obj', name + '.OBJ'))
        try:
            if name in DATA_PIECES: r = data_records(r, DATA_PIECES[name], cuts)
            elif len(m) > 2:
                segments = [s.split('=') for s in m[2].split()]
                have = omfedit.segments(r); code = next(i for i, x in enumerate(have, 1) if x[0] == segments[0][0])
                names = dict(segments); names[have[code - 1][1]] = 'FCODE' if m[3] == 'overlay' else 'CODE'
                r = omfedit.rename_lnames(rename_externs(r, same), names)
                if 'word' in m[4:]: r = omfedit.set_alignment(r, code, 2)
                if name in static:
                    offset = static_functions(name, m[1])
                    r = omfedit.add_publics(r, [(public, code, offset[f]) for public, f in static[name]])
                if name in entries: r = order_publics(r, code, entries[name])
                if name == 'CGDRIVER': r = last_fixup_after(r)
        except (ValueError, KeyError, StopIteration) as e: sys.exit('%s: %s' % (m[1], e or 'its code segment is not in the object'))
        omfedit.write(r, os.path.join(out, name + '.OBJ'))


# ---- 3. link

def link(rows):
    folder = os.path.join(B, 'link')
    lines = [r[0] if r[0][0] == '/' else 'O\\' + r[0] + ' +' for r in rows + [['NEARCODE']]]
    i = lines.index('/oFCODE'); lines[i:i + 2] = ['/oFCODE ' + lines[i + 1]]
    lines[-1] = lines[-1][:-2]
    rsp = os.path.join(folder, 'LINK.RSP')
    open(rsp, 'w', newline='\r\n').write('\n'.join(lines) + '\nTCC.EXE\nTCC.MAP\n\n')
    out = os.path.join(folder, 'out')
    r = subprocess.run(['node', DOSRUN, out, '-t', '300', '-f', os.path.join(TC, 'TC101', 'BIN', 'TLINK.EXE'),
                        '-f', os.path.join(folder, 'O') + '=O', '-f', rsp + '=LINK.RSP', '-c', 'TLINK /c /m /s /n @LINK.RSP > LINK.LOG',
                        '-O', 'LINK.LOG', '-O', 'TCC.EXE', '-O', 'TCC.MAP'], capture_output=True, text=True)
    exe = os.path.join(out, 'TCC.EXE'); log = os.path.join(out, 'LINK.LOG')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    messages = [l for l in text.splitlines() if re.match(r'(Error|Fatal|Warning|Undefined)', l)]
    if messages: print('\n'.join(messages[:20]))
    if not os.path.exists(exe): sys.exit('no TCC.EXE\n' + text[-1000:])
    return exe


# ---- 4. the finished file

def finish(exe):
    e = bytearray(open(exe, 'rb').read())
    word = lambda a: struct.unpack_from('<H', e, a)[0]
    image = word(8) * 16
    fbov = e.index(b'FBOV'); _, _, segments, count = struct.unpack_from('<4sIII', e, fbov)
    for k in range(count):                      # the far calls of the overlays
        paragraph, _, flags, _ = struct.unpack_from('<4H', e, segments + 8 * k)
        if flags != 3: continue
        start, size, fixups = struct.unpack_from('<IHH', e, image + paragraph * 16 + 4)
        start += fbov + 16
        for i in range(fixups // 2):
            place = start + word(start + size + 2 * i)
            if e[place - 3] == 0x9A: e[place] |= 4
    dgroup = word(image + 1)                    # C0 starts with mov dx,DGROUP
    struct.pack_into('<HH', e, 14, dgroup, ((word(14) - dgroup) << 4) + STACK_SIZE)
    first, n = word(24), word(6)
    entry = [struct.unpack_from('<HH', e, first + 4 * i) for i in range(n)]
    for paragraph, offsets in table('relocations.tsv'):
        want = [(int(o, 16), int(paragraph, 16)) for o in offsets.split()]
        i = min((entry.index(x) for x in want if x in entry), default=0)
        if sorted(entry[i:i + len(want)]) != sorted(want): print('relocations.tsv: the run at %s:%s is not in this link; left as it is' % (paragraph, offsets.split()[0])); continue
        entry[i:i + len(want)] = want
    for i, x in enumerate(entry): struct.pack_into('<HH', e, first + 4 * i, *x)
    date = e.index(b'tcc.exe', segments + 8 * count) + 12
    e[date:date + 4] = LINK_DATE
    open(exe, 'wb').write(e)
    return e


def main(args):
    if not os.path.exists(ORIGINAL): sys.exit('no toolchains/TC101 (docs/SETUP.md)')
    rows = table('modules.tsv'); modules = [r for r in rows if r[0][0] != '/']
    os.makedirs(B, exist_ok=True)
    if '--no-compile' not in args: build_objects(modules)
    prepare(modules)
    ours = finish(link(rows)); theirs = open(ORIGINAL, 'rb').read()
    a, b = (hashlib.sha256(x).hexdigest() for x in (ours, theirs))
    if a == b: print('TCC.EXE 1.01: %d objects, %d bytes, byte-identical to the original (SHA-256 %s)' % (len(modules), len(ours), a)); return 0
    print('TCC.EXE 1.01 differs: %d bytes, the original has %d; %d bytes differ in the common length' %
          (len(ours), len(theirs), sum(x != y for x, y in zip(ours, theirs)))); return 1


if __name__ == '__main__': sys.exit(main(sys.argv[1:]))
