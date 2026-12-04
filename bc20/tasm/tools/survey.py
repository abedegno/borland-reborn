"""survey.py [FIRST [LAST]]: a naming aid for TASM's address labels.

For each address label (Lnnnnn) left in src/*.ASM, between the hex addresses FIRST and LAST,
prints how often it is referenced, the error messages its code reports, and the first lines
of its code. TASM reports an error by loading CX with the error's number and calling the
reporter (ERROR_REPORT, or one of the routines that jump to it); error n (CX and 7FFh) is
entry n+8 of the table, and the messages come from
TASM.EXE's message table, with its shared fragments put back in (02h n stands for fragment n-7)."""
import glob, os, re, struct, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
EXE = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE')
DGROUP = 0x15F60
MSG_TABLE, MSG_COUNT = 0xA62, 152


def messages():
    d = open(EXE, 'rb').read()
    img = d[struct.unpack_from('<H', d, 8)[0] * 16:]
    raw = []
    for k in range(MSG_COUNT):
        o = DGROUP + struct.unpack_from('<H', img, DGROUP + MSG_TABLE + 2 * k)[0]
        raw.append(img[o:img.index(b'\0', o)])

    def expand(b):
        out = ''; i = 0
        while i < len(b):
            if b[i] == 2:
                out += expand(raw[b[i + 1] - 7]); i += 2     # 02h n: fragment n-7
            else:
                out += chr(b[i]); i += 1
        return out
    return [expand(b) for b in raw]


# the error reporter and the routines that pass CX (or AX) on to it
REPORTERS = r'(?:ERROR_REPORT\w*)'


def main():
    lo = int(sys.argv[1], 16) if len(sys.argv) > 1 else 0
    hi = int(sys.argv[2], 16) if len(sys.argv) > 2 else 0xFFFFF
    msgs = messages()
    lines = []
    for f in sorted(glob.glob(os.path.join(R, 'src', '*.ASM'))):
        lines += [l.rstrip('\n') for l in open(f, encoding='latin1')]
    code = '\n'.join(l.split(';')[0] for l in lines)
    starts = [k for k, l in enumerate(lines) if re.match(r'^[A-Za-z_]\w*:', l)]
    for n, k in enumerate(starts):
        m = re.match(r'^L([0-9A-F]{5}):', lines[k])
        if not m or not lo <= int(m.group(1), 16) <= hi:
            continue
        lab = 'L' + m.group(1)
        end = starts[n + 1] if n + 1 < len(starts) else len(lines)
        body = lines[k:end]
        refs = len(re.findall(r'\b%s\b' % lab, code)) - 1
        errs = []
        for j, l in enumerate(body):
            if re.search(r'(call|jmp)\s+(far ptr )?' + REPORTERS, l):
                for p in body[max(0, j - 3):j][::-1]:
                    c = re.match(r'\s+mov\s+(?:cx|ax), ([0-9A-F]+)h?\s', p)   # ERROR_REPORT_AX takes AX
                    if c:
                        e = (int(c.group(1), 16) & 0x7FF) + 8   # the reporter reads [n*2+0A72h]
                        errs.append(msgs[e] if e < len(msgs) else '#%X' % e)
                        break
        print('== %s refs=%d lines=%d%s' % (lab, refs, len(body),
              (' errors: ' + ' | '.join(sorted(set(errs)))) if errs else ''))
        shown = [re.sub(r'\s*;@[0-9A-F]{5}$', '', l).replace('\t', ' ').strip()
                 for l in body[1:14]]
        print('   ' + body[0].split(';')[0].replace('\t', ' ') + ' | ' + ' | '.join(shown)[:600])


if __name__ == '__main__':
    main()
