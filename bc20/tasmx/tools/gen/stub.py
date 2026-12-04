# TASMX.EXE's DOS stub: the spec for ../../../tools/genloop.py.
#   ../tools/genloop.py tools/gen/stub.py --check     (from bc20/tasmx) regenerate src/STUB.ASM
# One code segment holding its own messages, then a byte-aligned stack of C8h bytes; the stub
# file was 6DBh bytes before the NE linker put the New Executable after it.
import os, struct, subprocess, sys
R = os.path.abspath(os.path.join(SPEC_DIR, '..', '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import dosbuild, libscan
_tx = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASMX.EXE')
os.makedirs(os.path.join(R, 'build', 'gen'), exist_ok=True)
EXE = os.path.join(R, 'build', 'gen', 'stub.exe')
_b = bytearray(open(_tx, 'rb').read()[:0x6DB])
struct.pack_into('<HH', _b, 2, 0x6DB % 512, (0x6DB + 511) // 512)
open(EXE, 'wb').write(_b)
SRC = os.path.join(R, 'src', 'STUB.ASM')
SEGS=[('STUB',0,0x413,'code',"segment para public 'CODE'",0),('STK',0x413,0x4DB,'data',"segment byte stack 'STACK'",0x41)]
SEGNAME={0:'STUB',0x41:'STK'}
ENTRIES=[0x239]
NAMES={0x239:'start'}
HEAD='\t.286\n\tlocals'
TAIL='\tend\tstart'
TRACE_ONLY=True
DSDEFAULT='STUB'


def BUILD(files, work):
    objs, log = dosbuild.assemble(files, os.path.join(work, 'obj'))
    exe, log2 = dosbuild.link([objs[os.path.basename(f)[:-4].upper()] for f in files], os.path.join(work, 'out'), '{objs},TL,TL')
    return libscan.load_image(exe), log + log2
