"""Where TLINK put each module's part (BC.MAP) and where it belongs (MODULES.txt): the modules that begin a shift.   python tools/drift.py"""
from parts import *
import tlinkrun
import filler
def drift(B, say=print):
    want = collections.defaultdict(list)
    for l in open(os.path.join(HOME, 'work', 'MODULES.txt')):
        m, n, p = l.rstrip('\n').split('\t')
        for x in p.split():
            r, a = x.split(':'); a, b = (int(z, 16) for z in a.split('-'))
            if b > a: want[r].append((a, b, n))
    got = collections.defaultdict(list); path = os.path.join(HOME, 'work', 'SEGMENTS.txt')
    if filler.NAMES: open(path, 'w').write(''.join('%s\t%s\n' % (n, r) for r, n in filler.NAMES.items()))
    own = dict(rows(path)) if os.path.exists(path) else {}
    for l in open(os.path.join(HOME, 'out', tlinkrun.MAP.split('\\')[-1]), encoding='latin1'):
        m = re.match(r'\s*([0-9A-F]+):([0-9A-F]+) ([0-9A-F]+) C=(\S*)\s+S=(\S+)\s+G=(\S+)\s+M=(\S+)', l)
        if not m or not int(m[3], 16): continue
        s = m[5]; r = {'_DATA': 'DATA', '_BSS': 'BSS', 'BUILTIN_NAME_TEXT': 'MID'}.get(s) or own.get(s) or (str(int(s[1:])) if re.fullmatch(r'[SO]\d{3}', s) else None)
        if m[4] == 'STUBSEG' or not r: continue
        if m[7] == 'ORDER': continue
        got[r].append((int(m[2], 16), int(m[3], 16), m[7]))
    n = 0
    for r in sorted(want, key=lambda r: (not r.isdigit(), int(r) if r.isdigit() else r)):
        if r.isdigit() and int(r) in B.manager: continue
        w, g = sorted(want[r]), got[r]; last = 0
        if len(w) != len(g): say('%s: %d parts, here %d: %s' % (r, len(w), len(g), ' '.join('%s@%04X+%X' % (z[2], z[0], z[1]) for z in g[:6])))
        for (a, b, m), (x, z, q) in zip(w, g):
            if x - a != last: say('%s:%04X %s is at %04X (%+d)' % (r, a, m, x, x - a)); last = x - a; n += 1
            if z != b - a: say('%s:%04X %s has %d bytes, not %d' % (r, a, m, z, b - a)); n += 1
    say('%d shifts' % n); return n
if __name__ == '__main__': drift(Original())
