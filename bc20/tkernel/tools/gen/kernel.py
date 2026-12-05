# TKERNEL.EXE's kernel (the DOS program after the driver, from DB30h): the spec for
# ../../../tools/genloop.py.   ../tools/genloop.py tools/gen/kernel.py --check   (from bc20/tkernel)
# One module, all segments declared at the top so that the segment words of the start-up table
# are not forward references; the last segment is empty.
import os, re, sys
R = os.path.abspath(os.path.join(SPEC_DIR, '..', '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import dosbuild, libscan
_tk = open(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TKERNEL.EXE'), 'rb').read()
os.makedirs(os.path.join(R, 'build', 'gen'), exist_ok=True)
EXE = os.path.join(R, 'build', 'gen', 'kernel.exe')
open(EXE, 'wb').write(_tk[0xDB30:])
SRC = os.path.join(R, 'src', 'kernel', 'KERNEL.ASM')
C="segment para public 'CODE'"
SEGS=[('K000',0x0,0x10,'code',C,0x0),('K001',0x10,0x810,'code',C,0x1),('K081',0x810,0x2260,'code',C,0x81),
 ('K226',0x2260,0x2840,'code',C,0x226),('K284',0x2840,0xBC13,'code',C,0x284),('KBC2',0xBC20,0xBC20,'bss',"segment para public 'BSS'",0xBC2)]
SEGNAME={0x0:'K000',0x1:'K001',0x81:'K081',0x226:'K226',0x284:'K284',0xBC2:'KBC2'}
ENTRIES=[0x2840]
NAMES={0x2840:'start'}
HEAD='\t.286p\n\tlocals'
TAIL='\tend\tstart'
TRACE_ONLY=True
HEAD='\t.286p\n\tlocals\n'+''.join('%s\t%s\n%s\tends\n'%(s[0],s[4],s[0]) for s in SEGS)


def BUILD(files, work):
    """TASM 2.51, then TLINK 2.0 (Turbo C 2.01's), as tools/build.py does"""
    objs, log = dosbuild.assemble(files, os.path.join(work, 'obj'))
    exe, log2 = dosbuild.link([objs[os.path.basename(f)[:-4].upper()] for f in files], os.path.join(work, 'out'),
                              '{objs},TL,TL', linker='TC201')
    return libscan.load_image(exe), log + log2

# and the start of each raw run an earlier draft left in the main code segment
# (../../../tools/rawstarts.py), less those shaped like word tables, and the runs that begin
# with a routine's usual first opcodes
import json as _json
_rf = os.path.join(SPEC_DIR, 'kernel_raw.json')
if os.path.exists(_rf):
    ENTRIES += _json.load(open(_rf))

# the kernel's header block ('$*$*$*', the name PROTKERNEL), among the code: data
CODEDATA = [(0xBAEC, 0xBB10)]

# names and comments, from tools/gen/kernel_names.tsv (address, name, comment; '|' breaks a line)
_nf = os.path.join(SPEC_DIR, 'kernel_names.tsv')
COMMENTS = dict(globals().get('COMMENTS', {}))
if os.path.exists(_nf):
    for _l in open(_nf):
        _p = _l.rstrip('\n').split('\t')
        if len(_p) >= 2 and _p[0] and not _p[0].startswith('#'):
            NAMES[int(_p[0], 16)] = _p[1]
            if len(_p) > 2 and _p[2]: COMMENTS[int(_p[0], 16)] = _p[2].replace('|', '\n')
DERIVED_NAMES = True
# far addresses with no relocation (exegen FAR_NAMES): a task switch through the TSS selector
# 118h, and calls through the gate selectors ABh and 100h
FAR_NAMES = {(0x118, 0): 'TASK_SWITCH_TSS', (0xAB, 0): 'CALLBACK_GATE', (0x100, 0x49A): 'GATE_100_ENTRY'}

# near branches into the next segment: grouped, or written relative to $ (exegen BRANCH_GROUPS)
BRANCH_GROUPS = True
