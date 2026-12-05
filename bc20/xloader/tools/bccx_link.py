"""bccx_link.py: BCCX.OVY's link: BCC's C (and its run-time assembler) with BCCX's own
assembler, called by build.py.

BCCX.OVY is BCC.EXE's compiler rebuilt as a protected-mode program, so most of it is the same
objects as BCC.EXE.  This compiles them from source, turns each into an object for BCCX's link,
assembles the rest, links the lot with TLINK 4.0 and writes the YO file.

Inputs, all in the tree:
  bccx/objects.csv   every object taken from source, in address order: stem, source
                     (bcc: ../bcc/src as BCC.EXE has it; bccx: the same C with BCCX's
                     STACK_FLOOR and DS_NUM, see ../bcc/src/include/BUILD.H; pm: pm/src),
                     image address, segment, alignment, group, code frame
  bccx/symbols.tsv   the addresses objects name: DS (an offset in DGROUP) or CODE (an image
                     address of a label in code)
  bccx/externs.tsv   far references an object makes under another name: a call into another
                     overlay goes to that function's entry thunk (OV@name, which TLINK's /o
                     names for itself), a function reached through a second selector is
                     name_selector
  src/ovy/bccx/LINK.LST   the link order: assembler modules (src/ovy/bccx/*.ASM), objects,
                     and the data segment (DATA: ../bcc/src/data/DGROUP.ASM, data_segment())

How an object becomes one of BCCX's (convert()):
  - a data reference (an offset framed by DGROUP or _DATA) gets its DS address from
    symbols.tsv; a segment reference to DGROUP or to a data name gives DGROUP_SELECTOR (STUBS.ASM)
  - a far call to the object's own code: in an overlay, the near call TLINK's /o makes of it
    (nop, push cs, call); in resident code, a far call through the code's selector
    (name_selector, STUBS.ASM)
  - a far call to another function: its entry point in STUBS.ASM (selector:offset), or, in an
    overlay, a near call when the function is in the same overlay
  - near calls and offsets of code labels stay fixups, resolved by TLINK
  - the code segment is named and aligned as objects.csv says, in its group when it has one;
    _DATA and _BSS (empty) go
  - names from symbols.tsv that fall inside the object become publics of it
"""
import csv, os, re, shutil, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
BC20 = os.path.join(R, '..')
sys.path.insert(0, os.path.join(BC20, 'bcc', 'tools'))
import omfedit as omf
sys.path.insert(0, os.path.join(R, 'tools'))
from bccx_ovy import DESCRIPTORS

RESIDENT_END = 0xB400      # resident code ends here; the thunk segments and tables follow
DEFINES = '#define STACK_FLOOR 0x912C\n#define DS_NUM(a) ((a)+0x20)\n'


# ---- reading OMF fixups ----

def fixups(records):
    """(segment index, offset, location, M, frame method, frame index, target method,
    target index, displacement) for each FIXUPP subrecord, threads resolved"""
    last = None; threads = {}
    for kind, body in records:
        if kind == 0xA0:
            seg, j = omf.index(body, 0); last = (seg, body[j] | body[j + 1] << 8)
        elif kind == 0xA2:
            last = None
        elif kind == 0x9C:
            j = 0
            while j < len(body):
                b = body[j]
                if not b & 0x80:
                    method = (b >> 2) & 7; frame = b & 0x40; j += 1; ix = None
                    if (frame and method < 3) or not frame: ix, j = omf.index(body, j)
                    threads[('F' if frame else 'T', b & 3)] = (method, ix); continue
                locat = (b << 8) | body[j + 1]; j += 2
                fd = body[j]; j += 1
                if fd & 0x80: fm, fi = threads[('F', (fd >> 4) & 3)]
                else:
                    fm = (fd >> 4) & 7; fi = None
                    if fm < 3: fi, j = omf.index(body, j)
                if fd & 0x08:
                    tm, ti = threads[('T', fd & 3)]; tm = tm & 3
                else:
                    tm = fd & 3; ti, j = omf.index(body, j)
                disp = 0
                if not fd & 0x04: disp = body[j] | body[j + 1] << 8; j += 2
                yield (last[0], last[1] + (locat & 0x3FF), (locat >> 10) & 0xF, (locat >> 14) & 1,
                       fm, fi, tm, ti, disp)


def code_selector(frame):
    """the resident code selector whose segment has this frame"""
    for i, (limit, base, access) in enumerate(DESCRIPTORS):
        if access == 0xFA and base - 0x100 == frame: return i * 8 | 7
    raise ValueError('no code selector for frame %05X' % frame)


# ---- turning an object into one of BCCX's ----

def convert(path, row, ds, code, renames, segment_ranges, segment_of):
    """the object at path (one code segment), converted for BCCX's link"""
    rec = omf.read(path)
    externs = omf.externs(rec); segs = omf.segments(rec); groups = omf.groups(rec)
    ci = next(i + 1 for i, s in enumerate(segs) if s[1] == 'CODE')
    image, _ = omf.code_image(rec, ci)
    image = bytearray(image)
    stem = row['stem']; start = int(row['start'], 16); end = start + len(image)
    frame = int(row['frame'], 16); group = row['group'] if row['group'] != '-' else None
    resident = start < RESIDENT_END
    own_range = segment_ranges[row['segment']]
    publics = [(n, of) for n, s, of in omf.publics(rec) if s == ci]
    keep = []      # (kind, offset, location, name, displacement)

    def word(off): return image[off] | image[off + 1] << 8
    def put(off, v): image[off:off + 2] = struct.pack('<H', v & 0xFFFF)
    def is_data_frame(fm, fi):
        return (fm == 1 and groups[fi - 1] == 'DGROUP') or (fm == 0 and segs[fi - 1][0] in ('_DATA', '_BSS'))
    def far_name(n):
        if (stem, n) in renames: return renames[(stem, n)]
        s = segment_of.get(n)
        # a call into another overlay goes to the function's entry thunk
        if s and s.startswith('O') and s != row['segment']: return 'OV@' + n
        return n

    for seg, off, loc, M, fm, fi, tm, ti, disp in fixups(rec):
        if seg != ci: raise ValueError('%s: a fixup outside the code' % stem)
        name = externs[ti - 1] if tm == 2 else None
        if loc == 1 and tm == 2 and name in ds and (fm in (0, 1, 5)) and M == 1 and \
                (is_data_frame(fm, fi) or fm == 5 or (fm == 0 and fi == ci)):
            # data: DS offset (inline asm may frame it by the code or by the target)
            put(off, int(ds[name], 16) + disp + word(off))
        elif loc == 1 and tm == 2 and is_data_frame(fm, fi):
            raise ValueError('%s: data symbol %s is not in symbols.tsv' % (stem, name))
        elif loc == 2 and tm == 2 and name in ds:
            # the segment of a data name: the data selector
            keep.append(('ext', off, loc, 'DGROUP_SELECTOR', 0))
        elif loc == 2 and ((tm == 1 and groups[ti - 1] == 'DGROUP') or (tm == 0 and segs[ti - 1][0] in ('_DATA', '_BSS'))):
            keep.append(('ext', off, loc, 'DGROUP_SELECTOR', 0))
        elif loc == 3 and tm == 0 and ti == ci:
            target = disp + word(off)
            if resident:
                pn = [n for n, of in publics if of == target]
                keep.append(('ext', off, loc, '%s_%X' % (pn[0] if pn else 'L%05X' % (start + target),
                                                         code_selector(frame)), 0))
                image[off:off + 4] = b'\0\0\0\0'
            else:
                op = off - 1
                rel = (target - (op + 5)) & 0xFFFF
                image[op:op + 5] = bytes([0x90, 0x0E, 0xE8, rel & 0xFF, rel >> 8])
        elif loc == 3 and tm == 2:
            if not resident and name in code and own_range[0] <= int(code[name], 16) < own_range[1]:
                op = off - 1
                rel = (int(code[name], 16) - (start + op + 5)) & 0xFFFF
                image[op:op + 5] = bytes([0x90, 0x0E, 0xE8, rel & 0xFF, rel >> 8])
            else:
                keep.append(('ext', off, loc, far_name(name), disp))
        elif loc == 1 and M == 0 and tm == 2:
            keep.append(('near', off, loc, name, disp))
        elif loc == 1 and M == 1 and fm == 0 and fi == ci and tm == 2:
            keep.append(('csref', off, loc, name, disp))
        elif loc in (1, 5) and fm == 5 and tm == 2:
            keep.append(('ext', off, loc, far_name(name), disp))
        elif loc == 2 and fm == 5 and tm == 2:
            keep.append(('ext', off, loc, far_name(name), disp))
        elif loc == 1 and tm == 0 and ti == ci:
            keep.append(('self', off, loc, None, disp))
        else:
            raise ValueError('%s: fixup kind %d/%d/%d at +%X' % (stem, loc, fm, tm, off))

    # emit: THEADR, LNAMES, SEGDEF, GRPDEF, EXTDEF, PUBDEF, LEDATA+FIXUPP, MODEND
    segname = row['segment']; align = {'para': 0x60, 'word': 0x40, 'byte': 0x20}[row['align']]
    names = [segname, 'CODE'] + ([group] if group else [])
    out = [rec[0]]
    out.append((0x96, b''.join(bytes([len(n)]) + n.encode() for n in names)))
    out.append((0x98, bytes([align | 0x08]) + len(image).to_bytes(2, 'little') + omf.put_index(1) + omf.put_index(2) + omf.put_index(1)))
    if group: out.append((0x9A, omf.put_index(3) + b'\xff' + omf.put_index(1)))
    exts = sorted({k[3] for k in keep if k[0] in ('ext', 'near', 'csref')})
    if exts: out.append((0x8C, b''.join(bytes([len(n)]) + n.encode() + b'\x00' for n in exts)))
    have = {n for n, of in publics}
    for n, a in code.items():
        if start <= int(a, 16) < end and n not in have: publics.append((n, int(a, 16) - start)); have.add(n)
    if publics:
        out.append((0x90, omf.put_index(0) + omf.put_index(1) + b''.join(
            bytes([len(n)]) + n.encode() + of.to_bytes(2, 'little') + b'\x00' for n, of in publics)))
    pos = 0
    while pos < len(image):
        n = min(1000, len(image) - pos)
        for k in keep:
            w = 4 if k[2] == 3 else 2
            if k[1] < pos + n < k[1] + w: n = k[1] - pos
        out.append((0xA0, omf.put_index(1) + pos.to_bytes(2, 'little') + bytes(image[pos:pos + n])))
        subs = b''
        for kind, off, loc, name, disp in sorted(k for k in keep if pos <= k[1] < pos + n):
            rel = off - pos
            locat = 0x80 | (0 if kind == 'near' else 0x40) | (loc << 2) | (rel >> 8)
            d = disp.to_bytes(2, 'little')
            if kind == 'csref' and group:
                subs += bytes([locat, rel & 0xFF, 0x12]) + omf.put_index(1) + omf.put_index(exts.index(name) + 1) + d
            elif kind in ('ext', 'near', 'csref'):
                subs += bytes([locat, rel & 0xFF, 0x52]) + omf.put_index(exts.index(name) + 1) + d
            elif group:
                subs += bytes([locat, rel & 0xFF, 0x10]) + omf.put_index(1) + omf.put_index(1) + d
            else:
                subs += bytes([locat, rel & 0xFF, 0x50]) + omf.put_index(1) + d
        if subs: out.append((0x9C, subs))
        pos += n
    out.append((0x8A, b'\x00'))
    return out, end


# ---- the tables ----

def tables():
    B = os.path.join(R, 'bccx')
    rows = list(csv.DictReader(open(os.path.join(B, 'objects.csv'))))
    ds = {}; code = {}
    for l in open(os.path.join(B, 'symbols.tsv')):
        if l.startswith('#') or not l.strip(): continue
        n, kind, v = l.split()
        (ds if kind == 'DS' else code)[n] = v
    renames = {}
    for l in open(os.path.join(B, 'externs.tsv')):
        if l.strip() and not l.startswith('#'):
            o, a, b = l.split(); renames[(o, a)] = b
    return rows, ds, code, renames


# ---- compiling the objects ----

def source_of(row):
    if row['source'] == 'pm':
        return os.path.join(R, 'pm', 'src', 'heap', row['stem'] + '.C')
    for d, _, files in os.walk(os.path.join(BC20, 'bcc', 'src')):
        for f in files:
            if os.path.splitext(f)[0].upper() == row['stem'] and f.upper().endswith(('.C', '.ASM')):
                return os.path.join(d, f)
    raise ValueError('no source for ' + row['stem'])


def compile_objects(rows, out):
    """compile every object's source with exhume's build (DOS); returns {stem: object path}"""
    sys.path.insert(0, os.path.join(BC20, '..', 'exhume', 'tools'))
    import config, build
    paths = {}
    for project, kinds in (('bcc', ('bcc', 'bccx')), ('pm', ('pm',))):
        cfg = config.load(os.path.join(BC20, 'bcc', 'exhume.toml') if project == 'bcc' else os.path.join(R, 'pm', 'exhume.toml'))
        cfg.build = os.path.join(out, project); os.makedirs(cfg.build, exist_ok=True)
        srcs = []
        for row in rows:
            if row['source'] not in kinds: continue
            s = source_of(row)
            if row['source'] == 'bccx':
                t = open(s, encoding='latin1').read(); i = t.index('#include')
                d = os.path.join(out, 'bccx-src'); os.makedirs(d, exist_ok=True)
                s2 = os.path.join(d, os.path.basename(s))
                open(s2, 'w', encoding='latin1').write(t[:i] + DEFINES + t[i:]); s = s2
            srcs.append(s)
        build.build(cfg, srcs)
        for s in srcs:
            st = cfg.stem(s); p = cfg.obj(st)
            if not os.path.exists(p):
                sys.exit('bccx_link: %s did not compile (%s)' % (st, os.path.join(cfg.build, st, 'BUILD.LOG')))
            paths[st] = p
    return paths


def data_segment(work, segment_of, renames):
    """BCCX's data segment: ../bcc/src/data/DGROUP.ASM assembled with /dBCCX.  Each function a
    far pointer points at is named as BCCX reaches it: externs.tsv's name (object DGROUP),
    else the entry thunk OV@name of a function in an overlay; BCCXFAR.INC makes DGROUP_SEG
    the data selector.  Its segments get class CODE, so that TLINK keeps them where LINK.LST
    puts them, among the image's other segments."""
    sys.path.insert(0, os.path.join(BC20, '..', 'scripts'))
    import interim_rtl as rtl
    BIN = os.path.join(rtl.toolchains(R), 'BC20', 'BIN')
    def run(out, args):
        subprocess.run(['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '300'] + args,
                       capture_output=True, text=True)
        log = os.path.join(out, 'RUN.LOG')
        return None, (open(log, encoding='latin1').read() if os.path.exists(log) else '')
    src = os.path.join(BC20, 'bcc', 'src', 'data', 'DGROUP.ASM')
    d = os.path.join(work, 'dgroup'); os.makedirs(d, exist_ok=True)
    text = open(src, encoding='latin1', newline='').read()
    names = {}
    for n in re.findall(r'extrn\t(\S+):far', text):
        if ('DGROUP', n) in renames: names[n] = renames[('DGROUP', n)]
        elif (segment_of.get(n) or '').startswith('O'): names[n] = 'OV@' + n
        else: raise ValueError('DGROUP.ASM: no BCCX name for the far pointer to %s' % n)
    # (as text equates in BCCXFAR.INC, 169 names leave TASM out of memory)
    text = re.sub(r'(?m)^(\t\t(?:extrn|dd)\t)([^:\s;]+)', lambda m: m.group(1) + names.get(m.group(2), m.group(2)), text)
    open(os.path.join(d, 'DGROUP.ASM'), 'w', encoding='latin1', newline='').write(text)
    open(os.path.join(d, 'BCCXFAR.INC'), 'w', newline='\r\n').write(
        '; written by tools/bccx_link.py for DGROUP.ASM\n\t\textrn\tDGROUP_SELECTOR:far\n'
        'DGROUP_SEG\tequ\t<seg DGROUP_SELECTOR>\n')
    r, log = run(os.path.join(d, 'out'), ['-f', os.path.join(BIN, 'TASM.EXE'), '-f', os.path.join(d, 'DGROUP.ASM'),
                 '-f', os.path.join(d, 'BCCXFAR.INC'), '-c', 'TASM /ml /dBCCX DGROUP.ASM', '-o', 'DGROUP.OBJ'])
    obj = os.path.join(d, 'out', 'DGROUP.OBJ')
    if not os.path.exists(obj) or 'Error messages:    None' not in log:
        print(log); sys.exit('bccx_link: DGROUP.ASM did not assemble')
    records = []
    for kind, body in omf.read(obj):
        if kind == 0x96:      # LNAMES: the classes DATA and STACK become CODE
            names = []; j = 0
            while j < len(body): names.append(body[j + 1:j + 1 + body[j]].decode()); j += 1 + body[j]
            body = b''.join(bytes([len(n)]) + n.encode() for n in
                            ('CODE' if n in ('DATA', 'STACK') else n for n in names))
        elif kind == 0x98 and (body[0] >> 2) & 7 == 5:      # SEGDEF: stack combines as public
            body = bytes([body[0] & ~0x1C | 0x08]) + body[1:]
        records.append((kind, body))
    out = os.path.join(work, 'obj', 'DGROUP.OBJ'); omf.write(records, out)
    return out


def prepare(work):
    """compile and convert every object into work/obj; returns the link order (kind, name, path)"""
    rows, ds, code, renames = tables()
    objs = compile_objects(rows, os.path.join(work, 'compile'))
    od = os.path.join(work, 'obj'); os.makedirs(od, exist_ok=True)
    # extent of each segment the objects use, from the objects themselves
    sizes = {r['stem']: omf.segments(omf.read(objs[r['stem']])) for r in rows}
    ranges = {}
    for r in rows:
        s = int(r['start'], 16); n = next(x[2] for x in sizes[r['stem']] if x[1] == 'CODE')
        lo, hi = ranges.get(r['segment'], (s, s + n)); ranges[r['segment']] = (min(lo, s), max(hi, s + n))
    # the segment each name is defined in: the objects' publics, and code names by address
    segment_of = {}
    for r in rows:
        rec = omf.read(objs[r['stem']])
        for n, s, of in omf.publics(rec): segment_of[n] = r['segment']
    starts = sorted((int(r['start'], 16), r['segment'], r['stem']) for r in rows)
    for n, a in code.items():
        if n in segment_of: continue
        a = int(a, 16)
        for s, seg, st in starts:
            n_ = next(x[2] for x in sizes[st] if x[1] == 'CODE')
            if s <= a < s + n_: segment_of[n] = seg; break
    converted = {}
    for r in rows:
        records, end = convert(objs[r['stem']], r, ds, code, renames, ranges, segment_of)
        p = os.path.join(od, r['stem'] + '.OBJ'); omf.write(records, p); converted[r['stem']] = p
    order = []
    src = os.path.join(R, 'src', 'ovy', 'bccx')
    for l in open(os.path.join(src, 'LINK.LST')):
        if not l.strip() or l.startswith('#'): continue
        kind, name = l.split()
        if kind == 'DATA':
            order.append(('OBJ', name, data_segment(work, segment_of, renames))); continue
        order.append((kind, name, converted[name] if kind == 'OBJ' else os.path.join(src, name + '.ASM')))
    return order
