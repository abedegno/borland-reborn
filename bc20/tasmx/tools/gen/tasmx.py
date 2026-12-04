# TASMX.EXE's protected-mode program: the spec for ../../../tools/genloop.py.
#   ../tools/genloop.py tools/gen/tasmx.py --check     (from bc20/tasmx) regenerate src/TASMX.ASM
# Its five NE segments as a DOS image (../../../tools/ne2mz.py: each selector fixup becomes a
# relocation holding the segment's paragraph).
import os, struct, subprocess, sys
R = os.path.abspath(os.path.join(SPEC_DIR, '..', '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import dosbuild, libscan
_tx = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASMX.EXE')
os.makedirs(os.path.join(R, 'build', 'gen'), exist_ok=True)
EXE = os.path.join(R, 'build', 'gen', 'tasmx_mz.exe')
subprocess.run([sys.executable, os.path.join(R, '..', 'tools', 'ne2mz.py'), _tx, EXE], check=True, capture_output=True)
SRC = os.path.join(R, 'src', 'TASMX.ASM')
ORIGINAL = lambda: libscan.load_image(EXE)[:0x16710 + 0x36A0]
C="segment para public 'CODE'"
SEGS=[('SEG1',0x0,0xFF77,'code',C,0x0),('SEG2',0xFF80,0xFF80+0x4F92,'code',C,0xFF8),('SEG3',0x14F20,0x14F5D,'code',C,0x14F2),
 ('SEG4',0x14F60,0x14F60+0x17A2,'code',C,0x14F6),('SEG5',0x16710,0x16710+0x36A0,'data',"segment para public 'DATA'",0x1671),
 ('SEG5B',0x16710+0x36A0,0x16710+0x5CE0,'bss',"segment para public 'DATA'",0x1671,'SEG5')]
SEGNAME={0:'SEG1',0xFF8:'SEG2',0x14F2:'SEG3',0x14F6:'SEG4',0x1671:'SEG5'}
ENTRIES=[0x14F60+0xADD]
NAMES={0x14F60+0xADD:'start'}
HEAD='\t.286p\n\tlocals'
TAIL='\tend\tstart'
TRACE_ONLY=True
import struct as _st
_d=open(EXE,'rb').read(); _h=_st.unpack_from('<H',_d,8)[0]*16; _img=_d[_h:]
_n=_st.unpack_from('<H',_d,6)[0]
for _k in range(_n):
    _o,_s=_st.unpack_from('<HH',_d,0x1C+4*_k); _r=_s*16+_o
    if _r>=3 and _img[_r-3] in (0x9a,0xea):
        _oo,_sv=_st.unpack_from('<HH',_img,_r-2); ENTRIES.append(_sv*16+_oo)
ENTRIES+=__import__('json').load(open(os.path.join(SPEC_DIR,'xentries.json')))   # routines matched from tasm's


def BUILD(files, work):
    objs, log = dosbuild.assemble(files, os.path.join(work, 'obj'))
    exe, log2 = dosbuild.link([objs[os.path.basename(f)[:-4].upper()] for f in files], os.path.join(work, 'out'), '{objs},TL,TL')
    return libscan.load_image(exe), log + log2

# and every instruction start of tasm's draft whose bytes occur exactly once here
import glob, matchstarts
ENTRIES += sorted(matchstarts.starts(sorted(glob.glob(os.path.join(R, '..', 'tasm', 'src', 'M[1-6].ASM'))),
                                     os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE'),
                                     libscan.load_image(EXE)[:0x16710]))
