"""draftsurvey.py IMAGE.EXE 'SRC_GLOB' [FIRST LAST]: a naming aid for a draft's address labels.

For each address label (Lnnnnn) of the draft's files, between the hex addresses FIRST and LAST:
the named routines whose code refers to it, its first lines, and the messages its code points at
(an immediate operand that is the offset of a string in the label's own segment)."""
import glob, re, struct, sys

MARK = re.compile(r';@([0-9A-F]{5})\s*$')


def main():
    exe, pat = sys.argv[1], sys.argv[2]
    lo = int(sys.argv[3], 16) if len(sys.argv) > 3 else 0
    hi = int(sys.argv[4], 16) if len(sys.argv) > 4 else 0xFFFFF
    d = open(exe, 'rb').read()
    img = d[struct.unpack_from('<H', d, 8)[0] * 16:]
    files = {f: open(f, encoding='latin1').read().split('\n') for f in sorted(glob.glob(pat))}
    frames = set()
    owner = {}
    for f, L in files.items():
        cur = None; seg = None
        for k, l in enumerate(L):
            m = re.match(r'^(\w+)\s+segment\b', l)
            if m: seg = m.group(1)
            m = re.match(r'^([A-Za-z_?$][\w?$]*):', l)
            if m and not re.match(r'L[0-9A-F]{5}$', m.group(1)): cur = m.group(1)
            owner[(f, k)] = cur
            mk = MARK.search(l)
            if mk and seg and re.match(r'[A-Z]([0-9A-F]{3,5})$', seg):
                frames.add(int(re.match(r'[A-Z]([0-9A-F]{3,5})$', seg).group(1), 16) * (16 if len(seg) == 4 else 1))

    def string_at(a):
        if not 0 < a < len(img) or 32 <= img[a - 1] < 127 and img[a - 1] != ord('$'): return None
        e = a
        while e < len(img) and e - a < 80 and (32 <= img[e] < 127): e += 1
        if e - a >= 6 and (e >= len(img) or img[e] in (0, ord('$'), 13, 10)):
            return img[a:e].decode('latin1')
        return None

    for f, L in files.items():
        for k, l in enumerate(L):
            m = re.match(r'^(L([0-9A-F]{5})):', l)
            if not m or not lo <= int(m.group(2), 16) <= hi: continue
            n = m.group(1); word = re.compile(r'(?<![\w@])%s(?![\w$])' % n)
            users = sorted({str(owner[(g, j)]) for g, G in files.items() for j, x in enumerate(G)
                            if (g, j) != (f, k) and word.search(x.split(';')[0]) and not re.match(r'^\s+(public|extrn)', x)})
            body = []; msgs = []
            for x in L[k:k + 40]:
                if x is not L[k] and re.match(r'^[A-Za-z_]', x) and not x.startswith('@@'): break
                c = re.sub(r'\s*;@[0-9A-F]{5}$', '', x).split(';')[0].strip()
                if c: body.append(re.sub(r'\s+', ' ', c))
                for imm in re.findall(r',\s*([0-9A-F]+)h\b|push\s+([0-9A-F]+)h\b', c):
                    v = int(imm[0] or imm[1], 16)
                    sm = None
                    for y in L[k::-1]:
                        sm = re.match(r'^([A-Z])([0-9A-F]{3,5})\s+segment\b', y)
                        if sm: break
                    if not sm: continue
                    fr = int(sm.group(2), 16) * (16 if len(sm.group(2)) == 3 else 1)
                    s = string_at(fr + v)
                    if s and s not in msgs: msgs.append(s)
            print('== %s users=%s%s' % (n, users, (' msgs: ' + ' | '.join(msgs)) if msgs else ''))
            print('   ' + ' | '.join(body)[:400])


if __name__ == '__main__':
    main()
