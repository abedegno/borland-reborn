"""Write link.tsv: every source that the project's checks call equal, with the place of its code."""
import json, sys, os, re, glob
from orig import *; from parts import *
TREE = os.path.abspath(os.environ.get('BC_TREE') or BC)                    # the IDE's tree: bc20/bc or a mirror of it
B = Original(TREE); im = B.im; out = []
for x in json.load(open(os.path.join(BC, 'build', 'state.json'))):
    if not x['exact']: continue
    s = [s for s in im.bypara[int(x['seg'], 16)] if s.code]
    s = [z for z in s if z.flags & 2 or z.start <= x['at'] + z.start < z.end]
    out.append((s[0].index, x['at'], 'bcc/src/' + x['file'], '%s:%04X' % (im.name(s[0].index), x['at'] + (0 if s[0].flags & 2 else s[0].start)), x['size']))
L = [os.path.join(TREE, 'src', n) for n in open(os.path.join(TREE, 'ide-matched.txt')).read().split()]
for f in sorted([f for f in glob.glob(TREE + '/src/*/*.C') + glob.glob(TREE + '/src/*/*.ASM') if os.path.basename(os.path.dirname(f)) not in ('overlay', 'data')]) + sorted(glob.glob(BC + '/../tlink/src/core/*.ASM')):
    t = open(f, encoding='latin1').read(4000); g = ideimage.segments(f)
    pl = re.findall(r'/\* place: (\w+) (\w+:\w+) \*/', t); m = re.search(r'/\* part: (\w+)-', t)
    if not g or not re.match('seg|ovr', g[0]): print('no target in this program', f); continue
    i = im.index(g[0]); spec = ','.join('%s=%s' % z for z in pl) or '%s:%s' % (im.name(i), m[1] if m else '%04X' % im.segs[i].start)
    out.append((i, 0, os.path.relpath(os.path.normpath(f), os.path.normpath(BC + '/..')), spec, 0))
with open(os.path.join(TABLES, 'link.tsv'), 'w') as f:
    f.write('# sources of the trial link: source (from bc20/), the place of its code. A line with # in front: the filler is used\n')
    other = {r[0]: r[1:] for r in rows(os.path.join(TABLES, 'except.tsv'))}
    SPLIT = {'bcc/src/' + r[1] for r in rows(os.path.join(TABLES, 'split.tsv'))}
    units = {x: r[0] for r in rows(os.path.join(TABLES, 'units.tsv')) for x in r[0].split('+')}
    for r in sorted(out):
        if r[2] in units:
            if units[r[2]].split('+')[0] != r[2]: continue
            r = r[:2] + (units[r[2]],) + r[3:]
        e = next((v for k, v in other.items() if r[2] == k or k.startswith('src/') and r[2].startswith('bc/') and r[2].endswith('/' + k)), None)
        if e and e[0] == '-': f.write('# '); r = r[:3] + (r[3] + '\t' + e[1], 0)
        elif e: r = r[:3] + (e[0], 0)
        f.write('%s\t%s\n' % (r[2], r[3]))
    j = os.path.join(HOME, 'joined.txt'); JOINED = open(j).read().split('\n') if os.path.exists(j) and any(x.endswith('cdata.tsv') for x in sys.argv) else []      # cdata.py put them into one module
    for x in sys.argv[1:]:                                  # further lists: source, place
        f.write('# from %s\n' % os.path.basename(x))
        for r in rows(x):
            if r[0] in JOINED: f.write('# in a joined module: %s\t%s\n' % (r[0], r[1])); continue
            if not os.path.exists(patched(os.path.join(BC, '..', r[0]))): print('NO FILE, a filler instead:', r[0]); f.write('# no file: %s\t%s\n' % (r[0], r[1])); continue
            e = other.get(r[0], (r[1],)); f.write('%s\t%s\n' % (r[0], r[1] if e[0] == '-' else e[0]) if r[0] not in SPLIT else '# %s\t%s\n' % (r[0], r[1]))      # '-' speaks of the place of the first list, except for a source that split.tsv divides
open(os.path.join(HOME, 'tree.txt'), 'w').write(TREE + '\n'); print(len(out))
