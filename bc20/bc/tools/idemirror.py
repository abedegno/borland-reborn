"""A private copy of the IDE's sources and tables for one package, so that agents do not disturb each other.

    tools/idemirror.py PACKAGE          makes or renews build/PACKAGE: src/ and the ide-* tables. Files you changed or added there stay.

Then use --home build/PACKAGE with tools/idecheck.py and the others."""
from ideimage import *
import filecmp


def main(a):
    if len(a) != 1 or not re.fullmatch(r'\w+', a[0]) or a[0].upper() in ('IDE', 'OBJ'):
        sys.exit(__doc__)
    home = os.path.join(BC, 'build', a[0]); old = os.path.join(home, '.live'); mine = []
    for d, _, fs in os.walk(os.path.join(BC, 'src')):
        for f in fs:
            r = os.path.relpath(os.path.join(d, f), BC); copy(r, home, old, mine)
    for f in ('ide-symbols.tsv', 'ide-dgroup.tsv', 'ide-matched.txt'):
        copy(f, home, old, mine)
    print(home, 'is up to date' + ('; left as you changed them: ' + ' '.join(mine) if mine else ''))


def copy(r, home, old, mine):
    """a file that differs from what this tool put there is the agent's own"""
    a, b, c = os.path.join(BC, r), os.path.join(home, r), os.path.join(old, r)
    if os.path.exists(b) and not (os.path.exists(c) and filecmp.cmp(b, c, False)) and not filecmp.cmp(a, b, False):
        mine.append(r); return
    for q in (b, c):
        os.makedirs(os.path.dirname(q), exist_ok=True); shutil.copy(a, q)


if __name__ == '__main__':
    main(sys.argv[1:])
