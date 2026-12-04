"""matchstarts.py: carry a decoded draft's instruction starts over to another build of the same
program (TASM.EXE's to TASMX.EXE, TLINK.EXE's core to TLINKX.OVY).

    starts(src_files, exe, target_image, window=14, names=False)

For every line of the draft with an image mark (`;@nnnnn`) that is an instruction or a named
label, the WINDOW bytes of EXE's image from there are looked for in TARGET_IMAGE; bytes under
one of EXE's relocations match anything. Where they occur exactly once, that place is an
instruction start of the other build too. Returns {target address: name or None}; with names,
only labels that are not address labels (Lnnnnn) keep their name.

The result goes to a spec's ENTRIES (and NAMES): the generator traces from there, and decodes
only what the other build's draft had decoded at the same bytes."""
import re, struct

MARK = re.compile(r';@([0-9A-F]{5})\s*$')
LABEL = re.compile(r'^([A-Za-z_@$?][\w@$?]*):?\s')
DATA = re.compile(r'^\S*\s+d[bwd]\s', re.I)


def image_and_relocs(exe):
    d = open(exe, 'rb').read()
    hdr = struct.unpack_from('<H', d, 8)[0] * 16
    n = struct.unpack_from('<H', d, 6)[0]; ro = struct.unpack_from('<H', d, 0x18)[0]
    rel = set()
    for k in range(n):
        o, s = struct.unpack_from('<HH', d, ro + 4 * k)
        rel.update((s * 16 + o, s * 16 + o + 1))
    return d[hdr:], rel


def starts(src_files, exe, target, window=14, names=False):
    img, rel = image_and_relocs(exe)
    found = {}
    for f in src_files:
        for line in open(f, encoding='latin1'):
            m = MARK.search(line)
            if not m or DATA.match(line):
                continue
            a = int(m.group(1), 16)
            pat = b''
            for k in range(window):
                pat += b'.' if a + k in rel else re.escape(img[a + k:a + k + 1])
            hits = [h.start() for h in re.finditer(pat, target, re.S)]
            if len(hits) == 1:
                lab = LABEL.match(line)
                nm = lab.group(1) if lab else None
                if names and nm and (re.match(r'L[0-9A-F]{5}$', nm) or nm.startswith('@@')):
                    nm = None
                found[hits[0]] = nm if names else None
    return found
