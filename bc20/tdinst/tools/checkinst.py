"""Compile the sources of TDINST.EXE and TFINST.EXE and compare each with its whole segment: code, addresses, data.

    ../../.venv/bin/python tools/checkinst.py [tdinst|tfinst] [-q] [-d FUNCTION|all] [--update] [--control] [FILE.C ...]

The sources are those of map/sources.tsv: own ones in src/, shared ones in ../td/src or ../tprof/src. A shared one that needs an #ifdef which is
not there yet is taken from build/shared/ (build/shared.patch has the differences). Without a program both are checked. -d shows the
difference of a function (its offset), --update writes the names and the places of the data into symbols.tsv and dgroup.tsv,
and matched.txt. --control changes one byte of the program in each segment, or in the data, and requires that the check sees it.
The comparing is done by ../td/tools/multiseg.py, for assembler by asmcheck.py and for files that have only data by datacheck.py there. For
the last map/sources.tsv gives the place in DGROUP instead of the segment."""
import contextlib, io, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import plain, image, asmcheck, multiseg, datacheck
from build import build

TD_SRC = os.path.join(image.R, 'src')
TPROF_SRC = os.path.join(image.R, '..', 'tprof', 'src')


def table():
    """[(file, {program: segment})] of map/sources.tsv"""
    out = []
    for l in open(os.path.join(plain.H, 'map', 'sources.tsv')):
        if l.strip() and l[0] != '#':
            f, a, b = l.split()[:3]
            out.append((f, {k: v for k, v in zip(plain.KEYS, (a, b)) if v != '-'}))
    return out


def place(name):
    """the path of a source: own, changed shared copy, or shared"""
    for d in (os.path.join(plain.H, 'src'), os.path.join(plain.H, 'build', 'shared')):
        if os.path.exists(os.path.join(d, name)):
            return os.path.join(d, name)
    return image.find_source(name, TD_SRC, TPROF_SRC)


# where the assembler sources have their _DATA; the code is at the segment of map/sources.tsv
ASM_DATA = {'tdinst': {'IDADAPT': 0x26EA}, 'tfinst': {'IDADAPT': 0x29A2}}


def compare_data(path, seg, im, update):
    """a file without code, whose data begins at SEG, DS:xxxx"""
    datacheck.where = lambda path, program: ('DS', int(seg[3:], 16))
    known = datacheck.symbols(im.program)
    s = datacheck.Source(path, open(im.program.config().obj(im.program.config().stem(path)), 'rb').read(), im)
    bad, _ = datacheck.check(s, known, {})
    for b in bad:
        print('PROBLEM', b)
    new = [n for n in s.publics() if n not in known]
    if update and not bad and new:
        with open(im.program.path('symbols.tsv'), 'a') as f:
            f.write(''.join('%s\tDS:%04X\t%s\n' % (n, s.publics()[n][1], os.path.basename(path)) for n in new))
    elif new:
        print('PROBLEM not in symbols.tsv:', ' '.join(new))
    return not bad and (update or not new)


def compare(path, seg, im, show=(), update=False):
    said = io.StringIO()
    with contextlib.redirect_stdout(said):
        try:
            if seg.startswith('DS:'):
                ok = compare_data(path, seg, im, update)
            elif path.upper().endswith('.ASM'):
                stem = im.program.config().stem(path); s, dg = im.segs[im.index(seg)], im.dgroup.para
                asmcheck.PLACES[im.program.key] = asmcheck.Places(dg, {stem: {
                    stem + '_TEXT': (s.para, s.start), '_DATA': (dg, ASM_DATA[im.program.key][stem])}}, {'DGROUP': dg}, {}, {})
                ok = not asmcheck.check(path, im, im.program.config(), update=update)
            else:
                ok = multiseg.run(path, [seg], show, nobuild=True, im=im, update=update)
        except Exception as e:
            print('PROBLEM', repr(e)); ok = False
    return bool(ok), said.getvalue().splitlines()


def main(a):
    keys = [k for k in plain.KEYS if k in a] or list(plain.KEYS); a = [x for x in a if x not in plain.KEYS]
    show = ()
    if '-d' in a:
        i = a.index('-d'); show = a[i + 1].split(','); del a[i:i + 2]
    quiet, update, control = '-q' in a, '--update' in a, '--control' in a
    some = {os.path.basename(x) for x in a if x[0] != '-'}
    bad = 0
    for key in keys:
        im = plain.Image(image.PROGRAMS[key]); cfg = im.program.config()
        rows = [(f, s[key], place(f)) for f, s in table() if key in s and (not some or f in some)]
        rows = [r for r in rows if r[2]]
        done = build(cfg, [r[2] for r in rows]); good, size = [], 0
        for f, seg, path in rows:
            ok, msgs = done[cfg.stem(path)]; lines = ['PROBLEM ' + m for m in msgs]
            if ok:
                if control:                      # a wrong byte in the program must be found
                    n = im.dgroup.index if seg[:3] == 'DS:' else im.index(seg); s = im.segs[n]; keep = s; c = bytearray(s.code); i = int(seg[3:], 16) + 1 if seg[:3] == 'DS:' else len(c) // 2; c[i] ^= 1
                    im.segs[n] = s._replace(code=bytes(c)); file = im.d; at = s.base + i
                    im.d = file[:at] + bytes([file[at] ^ 1]) + file[at + 1:]
                    seen = not compare(path, seg, im)[0]; im.segs[n] = keep; im.d = file
                    if not seen:
                        bad += 1; print('%s %s: the control was NOT found' % (key, f))
                ok, more = compare(path, seg, im, show, update); lines = more
            n = 0 if seg[:3] == 'DS:' else len(im.segs[im.index(seg)].code)
            if ok:
                good.append(f); size += n
            else:
                bad += 1
            if not quiet or not ok:
                print('%s %-13s %s %5d bytes  %s' % (key, f, seg, n, 'equal and verified' if ok else 'DIFFERS: ' + (lines[0] if lines else '')))
            if not ok:
                print('\n'.join('    ' + l for l in lines if show or 'PROBLEM' in l or 'DIFFER' in l or l[:2] == '=='))
        if update and not some and not bad:
            open(im.program.path('matched.txt'), 'w').write(''.join(f + '\n' for f in good))
        print('%s: %d of %d sources equal, %d bytes' % (key, len(good), len(rows), size))
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
