# TLINKX.EXE's loader: the spec for ../../../tools/genloop.py (and exegen.py).
#   ../tools/genloop.py tools/gen/tlinkx.py --check     (from bc20/xloader) regenerate src/tlinkx/
# The image is the large-model C0L, CL.LIB's modules (with trancopy's PUTC), and the loader's own
# code from 2A96h; DGROUP is paragraph 70Ch. The loader's own data sits between C0's (91h bytes)
# and the library's (from 3C8h), and its BSS is 2CEh bytes before the library's.
import os
PROG = 'TLINKX'
B = [(0x2A9, 0x2A96), (0x2F4, 0x2F46), (0x3E6, 0x3E60), (0x400, 0x4008), (0x434, 0x4340), (0x444, 0x4440),
     (0x446, 0x4460), (0x51F, 0x51F9), (0x575, 0x5750), (0x686, 0x6866), (0x6BA, 0x6BA0), (0x6FE, 0x6FE0),
     (0x6FF, 0x6FF0), (0x707, 0x7070)]
DG, DATA_END, ENTRY, TABLE = 0x70C0, 0x3C8, 0x2A96, 0x6FE0
CUTS = ['3FF']        # the far pointer at 3FFh starts BCC's second data record
exec(open(os.path.join(SPEC_DIR, 'loader_common.py')).read())
