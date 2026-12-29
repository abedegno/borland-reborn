"""What a source still lacks: write the target table, compile, and show where the code differs, function by function.

    ../../.venv/bin/python tools/compare.py src/FILE.C [-n LINES] [-a]

Unlike exhume's match.py this shows static functions too: the whole segment is compared as a list of instructions, with
the bytes that relocations write taken from the original. -n sets how many lines of each function's difference are shown
(default 40); -a goes on after the first three functions. Ends with exhume's own verdict on the segment."""
import difflib, os, re, subprocess, sys
sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'exhume', 'tools')]
import image, targets
from iced_x86 import Decoder, Formatter, FormatterSyntax, OpKind

F = Formatter(FormatterSyntax.MASM)


def text(code, start=0):
    """[(offset, comparable text)]: jump and call targets hidden"""
    out, p = [], 0
    while p < len(code):
        i = Decoder(16, bytes(code[p:p + 16]), ip=p).decode()
        t = F.format(i)
        if i.op_count and i.op0_kind in (OpKind.NEAR_BRANCH16, OpKind.FAR_BRANCH16):
            t = t.split()[0]
        out.append((p, t)); p += max(i.len, 1)
    return out


def main(a):
    n, every = 40, '-a' in a
    a = [x for x in a if x != '-a']
    if '-n' in a:
        i = a.index('-n'); n = int(a[i + 1]); del a[i:i + 2]
    if not a:
        sys.exit(__doc__)
    if image.choose(a) is not image.PROGRAMS['td']:     # exhume's tables are only for TD.EXE
        import multiseg
        p = image.PROGRAMS['tprof']
        return not multiseg.run(a[0], targets.segments(a[0], p), ('all',) if every else (), im=image.Image(p))
    import config, match
    from build import build
    from omf import module_masked
    cfg = config.load(os.path.join(image.R, 'exhume.toml'))
    im = image.Image()
    bad = targets.write(im, a[0])
    ok, msgs = build(cfg, [os.path.abspath(a[0])])[cfg.stem(a[0])]
    for l in msgs:
        print(l)
    if not ok:
        return 1
    d = open(cfg.obj(cfg.stem(a[0])), 'rb').read()
    _, segs, data, mask, _ = module_masked(d)
    ci = match.code_segment(cfg, segs)[0]
    code, m = bytearray(data[ci]), mask[ci]
    seg, names = targets.names(a[0]); s = im.segs[im.index(seg)]
    want = s.code
    x, y = text(want), []
    # align first with what relocations write left out, then fill those bytes in from the original
    funcs = [(o - s.start, z, names[k] if k < len(names) else '?') for k, (o, z, _) in enumerate(im.functions(s))]
    hide = lambda t: re.sub(r'\b[0-9A-F]+h\b', '#', t)
    y = text(code)
    sm = difflib.SequenceMatcher(None, [hide(t) for _, t in x], [hide(t) for _, t in y], autojunk=False)
    for i, j, k in sm.get_matching_blocks():
        for q in range(k):
            for b in range(16):
                p, r = x[i + q][0] + b, y[j + q][0] + b
                if q + 1 < k and p >= x[i + q + 1][0] or p >= len(want) or r >= len(code):
                    break
                if m[r]:
                    code[r] = want[p]
    y = text(code)
    sm = difflib.SequenceMatcher(None, [t for _, t in x], [t for _, t in y], autojunk=False)
    by = {}
    for g in sm.get_grouped_opcodes(2):
        at = x[min(g[0][1] + 2, g[0][2], len(x) - 1)][0]
        f = next((z for z in reversed(funcs) if z[0] <= at), funcs[0])
        for tag, i1, i2, j1, j2 in g:
            if tag == 'equal':
                by.setdefault(f, []).extend('      ' + t for _, t in x[i1:i2])
            else:
                by.setdefault(f, []).extend(['    - %04X %s' % (s.start + p, t) for p, t in x[i1:i2]] + ['    + %s' % t for _, t in y[j1:j2]])
        by[f].append('    ...')
    for k, (f, lines) in enumerate(sorted(by.items())):
        print('== %s (%04X, %d bytes)' % (f[2], f[0] + s.start, f[1]))
        if every or k < 3:
            print('\n'.join(lines[:n]))

    r = subprocess.run([sys.executable, os.path.join(image.R, '..', '..', 'exhume', 'tools', 'match.py'), a[0], '--no-build', '--config', os.path.join(image.R, 'exhume.toml')], capture_output=True, text=True).stdout.splitlines()
    print(r[-1] if r else '')
    if r and 'WHOLE' in r[-1]:
        print(subprocess.run([sys.executable, os.path.join(image.R, '..', '..', 'exhume', 'tools', 'verify.py'), a[0], '--config', os.path.join(image.R, 'exhume.toml')],
                             capture_output=True, text=True).stdout.rstrip())
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
