"""BCX.OVY and the DOS program that TLINK wrote for it, one made from the other.

    ../../.venv/bin/python tools/dosform.py to-dos OUT.EXE              the DOS program behind BCX.OVY
    ../../.venv/bin/python tools/dosform.py to-ovy PROGRAM.EXE OUT.OVY  a linked program in the YO format, by ../tools/mz2yo.py
    ../../.venv/bin/python tools/dosform.py test                        there and back must give BCX.OVY

A paragraph of the DOS program is a selector in BCX.OVY. The rule (measured, without exception): row I of TLINK's table of segments has the pair I+1 of
descriptors, at the row's paragraph and with the row's end less 1 as limit. A paragraph becomes the selector of the last row that begins there, with 0Fh for
code and 7 for data; the last row of all, TLINK's __GHOST__, does not count. Pair 0 is the block of 100h bytes in front of the image.

What BCX.OVY has lost: the list of the places that held a paragraph, and most of the DOS program's header. The places are found again from BC.EXE's list, for
the segments and data that are the same (segments.tsv, dgroup-map.tsv), and from the code for the others (OvyImage). A place that is missed, or one too many, does no harm as long as
the segments stay where they are: the word is the same selector before and after."""
from ovyimage import *
import ideimage, subprocess, tempfile

TABLE_ROW = struct.Struct('<4H')
DOS_HEADER = 0x1C00
STACK_ROW = 389
EFLAGS = 0x3242                                                 # as in the original; the kernel sets its own
GHOST = -1                                                      # the last row


def table_of(d, at, n):
    return [TABLE_ROW.unpack_from(d, at + 8 * i) for i in range(n)]


def selectors(paragraphs, table):
    """{paragraph: selector}; PARAGRAPHS of the rows, whose flags are in TABLE"""
    return {p: (i + 1) * 16 + (15 if r[2] & 1 else 7) for i, (p, r) in enumerate(zip(paragraphs[:GHOST], table[:GHOST]))}


def data_places(o, b, listed, known):
    """the places in DGROUP: BC.EXE's, moved as dgroup-map.tsv says"""
    begin, end = b.dgroup.base - b.hdr, o.dgroup.base - o.hdr
    spans = [(int(r[0], 16), int(r[1], 16), int(r[2])) for r in rows(os.path.join(BCX, 'dgroup-map.tsv'))]
    for f in listed:
        x = f - begin
        if 0 <= x < len(b.dgroup.code):
            y = x + min(spans, key=lambda r: max(r[0] - x, x - r[1], 0))[2]
            if struct.unpack_from('<H', o.dgroup.code, y)[0] in known:
                yield end + y


def places(o):
    """the offsets in the image of all words that hold a paragraph in the DOS program"""
    at, b = set(), ideimage.load(); known = {s.para for s in o.segs}
    count, first = struct.unpack_from('<H', b.d, 6)[0], struct.unpack_from('<H', b.d, 0x18)[0]
    listed = [s * 16 + p for p, s in (struct.unpack_from('<2H', b.d, first + 4 * k) for k in range(count))]
    for old, new, _, _, _, state in rows(os.path.join(BCX, 'segments.tsv')):
        y = o.segs[int(new[3:])]; x = b.segs[int(old[3:])] if old != '-' else None
        if y.flags & 2 or not y.code or y.index in (112, o.dgroup.index, len(o.segs) - 1):
            continue
        if state == 'same' and not x.flags & 2:
            begin = x.base - b.hdr; mine = [f - begin for f in listed if begin <= f < begin + len(x.code)]
        else:
            mine = [r - y.start for r in y.relocs]
        at.update(y.base - o.hdr + k for k in mine if struct.unpack_from('<H', y.code, k)[0] in known)
    moved = set(data_places(o, b, listed, known)); guessed = {f - o.hdr for f in o.rel}
    # what only looks like a far address (a key's code, a colour) stands alone; a real one that BC.EXE does not have is in a table of them
    at.update(moved | {f for f in guessed if (f - 4 in guessed or f + 4 in guessed)})
    at.update(o.segtab - o.hdr + 8 * i for i in range(len(o.segs)))
    out = []
    for k in sorted(at):                                        # of two that overlap the first one
        if not out or k >= out[-1] + 2:
            out.append(k)
    return out


def to_dos(o):
    """the DOS program behind an OvyImage"""
    image = bytearray(o.d[o.hdr:o.end]); table = table_of(o.d, o.segtab, len(o.segs))
    paragraphs = [(o.descriptors[2 * (i + 1)][0] - 0x100) // 16 for i in range(len(table))]
    back = {s: p for p, s in selectors(paragraphs, table).items()}; listed = []
    for k in places(o):
        v = struct.unpack_from('<H', image, k)[0]
        if v in back:
            struct.pack_into('<H', image, k, back[v]); listed.append(k)
    if 0x3E + 4 * len(listed) > DOS_HEADER:
        sys.exit('%d relocations are too many for the header' % len(listed))
    header = bytearray(DOS_HEADER); size = DOS_HEADER + len(image); regs = struct.unpack_from('<14I', o.d, 0x2C)       # DS SS CS ES DI SI BP SP BX DX CX AX flags IP
    struct.pack_into('<14H', header, 0, 0x5A4D, size % 512, (size + 511) // 512, len(listed), DOS_HEADER // 16, 0, 0xFFFF,
                     paragraphs[(regs[1] >> 4) - 1], regs[7], 0, regs[13], paragraphs[(regs[2] >> 4) - 1], 0x3E, 0)
    for i, k in enumerate(listed):
        s = k >> 4; struct.pack_into('<2H', header, 0x3E + 4 * i, k - s * 16, s)
    return bytes(header) + bytes(image) + o.d[o.end:]


def to_ovy(exe, out):
    """write a linked DOS program as OUT, in the YO format"""
    h = struct.unpack_from('<14H', exe, 0); start = h[4] * 16; end = (h[2] - 1) * 512 + h[1] if h[1] else h[2] * 512
    if exe[end:end + 4] != b'FBOV':
        sys.exit('no FBOV block in the program')
    at, n = struct.unpack_from('<2I', exe, end + 8); image = bytearray(exe[start:end]); table = table_of(exe, at, n)
    new = selectors([r[0] for r in table], table); lost = []
    for k in range(h[3]):
        o, s = struct.unpack_from('<2H', exe, h[12] + 4 * k); p = s * 16 + o; v = struct.unpack_from('<H', image, p)[0]
        if v in new:
            struct.pack_into('<H', image, p, new[v])
        else:
            lost.append((p, v))
    if lost:
        print('%d relocated words are the beginning of no segment; the first: %05X has %04X' % (len(lost), *lost[0]))
    descriptors = [(0xFF, 0, k) for k in (0xF2, 0xFA)]
    for r in table:
        descriptors += [((r[1] - 1) & 0xFFFF, r[0] * 16 + 0x100, k) for k in (0xF2, 0xFA)]
    tail = bytearray(0x64 - 0x18)
    for where, value in ((0x2C, 7), (0x30, (STACK_ROW + 1) * 16 + 7), (0x34, new[h[11]]), (0x38, 7), (0x48, h[8]), (0x5C, EFLAGS), (0x60, h[10])):
        struct.pack_into('<I', tail, where - 0x18, value)
    with tempfile.TemporaryDirectory() as t:
        program, layout = os.path.join(t, 'P.EXE'), os.path.join(t, 'YO.PY')
        open(program, 'wb').write(exe[:start] + bytes(image) + exe[end:])
        open(layout, 'w').write('IMAGE_SIZE = %d\nDESCRIPTORS = %r\nHEADER_TAIL = %r\n' % (len(image), descriptors, tail.hex()))
        subprocess.run([sys.executable, os.path.join(ROOT, 'bc20', 'tools', 'mz2yo.py'), layout, program, out], check=True)


def main(a):
    if a[:1] == ['to-dos'] and len(a) == 2:
        open(a[1], 'wb').write(to_dos(load_ovy()))
    elif a[:1] == ['to-ovy'] and len(a) == 3:
        to_ovy(open(a[1], 'rb').read(), a[2])
    elif a == ['test']:
        os.makedirs(os.path.join(BCX, 'build'), exist_ok=True); o = load_ovy(); exe = to_dos(o); out = os.path.join(BCX, 'build', 'roundtrip.ovy'); to_ovy(exe, out); d = open(out, 'rb').read()
        bad = [i for i in range(min(len(d), len(o.d))) if d[i] != o.d[i]]
        print('%d relocations; %d bytes, the original %d; %d differ%s' % (struct.unpack_from('<H', exe, 6)[0], len(d), len(o.d), len(bad), ', the first at %X' % bad[0] if bad else ''))
        return d != o.d
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
