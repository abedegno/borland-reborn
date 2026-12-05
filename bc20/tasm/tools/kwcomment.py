"""kwcomment.py: comment each reference to a keyword's symbol slot in src/*.ASM.

ASSEMBLE_INIT and its helpers keep the symbols of chosen keywords in word tables (FIND_KEYWORDS):
the registers at 55EAh and 5642h, the macro, segment and model words at 573Eh, the operator and
type words at 5800h. Code tests a token against one with, say, `cmp ax, word ptr ds:[5838h]`.
This adds the keyword as a comment to every instruction line that names such a slot and has no
comment yet, so the line reads `cmp ax, word ptr ds:[5838h] ; ","`. Running it again changes
nothing."""
import glob, os, re, struct

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
EXE = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE')
DGROUP = 0x15F60
# (keyword list in DGROUP, count, slot table) as ASSEMBLE_INIT and its helpers load them
LISTS = [(0x3546, 0x2C, 0x55EA), (0x3613, 0x1B, 0x5642), (0x3198, 0x61, 0x573E),
         (0x33C9, 0x53, 0x5800)]


def slots():
    d = open(EXE, 'rb').read()
    img = d[struct.unpack_from('<H', d, 8)[0] * 16:]
    out = {}
    for lst, n, tab in LISTS:
        a = DGROUP + lst
        for k in range(n):
            ln = img[a]
            if ln & 0x80:                       # a punctuation character, by its code
                name = chr(img[a + 1]); ln &= 0x7F
            else:
                name = img[a + 1:a + 1 + ln].decode('latin1')
            out.setdefault(tab + 2 * k, '"%s"' % name)
            a += 1 + ln
    return out


def main():
    names = slots()
    ref = re.compile(r'(?<!cs:)\[(?:(?:bx|si|di|bp)\+)?([0-9A-F]{4})h\]')   # not a cs: table
    changed = 0
    for f in sorted(glob.glob(os.path.join(R, 'src', '*.ASM'))):
        lines = open(f, encoding='latin1').read().split('\n')
        for k, l in enumerate(lines):
            m = re.match(r'^(.*?)(\t;@[0-9A-F]{5})$', l)
            if not m or ';' in m.group(1) or re.match(r'^\S*\s+d[bwd]\s', l):
                continue
            hits = [names[int(x, 16)] for x in ref.findall(m.group(1)) if int(x, 16) in names]
            if hits:
                lines[k] = m.group(1) + '\t; ' + ' '.join(hits) + m.group(2)
                changed += 1
        open(f, 'w', encoding='latin1').write('\n'.join(lines))
    print(changed, 'lines commented')


if __name__ == '__main__':
    main()
