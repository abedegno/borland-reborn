"""How the original's header lists the relocations of _DATA, and how the link does: runs, with the module of each.   python tools/dataorder.py [original|here]"""
from orig import *
from paths import HOME as H; B = Original(open(H + '/tree.txt').read().strip())
M = [l.rstrip('\n').split('\t') for l in open(H + '/work/MODULES.txt')]; P = [(int(a.split(':')[1][:4], 16), int(a[-4:], 16), m[1]) for m in M for a in m[2].split() if a[:4] == 'DATA']
def sites(d):
    n, t = struct.unpack_from('<H', d, 6)[0], struct.unpack_from('<H', d, 0x18)[0]
    for k in range(n): o, s = struct.unpack_from('<2H', d, t + 4 * k); yield B.region(B.im.hdr + s * 16 + o)
def runs(d):
    out = []; prev = None
    for r in sites(d):
        if r[0] == 'DATA' and r[1] < 0x8800:
            m = next((n for a, b, n in P if a <= r[1] < b), '?')
            if prev and prev[0] == 'DATA' and out[-1][0] == m: out[-1][1].append(r[1])
            else: out.append([m, [r[1]]])
        prev = r
    return out
a, b = runs(B.d), runs(open(H + '/out/BC.EXE', 'rb').read())
for n, (x, y) in enumerate(zip(a, b)):
    if x != y: print(os.path.basename(x[0]), ' '.join('%04X' % v for v in x[1][:28]), '\n     here', os.path.basename(y[0]), ' '.join('%04X' % v for v in y[1][:28]))
