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


def carry(src_files, exe, target, window=14):
    """{target address: (name, comment)} for the source's named labels that lie between two
    matched instruction starts at the same distance (so the code between is the same): the
    label's name (not an address label or a local one) and the comment lines just above it."""
    img, rel = image_and_relocs(exe)
    labels = {}; anchors = []
    for f in src_files:
        lines = open(f, encoding='latin1').read().split('\n')
        for k, line in enumerate(lines):
            m = MARK.search(line)
            if not m: continue
            a = int(m.group(1), 16)
            lab = LABEL.match(line)
            if lab and not re.match(r'L[0-9A-F]{5}$', lab.group(1)) and not lab.group(1).startswith('@@'):
                com = []
                j = k - 1
                while j >= 0 and lines[j].startswith(';'):
                    com.insert(0, lines[j][1:].strip()); j -= 1
                labels[a] = (lab.group(1).rstrip(':'), '\n'.join(com) or None)
            if DATA.match(line): continue
            pat = b''.join(b'.' if a + k2 in rel else re.escape(img[a + k2:a + k2 + 1]) for k2 in range(window))
            hits = [h.start() for h in re.finditer(pat, target, re.S)]
            if len(hits) == 1:
                anchors.append((a, hits[0]))
    anchors.sort()
    out = {}
    for (a0, t0), (a1, t1) in zip(anchors, anchors[1:]):
        if t1 - a1 != t0 - a0 or a1 - a0 > 0x400: continue
        for a in [x for x in labels if a0 <= x < a1]:
            out[a + t0 - a0] = labels[a]
    return out


def _shape(md, img, a, n):
    """the shapes of the n instructions from a: mnemonic and operands with every number masked"""
    out = []; base = a
    for _ in range(n):
        i = next(md.disasm(img[a:a + 16], a), None)
        if i is None: return None
        out.append(i.mnemonic + ' ' + re.sub(r'0x[0-9a-f]+|\b\d+\b', '#', i.op_str))
        if i.mnemonic in ('ret', 'retf', 'jmp', 'iret') and len(out) < 3: return None
        a += i.size
    return '|'.join(out)


def carry_by_shape(src_files, exe, target, cache, n=10):
    """{target address: (name, comment)}: each named label of the source whose next n instructions,
    numbers masked, have the same shape at exactly one place of the target (built for another
    mode, its offsets and displacements differ). The result is cached in the file CACHE, keyed by
    the source text."""
    import capstone, hashlib, json, os
    key = hashlib.sha1(b''.join(open(f, 'rb').read() for f in src_files) + target).hexdigest()
    if os.path.exists(cache):
        c = json.load(open(cache))
        if c.get('key') == key:
            return {int(k): tuple(v) for k, v in c['map'].items()}
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16)
    img, rel = image_and_relocs(exe)
    labels = {}
    for f in src_files:
        lines = open(f, encoding='latin1').read().split('\n')
        for k, line in enumerate(lines):
            m = MARK.search(line); lab = LABEL.match(line)
            if not m or not lab or DATA.match(line): continue
            nm = lab.group(1).rstrip(':')
            if re.match(r'L[0-9A-F]{5}$', nm) or nm.startswith('@@'): continue
            com = []; j = k - 1
            while j >= 0 and lines[j].startswith(';'):
                com.insert(0, lines[j][1:].strip()); j -= 1
            labels[int(m.group(1), 16)] = (nm, '\n'.join(com) or None)
    want = {}
    for a in labels:
        s = _shape(md, img, a, n)
        if s: want.setdefault(s, []).append(a)
    want = {s: v[0] for s, v in want.items() if len(v) == 1}
    seen = {}
    for t in range(len(target)):
        s = _shape(md, target, t, n)
        if s in want:
            seen.setdefault(s, []).append(t)
    out = {v[0]: labels[want[s]] for s, v in seen.items() if len(v) == 1}
    json.dump({'key': key, 'map': {str(k): list(v) for k, v in out.items()}}, open(cache, 'w'))
    return out


def carry_names_by_shape(names, exe, target, cache, n=10):
    """the same as carry_by_shape for a program without assembler source: NAMES maps its image
    addresses to names (from a symbol list); {target address: (name, None)}."""
    import capstone, hashlib, json, os
    key = hashlib.sha1(repr(sorted(names.items())).encode() + target).hexdigest()
    if os.path.exists(cache):
        c = json.load(open(cache))
        if c.get('key') == key:
            return {int(k): tuple(v) for k, v in c['map'].items()}
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16)
    img, rel = image_and_relocs(exe)
    want = {}
    for a, nm in names.items():
        s = _shape(md, img, a, n)
        if s: want.setdefault(s, []).append(a)
    want = {s: v[0] for s, v in want.items() if len(v) == 1}
    seen = {}
    for t in range(len(target)):
        s = _shape(md, target, t, n)
        if s in want: seen.setdefault(s, []).append(t)
    out = {v[0]: (names[want[s]], None) for s, v in seen.items() if len(v) == 1}
    json.dump({'key': key, 'map': {str(k): list(v) for k, v in out.items()}}, open(cache, 'w'))
    return out
