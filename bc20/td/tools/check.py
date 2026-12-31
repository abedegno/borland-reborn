"""Compile every source, and require that its whole segment equals Turbo Debugger's (or Turbo Profiler's), that every address and datum in it
is the right one, and that a name has the same address in all of them.

    ../../.venv/bin/python tools/check.py [--tprof|--tdw] [-q] [-j N] [--update] [src/FILE.C ...]

--update writes the addresses found into symbols.tsv and dgroup.tsv. With no file named, matched.txt must list exactly
the sources of src/, and is written by --update. An .ASM source is checked by asmcheck.py, and need not be a whole
segment; a source for several segments (`also target:`) or with data in its code segment (`-zT`) by multiseg.py. -q shows only the totals. The files are shared out to N
processes, by default 7; with --update there is only one. Exit status 0 when all agree.

--tprof checks against TPROF.EXE the sources that have a line `tprof:` with its segments there. They are compiled with
PROFILER defined, all C files are checked by multiseg.py, and the tables are those of ../tprof: symbols.tsv, dgroup.tsv,
matched.txt. --tdw does the same for TDW.EXE, with the line `tdw:`, the macro TDW and the tables of ../tdw."""
import contextlib, io, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image, targets

R = image.R
EXHUME = os.path.join(R, '..', '..', 'exhume', 'tools')


def tool(name, *args):
    r = subprocess.run([sys.executable, os.path.join(R, 'tools', name) if name == 'verify.py' else os.path.join(EXHUME, name), *args, '--config', os.path.join(R, 'exhume.toml')], capture_output=True, text=True, cwd=R)
    return r.stdout + r.stderr


TOTAL = re.compile(r'(\d+) of (\d+) sources equal: (\d+) functions in C, (\d+) bytes(?:; DIFFERENT: (.*))?$')


def shared(sources, program, jobs, quiet):
    """check the sources in several processes: (the equal ones, their bytes, functions in C, the others)"""
    # the largest first, and in turn, so that all processes end at about the same time
    order = sorted(sources, key=lambda f: -os.path.getsize(os.path.join(R, f)))
    me = [sys.executable, os.path.abspath(__file__), '-j', '1'] + ['--' + program.key] * (program is not image.PROGRAMS['td']) + ['-q'] * quiet
    one = lambda k: subprocess.run(me + [os.path.join(R, f) for f in order[k::jobs]], capture_output=True, text=True)
    size, funcs, bad, lines = 0, 0, [], []
    with ThreadPoolExecutor(jobs) as pool:
        for k, r in enumerate(pool.map(one, range(jobs))):
            out = r.stdout.splitlines(); m = TOTAL.match(out[-1]) if out else None
            if not m:                       # it did not come to its end
                sys.exit(r.stdout + r.stderr)
            funcs += int(m.group(3)); size += int(m.group(4)); bad += (m.group(5) or '').split(); lines += out[:-1]
    head = [i for i, l in enumerate(lines) if l[:1] != ' ']             # keep the lines about one source together
    for i, j in sorted(zip(head, head[1:] + [len(lines)]), key=lambda x: lines[x[0]]):
        print('\n'.join(lines[i:j]))
    return [f for f in sources if f not in bad], size, funcs, bad


def main(a):
    a = list(a); jobs = 7
    if '-j' in a:
        i = a.index('-j'); jobs = int(a[i + 1]); del a[i:i + 2]
    program = image.choose(a); td = program is image.PROGRAMS['td']
    quiet, update = '-q' in a, '--update' in a
    some = [x for x in a if x[0] != '-']
    if set(a) - set(some) - {'-q', '--update'}:
        sys.exit(__doc__)
    if not os.path.exists(os.path.join(R, 'build', 'TD.EXE')) or not td and not os.path.isdir(os.path.join(R, 'build', 'toolchain')):
        subprocess.run([sys.executable, os.path.join(R, 'tools', 'setup.py')], check=True)
    if 'bc30' in program.key and not os.path.isdir(os.path.join(R, '..', '..', 'bc30', 'td', 'build', 'toolchain')):
        subprocess.run([sys.executable, os.path.join(R, '..', '..', 'bc30', 'td', 'tools', 'setup.py')], check=True)
    elif 'bc30' not in program.key and program.windows and not os.path.isdir(program.path('build', 'toolchain')):
        subprocess.run([sys.executable, program.path('tools', 'setup.py')], check=True)
    im = image.Image(program)
    sources = [os.path.relpath(os.path.abspath(f), R) for f in some] or sorted(os.path.relpath(f, R) for f in targets.sources(program))
    good, size, funcs, bad = [], 0, 0, []
    todo = sources
    if jobs > 1 and not update and len(sources) > jobs:
        todo, (good, size, funcs, bad) = [], shared(sources, program, jobs, quiet)
    for f in todo:
        if not td and not targets.segments(os.path.join(R, f), program):
            bad.append(f); print('%s has no line `%s:`' % (f, program.keyword)); continue
        if f.upper().endswith('.ASM') and not program.windows:         # asmcheck.py knows no segments of TDW.EXE
            import asmcheck
            cfg, said = program.config(), io.StringIO()
            with contextlib.redirect_stdout(said):
                ok = not asmcheck.check(os.path.join(R, f), im, cfg, update=update)
            n = asmcheck.code_size(f, im) if ok else 0
            size += n; (good if ok else bad).append(f)
            if not quiet or not ok:
                print('%-18s %-7s %5d bytes  assembler    %s' % (f, targets.names(os.path.join(R, f), program)[0], n, 'equal and verified' if ok else 'DIFFERS'))
            if not ok:
                print('\n'.join('    ' + l for l in said.getvalue().splitlines() if l.strip()))
            continue
        head = open(os.path.join(R, f), encoding='latin1').read(2000)
        if not td or 'also target:' in head or re.search(r'opts:.* -zT', head):
            import multiseg
            segs, said = multiseg.segments(os.path.join(R, f), program), io.StringIO()
            with contextlib.redirect_stdout(said):
                ok = multiseg.run(os.path.join(R, f), segs, quiet=True, im=im, update=update)
            for t in segs:
                if program.windows:
                    s = targets.place(im, t, multiseg.code_sizes(program, os.path.join(R, f))[segs.index(t)] if ok else 0)
                else:
                    s = im.segs[im.index(t)] if td or '_' not in t else targets.part(im, os.path.join(R, f))[0]
                n = len(im.functions(s)) if len(segs) > 1 and not program.windows else len(targets.names(os.path.join(R, f), program)[1])
                if ok:
                    size += len(s.code)
                    funcs += 0 if program.windows and t != segs[0] else n        # there n is the number of the whole source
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
    path = program.path('matched.txt')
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
