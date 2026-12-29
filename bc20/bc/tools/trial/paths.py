"""Where the trial link's files are.

    TOOLS   bc/tools, with ideimage.py
    TABLES  bc/link, the tables that people write, and the list of modules
    HOME    bc/build/bclink, everything that is made, with Borland's bytes in it; never to be committed

They can be tried from a copy of tools/trial and link elsewhere in bc20/bc: TABLES and HOME are then beside the copy."""
import os
HERE = os.path.dirname(os.path.abspath(__file__)); TOP = os.path.dirname(os.path.dirname(HERE)); TABLES = os.path.join(TOP, 'link'); HOME = os.path.join(TOP, 'build', 'bclink')
d = HERE if '/bcx/' not in HERE else os.path.join(HERE[:HERE.index('/bcx/')], 'bc')
while not os.path.exists(os.path.join(d, 'tools', 'ideimage.py')):
    if d == os.path.dirname(d): raise SystemExit('bc/tools/ideimage.py is not above ' + HERE)
    d = os.path.dirname(d)
TOOLS = os.path.join(d, 'tools')
os.makedirs(HOME, exist_ok=True)
