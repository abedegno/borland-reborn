"""localize.py [--dry] [GLOB...]: make interior address labels local (tasm's src/*.ASM, or the
files given).

An address label (Lnnnnn) that only its own routine jumps to is an interior jump target, which
a programmer writes as a local label. TASM's local labels (@@name) belong to the stretch between
two non-local labels, so making Lnnnnn local joins the stretch before it to the one after it.
This does that where the label is referenced and every reference lies inside the joined stretch
(nothing in another module names it): the label becomes the stretch's next free @@n, and the
local labels of the part after it are renumbered where they would clash with the part before
it. A label nothing names is left alone (it may be a routine reached through a pointer). Repeats
until nothing changes; tools/build.py proves the result."""
import glob, os, re, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
NONLOCAL = re.compile(r'^([A-Za-z_?$][\w?$]*)(:|\s+(?:label|d[bwd])\b)')
LOCALDEF = re.compile(r'^(@@\w+):')
ADDR = re.compile(r'^L[0-9A-F]{5}$')


def scan(L):
    return [k for k, l in enumerate(L) if NONLOCAL.match(l) and not l.startswith('@@')]


def one_pass(files, dry):
    changed = 0
    for f, L in files.items():
        starts = scan(L)
        k_i = 0
        while k_i < len(starts):
            k = starts[k_i]
            name = NONLOCAL.match(L[k]).group(1)
            if not ADDR.match(name) or k_i == 0 or k_i + 1 >= len(starts):
                k_i += 1; continue
            p, q = starts[k_i - 1], starts[k_i + 1]
            word = re.compile(r'(?<![\w@$?])%s(?![\w$?])' % name)
            # every reference inside (p, q) of this file, none elsewhere (public lines aside)
            ok = True; inside = 0
            for g, G in files.items():
                for j, l in enumerate(G):
                    if not word.search(l.split(';')[0]): continue
                    if re.match(r'^\s+(public|extrn)\s', l):
                        if g != f: ok = False
                        continue
                    if g != f or not p < j < q: ok = False
                    elif j != k: inside += 1
                if not ok: break
            # (a label nothing names may be a routine reached through a pointer: left alone)
            ok = ok and inside > 0
            if not ok:
                k_i += 1; continue
            before = {LOCALDEF.match(l).group(1) for l in L[p + 1:k] if LOCALDEF.match(l)}
            after = {LOCALDEF.match(l).group(1) for l in L[k + 1:q] if LOCALDEF.match(l)}
            nums = [int(x[2:]) for x in before | after if re.match(r'@@\d+$', x)]
            nxt = max(nums + [0]) + 1
            ren = {}
            for x in sorted(after & before):
                ren[x] = '@@%d' % nxt; nxt += 1
            new = '@@%d' % nxt
            if dry:
                print(f[-6:], name, '->', new, ren or ''); changed += 1; k_i += 1; continue
            else:
                for j in range(k + 1, q):
                    for a, b in ren.items():
                        L[j] = re.sub(r'(?<![\w@])%s(?!\w)' % re.escape(a), b, L[j])
                for j in range(p + 1, q):
                    L[j] = word.sub(new, L[j]) if j != k else new + L[j][len(name):]
                for j in [j for j, l in enumerate(L) if re.match(r'^\s+public\s+%s\s*$' % name, l)][::-1]:
                    del L[j]
            changed += 1
            starts = scan(L)
            k_i = max(0, k_i - 1)
    return changed


def main():
    dry = '--dry' in sys.argv
    pats = [a for a in sys.argv[1:] if a != '--dry'] or [os.path.join(R, 'src', '*.ASM')]
    files = {f: open(f, encoding='latin1').read().split('\n') for p in pats for f in sorted(glob.glob(p))}
    total = 0
    while True:
        n = one_pass(files, dry)
        total += n
        if dry or not n: break
    if not dry:
        for f, L in files.items():
            open(f, 'w', encoding='latin1').write('\n'.join(L))
    print(total, 'labels made local')


if __name__ == '__main__':
    main()
