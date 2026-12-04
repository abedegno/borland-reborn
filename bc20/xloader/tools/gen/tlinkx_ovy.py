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
