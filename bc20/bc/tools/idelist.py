"""Listing of a segment of BC.EXE, with the names of both tables.

    tools/idelist.py [--home MIRROR] SEGMENT [OFFSET ...]       SEGMENT: ovr146, seg048, or its paragraph as 11C6: or 0AC8:"""
from ideimage import *


def main(a):
    im = load(home=take_home(a))
    if not a:
        sys.exit(__doc__)
    s = next(x for x in im.bypara[int(a[0][:-1], 16)] if x.flags & 1) if a[0].endswith(':') else im.segs[im.index(a[0])]
    want = [int(x, 16) for x in a[1:]]
    print('; %s, paragraph %04X, %d bytes, functions with a stub: %s' % (im.name(s.index), s.para, len(s.code), ' '.join('%04X' % b for _, b in sorted(s.stubs.items())) or '-'))
    for f, n, near in im.functions(s):
        if want and f not in want:
            continue
        print('\n%s  %d bytes %s' % (im.label(s.index, f), n, 'near' if near else 'far') + ('' if im.label(s.index, f).endswith('%04X' % f) else '  %s_%04X' % (im.name(s.index), f)))
        for p, t, note in im.listing(s, f, n):
            print(('  %04X  %-46s %s' % (p, t, '; ' + note if note else '')).rstrip())


if __name__ == '__main__':
    with __import__('contextlib').suppress(BrokenPipeError):
        main(sys.argv[1:])
