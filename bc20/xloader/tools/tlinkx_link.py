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
                       address, segment
  tlinkx/symbols.tsv   DS (a data offset), SEL (a selector) and CODE (the image address of a
                       name another object calls, for the heap's statics)
  src/ovy/tlinkx/LINK.LST   the link order: ASM modules (src/ovy/tlinkx/*.ASM) and OBJ objects

Each object goes in its own segment at its address, byte-aligned as in TLINK.EXE, so TLINK gives
it the frame (paragraph) the original's descriptors show. The binding tool that made the YO
file turned each segment value into a selector; convert() does that for each object:
  - a data offset (framed by DGROUP, or by anything for a name symbols.tsv lists as DS) gets
    its value from symbols.tsv, and UNMANGLE.C's own _DATA and _BSS are where symbols.tsv puts
    them (the bytes of the data segment are TLINKX.ASM's);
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
from tlinkx_ovy import DESCRIPTORS


def code_selector(addr):
    """the code selector whose segment frame holds this image address: the code descriptor
    with the highest base at or below it (base = frame + 100h)"""
    best = None
    for i, (limit, base, access) in enumerate(DESCRIPTORS):
        if access == 0xFA and 0 < base - 0x100 <= addr <= base - 0x100 + limit:
            if best is None or base > DESCRIPTORS[best][1]: best = i
    if best is None: raise ValueError('no code selector for %05X' % addr)
    return best * 8 | 7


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
    image, _ = omf.code_image(rec, ci)
    image = bytearray(image)
    stem = row['stem']; start = int(row['start'], 16); end = start + len(image)
    publics = [(n, of) for n, s, of in omf.publics(rec) if s == ci]
    ds, sel, code = sym['DS'], sym['SEL'], sym['CODE']
    keep = []      # (kind, offset, location, name, displacement)

    def word(off): return image[off] | image[off + 1] << 8
    def put(off, v): image[off:off + 2] = struct.pack('<H', v & 0xFFFF)
    def where(name):
        if name in code: return code[name]
        if name in frames: return frames[name]
        raise ValueError('%s: no address for %s (add it to tlinkx/symbols.tsv as CODE)' % (stem, name))

    for seg, off, loc, M, fm, fi, tm, ti, disp in fixups(rec):
        if seg != ci: continue      # fixups in the object's own data: its data is TLINKX.ASM's
        name = externs[ti - 1] if tm == 2 else None
        tseg = segs[ti - 1][0] if tm == 0 else None
        dgroup_frame = fm == 1 and groups[fi - 1] == 'DGROUP'
        if loc == 1 and M == 1 and name in ds:
            put(off, ds[name] + disp + word(off))
        elif loc == 1 and M == 1 and dgroup_frame and tm == 0 and tseg in ('_DATA', '_BSS'):
            put(off, ds['%s@%s' % (stem, tseg)] + disp + word(off))
        elif loc == 1 and M == 1 and dgroup_frame:
            raise ValueError('%s: data name %s is not in symbols.tsv' % (stem, name))
        elif loc == 2:
            if tm == 1 and groups[ti - 1] == 'DGROUP' or tseg in ('_DATA', '_BSS'): v = sel['DGROUP']
            elif name in sel: v = sel[name]
            elif name: v = code_selector(where(name))
            elif tm == 0 and ti == ci: v = code_selector(start)
            else: raise ValueError('%s: segment fixup at +%X' % (stem, off))
            put(off, v)
        elif loc == 3:
            # far pointer: the selector here, the offset a fixup for TLINK
            put(off + 2, code_selector(where(name)) if name else code_selector(start))
            if name: keep.append(('ext', off, 1, name, disp))
            elif tm == 0 and ti == ci: keep.append(('self', off, 1, None, disp))
            else: raise ValueError('%s: far fixup at +%X' % (stem, off))
        elif loc == 1 and M == 0 and tm == 2:
            keep.append(('near', off, loc, name, disp))
        elif loc == 1 and M == 1 and fm == 0 and fi == ci and tm == 2:
            keep.append(('csref', off, loc, name, disp))
        elif loc == 1 and M == 1 and fm == 5 and tm == 2:
            keep.append(('ext', off, loc, name, disp))
        elif loc == 1 and tm == 0 and ti == ci:
            keep.append(('self', off, loc, None, disp))
        else:
            raise ValueError('%s: fixup kind %d/%d/%d at +%X' % (stem, loc, fm, tm, off))

    # emit: THEADR, LNAMES, SEGDEF, EXTDEF, PUBDEF, LEDATA+FIXUPP, MODEND
    out = [rec[0]]
    out.append((0x96, b''.join(bytes([len(n)]) + n.encode() for n in (row['segment'], 'CODE'))))
    out.append((0x98, bytes([0x20 | 0x08]) + len(image).to_bytes(2, 'little') + omf.put_index(1) + omf.put_index(2) + omf.put_index(1)))
    exts = sorted({k[3] for k in keep if k[0] in ('ext', 'near', 'csref')})
    if exts: out.append((0x8C, b''.join(bytes([len(n)]) + n.encode() + b'\x00' for n in exts)))
    have = {n for n, of in publics}
    for n, a in code.items():
        if start <= a < end and n not in have and '@' not in n: publics.append((n, a - start)); have.add(n)
    if publics:
        out.append((0x90, omf.put_index(0) + omf.put_index(1) + b''.join(
            bytes([len(n)]) + n.encode() + of.to_bytes(2, 'little') + b'\x00' for n, of in publics)))
    pos = 0
    while pos < len(image):
        n = min(1000, len(image) - pos)
        for k in keep:
            if k[1] < pos + n < k[1] + 2: n = k[1] - pos
        out.append((0xA0, omf.put_index(1) + pos.to_bytes(2, 'little') + bytes(image[pos:pos + n])))
        subs = b''
        for kind, off, loc, name, disp in sorted(k for k in keep if pos <= k[1] < pos + n):
            rel = off - pos
            locat = 0x80 | (0 if kind == 'near' else 0x40) | (loc << 2) | (rel >> 8)
            d = disp.to_bytes(2, 'little')
            if kind in ('ext', 'near'):
                subs += bytes([locat, rel & 0xFF, 0x52]) + omf.put_index(exts.index(name) + 1) + d
            elif kind == 'csref':
                subs += bytes([locat, rel & 0xFF, 0x02]) + omf.put_index(1) + omf.put_index(exts.index(name) + 1) + d
            else:
                subs += bytes([locat, rel & 0xFF, 0x50]) + omf.put_index(1) + d
        if subs: out.append((0x9C, subs))
        pos += n
    out.append((0x8A, b'\x00'))
    return out, end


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
        for n, s, of in omf.publics(omf.read(objs[r['stem']])): frames[n] = int(r['start'], 16) + of
    converted = {}
    for r in rows:
        records, end = convert(objs[r['stem']], r, sym, frames)
        p = os.path.join(od, r['stem'] + '.OBJ'); omf.write(records, p); converted[r['stem']] = p
    order = []
    src = os.path.join(R, 'src', 'ovy', 'tlinkx')
    for l in open(os.path.join(src, 'LINK.LST')):
        if not l.strip() or l.startswith('#'): continue
        kind, name = l.split()
        order.append((kind, name, converted[name] if kind == 'OBJ' else os.path.join(src, name + '.ASM')))
    return order
