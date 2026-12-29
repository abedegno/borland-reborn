"""Does the check find a mistake? Put one into copies of sources that are equal, a different kind each time, and check each.

    ../../.venv/bin/python tools/controls.py [TD]       TD: the debugger's directory, ../td

It must say DIFFERS for every one of them, and equal for the same source without the mistake. The second and the fifth are found
only by the names that other sources have put into symbols.tsv (check.py --update): a source alone cannot show them."""
import glob, os, re, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TD = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.join(R, '..', 'td')
MISTAKES = [        # kind, source, what stands there, what comes instead
    ('a constant', 'RECTS.C', 'buffer[at->column + at->row * widthOf(area)];', 'buffer[at->column + 1 + at->row * widthOf(area)];'),
    ('another function called', 'MSGBOX.C', '\t\tshortBeep();', '\t\tshowPointer();'),
    ('a text of the same length', 'HWDIALOG.C', '"Not range"', '"Not rangf"'),
    ('a longer text', 'HWDIALOG.C', '"Match all"', '"Match them all"'),
    ('another variable used', 'HWBREAK.C', 'hasHardware = 1;', 'hardwareIndex = 1;'),
    ('an initial value', 'HWBREAK.C', 'driver = -1;', 'driver = -2;')]


def check(path):
    p = subprocess.run([sys.executable, os.path.join(TD, 'tools', 'check.py'), '--tdw', '-q', path], capture_output=True, text=True, cwd=TD)
    return p.stdout.strip().splitlines()[-1].startswith('1 of 1')


bad = 0
os.makedirs(os.path.join(R, 'build', 'control'), exist_ok=True)
for kind, source, old, new in MISTAKES:
    text = open(glob.glob(os.path.join(TD, 'src', '*', source))[0], encoding='latin1', newline='').read().replace('\r\n', '\n')
    if text.count(old) != 1:
        sys.exit('%s: %r is there %d times' % (source, old, text.count(old)))
    place = os.path.join(R, 'build', 'control', source)
    try:
        said = []
        for t in (text, text.replace(old, new)):
            open(place, 'w', encoding='latin1', newline='').write(t)
            said.append(check(place))
    finally:
        os.remove(place)
    ok = said == [True, False]
    bad += not ok
    print('%-34s %-10s %s' % (kind, source, 'found' if ok else 'NOT FOUND' if said[0] else 'the source is not equal without it'))
sys.exit(bad != 0)
