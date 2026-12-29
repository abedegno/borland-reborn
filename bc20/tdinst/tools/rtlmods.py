"""Find the modules of the run-time library in seg001 of both programs, as ../td/tools/libmods.py does for TD.EXE.

    ../../.venv/bin/python tools/rtlmods.py [--write]        --write makes map/library.tsv here and in ../tfinst"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import plain, image, libmods

for key in plain.KEYS:
    im = plain.Image(image.PROGRAMS[key]); s = im.segs[1]; rows, p, left = [], s.start, 0
    found = sorted((o, -n, m, ' '.join(t)) for (i, o, n, m), t in libmods.scan(im).items() if i == 1)
    for o, n, m, t in found:
        if o < p:
            continue
        if o > p + 1:
            rows.append((p, o - p, '?', '-')); left += o - p
        rows.append((o, -n, m, t)); p = o - n
    if p < s.end - 1:
        rows.append((p, s.end - p, '?', '-')); left += s.end - p
    print('%s: %d bytes, %d modules, %d bytes in no library' % (key, len(s.code), sum(r[2] != '?' for r in rows), left))
    for r in rows:
        if r[2] == '?':
            print('   %04X %5d not found' % r[:2])
    if '--write' in sys.argv:
        with open(im.program.path('map', 'library.tsv'), 'w') as f:
            f.write('# made by tools/rtlmods.py: the modules in seg001; "old" is the library that ../tdremote/tools/build.py makes\n# offset\tsize\tmodule\tequal in\n')
            f.write(''.join('%04X\t%d\t%s\t%s\n' % r for r in rows))
