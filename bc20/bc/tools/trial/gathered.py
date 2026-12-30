"""The segments of BC.EXE that bc/gather.tsv puts together from functions of several sources: one module for each row.   -> HOME/gathered.tsv, rows for link.tsv

tools/gather.py knows how to switch a source's functions on; this writes each row's text to HOME/gather/ and gives it the place behind the row before."""
import importlib.util
from parts import *
from paths import HOME, TABLES, TOP, table
B = Original(BC)
if TC101: import tc101_program
keep = sys.path[:]; sys.path.insert(0, TOOLS); old = {n: sys.modules.pop(n) for n in ('image', 'build', 'compare') if n in sys.modules}      # gather.py's are those of bc/tools
s = importlib.util.spec_from_file_location('gather', os.path.join(TOOLS, 'gather.py')); G = importlib.util.module_from_spec(s); s.loader.exec_module(G)
for n in ('image', 'build', 'compare'): sys.modules.pop(n, None)
sys.modules.update(old); sys.path[:] = keep
def functions(t):
    """[(name, start of the header, brace, end)] of the functions in T: their braces stand in the first column"""
    b = G.bare(t); b = re.sub(r'(?m)^[ \t]*#[^\n]*(?:\\\r?\n[^\n]*)*', lambda m: re.sub(r'[^\r\n]', ' ', m[0]), b); out = []
    for m in re.finditer(r'(?ms)^\{.*?^\}', b):
        h = re.search(r'(?s)(?:^|[;}])\s*([^\s;{}][^;{}]*?\b(\w+)\s*\([^;{}]*\)\s*)$', b[max(0, m.start() - 1500):m.start()])
        if h: out.append((h[2] if '(' not in h[1][:h.start(2) - h.start(1)] else re.search(r'(\w+)\s*\(', h[1])[1], m.start() - len(h[1]), m.start(), m.end()))
    return out


def only(t, want):
    """the text with the functions WANT and declarations of all others (gather.py takes the functions out of the object instead)"""
    t = G.switched(t, want); a = list(t); ds = [d for d in functions(G.branches(t, True)) if d[0] not in want]
    for n, s, o, e in ds: a[o:e] = [';' + re.sub(r'[^\r\n]', '', t[o:e])] + [''] * (e - o - 1)
    t = ''.join(a)
    for n, *_ in ds: t = re.sub(r'(?m)^static ([^;{}()#]*?\b%s\s*\([^;{}]*\)\s*;)' % n, lambda m: 'extern ' + m[1], t)
    return t


if os.path.exists(os.path.join(TOP, 'gather.tsv')): G.TABLE = os.path.join(TOP, 'gather.tsv')


have = {r[1] for r in rows(table('link.tsv')) if '/gather/' not in r[0]}; todo = []
if TC101:                                                   # by the number of the segment
    T = {}
    for r in rows(os.path.join(TABLES, 'gather.tsv')): T.setdefault(int(r[0]), []).append((r[1], r[2].split() if len(r) > 2 else [], r[3] if len(r) > 3 else ''))
else: T = G.rows()
for r in rows(os.path.join(TABLES, 'split.tsv')): T.setdefault(int(r[0], 10 if TC101 else 16), []).append((r[1], r[2].split(), ''))      # one source that was several modules
if BCX: import ovycheck; BC_IMAGE = ideimage.load(); PAIR = ovycheck.Named()._to
else: BC_IMAGE = B.im
for para, l in T.items():
    s = B.im.segs[para] if TC101 else next(s for s in BC_IMAGE.bypara[para] if s.code)
    if BCX:                                                 # gather.tsv has BC.EXE's segments
        if not s.flags & 2 or s.index not in PAIR: continue
        s = B.im.segs[PAIR[s.index]]
    if not s.flags & 2: continue
    for k, (src, names, sw) in enumerate(l):
        p = os.path.normpath(os.path.join(G.B.SRC, src)); t = G.B.text(patched(p)); t = tc101_program.for_101(t) if TC101 else t; t = only(t, names) if names else t
        if sw and not TC101: t = t.replace(G.B.field(t, 'opts'), sw, 1)
        if TC101 and sw: t = '/* opts101ide: %s */\r\n' % sw + t
        if TC101 and names: t = re.sub(r'(?m)^#include "\w+\.C".*$', '', t)     # a joined file is not part of the piece
        q = os.path.join(HOME, 'gather', '%03d' % para if TC101 else '%04X' % para, '%02d' % k, os.path.basename(src)); os.makedirs(os.path.dirname(q), exist_ok=True)
        if not os.path.exists(q) or open(q, encoding='latin1', newline='').read() != t: open(q, 'w', encoding='latin1', newline='').write(t)
        todo.append((s, q))
r = tc101_program.compiled({q: q for _, q in todo}) if TC101 else compile_bcc([q for _, q in todo]); at = collections.Counter(); out = []
for s, q in todo:
    if not r.get(q): print('NOT compiled', q); continue
    o = fixups(r[q])
    if '%s:%04X' % (B.im.name(s.index), at[s.index]) not in have: out.append('%s\t%s:%04X\n' % (os.path.relpath(q, os.path.join(ROOT, 'bc20')), B.im.name(s.index), at[s.index]))
    at[s.index] += sum(len(o['data'][i]) for i, z in enumerate(o['segs']) if z and z[1].upper().endswith('CODE'))
for i, n in at.items():
    if n != len(B.im.segs[i].code): print('%s: %d bytes, the original %d' % (B.im.name(i), n, len(B.im.segs[i].code)))
open(os.path.join(HOME, 'gathered.tsv'), 'w').writelines(out); print(''.join(out))
