"""Where the trial link's files are.

    TOOLS   bc/tools, with ideimage.py
    TABLES  bc/link, the tables that people write, and the list of modules
    HOME    bc/build/bclink (bcxlink for BCX.OVY), everything that is made, with Borland's bytes in it; never to be committed

With the argument --bcx the tools link BCX.OVY and not BC.EXE, with --tc101 TC.EXE of Turbo C++ 1.01 (tables in bc/tc101). table(NAME): a table of bc/link, NAME-bcx.tsv for BCX.OVY where there is one.
They can be tried from a copy of tools/trial and link elsewhere in bc20/bc: TABLES and HOME are then beside the copy."""
import os, sys
BCX = '--bcx' in sys.argv
if BCX: sys.argv.remove('--bcx')
TC101 = '--tc101' in sys.argv                               # TC.EXE of Turbo C++ 1.01; its tables are in bc/tc101
if TC101: sys.argv.remove('--tc101')
HERE = os.path.dirname(os.path.abspath(__file__)); TOP = os.path.dirname(os.path.dirname(HERE)); TABLES = os.path.join(TOP, 'tc101' if TC101 else 'link'); HOME = os.path.join(TOP, 'build', 'tc101' if TC101 else 'bcxlink' if BCX else 'bclink')
d = HERE if '/bcx/' not in HERE else os.path.join(HERE[:HERE.index('/bcx/')], 'bc')
while not os.path.exists(os.path.join(d, 'tools', 'ideimage.py')):
    if d == os.path.dirname(d): raise SystemExit('bc/tools/ideimage.py is not above ' + HERE)
    d = os.path.dirname(d)
TOOLS = os.path.join(d, 'tools')
os.makedirs(HOME, exist_ok=True)
OWN = 'link.tsv', 'kinds.tsv', 'names.tsv', 'near.tsv', 'places.tsv', 'targets.tsv'


def table(name): return os.path.join(TABLES, name[:-4] + '-bcx.tsv' if BCX and name in OWN else name)
