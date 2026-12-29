"""Make symbols.tsv, dgroup.tsv and matched.txt anew: after functions, variables or files of ../td/src got other names.

    ../../.venv/bin/python tools/tables.py [TD]        TD: the debugger's directory, ../td

All three come from the sources with a line `tdw:` alone; those without code (`tdw data:`) add the names that no code uses. The old tables are put back when one of the sources is not equal, or when
two of them do not agree on a name.
Only one run at a time: build/tables.lock is a directory that stands while it works. After a run that was killed, remove it by hand."""
import os, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TD = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.join(R, '..', 'td')
# initialised words that no code uses. No source can show where they are, so their lines stay
UNUSED = ('_unusedInDiskTables', '_residentPsp')
TABLES = [os.path.join(R, n) for n in ('symbols.tsv', 'dgroup.tsv', 'matched.txt')]


def check(*more):
    """run check.py on all sources: are they equal, and what it said"""
    p = subprocess.run([sys.executable, os.path.join(TD, 'tools', 'check.py'), '--tdw', '-q', *more], capture_output=True, text=True, cwd=TD)
    return p.returncode == 0, p.stdout + p.stderr


def data():
    """are the sources without code equal? Their names that the table lacks go into it"""
    run = lambda flag: subprocess.run([sys.executable, os.path.join(TD, 'tools', 'datacheck.py'), '--tdw', flag], capture_output=True, text=True, cwd=TD)
    p = run('-q')
    if p.returncode:
        return False, p.stdout + p.stderr
    with open(TABLES[0]) as f:
        lines = f.read().splitlines()
    new = [l for l in run('--new').stdout.splitlines() if l.count('\t') == 2]
    with open(TABLES[0], 'w') as f:
        f.write('\n'.join(lines[:1] + sorted(set(lines[1:] + new), key=lambda l: l.split('\t')[0].lower())) + '\n')
    return True, p.stdout


LOCK = os.path.join(R, 'build', 'tables.lock')
os.makedirs(os.path.dirname(LOCK), exist_ok=True)
try:
    os.mkdir(LOCK)
except FileExistsError:
    sys.exit('another run is at work on the tables (%s)' % LOCK)
good, old = False, {}
try:
    old = {t: open(t).read() for t in TABLES}
    for t in TABLES[:2]:            # the first line says what the columns are
        lines = old[t].splitlines()
        open(t, 'w').write('\n'.join(lines[:1] + [l for l in lines[1:] if t == TABLES[0] and l.split('\t')[0] in UNUSED]) + '\n')
    good, said = check('--update')
    if good:                        # once more: a source that was read early has not seen the names of the later ones
        good, said = check('-j', '2')
    if good:
        good, more = data(); said += more
finally:
    if not good:
        for t in old:
            open(t, 'w').write(old[t])
    os.rmdir(LOCK)
print(said.strip())
print('written anew' if good else 'the old tables are kept')
sys.exit(not good)
