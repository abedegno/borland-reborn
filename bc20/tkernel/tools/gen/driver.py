# TKERNEL.EXE's driver (its first DB30h bytes, a DOS program of its own): the spec for
# ../../../tools/genloop.py.   ../tools/genloop.py tools/gen/driver.py --check   (from bc20/tkernel)
# Five modules: M0 is the first nine bytes, so that its fixup comes first in TLINK's table;
# S000 and S9FA are byte-aligned so the modules' pieces follow each other without gaps.
import os, re, sys
R = os.path.abspath(os.path.join(SPEC_DIR, '..', '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import dosbuild, libscan
_tk = open(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TKERNEL.EXE'), 'rb').read()
os.makedirs(os.path.join(R, 'build', 'gen'), exist_ok=True)
EXE = os.path.join(R, 'build', 'gen', 'driver.exe')
open(EXE, 'wb').write(_tk[:0xDB30])
SRC = os.path.join(R, 'src', 'driver')
F=[0x0,0x50a,0x589,0x59f,0x5ad,0x5ed,0x5fd,0x8ef,0x8f6,0x908,0x9cf,0x9d2,0x9f3,0x9fa,0xbb9]
END=0xD330
SEGS=[]
for i,f in enumerate(F):
    lo=f*16; hi=F[i+1]*16 if i+1<len(F) else END
    if f==0x9d2: hi=0x9D20+0x207
    decl="segment para stack 'CODE'" if f==0x9d2 else "segment para public 'CODE'"
    SEGS.append(('S%03X'%f,lo,hi,'code',decl,f))
SEGS.append(('SD33',END,END,'bss',"segment para public 'BSS'",0xd33))
SEGNAME={f:'S%03X'%f for f in F}; SEGNAME[0xd33]='SD33'
ENTRIES=[0x9fa9]
NAMES={0x9fa9:'start'}
HEAD='\t.286p\n\tlocals'
TAIL='\tend\tstart'
TRACE_ONLY=True
import struct as _st
_d=open(EXE,'rb').read(); _img=_d[0x800:]
_n=_st.unpack_from('<H',_d,6)[0]; _ro=_st.unpack_from('<H',_d,0x18)[0]
_rel=set(s*16+o for o,s in (_st.unpack_from('<HH',_d,_ro+4*k) for k in range(_n)))
for _r in sorted(_rel):
    if _d[0x800+_r-3:0x800+_r-2] and _img[_r-3] in (0x9a,0xea):
        _o,_sv=_st.unpack_from('<HH',_img,_r-2); ENTRIES.append(_sv*16+_o)
NODD={0x56AC}

# the five modules
SEGS=[(x[0],x[1],x[2],x[3],x[4].replace('para','byte'),x[5]) if x[0] in ('S000','S9FA') else x for x in SEGS]
D=dict((s[0],s) for s in SEGS)
def P(name,base,lo,hi): s=D[base]; return (name,lo,hi,s[3],s[4],s[5],base)
A,B,C1,C2=0xA7E4,0xB74F,0x48E0,0x4F13
SEGS=[P('FA0','S9FA',0x9FA0,0x9FA9),P('FA1','S9FA',0x9FA9,A),
 P('S0a','S000',0,C1),P('FA2','S9FA',A,B),
 P('S0b','S000',C1,C2),P('S50A','S50A',0x50A0,0x5890),P('FA3','S9FA',B,0xBB90),
 P('S0c','S000',C2,0x50A0),P('S9CF','S9CF',0x9CF0,0x9D20)]+[D[n] for n in ('S589','S59F','S5AD','S5ED','S5FD','S8EF','S8F6','S908','S9D2','S9F3','SBB9')]
DECL=''.join("%s\t%s\n%s\tends\n"%(n,D[n][4],n) for n in ('S000','S50A','S589','S59F','S5AD','S5ED','S5FD','S8EF','S8F6','S908','S9CF','S9D2','S9F3','S9FA','SBB9','SD33'))
HEAD='\t.286p\n\tlocals\n'+DECL
MODULES=[('M0.ASM',['FA0']),('M1.ASM',['FA1']),('M2.ASM',['S0a','FA2']),('M3.ASM',['S0b','S50A','FA3']),('M4.ASM',['S0c','S9CF','S589','S59F','S5AD','S5ED','S5FD','S8EF','S8F6','S908','S9D2','S9F3','SBB9'])]
NEAR_EXTRNS=True
SELFSEG=['S0a','FA0','S50A','S9CF']
NODD=NODD|set([3570, 3574, 3578, 3582, 3586, 3590, 3594, 3598, 3602, 3606, 3610, 3614, 3618, 3622, 3626, 3630, 3634, 3638, 3642, 3646, 3650, 3654, 3658, 3662, 3666, 3670, 3674, 3678, 3682, 3686, 3690, 3694, 3698, 3702, 3706, 3710, 3714, 3718, 3816, 3944, 4056])
NODD=NODD|{0x4B8A}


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
                              '{objs},TL,TL', linker='TC201')
    return libscan.load_image(exe), log + log2

# follow the compiler's switch tables (../../../tools/exegen.py: SWITCHES); and trace the raw
# runs an earlier draft left that begin with a C prologue (push bp; mov bp, sp): functions only
# pointers reach (from ../../../tools/rawstarts.py)
SWITCHES = True
import json as _json
_rf = os.path.join(SPEC_DIR, 'driver_raw.json')
if os.path.exists(_rf):
    ENTRIES += _json.load(open(_rf))

# the variables after the VCPI switch (`int 67h` with AX=DE0Ch does not come back here), which
# the code reaches through cs: (L04C9B and on): data
CODEDATA = [(0x4C9B, 0x4CAF)]
DATA = dict(globals().get('DATA', {}))
for _a in (0x4C9B, 0x4C9D, 0x4C9F, 0x4CAB, 0x4CAD):     # each variable on its own line
    DATA.setdefault(_a, ('bytes', None))

# names and comments, from tools/gen/driver_names.tsv (address, name, comment; '|' breaks a line)
_nf = os.path.join(SPEC_DIR, 'driver_names.tsv')
COMMENTS = dict(globals().get('COMMENTS', {}))
if os.path.exists(_nf):
    for _l in open(_nf):
        _p = _l.rstrip('\n').split('\t')
        if len(_p) >= 2 and _p[0] and not _p[0].startswith('#'):
            NAMES[int(_p[0], 16)] = _p[1]
            if len(_p) > 2 and _p[2]: COMMENTS[int(_p[0], 16)] = _p[2].replace('|', '\n')
DERIVED_NAMES = True
# far addresses with no relocation (exegen FAR_NAMES): the protected-mode code's selector, and the
# stub whose target is patched at run time
FAR_NAMES = {(0x20, 0): 'PROTECTED_CODE_SELECTOR', (0, 0): 'PATCHED_FAR_TARGET'}
BRANCH_GROUPS = True
