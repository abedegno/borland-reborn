"""How much of BCX.OVY's code the equal sources cover, each byte counted once, and where the two checks count the same bytes.

    ../../.venv/bin/python tools/coverage.py

It reads what the last runs left: matched.txt and the objects in build/obj (ovycheck.py), and compiler.tsv (compilercheck.py). It compiles nothing."""
import ovycheck
from ovyimage import *
from fixups import fixups
import glob, ideasm, idecheck, ideimage, targets


def ide():
    """[(file, segment by BCX.OVY's number, from, to)] of the IDE's equal sources"""
    im = ovycheck.Named(); p = ovycheck.Bcx(os.path.join(BC, 'src')); im.program = p; old = ideimage.load(); out = []
    files = {os.path.basename(f): f for d in idecheck.FOLDERS for f in glob.glob(os.path.join(BC, 'src', d, '*.*'))}
    files.update((os.path.basename(f), os.path.join(BC, f)) for f in idecheck.OUTSIDE)
    for name in open(os.path.join(BCX, 'matched.txt')).read().split():
        path = files[name]
        if name.endswith('.ASM') and '; only data' not in open(path, encoding='latin1').read(4000):
            stem = name[:-4]; o = fixups(open(os.path.join(BCX, 'build', 'obj', stem, stem + '.OBJ'), 'rb').read())
            own = ovycheck.own_places(path)                     # one in far data (LINK.ASM's names) is not code and is not counted
            size = {s[0]: len(o['data'].get(i, b'')) for i, s in enumerate(o['segs']) if s}
            for n, (s, at) in ideasm.notes(path, p.config().includes)[0].items():
                if s != 'DS':
                    if n in own:
                        s, at = own[n]
                    else:
                        at += im.segs[im.index(s)].start - old.segs[old.index(s)].start
                    out.append((name, im.index(s), at, at + size.get(n, 0)))
        else:
            for t in targets.segments(path):
                s = targets.part(im, path)[0] if '_' in t else im.segs[im.index(t)]
                out.append((name, s.index, s.start, s.start + len(s.code)))
    return out


def main():
    o = load_ovy(); mine = ide()
    theirs = [(r[0], int(r[1][3:]), int(r[2], 16), int(r[2], 16) + int(r[3])) for r in rows(os.path.join(BCX, 'compiler.tsv')) if r[4] == 'equal']
    def cells(places):
        return {(s, k) for _, s, a, b in places for k in range(a, b)}
    A, B = cells(mine), cells(theirs)
    print('the IDE\'s sources %d bytes, the compiler\'s and the heap\'s %d' % (len(A), len(B)))
    print('in both: %d bytes' % len(A & B))
    for n, s, a, b in mine:
        for m, t, c, d in theirs:
            if s == t and a < d and c < b:
                print('    %s and %s, %s:%04X-%04X' % (n, m, o.name(s), max(a, c), min(b, d) - 1))
    for what, x in (('the IDE\'s', mine), ('the compiler\'s', theirs)):
        twice = sum(b - a for _, _, a, b in x) - len(cells(x))
        if twice:
            print('%d bytes are counted twice in %s' % (twice, what))
    code = [s for s in o.segs if s.flags & 1 and s.code]
    whole = {(s.index, k) for s in code for k in range(s.start, s.start + len(s.code))}
    print('covered: %d of %d bytes of code (%d of the covered bytes are not in a segment that TLINK\'s table calls code)' % (len((A | B) & whole), len(whole), len((A | B) - whole)))


if __name__ == '__main__':
    main()
