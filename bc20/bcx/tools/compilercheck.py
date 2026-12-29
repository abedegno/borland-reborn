"""Find the code of the compiler's sources (../bcc/src, as in BC.EXE: -DIDE, no -O) and of the protected-mode heap and overlay manager (../xloader/pm, ../xloader/src/ovy/bccx; -DBCX) in BCX.OVY.

    ../../.venv/bin/python tools/compilercheck.py [--src DIR] [--pm DIR] [--ovy DIR] [--out DIR] [-q]

A source is `equal` when every byte outside its fixups is the original's at one place, and each name its fixups use has one address there, the
same as in all other sources found. A short source that fits at several places is `unclear` unless the names leave one of them.
Writes compiler.tsv (source, segment by BCX.OVY's own number, offset, bytes, verdict) and compiler-symbols.tsv (the names' addresses).
The tables and variables in the data segment are not compared.
--src names a copy of ../bcc/src to use instead, --pm one of ../xloader/pm/src, --ovy one of ../xloader/src/ovy/bccx (the overlay manager), --out another place for the two tables."""
from ovyimage import *
from fixups import fixups
import glob, importlib.util
from collections import Counter, defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
WORK = os.path.join(BCX, 'build', 'compiler')
SIZE = {0: 1, 1: 2, 2: 2, 3: 4, 4: 1, 5: 2}


# in ../xloader/pm for BCCX.OVY only: the IDE has its own code for these (../bc/src/main/MEMORY.C, IDEMAIN.C)
NOT_HERE = {'MEMINIT.C', 'BANKINIT.C', 'POOLMARK.C'}

MANAGER = 'OVREXMEM.ASM', 'OVRMGR.ASM'     # the overlay manager
PM, OVY = (os.path.join(ROOT, 'bc20', 'xloader', *n) for n in (('pm', 'src'), ('src', 'ovy', 'bccx')))


def heap(B, pm, ovy):
    """{name of the source: object} of seg044: the protected-mode heap, compiled with -DBCX, and the overlay manager"""
    B.SRC, B.INC = pm, os.path.join(pm, 'include'); B.for_ide = B.text
    B.command = lambda path, *more: ('BC20', 'BCC -c -DBCX %s -IC:\\ %%s.C' % B.field(B.text(path), 'opts'))
    files = [f for f in sorted(glob.glob(pm + '/heap/*.C')) if os.path.basename(f) not in NOT_HERE]
    out = {'pm/' + os.path.basename(f): d for f, d in B.compile_many(files, jobs=1).items()}
    work = os.path.join(WORK, 'manager'); os.makedirs(work, exist_ok=True)
    sources = [os.path.join(ROOT, 'bc20', 'bcc', 'src', 'heap', 'HPDOSIO.ASM')] + [os.path.join(ovy, n) for n in MANAGER]
    names = [os.path.basename(p) for p in sources]; objects = [n[:-4] + '.OBJ' for n in names]
    for n in objects:
        if os.path.exists(os.path.join(work, n)):
            os.remove(os.path.join(work, n))
    B.padlib.dosrun(work, [(p, os.path.basename(p)) for p in sources + [os.path.join(ovy, 'OVRDATA.INC')]], ['TASM /dBCX /ml ' + n for n in names],
                    objects, stage=[os.path.join(B.TC, 'BC20', 'BIN', 'TASM.EXE')], timeout=300, retries=1)
    out.update(('pm/' + n, B.padlib.read(os.path.join(work, k))) for n, k in zip(names, objects))
    return out


def builder():
    """bc/tools/build.py, with a store of objects of our own"""
    s = importlib.util.spec_from_file_location('bcbuild', os.path.join(BC, 'tools', 'build.py')); B = importlib.util.module_from_spec(s)
    saved = sys.modules.pop('image', None); s.loader.exec_module(B); sys.modules['image'] = saved
    B.WORK = WORK
    return B


def heap_only(xloader=None):
    """for the trial link: the objects of seg044 alone. XLOADER: a copy of ../xloader to use instead"""
    return heap(builder(), *(os.path.join(xloader, *n) for n in (('pm', 'src'), ('src', 'ovy', 'bccx'))) if xloader else (PM, OVY))


def compiled(src=None, pm=None, ovy=None):
    """{name of the source: object}"""
    B = builder()
    if src:
        B.SRC = os.path.abspath(src); B.INC = os.path.join(B.SRC, 'include')
    plain = B.command

    def command(path, *more):
        cc, line = plain(path, *more)
        return cc, line.replace('-DIDE ', '-DIDE -DBCX ').replace('/dIDE ', '/dIDE /dBCX ')
    B.command = command
    # the heap in seg044 is the protected-mode one below
    files = [f for f in sorted(glob.glob(B.SRC + '/**/*.C', recursive=True) + glob.glob(B.SRC + '/**/*.ASM', recursive=True)) if not os.path.relpath(f, B.SRC).startswith('heap/')]
    out = {os.path.relpath(f, B.SRC): d for f, d in B.compile_many(files, jobs=1).items()}
    out.update(heap(B, os.path.abspath(pm or PM), os.path.abspath(ovy or OVY)))
    return out


def places(o, ci, code, im):
    """[(segment, offset, the calls that TLINK made near)] where the code fits"""
    fix = {f['off']: f for f in o['fixups'] if f['seg'] == ci}
    pattern, k = b'', 0
    while k < len(code):
        f = fix.get(k) or (code[k] == 0x9A and fix.get(k + 1))
        if f and k == f['off']:
            n = SIZE[f['loc']]; pattern += b'.{%d}' % n; k += n
        elif f and f['loc'] == 3:
            pattern += b'(?:\x9a....|\x90\x0e\xe8..)'; k += 5
        else:
            pattern += re.escape(bytes(code[k:k + 1])); k += 1
    r = re.compile(b'(?=' + pattern + b')', re.S)
    return [(s, m.start()) for s in im.segs if s.flags & 1 and s.code for m in r.finditer(bytes(s.code))]


FUNCTIONS = set()                                               # the public names in code of all sources


def names(o, ci, code, s, at, im):
    """({name: address}, problems) for the code at one place"""
    out, wrong, bases = {}, [], {}
    want, ov = bytes(s.code[at:at + len(code)]), bool(s.flags & 2)
    word = lambda b, k: struct.unpack_from('<H', b, k)[0]
    segment = {f['target'][1]: word(want, f['off']) for f in o['fixups'] if f['seg'] == ci and f['loc'] == 2 and f['target'][0] == 2}

    def give(name, address):
        if address is None or out.setdefault(name, address) != address:
            wrong.append('%s: %s and %s' % (name, out.get(name), address))
    for n, (i, off) in o['pubs'].items():
        if i == ci:
            give(n, (s.index, s.start + at + off))
    for f in o['fixups']:
        if f['seg'] != ci:
            continue
        k, (kind, i), loc = f['off'], f['target'], f['loc']
        if loc == 3:
            add = word(code, k) + f['disp']
            if want[k - 1] == 0xE8 or want[k - 1:k + 2] == b'\x90\x0e\xe8':
                to = (s.index, (word(want, k + 2) + s.start + at + k + 4) & 0xFFFF)
            else:
                to = im.resolve(word(want, k + 2), word(want, k), ov)
        elif loc in (1, 5):
            add, v = (word(code, k) + f['disp']) & 0xFFFF, word(want, k)
            if not f['rel']:
                to = (s.index, (v + s.start + at + k + 2) & 0xFFFF)
            elif kind == 2 and i in segment:
                to = im.resolve(segment[i], (v - add) & 0xFFFF, ov); add = 0
            elif kind == 0 and i == ci:
                to = (s.index, v)
            else:
                to = (s.index if kind == 2 and o['ext'][i] in FUNCTIONS else im.dgroup.index, v)     # `offset name' alone
        else:
            continue
        to = to and (to[0], (to[1] - add) & 0xFFFF)
        if kind == 2:
            give(o['ext'][i], to)
        elif kind == 0 and i == ci:
            if to != (s.index, s.start + at):
                wrong.append('%04X leads to %s' % (k, to))
        elif kind == 0:
            if to is None or bases.setdefault(i, to) != to:
                wrong.append('%s has two bases' % o['segs'][i][0])
    return out, wrong


def main(a):
    im, table, state, src = load_ovy(), {}, Counter(), None
    value = lambda o: a[a.index(o) + 1] if o in a else None
    if '--src' in a:
        src = a[a.index('--src') + 1]
    out = a[a.index('--out') + 1] if '--out' in a else BCX
    work = {}
    for name, d in compiled(src, value('--pm'), value('--ovy')).items():
        if not d:
            print(name, 'does not compile'); continue
        o = fixups(d)
        ci = [i for i, s in enumerate(o['segs']) if s and s[1].upper().endswith('CODE') and len(o['data'].get(i, b''))]
        if len(ci) == 1:
            work[name] = (o, ci[0], bytes(o['data'][ci[0]]))
    for o, ci, code in work.values():
        FUNCTIONS.update(n for n, (i, off) in o['pubs'].items() if i == ci)
    fits = {}
    for name, (o, ci, code) in work.items():
        fits[name] = [(s, at, *names(o, ci, code, s, at, im)) for s, at in places(o, ci, code, im)]
    done, order = {}, sorted(work, key=lambda n: (len(fits[n]), -len(work[n][2])))
    for again in range(3):                                      # the names of the clear ones decide on the others
        for name in order:
            if name in done:
                continue
            good = [f for f in fits[name] if not f[3] and all(table.get(k, v) == v for k, v in f[2].items())]
            if len(good) > 1:                                   # one that another place's name speaks for
                known = [f for f in good if any(k in table for k in f[2])]
                good = known if len(known) == 1 else good
            if len(good) == 1 and (len(work[name][2]) >= 12 or any(k in table for k in good[0][2])):
                done[name] = good[0]; table.update(good[0][2])
    at = {}
    for n, v in table.items():
        at.setdefault(v, []).append(n)
    with open(os.path.join(out, 'compiler.tsv'), 'w') as g:
        g.write('# the compiler\'s sources in BCX.OVY (tools/compilercheck.py): source, segment, offset, bytes, verdict\n')
        for name in sorted(work):
            size = len(work[name][2]); f = done.get(name)
            verdict = 'equal' if f else 'unclear' if any(not x[3] for x in fits[name]) and len(fits[name]) > 1 else 'names' if fits[name] else 'differs'
            state[verdict] += 1; state[verdict + ' bytes'] += size
            g.write('%s\t%s\t%s\t%d\t%s\n' % (name, im.name(f[0].index) if f else '-', '%04X' % (f[0].start + f[1]) if f else '-', size, verdict))
            if verdict != 'equal' and '-q' not in a:
                x = fits[name][0][3] or [(k, v, table.get(k)) for k, v in fits[name][0][2].items() if table.get(k, v) != v] if fits[name] else ''
                print('%-20s %6d %-8s %s' % (name, size, verdict, str(x)[:150]))
    with open(os.path.join(out, 'compiler-symbols.tsv'), 'w') as g:
        g.write('# names of the compiler\'s sources in BCX.OVY: name, segment by its number in the file or DS, offset\n')
        for n, (i, off) in sorted(table.items()):
            g.write('%s\t%s:%04X\n' % (n, 'DS' if i == im.dgroup.index else im.name(i), off))
    print('sources:', ', '.join('%s %d (%d bytes)' % (k, state[k], state[k + ' bytes']) for k in ('equal', 'unclear', 'names', 'differs')))
    print('%d names; one address with several: %d' % (len(table), sum(len(x) > 1 for x in at.values())))


if __name__ == '__main__':
    main(sys.argv[1:])
