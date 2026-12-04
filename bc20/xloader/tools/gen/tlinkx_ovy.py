# TLINKX.OVY: the spec for ../../../tools/genloop.py. One module; traced from the entry (282h)
# and from the routines found by matching tlink's core (ovy_entries.json), with their names.
import os, re
PROG, ENTRY_FILE = 'TLINKX', 'ovy_entries.json'
exec(open(os.path.join(SPEC_DIR, 'ovy_common.py')).read())
ENTRIES = [0x282] + sorted(_e)
NAMES = {0x282: 'start'}
_seen = set(NAMES.values())
for _a, _n in sorted(_e.items()):
    if not re.match(r'L[0-9A-F]{5}$', _n) and _n not in _seen and _a not in NAMES:
        NAMES[_a] = _n; _seen.add(_n)
TAIL = '\tend\tstart'
SRC = os.path.join(SRC, 'TLINKX.ASM')

# and every instruction start of tlink's core whose bytes occur exactly once here, with the
# core's names
import matchstarts
_m = matchstarts.starts([os.path.join(R, '..', 'tlink', 'src', 'core', 'TLINK.ASM')],
                        os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'),
                        libscan.load_image(EXE)[:_isz], names=True)
ENTRIES += sorted(_m)
for _a, _n in sorted(_m.items()):
    if _n and _n not in _seen and _a not in NAMES:
        NAMES[_a] = _n; _seen.add(_n)

# and tlink's functions past the core (the demangler, the heap, the library routines), from its
# link map, where their bytes occur exactly once here (needs tlink built: make -C ../tlink check)
_map = os.path.join(R, '..', 'tlink', 'build', 'link', 'out', 'TLINK.MAP')
if os.path.exists(_map):
    _img, _rel = matchstarts.image_and_relocs(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'))
    _t = libscan.load_image(EXE)[:_isz]
    _txt = open(_map).read()
    for _s, _o, _n in re.findall(r'^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)', _txt[_txt.index('Publics by Value'):], re.M):
        _a = int(_s, 16) * 16 + int(_o, 16)
        if _a < 0xBF90:
            continue
        _pat = b''.join(b'.' if _a + k in _rel else re.escape(_img[_a + k:_a + k + 1]) for k in range(14))
        _h = [x.start() for x in re.finditer(_pat, _t, re.S)]
        if len(_h) == 1:
            ENTRIES.append(_h[0])
            if _n not in _seen and _h[0] not in NAMES and _n.isidentifier():
                NAMES[_h[0]] = _n; _seen.add(_n)

# and the start of each raw run an earlier draft left in the code (../../../tools/rawstarts.py),
# less those that tlink's source shows as data and those that look like switch tables
ENTRIES += json.load(open(os.path.join(SPEC_DIR, 'tlinkx_raw.json')))
