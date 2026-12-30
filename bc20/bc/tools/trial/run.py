"""The trial link of BC.EXE: make trial; with --bcx of BCX.OVY: make trial-bcx.

    run.py [--bcx] [--accept] [-v]      list the sources, make the compiler's data, compile, link with Borland's TLINK, compare

link/targets.tsv has the best result so far: the bytes that come from sources, and those that differ from Borland's BC.EXE. A better result is written
there; a worse one is an error, and so is a kind of correction that becomes more (link/kinds.tsv). --accept takes the present result as it is.
BCX.OVY takes its list of sources from link/link.tsv, so make trial comes first when sources are new. A source that does not fit is replaced by a filler, and the
linked DOS program is converted to BCX.OVY's format before the comparison.
BC_TREE names a mirror of bc20/bc whose IDE sources count instead of those here."""
import os, subprocess, sys
from paths import BCX, TC101, HERE, HOME, TABLES, table
def step(name, *a):
    r = subprocess.run([sys.executable, os.path.join(HERE, name), *a, *['--bcx'] * BCX, *['--tc101'] * TC101], stdout=open(os.path.join(HOME, name + '.log'), 'w'), stderr=subprocess.STDOUT)
    if r.returncode: print(open(os.path.join(HOME, name + '.log')).read()[-1500:]); raise SystemExit('%s failed' % name)
from orig import BC
for n in ('BC.EXE', 'LISTED.EXE', 'BCX.TMP', 'BCX.OVY', 'TC.EXE'):                         # never compare the file of an earlier run
    if os.path.exists(os.path.join(HOME, 'out', n)): os.remove(os.path.join(HOME, 'out', n))
if BCX: step('mkbcx.py'); step('gathered.py'); step('mkbcx.py'); step('cdata.py', '-v'); step('mkbcx.py', '--data')
library = [os.path.join(BC, 'ide-library.tsv')]; more = [p for p in [os.path.join(TABLES, 'more.tsv')] if os.path.exists(p)]
if TC101: more = []; step('mktc101.py'); step('gathered.py'); more.append(os.path.join(HOME, 'gathered.tsv')); step('mktc101.py', *more); step('cdata101.py', '-v'); step('mktc101.py', *more, os.path.join(HOME, 'cdata.tsv'))
if not BCX and not TC101: step('mklink.py', *library, *more); step('gathered.py'); more.append(os.path.join(HOME, 'gathered.tsv')); step('mklink.py', *library, *more); step('cdata.py', '-v'); step('mklink.py', *library, *more, os.path.join(HOME, 'cdata.tsv'))
for l in open(os.path.join(HOME, 'mktc101.py.log' if TC101 else 'mkbcx.py.log' if BCX else 'mklink.py.log')):
    if l[:7] == 'NO FILE' or l[:9] == 'no place:': print(l, end='')
sys.path.insert(0, HERE)                                    # td/tools has a link.py too
import link
bad = link.main(sys.argv[1:]); path = table('targets.tsv'); old = {r[0]: int(r[1]) for r in link.rows(path)} if os.path.exists(path) else {}; worse = 0
made = os.path.join(HOME, 'out', 'BCX.TMP')
if BCX and os.path.exists(made):                            # the DOS program as BCX.OVY, against the original
    import dosform, linkdiff
    name = made[:-4] + '.OVY'; dosform.to_ovy(open(made, 'rb').read(), name); print(); linkdiff.main(name)
    a, b = open(linkdiff.OVY, 'rb').read(), open(name, 'rb').read(); link.RESULT['bytes that differ'] = sum(x != y for x, y in zip(a, b)) + abs(len(a) - len(b))
print('\nresult, the best before:')
for k, sign in (('bytes from sources', 1), ('bytes that differ', -1)):
    n = link.RESULT.get(k)
    if n is None: raise SystemExit('nothing was linked')
    m = old.get(k); w = m is not None and (n - m) * sign < 0 and '--accept' not in sys.argv; worse += w
    print('  %-20s %9d %9s%s' % (k, n, '-' if m is None else m, '   WORSE' if w else '')); old[k] = m if w else n
z = None if BCX or TC101 else link.listed(link.Original(BC))
if z: print('  with %d relocations of the header put in the order of link/relorder.tsv (a list, no proof): %d differ; out/LISTED.EXE' % z)
open(path, 'w').write('# the best result of make trial%s; written by tools/trial/run.py\n' % ('-tc101' if TC101 else '-bcx' * BCX) + ''.join('%s\t%d\n' % z for z in old.items()))
if not worse and not link.WORSE: open(table('kinds.tsv'), 'w').write(link.RESULT['kinds'])      # not after a bad run: fewer sources need fewer corrections
sys.exit(1 if worse or link.WORSE else 0)
