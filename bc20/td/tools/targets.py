"""Write targets/SEGMENT.tsv, exhume's table of a segment's functions, with the names a source gives them.

    ../../.venv/bin/python tools/targets.py src/.../FILE.C ...

The segment is the one in the source's `target:` line. The functions of the source and of the segment must be in the
same order and of the same number. A function is recognised by a line that starts in the first column and ends in ')'
with '{' on the next one, or after the declarations of old-style parameters. A pascal function is NAME in the object file, any other _name.
`/* also at: 0064 0155 */` gives the offsets of functions that the tools do not find, because only a pointer leads to them."""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image

DEF = re.compile(r'^([A-Za-z_][^\n;=#]*?)\b(\w+)\(([^\n;]*(?:\n[ \t]+[^\n;{}]*)*)\)[ \t]*(?:\r?\n[a-z][^\n(){}]*;)*\r?\n\{', re.M)


def names(path):
    text = open(path, encoding='latin1').read()
    out = []
    for m in DEF.finditer(re.sub(r'/\*.*?\*/', lambda c: re.sub(r'[^\n]', ' ', c.group()), text, flags=re.S)):
        n = m.group(2)[:32]
        out.append(n.upper() if re.search(r'\bpascal\b', m.group(1)) else '_' + n)
    return re.search(r'target:\s*(\w+)', text).group(1), out


def write(im, path):
    seg, src = names(path)
    s = im.segs[im.index(seg)]
    f = im.functions(s)
    also = re.search(r'/\* also at: ([0-9A-F ]+) \*/', open(path, encoding='latin1').read())
    if also:                           # places that nothing in the code points to
        at = sorted({x[0] for x in f} | {int(x, 16) for x in also.group(1).split()})
        f = [(a, b - a, 0) for a, b in zip(at, at[1:] + [s.end])]
    if len(f) != len(src):
        print('%s: %d functions, %s has %d:' % (path, len(src), seg, len(f)))
        for k in range(max(len(f), len(src))):
            print('   %-32s %s' % (src[k] if k < len(src) else '', '%04X %d' % f[k][:2] if k < len(f) else ''))
        return 1
    with open(os.path.join(image.R, 'targets', seg + '.tsv'), 'w') as o:
        o.write('# segment %s base 0x%X size 0x%X org 0x%X\n' % (seg, s.base, len(s.code), s.start))
        for n, (off, size, _) in zip(src, f):
            o.write('%s\t%s_%04X\t0x%X\t0x%X\n' % (n, seg, off, off - s.start, size))
    return 0


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    im = image.Image()
    sys.exit(max(write(im, p) for p in sys.argv[1:]))
