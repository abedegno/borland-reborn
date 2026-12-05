# TASMX.EXE's protected-mode program: the spec for ../../../tools/genloop.py.
#   ../tools/genloop.py tools/gen/tasmx.py --check     (from bc20/tasmx) regenerate src/TASMX1.ASM, TASMX2.ASM
# Its five NE segments as a DOS image (../../../tools/ne2mz.py: each selector fixup becomes a
# relocation holding the segment's paragraph).
import os, re, struct, subprocess, sys
R = os.path.abspath(os.path.join(SPEC_DIR, '..', '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import dosbuild, libscan
_tx = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASMX.EXE')
os.makedirs(os.path.join(R, 'build', 'gen'), exist_ok=True)
EXE = os.path.join(R, 'build', 'gen', 'tasmx_mz.exe')
subprocess.run([sys.executable, os.path.join(R, '..', 'tools', 'ne2mz.py'), _tx, EXE], check=True, capture_output=True)
SRC = os.path.join(R, 'src')
ORIGINAL = lambda: libscan.load_image(EXE)[:0x16710 + 0x36A0]
C="segment para public 'CODE'"
# SEG1 is cut in two modules (TASMX1.ASM, TASMX2.ASM): in one, DOS TASM runs out of memory
SEGS=[('SEG1',0x0,0x8001,'code',C,0x0),('SEG1B',0x8001,0xFF77,'code',"segment byte public 'CODE'",0x0,'SEG1'),('SEG2',0xFF80,0xFF80+0x4F92,'code',C,0xFF8),('SEG3',0x14F20,0x14F5D,'code',C,0x14F2),
 ('SEG4',0x14F60,0x14F60+0x17A2,'code',C,0x14F6),('SEG5',0x16710,0x16710+0x36A0,'data',"segment para public 'DATA'",0x1671),
 ('SEG5B',0x16710+0x36A0,0x16710+0x5CE0,'bss',"segment para public 'DATA'",0x1671,'SEG5')]
SEGNAME={0:'SEG1',0xFF8:'SEG2',0x14F2:'SEG3',0x14F6:'SEG4',0x1671:'SEG5'}
ENTRIES=[0x14F60+0xADD]
NAMES={0x14F60+0xADD:'start'}
HEAD='\t.286p\n\tlocals'
TAIL='\tend\tstart'
TRACE_ONLY=True
MODULES=[('TASMX1.ASM',['SEG1']),('TASMX2.ASM',['SEG1B','SEG2','SEG3','SEG4','SEG5','SEG5B'])]
NEAR_EXTRNS=True
import struct as _st
_d=open(EXE,'rb').read(); _h=_st.unpack_from('<H',_d,8)[0]*16; _img=_d[_h:]
_n=_st.unpack_from('<H',_d,6)[0]
for _k in range(_n):
    _o,_s=_st.unpack_from('<HH',_d,0x1C+4*_k); _r=_s*16+_o
    if _r>=3 and _img[_r-3] in (0x9a,0xea):
        _oo,_sv=_st.unpack_from('<HH',_img,_r-2); ENTRIES.append(_sv*16+_oo)
ENTRIES+=__import__('json').load(open(os.path.join(SPEC_DIR,'xentries.json')))   # routines matched from tasm's


def _segname(a):
    for s in SEGS:
        if s[1] <= a < s[2]:
            return s[6] if len(s) > 6 else s[0]


def POST(name, text):
    """a far call or jump to a label of the same segment in the other module is wrapped in
    nosmart, or TASM makes it a near one"""
    out = []
    for l in text.split('\n'):
        m = re.search(r'\b(call|jmp)\s+far ptr (\w+)', l); mk = re.search(r';@([0-9A-F]{5})', l)
        t = None
        if m:
            t = int(m.group(2)[1:], 16) if re.match(r'L[0-9A-F]{5}$', m.group(2)) else _LABADDR.get(m.group(2))
            dm = re.match(r'(\w+)_\d+$', m.group(2))
            if t is None and dm: t = _LABADDR.get(dm.group(1))    # a derived name: its routine's segment
        if t is not None and mk and _segname(t) == _segname(int(mk.group(1), 16)):
            out += ['\tnosmart', l, '\tsmart']
        else:
            out.append(l)
    return '\n'.join(out)


def BUILD(files, work):
    objs, log = dosbuild.assemble(files, os.path.join(work, 'obj'))
    exe, log2 = dosbuild.link([objs[os.path.basename(f)[:-4].upper()] for f in files], os.path.join(work, 'out'), '{objs},TL,TL')
    return libscan.load_image(exe), log + log2

# and every instruction start of tasm's source whose bytes occur exactly once here, with tasm's
# names for the routines it has named
import glob, matchstarts
_ms = matchstarts.starts(sorted(glob.glob(os.path.join(R, '..', 'tasm', 'src', 'M[1-6].ASM'))),
                         os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE'),
                         libscan.load_image(EXE)[:0x16710], names=True)
ENTRIES += sorted(_ms)
_used = set(NAMES.values())
for _a, _nm in sorted(_ms.items()):
    if _nm and _nm not in _used and _a not in NAMES:
        NAMES[_a] = _nm; _used.add(_nm)

# and tasm's named labels between two matched starts at the same distance (the same code), with
# the comments above them
_cy = matchstarts.carry(sorted(glob.glob(os.path.join(R, '..', 'tasm', 'src', 'M[1-6].ASM'))),
                        os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE'),
                        libscan.load_image(EXE)[:0x16710])
# and, by the shape of their code (numbers masked: this build's offsets differ), the rest
_cy2 = matchstarts.carry_by_shape(sorted(glob.glob(os.path.join(R, '..', 'tasm', 'src', 'M[1-6].ASM'))),
                                  os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE'),
                                  libscan.load_image(EXE)[:0x16710], os.path.join(R, 'build', 'gen', 'shapes.json'))
for _a, _v in _cy2.items():
    _cy.setdefault(_a, _v)
COMMENTS = dict(globals().get('COMMENTS', {}))
for _a, (_nm, _cm) in sorted(_cy.items()):
    ENTRIES.append(_a)
    if _a not in NAMES and _nm not in _used:
        NAMES[_a] = _nm; _used.add(_nm)
    if _cm and NAMES.get(_a) == _nm:
        COMMENTS.setdefault(_a, _cm)

# the statement handlers: TASMX keeps tasm's keyword list and, just before it, the handler of
# each keyword; each gets the name tasm's source gives the same keyword's handler
import re as _re
def _kwtable(img, dgroup):
    i = img.find(b'\x07COMMENT\x04.ERR', dgroup)
    return [_st.unpack_from('<H', img, i - 0x424 + 2 * k)[0] for k in range(530)]
_timg = libscan.load_image(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE'))
_tnames = {}
for _f in glob.glob(os.path.join(R, '..', 'tasm', 'src', 'M[1-6].ASM')):
    for _l in open(_f, encoding='latin1'):
        _m = _re.match(r'^([A-Za-z_][\w$?]*):.*;@([0-9A-F]{5})\s*$', _l)
        if _m: _tnames[int(_m.group(2), 16)] = _m.group(1)
for _ta, _xa in zip(_kwtable(_timg, 0x15F60), _kwtable(_img, 0x16710)):
    ENTRIES.append(_xa)
    _nm = _tnames.get(_ta)
    if _nm and _nm not in _used and _xa not in NAMES:
        NAMES[_xa] = _nm; _used.add(_nm)

_LABADDR = {v: k for k, v in NAMES.items()}

# and the start of each raw run the drafts above left in the code (../../tools/rawstarts.py):
# code reached only through tables
ENTRIES += __import__("json").load(open(os.path.join(SPEC_DIR, "rawentries.json")))

# the option table among SEG4's code (tasm's OPTIONS): the bad-switch handler, the count, then a
# letter and its handler for each option; data, and its handlers are traced
_OPT, _OPT_N, _base = 0x163E7, 24, 0x14F60
_oimg = libscan.load_image(EXE)
_hand = [_base + struct.unpack_from('<H', _oimg, _OPT)[0]] + \
        [_base + struct.unpack_from('<H', _oimg, _OPT + 4 + 3 * k)[0] for k in range(_OPT_N)]
CODEDATA = [(_OPT, _OPT + 3 + 3 * _OPT_N)]
ENTRIES += _hand
NAMES.setdefault(_OPT, 'OPTIONS')
_onames = ['OPT_BAD_SWITCH', 'OPT_NO_LETTER'] + ['OPT_' + chr(_oimg[_OPT + 3 + 3 * k]).upper() for k in range(1, _OPT_N)]
_onames = ['OPT_HELP' if n in ('OPT_H', 'OPT_?') else n for n in _onames]   # /h and /? share it
for _a, _n in zip(_hand, _onames):
    if _a not in NAMES and _n not in set(NAMES.values()):
        NAMES[_a] = _n
_ref = lambda a: NAMES.get(a, 'L%05X' % a)
_txt = ['\tdw\t' + _ref(_hand[0]), '\tdb\t%d' % _OPT_N]
for k in range(_OPT_N):
    c = _oimg[_OPT + 3 + 3 * k]
    _txt += ['\tdb\t' + ("'%s'" % chr(c) if c else '0'), '\tdw\t' + _ref(_hand[k + 1])]
DATA = dict(DATA) if 'DATA' in dir() else {}
DATA[_OPT] = ('raw', 'OPTIONS: the command-line options: the handler for an unknown one, the count, then each\n'
              "option's letter and handler.", '\n'.join(_txt))
NAMES.setdefault(0x5BDA, 'TYPE_OF_DISTANCE')     # tasm's cs: table of TYPE's distance values

# and the routines the shapes miss, matched by their whole sequence of instructions (tasmx_names.tsv)
# ("hand" rows are chosen by reading both: they move a name, and its comment, that the shapes put
# at the wrong address)
for _l in open(os.path.join(SPEC_DIR, 'tasmx_names.tsv')):
    _p = _l.rstrip('\n').split('\t')
    if len(_p) < 2 or _p[0].startswith('#'): continue
    _a = int(_p[0], 16)
    if _p[2:3] == ['hand']:
        for _k in [k for k, v in NAMES.items() if v == _p[1] and k != _a]:
            del NAMES[_k]
            if _k in COMMENTS and _a not in COMMENTS: COMMENTS[_a] = COMMENTS.pop(_k)
    elif _p[1] in set(NAMES.values()): continue
    ENTRIES.append(_a); NAMES[_a] = _p[1]
# far entries (call X, retf) named FAR_X (exegen THUNK_NAMES)
THUNK_NAMES = True

# address labels inside named routines are named after them (exegen DERIVED_NAMES)
DERIVED_NAMES = True

