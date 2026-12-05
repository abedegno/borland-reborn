"""rawfix.py FILE.ASM REF.EXE OUTDIR: after rawdecode.py, assemble the module (lstcheck.py); the
decoded lines (FILE.ASM.len.json) that TASM rejects or encodes differently become db of the
original bytes; repeat until every line with an address assembles to the original's bytes."""
import os
import sys, re, json, subprocess, struct
src, ref, out = sys.argv[1:4]
d = open(ref, 'rb').read(); IMG = d[struct.unpack_from('<H', d, 8)[0] * 16:]
lens = {int(k, 16): v for k, v in json.load(open(src + '.len.json')).items()}
def hx(v):
    s = '%Xh' % v; return ('0' + s if s[0] in 'ABCDEF' else s) if v > 9 else str(v)
for it in range(10):
    r = subprocess.run(['python3', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'lstcheck.py'), src, ref, out], capture_output=True, text=True)
    o = r.stdout
    L = open(src, encoding='latin1', newline='').read().split('\r\n')
    bad = set()
    for m in re.finditer(r'\*\*Error\*\* \S+\((\d+)\)', o):
        ln = int(m.group(1)) - 1
        a = re.search(r';@([0-9A-F]{5})', L[ln]); 
        if a: bad.add(int(a.group(1), 16))
        else: print('error line without address', ln + 1, L[ln])
    m = re.search(r'(\d+) differ ?(.*)', o)
    if m and not bad: bad |= {int(x, 16) for x in m.group(2).split()}
    bad = {a for a in bad if a in lens}
    print('round', it, o.strip().split('\n')[-1][:100], 'fixing', len(bad))
    if not bad: break
    for i, l in enumerate(L):
        a = re.search(r';@([0-9A-F]{5})', l)
        if a and int(a.group(1), 16) in bad and not l.lstrip().startswith(';'):
            ad = int(a.group(1), 16); lab = re.match(r'^(\w+:)?', l).group(0)
            L[i] = lab + '\tdb\t' + ', '.join(hx(x) for x in IMG[ad:ad + lens[ad]]) + '\t;@%05X' % ad
            del lens[ad]
    open(src, 'w', encoding='latin1', newline='').write('\r\n'.join(L))
