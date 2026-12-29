"""Make symbols.tsv, dgroup.tsv and matched.txt anew: after functions, variables or files of ../td/src got other names.

    ../../.venv/bin/python tools/tables.py [TD]        TD: the debugger's directory, ../td

All three come from the sources with a line `tdw:` alone. The old tables are put back when one of the sources is not equal, or when
two of them do not agree on a name.
Only one run at a time: build/tables.lock is a directory that stands while it works. After a run that was killed, remove it by hand."""
import os, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TD = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.join(R, '..', 'td')
TABLES = [os.path.join(R, n) for n in ('symbols.tsv', 'dgroup.tsv', 'matched.txt')]


def check(*more):
    """run check.py on all sources: are they equal, and what it said"""
    p = subprocess.run([sys.executable, os.path.join(TD, 'tools', 'check.py'), '--tdw', '-q', *more], capture_output=True, text=True, cwd=TD)
    return p.returncode == 0, p.stdout + p.stderr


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
        open(t, 'w').write(old[t].splitlines()[0] + '\n')
    good, said = check('--update')
    if good:                        # once more: a source that was read early has not seen the names of the later ones
        good, said = check('-j', '2')
finally:
    if not good:
        for t in old:
            open(t, 'w').write(old[t])
    os.rmdir(LOCK)
print(said.strip())
print('written anew' if good else 'the old tables are kept')
sys.exit(not good)
