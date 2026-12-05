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
NAMES={0x239:'start',
       # the routines (start calls them)
       0x207:'EXEC_PROGRAM', 0x218:'EXIT_PROGRAM', 0x21D:'SHRINK_FAILED', 0x227:'EXEC_FAILED',
       0x2A5:'GET_OWN_PATH', 0x2E0:'FIND_PATH_VARIABLE', 0x300:'CHOOSE_PROGRAM', 0x39A:'SEARCH_PATH',
       0x3F7:'FILL_EXEC_PARAMS',
       # the data (DS is the stub's own segment)
       0x40:'COMMAND_TAIL', 0x90:'EXEC_ENVIRONMENT', 0x92:'EXEC_TAIL_OFFSET', 0x94:'EXEC_TAIL_SEGMENT',
       0x98:'EXEC_FCB1_SEGMENT', 0x9C:'EXEC_FCB2_SEGMENT', 0xAB:'PATH_VALUE', 0xAD:'PATH_CURSOR',
       0xB0:'PROGRAM_NAME', 0xB2:'PSP_SEGMENT', 0xB4:'TAIL_END'}
COMMENTS={0x239:'start: find the program to run (DPMILOAD.EXE with TASMX.EXE when DPMI services are\npresent, else the real-mode TASM.EXE, each along PATH), make its command tail and run it.',
          0x40:'COMMAND_TAIL: the command tail for EXEC (a length, then the text): this program\'s own path, then\nthe arguments it was given.',
          0x90:'EXEC_ENVIRONMENT ... EXEC_FCB2_SEGMENT: the EXEC parameter block (environment, command tail,\nthe two FCBs).'}
ASSUMES={'STUB': 'ds:STUB'}
HEAD='\t.286\n\tlocals'
TAIL='\tend\tstart'
TRACE_ONLY=True
DSDEFAULT='STUB'


def BUILD(files, work):
    objs, log = dosbuild.assemble(files, os.path.join(work, 'obj'))
    exe, log2 = dosbuild.link([objs[os.path.basename(f)[:-4].upper()] for f in files], os.path.join(work, 'out'), '{objs},TL,TL')
    return libscan.load_image(exe), log + log2
