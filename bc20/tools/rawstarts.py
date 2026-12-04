"""rawstarts.py OUT.json SEGMENT_RANGES ASM...: the start of each run of raw bytes in code.

A generated draft writes what the generator did not reach as raw `db` lines (no instruction
comment). In a program written in assembler (TASM, TLINK) such a run in a code segment is
nearly always code that only a table or a computed jump reaches. This lists the address each
such run starts at, for a spec's ENTRIES, so that the generator traces from there; genloop.py
then writes back as bytes whatever does not assemble to the same bytes.

SEGMENT_RANGES is lo-hi[,lo-hi...] in hex: the code segments' addresses. Runs of text (four
fifths printable), and runs of one byte, are left out, and a run's leading alignment pads
(00h, 90h) are skipped: decoding from a pad would misread the routine after it. Not for
compiled C: BCC puts switch tables in the code segment."""
import json, re, sys

MARK = re.compile(r';@([0-9A-F]{5})\s*$')


def raw(l):
    if not re.match(r'^\S*\s+db\s', l): return False
    rest = re.sub(r"'[^']*'", "''", l)
    rest = re.sub(r';@[0-9A-F]{5}\s*$', '', rest)
    return ';' not in rest


def starts(files, ranges, image):
    out = []
    for f in files:
        L = open(f, encoding='latin1').read().split('\n')
        for k, l in enumerate(L):
            m = MARK.search(l)
            if not m or not raw(l): continue
            if k and raw(L[k - 1]) and not MARK.search(L[k - 1]): continue   # inside a run
            if k and raw(L[k - 1]) and MARK.search(L[k - 1]): continue       # a run goes on
            a = int(m.group(1), 16)
            if not any(lo <= a < hi for lo, hi in ranges): continue
            # its end: the next marked line that is not raw
            e = None
            for j in range(k + 1, len(L)):
                mm = MARK.search(L[j])
                if mm and not raw(L[j]): e = int(mm.group(1), 16); break
            # alignment pads (00h, 90h) come before a routine: start after them
            while e is not None and a < e and image[a] in (0x00, 0x90): a += 1
            if e is None or e - a < 2: continue
            if sum(32 <= c < 127 for c in image[a:e]) / (e - a) >= 0.8: continue
            out.append(a)
    return out


if __name__ == '__main__':
    sys.path.insert(0, __file__.rsplit('/', 1)[0])
    import libscan
    out, rng, exe = sys.argv[1], sys.argv[2], sys.argv[3]
    ranges = [tuple(int(x, 16) for x in r.split('-')) for r in rng.split(',')]
    json.dump(starts(sys.argv[4:], ranges, libscan.load_image(exe)), open(out, 'w'))
