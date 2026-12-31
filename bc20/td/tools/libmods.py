"""Find the run-time library modules in TD.EXE.

    ../../.venv/bin/python tools/libmods.py [--tprof|--tdbc30|...]

Every module of the medium-model, maths, emulator and overlay libraries of Turbo C++ 1.00 and 1.01, Turbo C 2.01's
maths, Borland C++ 2.0 and 3.0, and the older library tools/setup.py builds (TDSTRIP's, TDREMOTE's and TDCONVRT's) is looked
for in the code: its bytes must be there wherever no relocation writes. Prints segment, offset, size, module, and the
libraries that have it, then the parts of the library's segments that nothing explains."""
import collections, os, sys
sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'exhume', 'tools'),
                os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')]
import image, libscan

T = image.TOOLCHAINS
LIBS = [('old', os.path.join(image.R, 'build', 'lib', 'lib', 'CM.LIB')), ('old', os.path.join(image.R, 'build', 'lib', 'lib', 'C0M.OBJ')),
        ('tdconvrt', os.path.join(image.R, 'build', 'lib', 'near', 'NEARHEAP.OBJ'))]
for tc in ('TC101', 'TC100', 'BC20', 'BC30', 'TC201'):
    for l in ('CM', 'MATHM', 'EMU', 'FP87', 'OVERLAY', 'GRAPHICS'):
        LIBS.append((tc, os.path.join(T, tc, 'LIB', l + '.LIB')))


def scan(im):
    """{(segment index, offset, size, module): [libraries]}"""
    out = collections.defaultdict(list)
    for tag, path in LIBS:
        if not os.path.exists(path):
            continue
        for name, segs, data, mask, _ in libscan.modules(path):
            for i, (sn, cn, ln) in enumerate(segs, 1):
                if not cn.upper().endswith('CODE') or ln < 8:
                    continue
                for s in im.codesegs():
                    if ln > len(s.code):
                        continue
                    for h in libscan.find(s.code, data[i], mask[i]):
                        k = (s.index, s.start + h, ln, os.path.splitext(name)[0].upper())
                        t = tag + (':' + os.path.basename(path)[:-4] if os.path.basename(path)[:2] not in ('CM', 'C0', 'NE') else '')
                        if t not in out[k]:
                            out[k].append(t)
    return out


if __name__ == '__main__':
    im = image.Image(image.choose(sys.argv[1:]))
    found = scan(im)
    bysegs = collections.defaultdict(list)
    for (i, o, n, m), tags in sorted(found.items()):
        print('%s %04X %5d  %-10s %s' % (im.name(i), o, n, m, ' '.join(tags)))
        bysegs[i].append((o, o + n))
    print()
    for i, spans in bysegs.items():
        s = im.segs[i]; p = s.start
        for a, b in spans + [(s.end, s.end)]:
            if a > p + 1:
                print('%s %04X-%04X  %d bytes not found' % (im.name(i), p, a, a - p))
            p = max(p, b)
