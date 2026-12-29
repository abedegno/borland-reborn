"""Run the tests of profiler.py and debugger.py in Borland's TD.EXE and TPROF.EXE, or in those built from source, and compare.

    python3 run.py                          the original programs; screens in ../build/tests/original
    python3 run.py --built                  those that `make build` made here and in ../../tprof; screens in ../build/tests/built
    python3 run.py --td FILE --tprof FILE --out DIR
    python3 run.py compare DIR DIR          two sets of screens. Times, dates, addresses and what follows from them are left out
    --list          names of the tests                    NAME...     only these tests
    --keep          do not make the test programs again
    --once          do not repeat a test that failed. Without it a test has three tries, and the end says which ones needed them
    --alone         start each machine only when no other QEMU runs on this computer

Exit status 1 when a test did not see what the source says, or when two sets differ. About 20 minutes for all, more on a busy computer."""
import os, re, shutil, subprocess, sys, time
import debugger, lab, mk, profiler, rundos          # the first and the fourth fill lab.TESTS
HERE, ROOT = rundos.HERE, rundos.qemudos.ROOT
BUILD = os.path.join(HERE, '..', 'build', 'tests')
IDE = os.path.join(ROOT, 'toolchains', 'BC20', 'IDE')
BUILT = {'TD': os.path.join(HERE, '..', 'build', 'program', 'out', 'TD.EXE'),
         'TPROF': os.path.join(HERE, '..', '..', 'tprof', 'build', 'program', 'out', 'TPROF.EXE')}


def alone():
    while subprocess.run(['pgrep', '-f', r'^[^ ]*qemu-system-i386'], capture_output=True).returncode == 0: time.sleep(3)


def once(f, files, out, wait, machine):
    """one test in a machine of its own; what was not as expected"""
    if wait: time.sleep(5); alone()
    try:
        with lab.Lab(os.path.join(BUILD, 'work'), files, out, **machine) as d:
            try:
                f(d)
            except (rundos.TimeOut, IndexError, TypeError, ValueError) as e:
                d.save(f.__name__ + '_stopped', repr(e)[:200]); d.expect('the test comes to its end: %s' % str(e).split('\n')[0], False)
            return d.failed
    except (rundos.TimeOut, OSError) as e:
        print('    FAILED the machine: %s' % str(e).split('\n')[0]); return ['the machine']


def run(programs, out, names, wait, tries):
    if not names: shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out, exist_ok=True)
    bad, repeated = [], []
    for f, tests, machine in lab.TESTS:
        if names and f.__name__ not in names: continue
        files = [(p, n + '.EXE') for n, p in programs.items()]
        for t in tests:
            files += [(os.path.join(BUILD, 'programs', t + '.EXE'), t + '.EXE')] + [(s, os.path.basename(s)) for s in mk.sources(t)]
        for k in range(tries):
            print(f.__name__ + (', try %d' % (k + 1) if k else ''), flush=True)
            for end in ('.txt', '.att'):            # of an earlier try
                p = os.path.join(out, f.__name__ + '_stopped' + end)
                if os.path.exists(p): os.remove(p)
            failed = once(f, files, out, wait, machine)
            if not failed: break
        if failed: bad.append(f.__name__)
        elif k: repeated.append(f.__name__)
    if repeated: print('only good after a repetition: ' + ' '.join(repeated))
    return bad


def plain(text):
    """a screen without what is another one in each run"""
    text = re.sub(r'\d+(\.\d+)? sec', 'T sec', text)
    text = re.sub(r'<?\d+ ?%|(?<=% of total: )\d+ +%', 'P', text)
    text = re.sub(r'(?<=[│|])[▬=*+]+(?= *([║▲▼▒■]|$))', '', text, flags=re.M)      # the bars of times
    text = re.sub(r'\d+-\d+-\d+\s+\d+\D\d+\w+|\w{3} \w{3} \d+ \d\d:\d\d:\d\d \d{4}', 'DATE', text)
    text = re.sub(r'Total Ticks: \d+', 'Total Ticks: N', text)
    text = re.sub(r'[■▒]', '▒', text)                          # the scroll bar
    return re.sub(r'[ ]+', ' ', text)


def order(lines):
    return sorted(l.rstrip('▲▼▒ ║') for l in lines)


def times(lines):
    """is it the Execution Profile, whose lines are sorted by measured times?"""
    return 'Execution Profile' in ''.join(lines[:3])


def head(lines):
    return [l for l in lines if not re.search(r'T sec P', l)]


def compare(a, b):
    """0 when both have the same screens"""
    names = sorted({n for d in (a, b) for n in os.listdir(d) if n.endswith('.txt')}); wrong = 0
    for n in names:
        if not all(os.path.exists(os.path.join(d, n)) for d in (a, b)):
            print('%s: only in one' % n); wrong += 1; continue
        x, y = ([plain(l) for l in open(os.path.join(d, n)).read().split('\n')] for d in (a, b))
        if x == y: continue
        if order(x) == order(y): print('%s: the same lines in another order' % n); continue
        if times(x) and head(x) == head(y): print('%s: a list in the order of times, other lines at its end' % n); continue
        wrong += 1; print('%s:' % n)
        for p, q in zip(x, y):
            if p != q: print('   < %s\n   > %s' % (p, q))
    print('%d screens and printed lists, %d differ' % (len(names), wrong))
    return wrong


def main(a):
    a = list(a)
    if a[:1] == ['compare']: return int(compare(a[1], a[2]) != 0) if len(a) == 3 else sys.exit(__doc__)
    if '--list' in a:
        for f, _, _ in lab.TESTS: print('%-24s %s' % (f.__name__, f.__doc__))
        return 0
    flags = {f for f in ('--built', '--keep', '--alone', '--once') if f in a}
    a = [x for x in a if x not in flags]
    programs = dict(BUILT) if '--built' in flags else {n: os.path.join(IDE, n + '.EXE') for n in BUILT}
    out = os.path.join(BUILD, 'built' if '--built' in flags else 'original')
    while a and a[0] in ('--td', '--tprof', '--out'):
        o, v = a.pop(0), a.pop(0)
        if o == '--out': out = v
        else: programs[o[2:].upper()] = v
    if any(x.startswith('-') for x in a) or set(a) - {f.__name__ for f, _, _ in lab.TESTS}: sys.exit(__doc__)
    needed = sorted({t for f, tests, _ in lab.TESTS if not a or f.__name__ in a for t in tests})
    if not ('--keep' in flags and all(os.path.exists(os.path.join(BUILD, 'programs', t + '.EXE')) for t in needed)):
        if '--alone' in flags: alone()
        mk.build(needed)
    bad = run(programs, os.path.abspath(out), a, '--alone' in flags, 1 if '--once' in flags else 3)
    print('all as the sources say' if not bad else 'FAILED: ' + ' '.join(bad))
    return int(bool(bad))


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
