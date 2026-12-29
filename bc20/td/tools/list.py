"""List a segment of TD.EXE, or one function of it, with names from symbols.tsv.

    ../../.venv/bin/python tools/list.py SEGMENT [OFFSET ...] [--tprof] [--funcs]

SEGMENT is segNNN, ovrNNN or NNN; OFFSET (hexadecimal) picks functions. --funcs only lists the functions.
--tprof reads TPROF.EXE. Far calls through overlay stubs are shown as the function they reach."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image

if __name__ == '__main__':
    a = [x for x in sys.argv[1:] if not x.startswith('--')]
    if not a:
        sys.exit(__doc__)
    im = image.Image(image.TPROF if '--tprof' in sys.argv else image.TD)
    if '--tprof' not in sys.argv:
        im.symbols()
    s = im.segs[im.index(a[0])]
    want = {int(x, 16) for x in a[1:]}
    print('; %s para %04X %04X-%04X file %X, %d bytes' % (im.name(s.index), s.para, s.start, s.end, s.base, len(s.code)))
    stub = {b: e for e, b in s.stubs.items()}
    for off, size, near in im.functions(s):
        if want and off not in want:
            continue
        print('\n; ---- %s  %04X, %d bytes, %s%s' % (im.label(s.index, off), off, size, 'near' if near else 'far',
                                                     ', stub +%X' % stub[off] if off in stub else ''))
        if '--funcs' not in sys.argv:
            for p, t, note in im.listing(s, off, size):
                print('%04X  %s%s' % (p, t, '\t; ' + note if note else ''))
