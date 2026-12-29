"""A listing of a segment, or of one function, with the names that are known.

    ../../.venv/bin/python tools/listinst.py tdinst|tfinst SEGMENT [OFFSET ...]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import plain, image

if len(sys.argv) < 3:
    sys.exit(__doc__)
im = plain.Image(image.PROGRAMS[sys.argv[1]]); im.symbols(); s = im.segs[im.index(sys.argv[2])]
want = {int(x, 16) for x in sys.argv[3:]}
for a, n, near in im.functions(s):
    if not want or a in want:
        print('\n%s: %d bytes, %s' % (im.label(s.index, a), n, 'near' if near else 'far'))
        for at, t, note in im.listing(s, a, n):
            print('  %04X %-40s %s' % (at, t, '; ' + note if note else ''))
