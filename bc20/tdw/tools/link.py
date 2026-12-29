"""Link TDW.EXE from ../td/src and src, and compare it with Borland's, segment by segment.

    ../../.venv/bin/python tools/link.py [--objects] [--extra DIR ...] [-v]

1. tools/library.py makes the start-up module, the near heap and the two libraries (once; remove build/lib to have them made again).
2. Every source with a line `tdw:` is compiled. --objects takes the objects of the last run; --extra adds a directory of others, for a
   trial with sources that are not in the tree yet.
3. TLINK 4.0 of Borland C++ 2.0 links them, in the order in which their code stands in TDW.EXE: that is what the lines `tdw:` say, and it
   is the only order that gives Borland's segments. TLINK packs the segments of the sources into segments of up to 8,192 bytes itself (/P).
4. What is undefined is listed, then the segments that differ.

There is no RC step yet, and no stub: the comparison is that of the segments. Exit status 0 only when all are equal."""
import os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TD = os.path.join(R, '..', 'td')
sys.path[:0] = [os.path.join(R, 'tools'), os.path.join(TD, 'tools'), os.path.join(R, '..', 'tools'), os.path.join(R, '..', 'wrsetup', 'tools'),
                os.path.join(R, '..', '..', 'exhume', 'tools')]
import image, neimage, padlib, windows
import library

B = os.path.join(R, 'build', 'program')
OBJ, OUT = os.path.join(B, 'obj'), os.path.join(B, 'out')

# the head of the list; these are in segment 1, and their places there are not in the order of their names' lines
FIRST = ['C0WM', 'NEARHEAP', 'REALCVT', 'XCVT']

DEF = """NAME            TDW
DESCRIPTION     'Turbo Debugger for Windows'
EXETYPE         WINDOWS
CODE            LOADONCALL MOVEABLE DISCARDABLE
DATA            LOADONCALL MOVEABLE MULTIPLE
HEAPSIZE        20000
STACKSIZE       2000
"""


def places(path):
    """[(segment, offset)] of a source's line `tdw:`"""
    m = re.search(r'[/;]\*? ?tdw: ([^*\n]*)', open(path, encoding='latin1').read(600))
    return [(int(a), int(b, 16)) for a, b in re.findall(r'seg(\d+)_([0-9A-Fa-f]{4})', m[1])] if m else []


def sources():
    """{name: (its first place, path)}"""
    out = {}
    for top in (os.path.join(TD, 'src'), os.path.join(R, 'src')):
        for d, _, files in os.walk(top):
            for f in files:
                if f.upper().endswith(('.C', '.ASM')):
                    p = places(os.path.join(d, f))
                    if p:
                        out[f.rsplit('.', 1)[0]] = (min(p), os.path.join(d, f))
    return out


def compile_all(src):
    from build import build
    import dosbatch
    cfg = image.PROGRAMS['tdw'].config(); cfg.build = OBJ
    done = dosbatch.compile_many(cfg, [p for _, p in src.values()], batch=12, jobs=2)
    bad = [s for s in done if not done[s][0]]
    if bad:
        sys.exit('\n'.join('%s: %s' % (s, m) for s in bad for m in done[s][1]))


def link(objects):
    """objects: {name: (place, object file)}"""
    shutil.rmtree(OUT, ignore_errors=True); shutil.rmtree(os.path.join(B, 'O'), ignore_errors=True); os.makedirs(os.path.join(B, 'O'))
    for n in ('C0WM', 'NEARHEAP'):
        objects[n] = ((0, 0), os.path.join(library.OUT, n + '.OBJ'))
    order = [n for n in FIRST if n in objects] + sorted((n for n in objects if n not in FIRST), key=lambda n: objects[n][0])
    for n in order:
        shutil.copy(objects[n][1], os.path.join(B, 'O', n + '.OBJ'))
    for name, text in (('TDW.DEF', DEF), ('LINK.RSP', '/Tw/c/m/s ' + ' +\n'.join('O\\' + n for n in order) + '\nTDW.EXE\nTDW.MAP\nCWINM CM IMPORT\nTDW.DEF\n')):
        open(os.path.join(B, name), 'w', newline='\r\n').write(text)
    files = [(windows.tool('TLINK.EXE'), 'TLINK.EXE'), (windows.tool('IMPORT.LIB', 'LIB'), 'IMPORT.LIB'), (os.path.join(B, 'O'), 'O')] + \
            [(os.path.join(library.OUT, f), f) for f in ('CWINM.LIB', 'CM.LIB')] + [(os.path.join(B, f), f) for f in ('TDW.DEF', 'LINK.RSP')]
    code, log = padlib.dosrun(OUT, files, ['TLINK @LINK.RSP'], ['TDW.EXE', 'TDW.MAP'], timeout=300)
    path = os.path.join(OUT, 'RUN.LOG')
    log = (open(path, encoding='latin1').read() if os.path.exists(path) else '') + log
    errors = sorted(set(re.findall(r'(?:Error|Fatal|Warning): ([^\r\n]+)', log)))
    if not os.path.exists(os.path.join(OUT, 'TDW.EXE')):
        sys.exit(log)
    return errors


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
    return equal == len(want.segs) - 1 == len(got.segs) - 1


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
    errors = link(objects)
    undefined = sorted({e.split()[2] for e in errors if e.startswith('Undefined symbol')})
    print('%d objects; %d names undefined: %s' % (len(objects), len(undefined), ' '.join(undefined)))
    print('\n'.join(e for e in errors if not e.startswith('Undefined')))
    ok = compare('-v' in a)
    return 0 if ok and not errors else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
