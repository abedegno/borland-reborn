"""Where the original has the uninitialized variables of a source, beside where our object has them.

    ../../.venv/bin/python tools/bss.py --tdbc30|--tprofbc30 FILE.C ...

Borland C++ 3.0 gives _BSS out in the reverse of the order in which a source first declares its variables, and an `extern' in a header is a declaration.
Each line is a variable: its address in the original, from the instructions that use it; its offset in our object; its name. They are in the
order of the original, so the first declarations have to be in the reverse of it. Bases that differ mean that the order is wrong."""
import collections, os, re, struct, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path[:0] = [os.path.join(R, '..', '..', 'bc20', 'td', 'tools'), os.path.join(R, '..', '..', 'exhume', 'tools')]
import image, multiseg, targets
from fixups import fixups
from match import module_masked


def main():
    program = image.choose(arguments); im = image.Image(program)
    for f in arguments:
        stem = os.path.basename(f)[:-2].upper()
        path = ([p for p in targets.sources(program) if os.path.basename(p).upper() == stem + '.C'] or [f])[0]
        cfg = program.config()
        ok, messages = multiseg.build(cfg, [os.path.abspath(path)])[cfg.stem(path)]
        if not ok:
            print('\n'.join(messages)); continue
        d = open(cfg.obj(cfg.stem(path)), 'rb').read(); o = fixups(d); _, segs, data, _, _ = module_masked(d)
        codes = [i + 1 for i, s in enumerate(segs) if s[1].endswith('CODE')]
        places = targets.segments(path, program)
        bss = [i + 1 for i, s in enumerate(segs) if s[0] == '_BSS'][0]
        at = collections.defaultdict(collections.Counter)
        for c, t in zip(codes, places):
            s = im.segs[im.index(t)]
            for x in o['fixups']:
                if x['seg'] != c or x['loc'] not in (1, 5) or x['target'][0] != 0 or x['target'][1] != bss: continue
                if x['off'] + 2 > len(s.code): continue
                offset = (struct.unpack_from('<H', data[c], x['off'])[0] + x['disp']) & 0xffff
                at[offset][(struct.unpack_from('<H', bytes(s.code), x['off'])[0])] += 1
        names = {}
        for n, p in o['pubs'].items():
            if p[0] == bss: names[p[1]] = n
        rows = []
        for offset, c in at.items():
            owner = max([k for k in names if k <= offset], default=None)
            rows.append((c.most_common(1)[0][0], offset, (names[owner] + ('+%d' % (offset - owner) if offset > owner else '')) if owner is not None else 'static'))
        print(os.path.basename(path))
        for w, offset, n in sorted(rows): print('  %04X  %04X  base %04X  %s' % (w, offset, (w - offset) & 0xffff, n))
        for k, n in sorted(names.items()):
            if k not in at: print('        %04X             %s' % (k, n))


if __name__ == '__main__':
    main()
