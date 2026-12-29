"""Which switches BC.EXE's copy of each source was compiled with: every source under several sets of
switches, judged by compare.py. Prints, for each source, the sets that come closest; the last lines
count how often each set is among the best, and how often it is the only best.

    switches.py [NAME ...]"""
import collections, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build as B, compare as C
from image import Image

# name: (switches dropped from the source's own, switches added); IDE is what build.py uses
BASE = ' '.join(B.IDE_DROP)
SETS = {'IDE': (BASE, ''), 'own': ('', ''), '-O': (BASE.replace('-O', ''), ''), '-Z': (BASE.replace('-Z', ''), ''), '-G': (BASE, '-G'), '-B': (BASE, '-B'),
        '-Y': (BASE, '-Y'), 'no -Y': (BASE + ' -Y', ''), '-r-': (BASE + ' -rd', '-r-'), '-r': (BASE + ' -r- -rd', '-r'),
        '-rd': (BASE + ' -r-', '-rd'), '-k-': (BASE, '-k-'), '-a': (BASE, '-a'), '-1': (BASE, '-1'), '-d': (BASE, '-d')}


def main(names):
    I = Image(); F = C.Finder(I)
    src = [p for p in ([B.find(n) for n in names] or B.sources()) if p.endswith('.C') and B.command(p)[0] == 'BC20']
    q = collections.defaultdict(dict)
    for s, (drop, add) in SETS.items():
        for p, o in B.compile_many(src, set(drop.split()), add).items():
            if o is None: continue
            r = C.compare(p, o, I, F)
            if r.seg: q[p][s] = C.ratio(r)
    best, only = collections.Counter(), collections.Counter()
    for p in src:
        if not q[p]: continue
        m = max(q[p].values()); b = [s for s, v in q[p].items() if v > m - 1e-9]
        for s in b: best[s] += 1
        if len(b) == 1: only[b[0]] += 1
        note = '' if 'IDE' in b else '   (IDE: %.4f)' % q[p].get('IDE', 0)
        print('%-24s %.4f  %s%s' % (os.path.relpath(p, B.SRC), m, ', '.join(b), note))
    for s in SETS: print('%-8s best for %3d, the only best for %3d' % (s, best[s], only[s]))


if __name__ == '__main__': main(sys.argv[1:])
