"""Write link-bcx.tsv: the places in BCX.OVY of the sources in link.tsv, and of those that only BCX.OVY has.   (run.py --bcx calls it)

From bcx/segments.tsv and bcx/dgroup-map.tsv for the IDE's sources, from bcx/compiler.tsv for the compiler's, link/places-bcx.tsv by hand for the rest."""
import re
from orig import *; from parts import patched, rows; from paths import HOME, TABLES, table
import ovycheck
bc, bcx = ideimage.load(), Original(BC).im.ovy; HOME_BCX = os.path.join(ROOT, 'bc20', 'bcx'); SRC = os.path.join(BC, 'src')
named = ovycheck.Named()
PAIR = {int(r[0][3:]): (int(r[1][3:]), r[5]) for r in rows(HOME_BCX + '/segments.tsv') if r[0] != '-'}


def source(n):
    """bcx/compiler.tsv's name of a source, as link.tsv writes it"""
    if n[:3] != 'pm/': return 'bcc/src/' + n
    if n.startswith('pm/HPDOSIO'): return 'bcc/src/heap/' + n[3:]
    return ('xloader/src/ovy/bccx/' if n.endswith('.ASM') else 'xloader/pm/src/heap/') + n[3:]
compiler = {source(r[0]): r[1:] for r in rows(HOME_BCX + '/compiler.tsv')}


def moved(a):
    """a place of BC.EXE as BCX.OVY's"""
    if a == '-': return a
    if a[:3] == 'DS:': x = int(a[3:], 16); return 'DS:%04X' % (x + ovycheck.distance(x))
    s, x = a.split(':'); i = int(s[3:6]); n = named._to[i]
    if i == 112: return a
    return '%s:%04X' % (bcx.name(n), int(x, 16) + (0 if bc.segs[i].flags & 2 else bcx.segs[n].start - bc.segs[i].start))


def data_names(*tables):
    """{name: address in DGROUP}"""
    return {r[0].upper(): int(r[1].split(':')[1], 16) for t in tables for r in rows(t) if r[1][:3] == 'DS:'}
OLD, NEW = data_names(BC + '/symbols.tsv', BC + '/ide-symbols.tsv'), data_names(HOME_BCX + '/compiler-symbols.tsv', HOME_BCX + '/symbols.tsv')


def data(name, spec):
    """the place of a module of data: how far its names are from their places in BC.EXE; all must agree"""
    seg, at = spec.split('=DS:'); at = int(at, 16); v = collections.Counter()
    for x in set(re.findall(r'\w+', open(patched(os.path.normpath(os.path.join(BC, '..', name))), encoding='latin1').read().upper())) & set(OLD) & set(NEW):
        if at <= OLD[x] < at + 0x800: v[NEW[x] - OLD[x]] += 1
    if len(v) > 1: return '-', 'its names have moved differently'
    if not v and seg == '_BSS': return '-', 'its place in BCX.OVY is not known'
    return '%s=DS:%04X' % (seg, at + (next(iter(v)) if v else ovycheck.distance(at))), ''       # without a name: the bytes are compared


def place(name, spec):
    """(place, reason)"""
    if '/data/CID' in name: return data(name, spec)
    first = [f for f in name.split('+') if f in compiler]
    if first and '=' not in spec:
        c = [compiler[f] for f in first]
        if any(x[3] == 'differs' for x in c): return '-', 'differs from BCX.OVY'
        if c[0][3] == 'equal': return '%s:%s' % (c[0][0], c[0][1]), ''
        return (moved(spec), '') if PAIR[int(spec[3:6])][1] == 'same' else ('-', 'unclear or with other names in bcx/compiler.tsv')
    segments = {int(x) for x in re.findall(r'(?:seg|ovr)(\d+)', spec)}
    if name.startswith(('bc/src/', 'tlink/src/')):
        t = open(patched(os.path.normpath(os.path.join(BC, '..', name))), encoding='latin1').read(4000); own = {}
        for n, s, x in re.findall(r'/\* bcx place: (\w+) (\w+):(\w+) \*/', t):       # new386: a segment that BC.EXE has not, by its number in BCX.OVY
            i = int(s[3:]); own[n] = 'DS:8800' if s == 'new386' else '%s:%s' % (s if i == 112 else bcx.name(i if s[:3] == 'new' else named._to[i]), x)
        m = re.search(r'/\* bcx part: (\w+)-', t)
        if m: return '%s:%s' % (moved(spec).split(':')[0], m[1]), ''
        have = [z.split('=')[0] for z in spec.split(',') if '=' in z]
        l = ['%s=%s' % (z.split('=')[0], own.get(z.split('=')[0]) or moved(z.split('=')[1])) if '=' in z else moved(z) for z in spec.split(',')]
        return ','.join(l + ['%s=%s' % (n, a) for n, a in own.items() if n not in have and '=' in spec]), ''
    if any(PAIR.get(i, ('', 'same'))[1] != 'same' and i != 112 for i in segments): return '-', 'its segment is another one in BCX.OVY'
    return ','.join('%s=%s' % (z.split('=')[0], moved(z.split('=')[1])) if '=' in z else moved(z) for z in spec.split(',')), ''


hand = {r[0]: (r[1], r[2] if len(r) > 2 else '') for r in rows(os.path.join(TABLES, 'own-bcx.tsv'))}
exists = lambda n: all(os.path.exists(patched(os.path.join(BC, '..', x))) for x in n.split('+'))
out, seen = [], set()
for l in open(os.path.join(TABLES, 'link.tsv')):
    r = l.replace('# in a joined module: ', '').rstrip('\n').lstrip('# ').split('\t')
    if len(r) < 2 or '/' not in r[0] or '/build/' in r[0] or r[0] in seen or l.startswith('# no file'): continue
    n, spec = r[:2]; seen |= {n, *n.split('+')}
    if n in hand: p = hand[n]
    elif l[0] == '#' and 'in a joined' not in l: p = '-', r[2] if len(r) > 2 else ''
    elif n.startswith('bcc/src/heap/') and spec[:3] == 'seg' and compiler.get(n, ['-'])[0] == '-': p = '-', 'the heap is the one for protected mode, xloader/pm'
    else: p = place(n, spec)
    out.append((n, p[0], spec if p[0] != '-' else p[1]))
for n, (p, w) in hand.items():
    if n not in seen and exists(n): out.append((n, p, w)); seen.add(n)
for n, c in sorted(compiler.items(), key=lambda x: (x[1][0], x[1][1])):
    if n not in seen and c[3] == 'equal': out.append((n, '%s:%s' % (c[0], c[1]), ''))
for f in ('gathered.tsv', 'cdata.tsv'):
    p = os.path.join(HOME, f)
    if os.path.exists(p) and (f == 'gathered.tsv' or '--data' in sys.argv): out += [(*r[:2], '') for r in rows(p)]
with open(table('link.tsv'), 'w') as f:
    f.write('# the sources of BCX.OVY: source (from bc20/), its place in BCX.OVY or - for a filler, its place in BC.EXE or the reason. Written by tools/trial/mkbcx.py\n')
    f.writelines('\t'.join(x).rstrip('\t') + '\n' for x in out)
with open(table('near.tsv'), 'w') as f:                         # near functions: the code is the same, the segment has another number
    f.write('# near.tsv for BCX.OVY; written by tools/trial/mkbcx.py\n')
    for r in rows(os.path.join(TABLES, 'near.tsv')): f.write('\t'.join([r[0], r[1], bcx.name(named._to[int(r[2][3:6])]), r[3]]) + '\n')
open(os.path.join(HOME, 'tree.txt'), 'w').write(BC + '\n')
print(sum(x[1] != '-' for x in out), 'sources')
for x in out:
    if x[1] == '-' and '/heap/' not in x[0]: print('no place:', x[0], x[2])
