"""Link TDW.EXE from ../td/src and src, and compare it with Borland's, segment by segment.

    ../../.venv/bin/python tools/link.py [--objects] [--extra DIR ...] [--control] [-v]

1. tools/library.py makes the start-up module, the near heap and the two libraries (once; remove build/lib to have them made again).
2. Every source with a line `tdw:` is compiled. --objects takes the objects of the last run; --extra adds a directory of others, for a
   trial with sources that are not in the tree yet.
3. TLINK 4.0 of Borland C++ 2.0 links them, in the order in which their code stands in TDW.EXE: that is what the lines `tdw:` say, and it
   is the only order that gives Borland's segments. TLINK packs the segments of the sources into segments of up to 8,192 bytes itself (/P).
4. The stub in front is the one of WRSETUP.EXE and WREMOTE.EXE (../wrsetup/tools/windows.py). Microsoft's RC.EXE puts the icon in, in the two
   steps that these programs need as well.
5. What is undefined is listed, then the segments that differ, and whether the whole file is equal. Exit status 0 only when it is.

--control makes a mistake on purpose: two sources change places in the link. Then the file must differ, and exit status 0 means that it does."""
import os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TD = os.path.join(R, '..', 'td')
sys.path[:0] = [os.path.join(R, 'tools'), os.path.join(TD, 'tools'), os.path.join(R, '..', 'tools'), os.path.join(R, '..', 'wrsetup', 'tools'),
                os.path.join(R, '..', '..', 'exhume', 'tools')]
import image, neimage, padlib, windows
import icon, library

B = os.path.join(R, 'build', 'program')
OBJ, OUT = os.path.join(B, 'obj'), os.path.join(B, 'out')

# in segment 1 the start-up code comes first, then NEARHEAP, then these two, then the library's modules. So these two are the end of the list
FIRST = ['C0WM']
LAST = ['XCVT', 'REALCVT']
# NEARHEAP's data say that it stood behind DIALOG in the list
NEARHEAP_DATA = 0x5744

# ERRTEXT and MSGTEXT have no code, but an empty word aligned segment for it: that is the byte between STRINGS, which ends at seg034:0A03, and
# ADAPTER, which is byte aligned and begins at 0A04
FAR_TEXTS = (34, 0xA03)

# PRELOAD is proved for the segments 2, 16, 23, 25 and 37. One source of a segment is enough for it, and which one Borland named is a guess
DEF = """NAME            TDW
DESCRIPTION     'Turbo Debugger for Windows'
EXETYPE         WINDOWS
STUB            'WINSTUB.EXE'
CODE            LOADONCALL MOVEABLE DISCARDABLE
DATA            LOADONCALL MOVEABLE MULTIPLE
SEGMENTS
                WINMAIN_TEXT    PRELOAD
                DOSSHELL_TEXT   PRELOAD
                SCREENS_TEXT    PRELOAD
                MOUSE_TEXT      PRELOAD
                DEBUG_TEXT      PRELOAD
HEAPSIZE        20000
STACKSIZE       2000
"""


def places(path):
    """[(segment, offset)] of a source's line `tdw:`"""
    m = re.search(r'[/;]\*? ?tdw: ([^*\n]*)', open(path, encoding='latin1').read(600))
    return [(int(a), int(b, 16)) for a, b in re.findall(r'seg(\d+)_([0-9A-Fa-f]{4})', m[1])] if m else []


def data_of_sources():
    """[(offset in DGROUP, NAME)] of the sources' initialised data, in order"""
    lines = [l.split('\t') for l in open(os.path.join(R, 'dgroup.tsv')) if l[0] != '#']
    return sorted((int(f[2], 16), f[0]) for f in lines if f[1] == '_DATA')


def data_place(path):
    """where the initialised data of a source lie when these say its place in the link, and not its code: a source without code (`tdw data: DS:34DE`),
    and one whose code goes to another source's segment (-zC). Otherwise None"""
    head = open(path, encoding='latin1').read(600)
    m = re.search(r'/\* tdw data: DS:([0-9A-F]{4}) \*/', head)
    if m:
        return int(m[1], 16)
    if re.search(r'/\* tdw opts:[^\n]* -zC', head):
        name = os.path.basename(path).rsplit('.', 1)[0]
        return next((at for at, n in data_of_sources() if n == name), None)


def sources():
    """{name: (its place in the link, path)}. A place is (segment, offset) of the first code, or that of another source and the offset of the
    data: then it comes behind that source, and before the next one"""
    out, data = {}, {}
    for top in (os.path.join(TD, 'src'), os.path.join(R, 'src')):
        for d, _, files in os.walk(top):
            for f in files:
                if f.upper().endswith(('.C', '.ASM')):
                    name, path = f.rsplit('.', 1)[0], os.path.join(d, f)
                    p, at = places(path), data_place(path)
                    far = re.search(r'/\* tdw data: seg\d+(?:_([0-9A-F]{4}))? \*/', open(path, encoding='latin1').read(600))
                    if at is not None:
                        data[name] = (at, path)
                    elif p:
                        out[name] = (min(p), path)
                    elif far:
                        out[name] = (FAR_TEXTS + (int(far[1] or '0', 16),), path)
    for n, (at, path) in data.items():
        out[n] = (behind(at, out), path)
    return out


def behind(at, out):
    """the place in the link behind the source whose data come before the offset AT"""
    before = [out[n][0] for a, n in data_of_sources() if a < at and n in out and len(out[n][0]) == 2][-1]
    return before[0], before[1], at


def compile_all(src):
    from build import build
    import dosbatch
    cfg = image.PROGRAMS['tdw'].config(); cfg.build = OBJ
    done = dosbatch.compile_many(cfg, [p for _, p in src.values()], batch=12, jobs=2)
    bad = [s for s in done if not done[s][0]]
    if bad:
        sys.exit('\n'.join('%s: %s' % (s, m) for s in bad for m in done[s][1]))


def stub():
    """WINSTUB.EXE, made as for WRSETUP"""
    d = os.path.join(B, 'stub'); shutil.rmtree(d, ignore_errors=True)
    files = [(windows.tool(f), f) for f in ('TASM.EXE', 'TLINK.EXE')] + [(os.path.join(R, '..', 'wrsetup', 'src', 'STUB.ASM'), 'STUB.ASM')]
    code, log = padlib.dosrun(d, files, ['TASM /ml STUB', 'TLINK STUB,STUB.EXE'], ['STUB.EXE'])
    if not os.path.exists(os.path.join(d, 'STUB.EXE')):
        sys.exit(log)
    exe = open(os.path.join(d, 'STUB.EXE'), 'rb').read()
    open(os.path.join(B, 'WINSTUB.EXE'), 'wb').write(windows.stub(exe[int.from_bytes(exe[8:10], 'little') * 16:]))


def link(objects):
    """objects: {name: (place, object file)}"""
    shutil.rmtree(OUT, ignore_errors=True); shutil.rmtree(os.path.join(B, 'O'), ignore_errors=True); os.makedirs(os.path.join(B, 'O'))
    objects['NEARHEAP'] = (behind(NEARHEAP_DATA, objects), os.path.join(library.OUT, 'NEARHEAP.OBJ'))
    objects['C0WM'] = ((0, 0), os.path.join(library.OUT, 'C0WM.OBJ'))
    order = [n for n in FIRST if n in objects] + sorted((n for n in objects if n not in FIRST + LAST), key=lambda n: objects[n][0]) + LAST
    for n in order:
        shutil.copy(objects[n][1], os.path.join(B, 'O', n + '.OBJ'))
    stub(); open(os.path.join(B, 'TDW.ICO'), 'wb').write(icon.icon(open(os.path.join(R, 'src', 'TDW.PIC')).read()))
    for name, text in (('TDW.DEF', DEF), ('TDW.RC', open(os.path.join(R, 'src', 'TDW.RC')).read()), ('LINK.RSP', '/Tw/c/m/s ' + ' +\n'.join('O\\' + n for n in order) + '\nTDW.EXE\nTDW.MAP\nCWINM CM IMPORT\nTDW.DEF\n')):
        open(os.path.join(B, name), 'w', newline='\r\n').write(text)
    named = lambda *n: [(os.path.join(B, f), f) for f in n]
    files = [(windows.tool('TLINK.EXE'), 'TLINK.EXE'), (windows.tool('IMPORT.LIB', 'LIB'), 'IMPORT.LIB'), (os.path.join(B, 'O'), 'O')] + \
            [(os.path.join(library.OUT, f), f) for f in ('CWINM.LIB', 'CM.LIB')] + named('TDW.DEF', 'LINK.RSP', 'WINSTUB.EXE')
    log = run(files, ['TLINK @LINK.RSP'], ['TDW.EXE', 'TDW.MAP'])
    errors = sorted(set(re.findall(r'(?:Error|Fatal|Warning): ([^\r\n]+)', log)))
    if not errors:                                          # -k: the segments stay where they are, without an area for fast loading
        files = [(windows.tool('RC.EXE', 'IDE'), 'RC.EXE'), (windows.tool('RCPP.EXE', 'IDE'), 'RCPP.EXE'),
                 (windows.windows_file('RCPP.ERR'), 'RCPP.ERR'), (os.path.join(OUT, 'TDW.EXE'), 'TDW.EXE')] + named('TDW.RC', 'TDW.ICO')
        log = run(files, ['RC -r TDW.RC', 'RC -k -t TDW.RES'], ['TDW.EXE'])
        errors = re.findall(r'(RC: [^\r\n]+)', log)
    return errors


def run(files, lines, outputs):
    """one DOS session in OUT; what it said. The program ends when there is no TDW.EXE"""
    _, log = padlib.dosrun(OUT + '.new', files, lines, outputs, timeout=300)
    path = os.path.join(OUT + '.new', 'RUN.LOG')
    log = (open(path, encoding='latin1').read() if os.path.exists(path) else '') + log
    if not os.path.exists(os.path.join(OUT + '.new', 'TDW.EXE')):
        sys.exit(log)
    os.makedirs(OUT, exist_ok=True)
    for f in outputs:
        shutil.move(os.path.join(OUT + '.new', f), os.path.join(OUT, f))
    shutil.rmtree(OUT + '.new')
    return log


def compare(verbose):
    want, got = neimage.NeImage(), neimage.NeImage(os.path.join(OUT, 'TDW.EXE')); equal = 0
    for i in range(1, max(len(want.segs), len(got.segs))):
        if i >= len(want.segs) or i >= len(got.segs):
            print('segment %d: only in %s' % (i, 'ours' if i >= len(want.segs) else 'the original')); continue
        a, b = want.segs[i].code, got.segs[i].code
        d = [k for k in range(min(len(a), len(b))) if a[k] != b[k]]
        if not d and len(a) == len(b) and want.fix[i] == got.fix[i]:
            equal += 1
        elif verbose or len(a) != len(b):
            print('segment %d: %d bytes, want %d; %d differ, the first at %s' % (i, len(b), len(a), len(d), '%04X' % d[0] if d else '-'))
    print('%d of %d segments equal' % (equal, len(want.segs) - 1))
    same = want.d == got.d
    print('TDW.EXE: byte-identical to the original' if same else 'TDW.EXE: %d bytes, the original has %d; the two are not equal' % (len(got.d), len(want.d)))
    return same


def main(a):
    if not os.path.exists(os.path.join(library.OUT, 'NEARHEAP.OBJ')):
        library.make()
    extra = [a[i + 1] for i, x in enumerate(a) if x == '--extra']
    src = sources()
    if '--objects' not in a:
        shutil.rmtree(OBJ, ignore_errors=True); compile_all(src)
    objects = {n: (at, os.path.join(OBJ, n, n + '.OBJ')) for n, (at, _) in src.items()}
    for d in extra:                                         # NAME.OBJ with a first line of its place in PLACES.TXT: name, segment, offset
        for l in open(os.path.join(d, 'PLACES.TXT')):
            n, s, o = l.split(); objects.setdefault(n, ((int(s), int(o, 16)), os.path.join(d, n + '.OBJ')))
    control = '--control' in a
    if control:
        x, y = objects['CLOCK'], objects['CELLMEM']; objects['CLOCK'], objects['CELLMEM'] = (y[0], x[1]), (x[0], y[1])
    errors = link(objects)
    undefined = sorted({e.split()[2] for e in errors if e.startswith('Undefined symbol')})
    print('%d objects; %d names undefined: %s' % (len(objects), len(undefined), ' '.join(undefined)))
    print('\n'.join(e for e in errors if not e.startswith('Undefined')))
    ok = compare('-v' in a)
    if control:
        print('the mistake was %s' % ('NOT FOUND' if ok else 'found')); return 0 if not ok and not errors else 1
    return 0 if ok and not errors else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
