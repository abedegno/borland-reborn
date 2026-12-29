"""tlinkx_link.py: TLINKX.OVY's link: TLINK's C (the demangler, the run-time routines) and
TLINKX's protected-mode heap (../tlpm/) with the assembler, called by build.py.

TLINKX.OVY is TLINK 4.0 rebuilt as a protected-mode program. After its core (TLINKX.ASM) come
the objects TLINK.EXE has after its own core, in the same order: _TEXT (F_LXMUL from CL.LIB,
OVRHP from OVERLAY.LIB, STUB40), SETJMP, UNMANGLE, the seven run-time routines and CHARCASE,
all as TLINK.EXE has them, and then the heap (CODE2), compiled for protected mode, with the
heap's assembler (OVREXMEM.ASM) after EXTBANK.

Inputs, all in the tree:
  tlinkx/objects.csv   every object, in address order: stem, source (tlink:<file under
                       ../tlink/src>, tlpm:<file under ../tlpm/src>, lib:<library>), image
                       address ('-' for a data module), segment
  tlinkx/symbols.tsv   SEL (a selector), CODE (the image address of a name another object
                       calls, for the heap's statics) and DS (three offsets outside DGROUP)
  src/ovy/tlinkx/LINK.LST   the link order: ASM modules (src/ovy/tlinkx/*.ASM), CORE modules
                       (../tlink/src/core/*.ASM, with /dTLINKX) and OBJ objects

Each object goes in its own segment at its address, byte-aligned as in TLINK.EXE, so TLINK gives
it the frame (paragraph) the original's descriptors show. The binding tool that made the YO
file turned each segment value into a selector; convert() does that for each object:
  - its own _DATA and _BSS (UNMANGLE.C's) go into DGROUP with it; data references stay
    fixups, so TLINK places them against the publics of the data modules (tlink's HEAPHEAD and
    CTYPE, made class CODE by reclass(), and src/ovy/tlinkx/HEAPDATA.ASM); only the three names
    of the overlay data segment take their offsets from symbols.tsv;
  - a segment value is a selector: DGROUP's (SEL DGROUP), a name's from symbols.tsv, or the
    code selector of the segment a far call lands in;
  - a far pointer keeps its offset as a fixup for TLINK and gets its selector here, so the link
    itself places every function a far call names;
  - near calls and the offsets of code labels stay fixups, resolved by TLINK.
Names symbols.tsv lists as CODE inside an object become publics of it (most heap functions are
static in their sources, as in BCCX's).
"""
import csv, os, struct, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
BC20 = os.path.join(R, '..')
sys.path.insert(0, os.path.join(BC20, 'bcc', 'tools'))
import omfedit as omf
sys.path.insert(0, os.path.join(R, 'tools'))
from bccx_link import fixups
import ovylayout
from tlinkx_ovy import SEGMENTS
STARTS = []        # (address, segment) of each object of tlinkx/objects.csv


def code_selector(addr):
    """the code selector of the segment this original image address is in: the segment of the
    object at or below it in tlinkx/objects.csv, as tools/tlinkx_ovy.py's SEGMENTS gives it
    (the selectors are fixed; the addresses are the original's, as in the tables)"""
    if not STARTS:
        STARTS.extend((int(r['start'], 16), r['segment']) for r in tables()[0] if r['start'] != '-')
    best = None
    for start, segment in STARTS:
        if start <= addr: best = segment
    if best is None: raise ValueError('no code selector for %05X' % addr)
    return ovylayout.selector_of(SEGMENTS, best)


def tables():
    rows = list(csv.DictReader(open(os.path.join(R, 'tlinkx', 'objects.csv'))))
    sym = {'DS': {}, 'SEL': {}, 'CODE': {}}
    for l in open(os.path.join(R, 'tlinkx', 'symbols.tsv')):
        if l.startswith('#') or not l.strip(): continue
        n, kind, v = l.split()
        sym[kind][n] = int(v, 16)
    return rows, sym


def convert(path, row, sym, frames):
    """the object at path, converted for TLINKX's link: (records, end address)"""
    rec = omf.read(path)
    externs = omf.externs(rec); segs = omf.segments(rec); groups = omf.groups(rec)
    ci = next(i + 1 for i, s in enumerate(segs) if s[1] == 'CODE')
    images = {1: bytearray(omf.code_image(rec, ci)[0])}
    # its own _DATA and _BSS (UNMANGLE.C's) go into DGROUP: segments 2 and 3 of the new object
    own = {ci: 1}
    lengths = {1: len(images[1]), 2: 0, 3: 0}
    for i, s in enumerate(segs, 1):
        if s[0] in ('_DATA', '_BSS'):
            k = 2 if s[0] == '_DATA' else 3
            own[i] = k; lengths[k] = s[2]
            if k == 2: images[2] = bytearray(omf.code_image(rec, i)[0]).ljust(s[2], b'\0')
    stem = row['stem']; start = int(row['start'], 16); end = start + lengths[1]
    publics = [(n, of) for n, s, of in omf.publics(rec) if s == ci]
    ds, sel, code = sym['DS'], sym['SEL'], sym['CODE']
    keep = []      # (segment, offset, location, M, frame, target, displacement)

    def word(k, off): return images[k][off] | images[k][off + 1] << 8
    def put(k, off, v): images[k][off:off + 2] = struct.pack('<H', v & 0xFFFF)
    def where(name):
        if name in code: return code[name]
        if name in frames: return frames[name]
        raise ValueError('%s: no address for %s (add it to tlinkx/symbols.tsv as CODE)' % (stem, name))

    for seg, off, loc, M, fm, fi, tm, ti, disp in fixups(rec):
        k = own.get(seg)
        if k is None: raise ValueError('%s: a fixup in segment %d' % (stem, seg))
        name = externs[ti - 1] if tm == 2 else None
        target = ('E', name) if tm == 2 else ('S', own[ti]) if tm == 0 and ti in own else None
        dgroup_frame = fm == 1 and groups[fi - 1] == 'DGROUP'
        if loc == 1 and M == 1 and name in ds:
            # a name outside DGROUP (the overlay data's): its offset from symbols.tsv
            put(k, off, ds[name] + disp + word(k, off))
        elif loc == 1 and dgroup_frame and target:
            keep.append((k, off, 1, M, ('G',), target, disp))
        elif loc == 2:
            if tm == 1 and groups[ti - 1] == 'DGROUP' or (target and target[0] == 'S' and target[1] > 1): v = sel['DGROUP']
            elif name in sel: v = sel[name]
            elif name: v = code_selector(where(name))
            elif target == ('S', 1): v = code_selector(start)
            else: raise ValueError('%s: segment fixup at +%X' % (stem, off))
            put(k, off, v)
        elif loc == 3 and target:
            # far pointer: the selector here, the offset a fixup for TLINK
            put(k, off + 2, code_selector(where(name)) if name else code_selector(start))
            keep.append((k, off, 1, 1, ('T',), target, disp))
        elif loc == 1 and M == 0 and tm == 2:
            keep.append((k, off, 1, 0, ('T',), target, disp))
        elif loc == 1 and fm == 0 and own.get(fi) == 1 and target:
            keep.append((k, off, 1, M, ('S', 1), target, disp))
        elif loc == 1 and fm == 5 and target:
            keep.append((k, off, 1, M, ('T',), target, disp))
        else:
            raise ValueError('%s: fixup kind %d/%d/%d at +%X' % (stem, loc, fm, tm, off))

    # emit: THEADR, LNAMES, SEGDEF (its code, _DATA, _BSS), GRPDEF, EXTDEF, PUBDEF, LEDATA+FIXUPP, MODEND
    out = [rec[0]]
    out.append((0x96, b''.join(bytes([len(n)]) + n.encode() for n in (row['segment'], 'CODE', '_DATA', '_BSS', 'DGROUP'))))
    for k, align, nm in ((1, 0x20, 1), (2, 0x40, 3), (3, 0x40, 4)):
        out.append((0x98, bytes([align | 0x08]) + lengths[k].to_bytes(2, 'little') + omf.put_index(nm) + omf.put_index(2) + omf.put_index(1)))
    out.append((0x9A, omf.put_index(5) + b'\xff' + omf.put_index(2) + b'\xff' + omf.put_index(3)))
    exts = sorted({x[5][1] for x in keep if x[5][0] == 'E'})
    if exts: out.append((0x8C, b''.join(bytes([len(n)]) + n.encode() + b'\x00' for n in exts)))
    have = {n for n, of in publics}
    for n, a in code.items():
        if start <= a < end and n not in have and '@' not in n: publics.append((n, a - start)); have.add(n)
    if publics:
        out.append((0x90, omf.put_index(0) + omf.put_index(1) + b''.join(
            bytes([len(n)]) + n.encode() + of.to_bytes(2, 'little') + b'\x00' for n, of in publics)))
    for k in sorted(images):
        image = images[k]; pos = 0
        while pos < len(image):
            n = min(1000, len(image) - pos)
            for x in keep:
                if x[0] == k and x[1] < pos + n < x[1] + 2: n = x[1] - pos
            out.append((0xA0, omf.put_index(k) + pos.to_bytes(2, 'little') + bytes(image[pos:pos + n])))
            subs = b''
            for _, off, loc, M, frame, target, disp in sorted(x for x in keep if x[0] == k and pos <= x[1] < pos + n):
                rel = off - pos
                fd = {'S': 0, 'G': 1, 'T': 5}[frame[0]] << 4 | (2 if target[0] == 'E' else 0)
                d = bytes([0x80 | M << 6 | loc << 2 | rel >> 8, rel & 0xFF, fd])
                if frame[0] == 'S': d += omf.put_index(frame[1])
                if frame[0] == 'G': d += omf.put_index(1)
                d += omf.put_index(exts.index(target[1]) + 1 if target[0] == 'E' else target[1])
                subs += d + disp.to_bytes(2, 'little')
            if subs: out.append((0x9C, subs))
            pos += n
    out.append((0x8A, b'\x00'))
    return out, end


def reclass(path):
    """a data module of tlink's (HEAPHEAD, CTYPE) with its classes made CODE, so that TLINK keeps
    its segments where TLINKX.ASM declares DGROUP"""
    records = []
    for kind, body in omf.read(path):
        if kind == 0x96:
            names = []; j = 0
            while j < len(body): names.append(body[j + 1:j + 1 + body[j]].decode()); j += 1 + body[j]
            body = b''.join(bytes([len(n)]) + n.encode() for n in ('CODE' if n in ('DATA', 'BSS') else n for n in names))
        records.append((kind, body))
    return records


def compile_objects(rows, out):
    """compile every object from source with exhume's build (DOS), or take it from Borland's
    library; returns {stem: object path}"""
    sys.path.insert(0, os.path.join(BC20, '..', 'exhume', 'tools'))
    sys.path.insert(0, os.path.join(BC20, '..', 'scripts'))
    import config, build
    import interim_rtl as rtl
    paths = {}
    for project, toml in (('tlink', os.path.join(BC20, 'tlink', 'exhume.toml')),
                          ('tlpm', os.path.join(R, 'tlpm', 'exhume.toml'))):
        cfg = config.load(toml)
        cfg.build = os.path.join(out, project); os.makedirs(cfg.build, exist_ok=True)
        root = os.path.dirname(toml)
        srcs = [os.path.join(root, 'src', r['source'].split(':', 1)[1]) for r in rows if r['source'].startswith(project + ':')]
        build.build(cfg, srcs)
        for s in srcs:
            st = cfg.stem(s); p = cfg.obj(st)
            if not os.path.exists(p):
                sys.exit('tlinkx_link: %s did not compile (%s)' % (st, os.path.join(cfg.build, st, 'BUILD.LOG')))
            paths[st] = p
    lib = os.path.join(rtl.toolchains(R), 'BC20', 'LIB')
    os.makedirs(os.path.join(out, 'lib'), exist_ok=True)
    for r in rows:
        if not r['source'].startswith('lib:'): continue
        for n, data in rtl.lib_modules(os.path.join(lib, r['source'][4:])):
            if n == r['stem']:
                p = os.path.join(out, 'lib', n + '.OBJ'); open(p, 'wb').write(data); paths[n] = p; break
        else:
            sys.exit('tlinkx_link: %s has no module %s' % (r['source'][4:], r['stem']))
    return paths


def prepare(work):
    """compile and convert every object into work/obj; returns the link order (kind, name, path)"""
    rows, sym = tables()
    objs = compile_objects(rows, os.path.join(work, 'compile'))
    od = os.path.join(work, 'obj'); os.makedirs(od, exist_ok=True)
    # the address of every public of the objects, for the selectors of far calls
    frames = {}
    for r in rows:
        if r['start'] == '-': continue
        for n, s, of in omf.publics(omf.read(objs[r['stem']])): frames[n] = int(r['start'], 16) + of
    converted = {}
    for r in rows:
        if r['start'] == '-': records = reclass(objs[r['stem']])
        else: records, end = convert(objs[r['stem']], r, sym, frames)
        p = os.path.join(od, r['stem'] + '.OBJ'); omf.write(records, p); converted[r['stem']] = p
    order = []
    src = os.path.join(R, 'src', 'ovy', 'tlinkx')
    for l in open(os.path.join(src, 'LINK.LST')):
        if not l.strip() or l.startswith('#'): continue
        kind, name = l.split()
        path = converted[name] if kind == 'OBJ' else os.path.join(src, name + '.ASM')
        if kind == 'CORE' and not os.path.exists(path): path = os.path.join(BC20, 'tlink', 'src', 'core', name + '.ASM')
        order.append((kind, name, path))
    return order
