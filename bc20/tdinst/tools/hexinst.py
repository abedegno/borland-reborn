"""Show data of DGROUP: as bytes and characters, with the places that hold far pointers marked.

    ../../.venv/bin/python tools/hexinst.py tdinst|tfinst FROM TO        offsets in DGROUP"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import plain, image

if len(sys.argv) != 4:
    sys.exit(__doc__)
im = plain.Image(image.PROGRAMS[sys.argv[1]]); im.symbols()
rel = {r - im.dgroup.base for r in im.rel}
a, b = int(sys.argv[2], 16), int(sys.argv[3], 16)
at = {int(k[3:], 16): v for k, v in im._names.items() if k[:3] == 'DS:'}
for p in range(a, b, 16):
    row = im.dgroup.code[p:min(p + 16, b)]
    here = ' '.join('%s@%04X' % (at[q], q) for q in range(p, p + 16) if q in at)
    marks = ' '.join('far@%04X' % (q - 2) for q in range(p, p + 16) if q in rel)
    print('%04X %-48s %s  %s %s' % (p, row.hex(' '), ''.join(chr(c) if 32 <= c < 127 else '.' for c in row), here, marks))
