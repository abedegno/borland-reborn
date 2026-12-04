"""libscan.py EXE LIB|OBJ...: find the library modules an EXE was linked with, and where.

For every module of the given libraries (and plain objects), each segment of class CODE is
looked for in the EXE's load image: its bytes must match wherever no fixup writes. Prints one
line per match, address, length, module and segment, in address order.

As a module: scan(exe, libs) gives [(address, length, module, segment, matches)], and
publics(exe, libs) gives {address: public name} for the matched modules' code, preferring the
plain name where a library has a module under two names (MEMCPY and FMEMCPY hold the same
code; TLINK links the first, so a draft must name memcpy, not _fmemcpy)."""
import os, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'exhume', 'tools'))
import omf


def load_image(exe):
    d = open(exe, 'rb').read()
    return d[struct.unpack_from('<H', d, 8)[0] * 16:]


def modules(path):
    """(name, segs, data, mask, raw module bytes) for each module of a .LIB or one .OBJ"""
    d = open(path, 'rb').read()
    if not path.upper().endswith('.LIB'):
        r = omf.module_masked(d)
        yield r[:4] + (d,)
        return
    page = struct.unpack_from('<H', d, 1)[0] + 3
    p = page
    while p < len(d) and d[p] == 0x80:
        r = omf.module_masked(d, p)
        yield r[:4] + (d[p:r[4]],)
        p = ((r[4] + page - 1) // page) * page


def find(img, code, mask):
    """every place in IMG where CODE matches outside MASK, anchored on its longest unmasked run"""
    best = (0, 0); i = 0
    while i < len(code):
        if mask[i]:
            i += 1; continue
        j = i
        while j < len(code) and not mask[j]:
            j += 1
        if j - i > best[1] - best[0]:
            best = (i, j)
        i = j
    a, b = best
    if b - a < 6:
        return []
    hits = []; p = img.find(bytes(code[a:b]))
    while p >= 0:
        s = p - a
        if s >= 0 and s + len(code) <= len(img) and all(mask[k] or img[s + k] == code[k] for k in range(len(code))):
            hits.append(s)
        p = img.find(bytes(code[a:b]), p + 1)
    return hits


def scan(exe, libs):
    img = load_image(exe); out = []
    for lib in libs:
        for name, segs, data, mask, _ in modules(lib):
            for k, (sn, cn, ln) in enumerate(segs, 1):
                if cn == 'CODE' and ln >= 8:
                    h = find(img, data[k], mask[k])
                    if h:
                        out.append((h[0], ln, name, sn, len(h)))
    return sorted(out)


def publics(exe, libs):
    base = {}
    for a, ln, name, sn, n in scan(exe, libs):
        if sn == '_TEXT':
            base.setdefault(name, a)
    names = {}
    for lib in libs:
        for name, segs, data, mask, raw in modules(lib):
            if name not in base:
                continue
            for pn, (si, off) in omf.publics(raw).items():
                if si and segs[si - 1][0] == '_TEXT':
                    names[base[name] + off] = pn      # the module's last public at an address
    # the plain name in place of the far-model alias (_fmemcpy -> _memcpy)
    return {a: ('_' + n[3:] if n.startswith('__f') else n) for a, n in names.items()}


if __name__ == '__main__':
    for row in scan(sys.argv[1], sys.argv[2:]):
        print('%05X %5X %-12s %-14s x%d' % row)
