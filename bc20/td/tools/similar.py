"""Compare code by the shape of its instructions: mnemonics and operand kinds, the registers, and offsets from BP.
Immediate values, addresses, field offsets and jump lengths are left out, so the same source linked elsewhere is
equal and a changed structure still is close.

    ../../.venv/bin/python tools/similar.py SEGMENT [OFFSET] [--in TPROF|TDINST|TFINST|TD10|...]

lists, for each function of the segment (or the one at OFFSET), the function of the other program that is most like
it: 100 means equal shapes. Any .EXE in toolchains/BC20/IDE can be named, if it has an FBOV block.

ratio(a, b)        2 * matching / total instructions of two shape lists, 0 to 100
pairs(im, other)   {segment index: (index in the other, similarity)} for whole segments"""
import collections, difflib, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image
from iced_x86 import Decoder, OpKind, Register

N = 6


def shape(code):
    o = []
    for i in Decoder(16, bytes(code)):
        t = [i.mnemonic]
        for k in range(i.op_count):
            kd = i.op_kind(k)
            if kd == OpKind.REGISTER:
                t.append(i.op_register(k))
            elif kd == OpKind.MEMORY:
                t += [1000 + i.memory_base, i.memory_index, i.memory_displacement if i.memory_base == Register.BP else 1]
            else:
                t.append(2000)
        o.append(tuple(t))
    return o


def segshape(im, s):
    o = []
    for a, n, _ in im.functions(s):
        o += shape(s.code[a - s.start:a - s.start + n])
    return o


def ratio(a, b):
    if not a and not b:
        return 0.0
    return 100 * difflib.SequenceMatcher(None, a, b, autojunk=False).ratio()


def grams(sh):
    return collections.Counter(hash(tuple(sh[i:i + N])) for i in range(max(1, len(sh) - N + 1)))


def best(sh, table, top=3):
    """the most similar entries of {key: (shape, grams)}: [(similarity, key)]"""
    g = grams(sh); c = []
    for k, (o, og) in table.items():
        n = sum((g & og).values())
        if n:
            c.append((2 * n / (sum(g.values()) + sum(og.values())), k))
    c.sort(reverse=True)
    return sorted(((ratio(sh, table[k][0]), k) for _, k in c[:top]), reverse=True)


def pairs(im, other, start=1):
    table = {}
    for s in other.codesegs():
        if s.index > start:
            sh = segshape(other, s); table[s.index] = (sh, grams(sh))
    out = {}
    for s in im.codesegs():
        if s.index > start:
            b = best(segshape(im, s), table)
            if b:
                out[s.index] = (b[0][1], b[0][0])
    return out


if __name__ == '__main__':
    a = sys.argv[1:]
    which = 'TPROF'
    if '--in' in a:
        i = a.index('--in'); which = a[i + 1]; del a[i:i + 2]
    if not a:
        sys.exit(__doc__)
    im = image.Image(); im.symbols()
    other = image.Image(os.path.join(os.path.dirname(image.TD), which + '.EXE'))
    table = {}
    for s in other.codesegs():
        for f, n, _ in other.functions(s):
            sh = shape(s.code[f - s.start:f - s.start + n]); table[s.index, f] = (sh, grams(sh))
    s = im.segs[im.index(a[0])]
    for f, n, _ in im.functions(s):
        if len(a) > 1 and int(a[1], 16) != f:
            continue
        b = best(shape(s.code[f - s.start:f - s.start + n]), table)
        print('%-28s %5d  %s' % (im.label(s.index, f), n, '  '.join('%s_%04X %.0f' % (other.name(k[0]), k[1], r) for r, k in b)))
