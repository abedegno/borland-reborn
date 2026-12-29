"""The trial link of BC.EXE: make trial.

    run.py [--accept] [-v]      list the sources, make the compiler's data, compile, link with Borland's TLINK, compare

link/targets.tsv has the best result so far: the bytes that come from sources, and those that differ from Borland's BC.EXE. A better result is written
there; a worse one is an error, and so is a kind of correction that becomes more (link/kinds.tsv). --accept takes the present result as it is.
BC_TREE names a mirror of bc20/bc whose IDE sources count instead of those here."""
import os, subprocess, sys
from paths import HERE, HOME, TABLES
def step(name, *a):
    r = subprocess.run([sys.executable, os.path.join(HERE, name), *a], stdout=open(os.path.join(HOME, name + '.log'), 'w'), stderr=subprocess.STDOUT)
    if r.returncode: print(open(os.path.join(HOME, name + '.log')).read()[-1500:]); raise SystemExit('%s failed' % name)
from orig import BC
for n in ('BC.EXE', 'LISTED.EXE'):                         # never compare the file of an earlier run
    if os.path.exists(os.path.join(HOME, 'out', n)): os.remove(os.path.join(HOME, 'out', n))
library = [os.path.join(BC, 'ide-library.tsv')]; more = [p for p in [os.path.join(TABLES, 'more.tsv')] if os.path.exists(p)]
step('mklink.py', *library, *more); step('gathered.py'); more.append(os.path.join(HOME, 'gathered.tsv')); step('mklink.py', *library, *more); step('cdata.py', '-v'); step('mklink.py', *library, *more, os.path.join(HOME, 'cdata.tsv'))
for l in open(os.path.join(HOME, 'mklink.py.log')):
    if l[:7] == 'NO FILE': print(l, end='')
sys.path.insert(0, HERE)                                    # td/tools has a link.py too
import link
bad = link.main(sys.argv[1:]); path = os.path.join(TABLES, 'targets.tsv'); old = {r[0]: int(r[1]) for r in link.rows(path)} if os.path.exists(path) else {}; worse = 0
print('\nresult, the best before:')
for k, sign in (('bytes from sources', 1), ('bytes that differ', -1)):
    n = link.RESULT.get(k)
    if n is None: raise SystemExit('no BC.EXE')
    m = old.get(k); w = m is not None and (n - m) * sign < 0 and '--accept' not in sys.argv; worse += w
    print('  %-20s %9d %9s%s' % (k, n, '-' if m is None else m, '   WORSE' if w else '')); old[k] = m if w else n
z = link.listed(link.Original(BC))
if z: print('  with %d relocations of the header put in the order of link/relorder.tsv (a list, no proof): %d differ; out/LISTED.EXE' % z)
open(path, 'w').write('# the best result of make trial; written by tools/trial/run.py\n' + ''.join('%s\t%d\n' % z for z in old.items()))
if not worse and not link.WORSE: open(os.path.join(TABLES, 'kinds.tsv'), 'w').write(link.RESULT['kinds'])      # not after a bad run: fewer sources need fewer corrections
sys.exit(1 if worse or link.WORSE else 0)
