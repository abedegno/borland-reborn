# BCCX.OVY: the spec for ../../../tools/genloop.py. 17 modules of 12 segments (one file is too
# big for TASM); traced from the routines found by matching bcc's functions (bccx_entries.json),
# with their names. The overlay block is still bytes.
import os
PROG, ENTRY_FILE = 'BCCX', 'bccx_entries.json'
exec(open(os.path.join(SPEC_DIR, 'ovy_common.py')).read())
_names = [s[0] for s in SEGS]
MODULES = [('M%02d.ASM' % (k // 12), _names[k:k + 12]) for k in range(0, len(_names), 12)]
ENTRIES = sorted(_e)
NAMES = {}
_seen = set()
for _a, _n in sorted(_e.items()):
    if _n.isidentifier() and _n not in _seen and len(_n) <= 32:
        NAMES[_a] = _n; _seen.add(_n)
TAIL = '\tend'
