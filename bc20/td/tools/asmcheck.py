"""Assemble an assembler source, place its segments where Turbo Debugger has them, apply every fixup as TLINK
does, and compare every byte with TD.EXE, or with TPROF.EXE. Stronger than exhume's match and verify, which mask fixups and do
not know data in segments of a module's own.

    ../../.venv/bin/python tools/asmcheck.py [--tprof] [-v] [src/FILE.ASM ...]

PLACES has the address of each segment of each source in each program; a new source needs an entry. The names a source makes public
must have the same address in symbols.tsv, if they are there. tools/check.py runs this for every .ASM file. -v also
shows the order of the relocations."""
import collections, difflib, glob, os, struct, sys
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, 'tools'), os.path.join(R, '..', '..', 'exhume', 'tools')]
import image, targets
from build import build
from fixups import fixups, target_name
from iced_x86 import Decoder, Formatter, FormatterSyntax

# where the program has the segments, groups and outside names: (paragraph, offset). Every address is proved by the bytes that
# depend on it. DG is the paragraph of DGROUP, LINKER what TLINK fills in
Places = collections.namedtuple('Places', 'DG PLACE GROUPS EXTERN LINKER')


def overlay_manager(DG, code, data, last, code_at, data_at):
    """the places of the modules of the overlay manager: CODE and DATA are the paragraphs of _OVRTEXT_ and _OVRDATA_, LAST that of
    _1STUB_. CODE_AT has the offsets of the code of the three modules that have some, DATA_AT those of the data"""
    stub = data + 0x14
    shared = {'_DATA': (DG, 0xAC), '_STUB_': (stub, 0), '_EXTSEG_': (stub + 2, 0), '_EMSSEG_': (stub + 3, 0),
              '_VDISKSEG_': (stub + 4, 0), '_EXEINFO_': (stub + 9, 0), '_1STUB_': (last, 0)}
    return {m: dict(shared, _OVRTEXT_=(code, code_at.get(m, 0)), _OVRDATA_=(data, data_at[m])) for m in data_at}


DG = 0x1B67
TD = Places(DG, {
    **overlay_manager(DG, 0x375, 0x1625, 0x16F7, {'OVRMAN': 5, 'OVRSWAP': 0xD4B, 'OVRDETEC': 0x10BB},
                      {'OVRMAN': 0, 'OVRSWAP': 0x30, 'OVRDATA': 0x40, 'OVRDAT': 0xD0, 'OVRDETEC': 0x130}),
    'LINESCAN': {'LINESCAN_TEXT': (0x142F, 0xC), '_DATA': (DG, 0x66AA)},
    'IDADAPT': {'IDADAPT_TEXT': (0xEAB, 4), '_DATA': (DG, 0x38B6)},
    'OVRHALT': {'_TEXT': (0, 0x3FC), '_DATA': (DG, 0xAC)},
    'SETARGV': {'_TEXT': (0, 0x72D), '_DATA': (DG, 0x74C2), '_INIT_': (0x1B65, 6)},
    'EXEC': {'_TEXT': (0, 0x2C7B), '_DATA': (DG, 0x7DD8)}},         # its _DATA is empty: the address does not matter
    {'DGROUP': DG, '_OVRGROUP_': 0x1625},
         {'__OverlayOddStack': (0, 0x44F), '__OverlayReadError': (0, 0x457), '__OverlayHalt': (0, 0x45F),
          '__FAR_RETURN': (0, 0x47C), '__exit': (0, 0x1AE), '__psp': (DG, 0x8C), '__envseg': (DG, 0x88),
          '__SEGTABLE__': (0x1642, 0), '__SEGTABEND__': (0x1642, 0xB40), '__EXENAME__': (0x1642, 0xB40),
          'STARTOFLINE': (0x1402, 0x1FF), 'LINEOFCALL': (0x1402, 0x25F), 'READBYTE': (0x12F4, 0x3D2),
          'READWORD': (0x12F4, 0x62B), 'WRITEBYTE': (0x12F4, 0x64B), '_findFlow': (0x178B, 0x7F),
          '_restoreEmsMap': (0x68F, 0x1D5), '_saveEmsMap': (0x68F, 0x1A6), '_overlayInstruction': (DG, 0x5631),
          '_currentLanguage': (DG, 0x97C8), '_startsPassed': (DG, 0x9DBB), '_originalKind': (DG, 0x9DBA),
          '__C0argc': (DG, 0x80), '__C0argv': (DG, 0x82), '__envLng': (DG, 0x86), '__osmajor': (DG, 0x8E),
          '__version': (DG, 0x8E), '_abort': (0, 0x2B2), '__IOERROR': (0, 0x1E0A)},
    {(0x1639, 0): '__OVRTRAP__, which TLINK fills in'})
DG = 0x1C3E
TPROF = Places(DG, {
    **overlay_manager(DG, 0x490, 0x18C4, 0x1962, {'OVRMAN': 9, 'OVRSWAP': 0xD4F, 'OVRDETEC': 0x10BF},
                      {'OVRMAN': 0, 'OVRSWAP': 0x30, 'OVRDAT': 0x40, 'OVRDETEC': 0xA0, 'OVRDATA': 0xB0}),
    'IDADAPT': {'IDADAPT_TEXT': (0x17BC, 0xC), '_DATA': (DG, 0x660A)},
    'OVRHALT': {'_TEXT': (0, 0x3FC), '_DATA': (DG, 0xAC)},
    'EXEC': {'_TEXT': (0, 0x3D65), '_DATA': (DG, 0)}},              # as in TD.EXE
    {'DGROUP': DG, '_OVRGROUP_': 0x18C4},
         {'__OverlayOddStack': (0, 0x44F), '__OverlayReadError': (0, 0x457), '__OverlayHalt': (0, 0x45F),
          '__FAR_RETURN': (0, 0x47C), '__exit': (0, 0x1AE), '__psp': (DG, 0x8C), '__envseg': (DG, 0x88),
          '__SEGTABLE__': (0x18E1, 0), '__SEGTABEND__': (0x18E1, 0x800), '__EXENAME__': (0x18E1, 0x800),
          '__envLng': (DG, 0x86), '__osmajor': (DG, 0x8E), '__version': (DG, 0x8E), '__IOERROR': (0, 0x2C9B)},
    {(0x18D8, 0): '__OVRTRAP__, which TLINK fills in'})
DG = 0x1F4F
TD30 = Places(DG, {                     # Turbo Debugger 3.0
    **overlay_manager(DG, 0x38D, 0x1830, 0x1928, {'OVRMAN': 2, 'OVRSWAP': 0xD48, 'OVRDETEC': 0x10B8},
                      {'OVRMAN': 0, 'OVRSWAP': 0x30, 'OVRDATA': 0x40, 'OVRDAT': 0xD0, 'OVRDETEC': 0x130}),
    'LINESCAN': {'LINESCAN_TEXT': (0x15C0, 9), '_DATA': (DG, 0x6418)},
    'IDADAPT': {'IDADAPT_TEXT': (0xFA0, 0xE), '_DATA': (DG, 0x3816)}},
    {'DGROUP': DG, '_OVRGROUP_': 0x1830},
         {'__OverlayOddStack': (0, 0x44F), '__OverlayReadError': (0, 0x457), '__OverlayHalt': (0, 0x45F),
          '__FAR_RETURN': (0, 0x47C), '__psp': (DG, 0x8C), '__envseg': (DG, 0x88),
          '__SwapOverlay': (0x38D, 0x10A2), '__ReadOvrDisk': (0x38D, 0x63A), '__SEGTABLE__': (0x184D, 0), '__SEGTABEND__': (0x184D, 0xD98), '__EXENAME__': (0x184D, 0xD98),
          'STARTOFLINE': (0x1592, 0x206), 'LINEOFCALL': (0x1592, 0x268), 'READBYTE': (0x13A4, 0x3CB),
          'READWORD': (0x13A4, 0x627), 'WRITEBYTE': (0x13A4, 0x645), '_findFlow': (0x19C3, 0x98),
          '_restoreEmsMap': (0x6C8, 0x1D4), '_saveEmsMap': (0x6C8, 0x1A5), '_overlayInstruction': (DG, 0x5209),
          '_currentLanguage': (DG, 0x97D1), '_startsPassed': (DG, 0x9D4C), '_originalKind': (DG, 0x9D4B)},
    {(0x1844, 0): '__OVRTRAP__, which TLINK fills in'})
DG = 0x2234
TPROF30 = Places(DG, {                  # Turbo Profiler 2.0
    **overlay_manager(DG, 0x4B2, 0x1D64, 0x1E24, {'OVRMAN': 6, 'OVRSWAP': 0xD4C, 'OVRDETEC': 0x10BC},
                      {'OVRMAN': 0, 'OVRSWAP': 0x30, 'OVRDAT': 0x40, 'OVRDETEC': 0xA0, 'OVRDATA': 0xB0}),
    'IDADAPT': {'IDADAPT_TEXT': (0x1C1A, 8), '_DATA': (DG, 0x696C)}},
    {'DGROUP': DG, '_OVRGROUP_': 0x1D64},
         {'__OverlayOddStack': (0, 0x44F), '__OverlayReadError': (0, 0x457), '__OverlayHalt': (0, 0x45F),
          '__FAR_RETURN': (0, 0x47C), '__psp': (DG, 0x8C), '__envseg': (DG, 0x88),
          '__SwapOverlay': (0x4B2, 0x10A6), '__ReadOvrDisk': (0x4B2, 0x63E), '__SEGTABLE__': (0x1D81, 0), '__SEGTABEND__': (0x1D81, 0xA18), '__EXENAME__': (0x1D81, 0xA18),
          '_restoreEmsMap': (0x131E, 0x19E), '_saveEmsMap': (0x131E, 0x16F), '_overlayInstruction': (DG, 0x5EA1)},
    {(0x1D78, 0): '__OVRTRAP__, which TLINK fills in'})
del DG
PLACES = {'td': TD, 'tprof': TPROF, 'tdbc30': TD30, 'tprofbc30': TPROF30}


def text(code, ip):
    F, out, p = Formatter(FormatterSyntax.MASM), [], 0
    while p < len(code):
        i = Decoder(16, bytes(code[p:p + 16]), ip=ip + p).decode()
        t = F.format(i); out.append((ip + p, t.split()[0] if t[0] == 'j' or t[:4] in ('call', 'loop') else t)); p += max(i.len, 1)
    return out


def publics(o, place, DG):
    """{name: 'segment:offset', or 'DS:offset'} of what the object makes public"""
    out = {}
    for n, (s, off) in o['pubs'].items():
        if not s:                                          # an absolute one, as __setargv__
            continue
        para, start = place[o['segs'][s][0]]
        out[n] = 'DS:%04X' % (start + off) if para == DG else '%04X:%04X' % (para, start + off)
    return out


def check(path, im, cfg, verbose=False, update=False):
    """0 when every byte of the source's segments, every relocation and every public name's address is right"""
    program = im.program; DG, PLACE, GROUPS, EXTERN, LINKER = PLACES[program.key]
    stem = cfg.stem(path)
    if stem not in PLACE:
        print('PROBLEM %s: tools/asmcheck.py does not know where its segments are' % path)
        return 1
    ok, msgs = build(cfg, [os.path.abspath(path)])[stem]
    print('\n'.join(msgs))
    if not ok:
        return 1
    o = fixups(open(cfg.obj(stem), 'rb').read())
    lin = lambda a: a[0] * 16 + a[1]
    table = program.path('symbols.tsv')
    lines = open(table).read().splitlines()
    known = dict(l.split('\t')[:2] for l in lines if l and l[0] != '#')

    def outside(name):
        """where a name of another module is: from the list above, or symbols.tsv"""
        if name in EXTERN or name not in known:
            return EXTERN.get(name)
        p, q = known[name].split(':')[:2]
        return DG if p == 'DS' else int(p, 16), int(q, 16)
    place, bad, relocs = PLACE[stem], 0, []
    data = {i: bytearray(d) for i, d in o['data'].items()}
    seg = lambda i: place[o['segs'][i][0]]
    for f in o['fixups']:
        b, at = data[f['seg']], f['off']; here = lin(seg(f['seg'])) + at
        m, i = f['target']
        t = seg(i) if m == 0 else (GROUPS[o['groups'][i][0]], 0) if m == 1 else outside(o['ext'][i])
        if t is None and o['ext'][i] in o['pubs']:
            s, off = o['pubs'][o['ext'][i]]; t = (seg(s)[0], seg(s)[1] + off)
        if t is None:
            print('no address for', target_name(o, f['target'])); bad += 1; continue
        fm, fi = f['frame']
        frame = {0: lambda: seg(fi)[0], 1: lambda: GROUPS[o['groups'][fi][0]], 2: lambda: outside(o['ext'][fi])[0],
                 4: lambda: seg(f['seg'])[0], 5: lambda: t[0]}[fm]()
        if f['loc'] == 3 and program.key.endswith('bc30') and b[at - 1] == 0x9A and t[0] == seg(f['seg'])[0]:
            # TLINK 5.0 makes a far call within a segment `nop', `push cs' and a near call, without a relocation
            offset = struct.unpack_from('<H', b, at)[0] + f['disp'] + t[1] - (seg(f['seg'])[1] + at + 4)
            b[at - 1:at + 4] = b'\x90\x0E\xE8' + struct.pack('<H', offset & 0xFFFF); continue
        if f['loc'] in (1, 3, 5):
            v = struct.unpack_from('<H', b, at)[0] + f['disp']
            v += lin(t) - (frame * 16 if f['rel'] else here + 2)       # 'rel' is OMF's M bit: relative to the segment
            struct.pack_into('<H', b, at, v & 0xFFFF)
        if f['loc'] in (2, 3):
            p = at + (2 if f['loc'] == 3 else 0)
            struct.pack_into('<H', b, p, (struct.unpack_from('<H', b, p)[0] + frame) & 0xFFFF); relocs.append(lin(seg(f['seg'])) + p)
        elif f['loc'] not in (1, 5):
            print('fixup kind', f['loc']); bad += 1
    want_relocs = []
    for i, (name, cls, size) in ((i, s) for i, s in enumerate(o['segs']) if s):
        if not size:
            continue
        a = lin(place[name]); want = im.d[im.hdr + a:im.hdr + a + size]; got = bytes(data[i])
        for (p, q), why in LINKER.items():
            if a <= p * 16 + q < a + size:
                k = p * 16 + q - a
                if got[k:k + 2] == b'\0\0' and want[k:k + 2] in (b'\xcd\xfe',):
                    got = got[:k] + want[k:k + 2] + got[k + 2:]
        want_relocs += [r - im.hdr for r in im.rel if im.hdr + a <= r < im.hdr + a + size]
        n = sum(x != y for x, y in zip(want, got))
        print('%-10s %04X:%04X %5d bytes  %s' % (name, *place[name], size, 'equal' if not n else '%d bytes DIFFER' % n))
        if n:
            bad += 1
            if cls == 'CODE':
                x, y = text(want, place[name][1]), text(got, place[name][1])
                sm = difflib.SequenceMatcher(None, [t for _, t in x], [t for _, t in y], autojunk=False)
                for tag, i1, i2, j1, j2 in sm.get_opcodes():
                    if tag != 'equal':
                        print('\n'.join(['    - %04X %s' % z for z in x[i1:i2][:12]] + ['    + %04X %s' % z for z in y[j1:j2][:12]]))
            else:
                print('   ', [(hex(k), want[k], got[k]) for k in range(size) if want[k] != got[k]][:12])
    same = sorted(relocs) == sorted(want_relocs)
    print('relocations: %d, %s' % (len(relocs), 'the same places' if same else 'DIFFERENT: ' + ' '.join(hex(x) for x in set(relocs) ^ set(want_relocs))))
    if verbose:
        n = struct.unpack_from('<H', im.d, 6)[0]; rt = struct.unpack_from('<H', im.d, 0x18)[0]
        order = [s * 16 + q for q, s in (struct.unpack_from('<2H', im.d, rt + 4 * k) for k in range(n))]
        print('order in %s:' % program.title, [hex(x - 0x3750) for x in order if x in relocs]); print('order in the object:', [hex(x - 0x3750) for x in relocs])
    for name, cls, size in (s for s in o['segs'] if s and s[0] == '_OVRTEXT_' and s[2]):
        starts = {p[name] for p in PLACE.values() if name in p} | {(place[name][0], im.segs[2].end)}
        if (place[name][0], place[name][1] + size) not in starts:
            print('the code of the next module does not begin behind this one'); bad += 1
    names = publics(o, place, DG)
    spot = lambda t: t if t[:3] == 'DS:' else int(t.split(':')[0], 16) * 16 + int(t.split(':')[1], 16)
    for n, a in sorted(names.items()):
        if n in known and spot(known[n]) != spot(a):        # one place can be written in several ways
            print('PROBLEM %s: symbols.tsv has %s, this file gives %s' % (n, known[n], a)); bad += 1
        for k, v in known.items():
            if v == a and k != n and k not in names:
                print('PROBLEM %s is at %s, which symbols.tsv already calls %s' % (n, a, k)); bad += 1
    if update and not bad and same:
        head = [l for l in lines if l[:1] == '#']
        body = {l.split('\t')[0]: l for l in lines if l and l[0] != '#'}
        for n, a in names.items():
            body.setdefault(n, '%s\t%s\tprovisional' % (n, a))
        open(table, 'w').write('\n'.join(head + [body[n] for n in sorted(body, key=str.lower)]) + '\n')
    return int(bool(bad) or not same)


def code_size(path, im):
    """bytes of code that the source answers for"""
    o = im.program.config()
    f = fixups(open(o.obj(o.stem(path)), 'rb').read())
    return sum(s[2] for s in f['segs'] if s and s[1] == 'CODE')


if __name__ == '__main__':
    a = sys.argv[1:]; im = image.Image(image.choose(a)); cfg = im.program.config()
    a = [x for x in a if x != '-v'] or targets.sources(im.program, '.ASM')
    sys.exit(max([check(p, im, cfg, '-v' in sys.argv) for p in a]))
