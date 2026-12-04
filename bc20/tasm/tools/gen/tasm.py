# TASM.EXE: the spec for ../../../tools/genloop.py (and exegen.py).
#   ../tools/genloop.py tools/gen/tasm.py --check     (from bc20/tasm) regenerate src/M1..M7
# Four code segments (frames 0000h, 0F9Bh, 1455h, 1459h) and DGROUP (15F6h). The seven modules
# interleave pieces of CODE0 and C0F9B, which gives TASM.EXE's relocation order; entry points
# are found through TASM's handler tables and the code's own constants (cands.json).
import os, re, sys
R = os.path.abspath(os.path.join(SPEC_DIR, '..', '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import dosbuild, libscan
EXE = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE')
SRC = os.path.join(R, 'src')
C="segment byte public 'CODE'"
SEGS=[('CODE0',0x0,0xF9B0,'code',C,0x0),
 ('C0F9B',0xF9B0,0x14550,'code',C,0xF9B),
 ('C1455',0x14550,0x1459B,'code',C,0x1455),
 ('C1459',0x1459C,0x15F61,'code',"segment word public 'CODE'",0x1459),
 ('DATA',0x15F61,0x19819,'data',"segment byte public 'DATA'",0x15F6),
 ('BSS',0x19819,0x1B810,'bss',"segment byte public 'BSS'",0x15F6),
 ('STK',0x1B810,0x1BC1A,'bss',"segment para stack 'STACK'",0x1B81)]
SEGNAME={0x0:'CODE0',0xF9B:'C0F9B',0x1455:'C1455',0x1459:'C1459',0x15F6:'DGROUP'}
ENTRIES=[0x15217]
NAMES={0x15217:'start'}
HEAD='\t.286\n\tlocals\nDGROUP\tgroup\tDATA,BSS'
TAIL='\tend\tstart'
TRACE_ONLY=True
import struct as _st
_d=open(EXE,'rb').read(); _img=_d[0x800:]
_n=_st.unpack_from('<H',_d,6)[0]; _ro=_st.unpack_from('<H',_d,0x18)[0]
_rel=set(s*16+o for o,s in (_st.unpack_from('<HH',_d,_ro+4*k) for k in range(_n)))
for _r in sorted(_rel):
    _sv=_st.unpack_from('<H',_img,_r)[0]; _o=_st.unpack_from('<H',_img,_r-2)[0]
    if _sv in (0x0,0xF9B,0x1455,0x1459):
        _t=_sv*16+_o
        if _t<0x15F61 and (_img[_r-3] in (0x9a,0xea) or _img[_t] in (0x55,0xc8,0x50,0x53,0x51,0x52,0x56,0x57,0x1e,0x06,0xfa,0xfc,0x8b,0xb8,0x2e,0xe8,0xe9,0xeb,0x9c)): ENTRIES.append(_t)

# the seven modules
C="segment byte public 'CODE'"
SEGS=[('C0a',0x0,0x82,'code',C,0x0,'CODE0'),
 ('F9Ba',0xF9B0,0xfa44,'code',C,0xF9B,'C0F9B'),
 ('C1455',0x14550,0x1459B,'code',C,0x1455),
 ('C1459',0x1459C,0x15F61,'code',"segment word public 'CODE'",0x1459),
 ('F9Bb',0xfa44,0x1119a,'code',C,0xF9B,'C0F9B'),
 ('C0b',0x82,0x3208,'code',C,0x0,'CODE0'),
 ('F9Bc',0x1119a,0x121fd,'code',C,0xF9B,'C0F9B'),
 ('C0c',0x3208,0x3226,'code',C,0x0,'CODE0'),
 ('F9Bd',0x121fd,0x13ad9,'code',C,0xF9B,'C0F9B'),
 ('C0d',0x3226,0x33d6,'code',C,0x0,'CODE0'),
 ('F9Be',0x13ad9,0x14550,'code',C,0xF9B,'C0F9B'),
 ('C0e',0x33d6,0xF9B0,'code',C,0x0,'CODE0'),
 ('DATA',0x15F61,0x19819,'data',"segment byte public 'DATA'",0x15F6),
 ('BSS',0x19819,0x1B810,'bss',"segment byte public 'BSS'",0x15F6),
 ('STK',0x1B810,0x1BC1A,'bss',"segment para stack 'STACK'",0x1B81)]
HEAD='\t.286\n\tlocals\nCODE0\tsegment byte public \'CODE\'\nCODE0\tends\nDATA\tsegment byte public \'DATA\'\nDATA\tends\nBSS\tsegment byte public \'BSS\'\nBSS\tends\nDGROUP\tgroup\tDATA,BSS'
MODULES=[('M1.ASM',['C0a','F9Ba','C1455','C1459']),('M2.ASM',['F9Bb']),('M3.ASM',['F9Bc','C0b']),('M4.ASM',['C0c','F9Bd']),('M5.ASM',['C0d','F9Be']),('M6.ASM',['C0e']),('M7.ASM',['DATA','BSS','STK'])]
NEAR_EXTRNS=True
import json as _j
_C=_j.load(open(os.path.join(SPEC_DIR,'cands.json')))
ENTRIES=ENTRIES+_C
for _a in _C: NAMES.setdefault(_a,'L%05X'%_a)


def segname(a):
    for s in SEGS:
        if s[1] <= a < s[2]:
            return s[6] if len(s) > 6 else s[0]


def POST(name, text):
    """a far call or jump to a label of the same segment (another module's piece of it) is
    wrapped in nosmart, or TASM makes it a near call"""
    out = []
    for l in text.split('\n'):
        m = re.search(r'\b(call|jmp)\s+far ptr (L([0-9A-F]{5}))\b', l); mk = re.search(r';@([0-9A-F]{5})', l)
        if m and mk and segname(int(m.group(3), 16)) == segname(int(mk.group(1), 16)):
            out += ['\tnosmart', l, '\tsmart']
        else:
            out.append(l)
    return '\n'.join(out)


def BUILD(files, work):
    """TASM 2.51, then TLINK 2.0 (Turbo C 2.01's), as tools/build.py does"""
    objs, log = dosbuild.assemble(files, os.path.join(work, 'obj'))
    exe, log2 = dosbuild.link([objs[os.path.basename(f)[:-4].upper()] for f in files], os.path.join(work, 'out'),
                              '{objs},TASM,TASM', linker='TC201')
    return libscan.load_image(exe), log + log2
