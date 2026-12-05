# The two OVY images' common spec, included by tlinkx_ovy.py and bccx_ovy.py after they set
# PROG and ENTRY_FILE (the routine starts, with names, matched from tlink's or bcc's sources).
# The image comes from ../../../tools/yo2mz.py, made under build/gen; its selectors are plain
# numbers (the binder left no relocations to show where they are).
import json, os, re, sys
R = os.path.abspath(os.path.join(SPEC_DIR, '..', '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import dosbuild, libscan, yo2mz
TC = os.path.join(R, '..', '..', 'toolchains')
_mz = os.path.join(R, 'build', 'gen', PROG.lower() + '_ovy.exe')
os.makedirs(os.path.dirname(_mz), exist_ok=True)
_info = yo2mz.convert(os.path.join(TC, 'BC20', 'BIN', PROG + '.OVY'), _mz)
EXE = _mz
SRC = os.path.join(R, 'src', 'ovy', PROG.lower())
_isz = _info['isz']
SEGS = [('Y%05X' % a, a, b, 'code' if a < _isz else 'data',
         "segment para public 'CODE'" if a < _isz else "segment byte public 'OVRDATA'", a >> 4) for a, b in _info['segs']]
SEGNAME = {a >> 4: 'Y%05X' % a for a, b in _info['segs']}
HEAD = '\t.286p\n\tlocals'
TRACE_ONLY = True
_e = {int(k, 16): v for k, v in json.load(open(os.path.join(SPEC_DIR, ENTRY_FILE))).items()}


def BUILD(files, work):
    objs, log = dosbuild.assemble(files, os.path.join(work, 'obj'))
    exe, log2 = dosbuild.link([objs[os.path.basename(f)[:-4].upper()] for f in files], os.path.join(work, 'out'), '{objs},TL,TL')
    return libscan.load_image(exe), log + log2

# the far calls go through the image's descriptors (no relocations): selector -> base, for every
# selector form (table bit, privilege level) of each descriptor's index
SELECTORS = {}
for _k, (_lim, _bl, _bh, _ac, _z) in enumerate(_info['desc']):
    for _low in range(8):
        SELECTORS[_k << 3 | _low] = _bl | _bh << 16
