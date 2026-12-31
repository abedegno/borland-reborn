"""Build TDW.EXE or TPROFW.EXE of Borland C++ 3.0 from the sources and compare it with Borland's, segment by segment.

    ../../.venv/bin/python tools/link_windows.py [--tprof] [--objects] [-v]

As ../../bc20/tdw/tools/link.py does it for 2.0, with these differences:
- 3.0's own TLINK links the objects.
- The start-up module, the near heap and the two libraries are those that were found for 2.0's TDW.EXE (../../bc20/tdw/tools/library.py): the
  segment 1 of 3.0 has the same, to the byte.
- The icon is in a .RES file (tools/resources.py), as a resource editor saves it.
--tprof makes TPROFW.EXE. --objects links the objects of the last run again. -v tells the first difference of each segment."""
import os, re, shutil, sys

H = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TOP = os.path.join(H, '..', '..')
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path[:0] = [os.path.join(TOP, *d.split('/')) for d in ('bc20/tdw/tools', 'bc20/td/tools', 'bc20/tools', 'bc20/wrsetup/tools', 'scripts', 'exhume/tools')]
import link as old          # bc20/tdw/tools/link.py
import image, library, neimage, padlib, targets, windows
sys.path.append(os.path.join(H, 'tools'))
import resources

BC30 = os.path.join(TOP, 'toolchains', 'BC30')
LAST = ['XCVT', 'REALCVT']                      # in segment 1 they stand before the library: the end of the list
DEF = """NAME            %s
DESCRIPTION     '%s'
EXETYPE         WINDOWS
STUB            'WINSTUB.EXE'
CODE            LOADONCALL MOVEABLE DISCARDABLE
DATA            LOADONCALL MOVEABLE MULTIPLE
SEGMENTS
%s
HEAPSIZE        %d
STACKSIZE       5120
"""


class Program:
    def __init__(self, key, name, title, heap, preload, near_heap):
        self.program = image.PROGRAMS[key]
        self.keyword = self.program.keyword.rstrip(':')
        self.name, self.title, self.heap, self.preload = name, title, heap, preload
        self.near_heap = near_heap              # NEARHEAP stands behind this source in the list: its data say so
        self.build = self.program.path('build', 'program')
        self.obj, self.out = os.path.join(self.build, 'obj'), os.path.join(self.build, 'out')
        self.pictures = self.program.path('src', name + '.PIC')


# The segments that Windows loads at the start. TLINK 5.0 packs only sources of one kind together, so all sources of such a segment are named
TDW = Program('tdwbc30', 'TDW', 'Turbo Debugger for Windows', 24000, ('CLOCK', 'RECTS', 'BEEP', 'BLIT', 'MOUSE', 'DEBUG', 'WINKEYS'), 'DIALOG')
TPROFW = Program('tprofwbc30', 'TPROFW', 'Turbo Profiler for Windows', 20000, ('BEEP', 'RECTS', 'BLIT', 'MOUSE', 'CLOCK', 'DEBUG', 'WINKEYS'), 'IDADAPT')


def data_lines(k):
    """[(offset in DGROUP, NAME)] of the sources' initialised data, in order"""
    p = k.program.path('dgroup.tsv')
    lines = [l.split('\t') for l in open(p) if l[0] != '#'] if os.path.exists(p) else []
    return sorted((int(f[2], 16), f[0].split('/')[-1].split('.')[0]) for f in lines if f[1] == '_DATA')


def sources(k):
    """{NAME: (its place in the link, path)}: the place is (segment, offset) of the first code. A source with a line `tdw bc30 data: DS:...' has no
    code: it comes behind the source whose data lie in front of its own; one with `tdw bc30 behind: NAME' behind that one"""
    out, later = {}, []
    for d in k.program.places():
        for path in image.sources_in(d):
            name = os.path.basename(path).rsplit('.', 1)[0].upper(); head = open(path, encoding='latin1').read(1500)
            at = [tuple(int(x, 16) if i else int(x) for i, x in enumerate(m)) for m in
                  re.findall(r'seg(\d+)_([0-9A-F]{4})', (re.search(r'[/;]\*? ?%s: ([^*\n]*)' % k.keyword, head) or [0, ''])[1])]
            data = re.search(r'/\* %s data: DS:([0-9A-F]{4})' % k.keyword, head); behind = re.search(r'/\* %s behind: (\w+)' % k.keyword, head)
            if behind:
                later.append((name, path, behind[1], 1))
            elif at:
                out[name] = (min(at), path)
            elif data:
                later.append((name, path, None, int(data[1], 16)))
    behinds = {f[0] for f in later if f[2]}; later.sort(key=lambda f: f[2] in behinds)           # one may stand behind such a one
    for name, path, other, at in later:
        if not other:
            other = [n for a, n in data_lines(k) if a < at and n in out][-1]
        out[name] = ((out[other][0] if other in behinds else out[other][0][:2]) + (at,), path)
    return out


def compile_all(k, src):
    import dosbatch
    cfg = k.program.config(); cfg.build = k.obj
    done = dosbatch.compile_many(cfg, [p for _, p in src.values()], batch=12, jobs=3)
    bad = [s for s in done if not done[s][0]]
    if bad:
        sys.exit('\n'.join('%s: %s' % (s, m) for s in bad for m in done[s][1]))


def link(k, objects):
    shutil.rmtree(k.out, ignore_errors=True); o = os.path.join(k.build, 'O'); shutil.rmtree(o, ignore_errors=True); os.makedirs(o)
    order = ['C0WM'] + sorted((n for n in objects if n not in LAST), key=lambda n: objects[n][0]) + [n for n in LAST if n in objects]
    if k.near_heap in order:
        order.insert(order.index(k.near_heap) + 1, 'NEARHEAP')
    for n in order:
        shutil.copy(objects[n][1] if n in objects else os.path.join(library.OUT, n + '.OBJ'), os.path.join(o, n + '.OBJ'))
    old.B = k.build; old.stub()
    open(os.path.join(k.build, 'ICON.RES'), 'wb').write(resources.res(open(k.pictures).read()))
    text = DEF % (k.name, k.title, '\n'.join('                %-15s PRELOAD' % (n + '_TEXT') for n in k.preload), k.heap)
    response = '/Tw/c/m/s ' + ' +\n'.join('O\\' + n for n in order) + '\n%s.EXE\n%s.MAP\nCWINM CM IMPORT\nPROGRAM.DEF\n' % (k.name, k.name)
    for name, t in (('PROGRAM.DEF', text), ('LINK.RSP', response)):
        open(os.path.join(k.build, name), 'w', newline='\r\n').write(t)
    exe, map_ = k.name + '.EXE', k.name + '.MAP'
    files = [(os.path.join(BC30, 'BIN', f), f) for f in ('TLINK.EXE', 'DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')] + \
            [(os.path.join(BC30, 'LIB', 'IMPORT.LIB'), 'IMPORT.LIB'), (o, 'O')] + [(os.path.join(library.OUT, f), f) for f in ('CWINM.LIB', 'CM.LIB')] + \
            [(os.path.join(k.build, f), f) for f in ('PROGRAM.DEF', 'LINK.RSP', 'WINSTUB.EXE')]
    log = run(k, files, ['TLINK @LINK.RSP'], [exe, map_])
    errors = sorted(set(re.findall(r'(?:Error|Fatal|Warning): ([^\r\n]+)', log)))
    if not errors:
        files = [(os.path.join(BC30, 'IDE', f), f) for f in ('RC.EXE', 'RCPP.EXE', 'RCPP.ERR')] + \
                [(os.path.join(k.out, exe), exe), (os.path.join(k.build, 'ICON.RES'), k.name + '.RES')]
        errors = re.findall(r'(RC: [^\r\n]+)', run(k, files, ['RC -k -t %s.RES' % k.name], [exe]))
    return errors


def run(k, files, lines, outputs):
    new = k.out + '.new'; shutil.rmtree(new, ignore_errors=True)
    _, log = padlib.dosrun(new, files, lines, outputs, timeout=300)
    path = os.path.join(new, 'RUN.LOG')
    log = (open(path, encoding='latin1').read() if os.path.exists(path) else '') + log
    if not os.path.exists(os.path.join(new, outputs[0])):
        sys.exit(log[-6000:])
    os.makedirs(k.out, exist_ok=True)
    for f in outputs:
        if os.path.exists(os.path.join(new, f)):
            shutil.move(os.path.join(new, f), os.path.join(k.out, f))
    shutil.rmtree(new)
    return log


def compare(k, verbose):
    want, got = neimage.NeImage(k.program.exe), neimage.NeImage(os.path.join(k.out, k.name + '.EXE')); equal = 0
    for i in range(1, max(len(want.segs), len(got.segs))):
        if i >= len(want.segs) or i >= len(got.segs):
            print('segment %d: only in %s' % (i, 'ours' if i >= len(want.segs) else 'the original')); continue
        a, b = want.segs[i].code, got.segs[i].code
        d = [j for j in range(min(len(a), len(b))) if a[j] != b[j]]
        if not d and len(a) == len(b) and want.fix[i] == got.fix[i]:
            equal += 1
        elif verbose or len(a) != len(b):
            print('segment %d: %d bytes, want %d; %d differ, the first at %s' % (i, len(b), len(a), len(d), '%04X' % d[0] if d else '-'))
    print('%d of %d segments equal' % (equal, len(want.segs) - 1))
    if want.d == got.d:
        import hashlib
        print('%s.EXE: byte-identical to the original (%d bytes, SHA-256 %s)' % (k.name, len(got.d), hashlib.sha256(got.d).hexdigest()))
        return True
    n = sum(x != y for x, y in zip(want.d, got.d))
    print('%s.EXE: %d bytes, the original has %d; %d differ, the first at %05X of the file' %
          (k.name, len(got.d), len(want.d), n, next((i for i, (x, y) in enumerate(zip(want.d, got.d)) if x != y), min(len(want.d), len(got.d)))))
    return False


def main(a):
    if set(a) - {'--tprof', '--objects', '-v'}:
        sys.exit(__doc__)
    k = TPROFW if '--tprof' in a else TDW
    if not os.path.exists(os.path.join(library.OUT, 'NEARHEAP.OBJ')):
        library.make()
    src = sources(k)
    if '--objects' not in a:
        shutil.rmtree(k.obj, ignore_errors=True); compile_all(k, src)
    objects = {n: (at, os.path.join(k.obj, n, n + '.OBJ')) for n, (at, _) in src.items()}
    errors = link(k, objects)
    undefined = sorted({e.split()[2] for e in errors if e.startswith('Undefined symbol')})
    print('%d objects; %d names undefined: %s' % (len(objects), len(undefined), ' '.join(undefined)))
    print('\n'.join(e for e in errors if not e.startswith('Undefined')))
    return 0 if compare(k, '-v' in a) and not errors else 1


if __name__ == '__main__':
    sys.exit(main(arguments))
