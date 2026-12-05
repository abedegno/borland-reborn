# The two loaders' common spec, included by tlinkx.py and bccx.py after they set PROG, B (the
# segments' frames and starts), DG (DGROUP's start), DATA_END, ENTRY, TABLE (the two-entry table
# both later modules extend), CUTS (where BCC started M1's data records) and NODD.
import os, struct, sys
R = os.path.abspath(os.path.join(SPEC_DIR, '..', '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import dosbuild, libscan
TC = os.path.join(R, '..', '..', 'toolchains')
EXE = os.path.join(TC, 'BC20', 'BIN', PROG + '.EXE')
SRC = os.path.join(R, 'src', PROG.lower())
LIBS = [os.path.join(TC, 'BC20', 'LIB', 'C0L.OBJ'), os.path.join(TC, 'BC20', 'LIB', 'CL.LIB')]

# segments: (frame, start); each runs to the next, the last to DGROUP
SEGS = []
for i, (f, lo) in enumerate(B):
    hi = B[i + 1][1] if i + 1 < len(B) else DG
    SEGS.append(('S%03X' % f, lo, hi, 'code', "segment %s public 'CODE'" % ('para' if lo % 16 == 0 else 'byte'), f))
SEGS.append(('_DATA', DG + 0x91, DG + DATA_END, 'data', "segment byte public 'DATA'", DG >> 4))
SEGS.append(('_BSS', DG + 0x692, DG + 0x960, 'bss', "segment word public 'BSS'", DG >> 4))
SEGNAME = {f: 'S%03X' % f for f, _ in B}; SEGNAME[DG >> 4] = 'DGROUP'
# the segment declarations M1 opens with, in image order (a draft device: it fixes the order)
DECL = '\n'.join('%s\t%s\n%s\tends' % (s[0], s[4], s[0]) for s in SEGS if not s[0].startswith('_'))
# the table at 6FE0h: its two entries come from different modules
_tn = 'S%03X' % (TABLE >> 4); _t = [s for s in SEGS if s[0] == _tn][0]
SEGS = [s for s in SEGS if s[0] != _tn] + [(_tn + 'a', TABLE, TABLE + 8) + _t[3:6] + (_tn,),
                                           (_tn + 'b', TABLE + 8, TABLE + 16, _t[3], _t[4].replace('para', 'byte'), _t[5], _tn)]
SEGS.sort(key=lambda s: s[1])
_n = ['S%03X' % f for f, _ in B]     # the 14 segments in image order
MODULES = [('M1.ASM', [_n[0]]), ('M2.ASM', [_n[2]]), ('M2B.ASM', [_n[1], _n[8], _n[9], _tn + 'a']),
           ('M3.ASM', [_n[4], _n[5], _n[3], _tn + 'b']), ('M3B.ASM', [_n[12], _n[13], _n[10], '_DATA', '_BSS', _n[6], _n[7]])]
HEAD = '\t.286p\n\tlocals'
MODHEAD = {'M1.ASM': ['\tpublic\t_main', '\textrn\t__setargv__:far', '\textrn\t__setenvp__:far'],
           'M3B.ASM': ['DGROUP\tgroup\t_DATA,_BSS']}
TAIL = '\tend'
TRACE_ONLY = True
ENTRIES = [ENTRY]
NAMES = {ENTRY: '_main'}
EXTERN = libscan.publics(EXE, LIBS)          # the library's routines, by address
_d = open(EXE, 'rb').read(); _img = _d[0x400:]
for _k in range(struct.unpack_from('<H', _d, 6)[0]):
    _o, _s = struct.unpack_from('<HH', _d, struct.unpack_from('<H', _d, 0x18)[0] + 4 * _k); _r = _s * 16 + _o
    if _r >= ENTRY and _img[_r - 3] in (0x9A, 0xEA):
        _oo, _sv = struct.unpack_from('<HH', _img, _r - 2)
        if _sv:
            ENTRIES.append(_sv * 16 + _oo)


def POST(name, text):
    """M1 opens with every segment's declaration; a far call or jump to a label of the same
    segment (another module's piece of it) is wrapped in nosmart, or TASM makes it near"""
    if name == 'M1.ASM':
        text = text.replace('\t.286p\n', '\t.286p\n' + DECL + '\n', 1)
    return nosmart(text)


def segname(a):
    for s in SEGS:
        if s[1] <= a < s[2]:
            return s[6] if len(s) > 6 else s[0]


def nosmart(text):
    import re
    out = []
    for l in text.split('\n'):
        m = re.search(r'\b(call|jmp)\s+far ptr (L([0-9A-F]{5}))\b', l); mk = re.search(r';@([0-9A-F]{5})', l)
        if m and mk and segname(int(m.group(3), 16)) == segname(int(mk.group(1), 16)):
            out += ['\tnosmart', l, '\tsmart']
        else:
            out.append(l)
    return '\n'.join(out)


def BUILD(files, work):
    sys.path.insert(0, os.path.join(R, 'tools'))
    import build as xb
    cli = os.path.join(work, 'lib', 'out', 'CLI.LIB')
    if not os.path.exists(cli):
        xb.B = work
        cli = xb.library()
    objs, log = dosbuild.assemble(files, os.path.join(work, 'obj'))
    m1 = objs['M1']
    import subprocess
    subprocess.run([sys.executable, os.path.join(R, '..', 'tools', 'revfix.py'), m1] + CUTS, check=True)
    exe, log2 = dosbuild.link([objs[os.path.basename(f)[:-4].upper()] for f in files], os.path.join(work, 'out'),
                              '/c /m C0L {objs},TL,TL,CLI', extra=[LIBS[0], cli])
    return libscan.load_image(exe), log + log2

# the kernel finder and loader it shares with TKERNEL's driver: that draft's names and comments,
# by the shape of their code; then this loader's own names (tools/gen/<prog>_names.tsv)
import matchstarts as _ms
COMMENTS = dict(globals().get('COMMENTS', {}))
_drv = os.path.join(R, '..', 'tkernel', 'build', 'gen', 'driver.exe')
if os.path.exists(_drv):
    for _a, (_nm, _cm) in _ms.carry_by_shape(sorted(__import__('glob').glob(os.path.join(R, '..', 'tkernel', 'src', 'driver', '*.ASM'))),
                                             _drv, libscan.load_image(EXE),
                                             os.path.join(R, 'build', 'gen', PROG.lower() + '_drv_shapes.json')).items():
        if _a < ENTRY or _nm == 'start': continue
        ENTRIES.append(_a)
        if _a not in NAMES and _nm not in set(NAMES.values()):
            NAMES[_a] = _nm
            if _cm: COMMENTS[_a] = _cm
_nf = os.path.join(SPEC_DIR, PROG.lower() + '_names.tsv')
if os.path.exists(_nf):
    for _l in open(_nf):
        _p = _l.rstrip('\n').split('\t')
        if len(_p) >= 2 and _p[0] and not _p[0].startswith('#'):
            NAMES[int(_p[0], 16)] = _p[1]
            if len(_p) > 2 and _p[2]: COMMENTS[int(_p[0], 16)] = _p[2].replace('|', '\n')
DERIVED_NAMES = True

# near branches into the next segment: grouped, or written relative to $ (exegen BRANCH_GROUPS)
BRANCH_GROUPS = True
