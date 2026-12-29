"""Compile every source, and require that its whole segment equals Turbo Debugger's, that every address and datum in it
is the right one, and that a name has the same address in all of them.

    ../../.venv/bin/python tools/check.py [-q] [--update] [src/FILE.C ...]

--update writes the addresses found into symbols.tsv and dgroup.tsv. With no file named, matched.txt must list exactly
the sources of src/, and is written by --update. An .ASM source is checked by asmcheck.py, and need not be a whole
segment; a source for several segments (`also target:`) or with data in its code segment (`-zT`) by multiseg.py. -q shows only the totals. Exit status 0 when all agree."""
import contextlib, glob, io, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image, targets

R = image.R
EXHUME = os.path.join(R, '..', '..', 'exhume', 'tools')


def tool(name, *args):
    r = subprocess.run([sys.executable, os.path.join(R, 'tools', name) if name == 'verify.py' else os.path.join(EXHUME, name), *args, '--config', os.path.join(R, 'exhume.toml')], capture_output=True, text=True, cwd=R)
    return r.stdout + r.stderr


def main(a):
    quiet, update = '-q' in a, '--update' in a
    some = [x for x in a if x[0] != '-']
    if set(a) - set(some) - {'-q', '--update'}:
        sys.exit(__doc__)
    if not os.path.exists(os.path.join(R, 'build', 'TD.EXE')):
        subprocess.run([sys.executable, os.path.join(R, 'tools', 'setup.py')], check=True)
    im = image.Image()
    sources = [os.path.relpath(os.path.abspath(f), R) for f in some] or sorted(os.path.relpath(f, R) for f in glob.glob(os.path.join(R, 'src', '*.C')) + glob.glob(os.path.join(R, 'src', '*.ASM')))
    good, size, funcs, bad = [], 0, 0, []
    for f in sources:
        if f.upper().endswith('.ASM'):
            import asmcheck, config
            cfg, said = config.load(os.path.join(R, 'exhume.toml')), io.StringIO()
            with contextlib.redirect_stdout(said):
                ok = not asmcheck.check(os.path.join(R, f), im, cfg, update=update)
            n = asmcheck.code_size(f, im) if ok else 0
            size += n; (good if ok else bad).append(f)
            if not quiet or not ok:
                print('%-18s %-7s %5d bytes  assembler    %s' % (f, targets.names(os.path.join(R, f))[0], n, 'equal and verified' if ok else 'DIFFERS'))
            if not ok:
                print('\n'.join('    ' + l for l in said.getvalue().splitlines() if l.strip()))
            continue
        head = open(os.path.join(R, f), encoding='latin1').read(2000)
        if 'also target:' in head or re.search(r'opts:.* -zT', head):
            import multiseg
            segs, said = multiseg.segments(os.path.join(R, f)), io.StringIO()
            with contextlib.redirect_stdout(said):
                ok = multiseg.run(os.path.join(R, f), segs, quiet=True, im=im, update=update)
            for t in segs:
                s = im.segs[im.index(t)]; n = len(im.functions(s)) if len(segs) > 1 else len(targets.names(os.path.join(R, f))[1])
                if ok:
                    size += len(s.code); funcs += n
                if not quiet or not ok:
                    print('%-18s %-7s %5d bytes %3d functions  %s' % (f, t, len(s.code), n, 'equal and verified' if ok else 'DIFFERS'))
            if not ok:
                print('\n'.join('    ' + l for l in said.getvalue().splitlines() if 'PROBLEM' in l or 'differ' in l.lower() or 'rror' in l or 'WRONG' in l))
            (good if ok else bad).append(f)
            continue
        seg = targets.names(os.path.join(R, f))[0]
        s = targets.part(im, os.path.join(R, f))[0]
        table = open(os.path.join(R, 'targets', seg + '.tsv')).read() if os.path.exists(os.path.join(R, 'targets', seg + '.tsv')) else ''
        if targets.write(im, os.path.join(R, f)):
            bad.append(f); continue
        if table != open(os.path.join(R, 'targets', seg + '.tsv')).read():
            print('%s: targets/%s.tsv was out of date and is written anew' % (f, seg))
        m = tool('match.py', f)
        v = tool('verify.py', f, *(['--update'] if update else []))
        ok = 'WHOLE SEGMENT MATCHES' in m and v.rstrip().endswith('-- fixups and data verified')
        n = len(targets.names(os.path.join(R, f))[1])
        if ok:
            good.append(f); size += len(s.code); funcs += n
        else:
            bad.append(f)
        if not quiet or not ok:
            print('%-18s %-7s %5d bytes %3d functions  %s' % (f, seg, len(s.code), n, 'equal and verified' if ok else 'DIFFERS'))
        if not ok:
            print('\n'.join('    ' + l for l in m.splitlines()[-4:] + [l for l in v.splitlines() if 'PROBLEM' in l or 'rror' in l]))
    path = os.path.join(R, 'matched.txt')
    if not some:
        if update and not bad:
            open(path, 'w').write(''.join(f + '\n' for f in good))
        listed = open(path).read().split() if os.path.exists(path) else []
        if set(listed) != set(sources):
            bad.append('matched.txt'); print('matched.txt does not list the same sources:', ' '.join(sorted(set(listed) ^ set(sources))))
    print('%d of %d sources equal: %d functions in C, %d bytes%s' % (len(good), len(sources), funcs, size, '; DIFFERENT: ' + ' '.join(bad) if bad else ''))
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
