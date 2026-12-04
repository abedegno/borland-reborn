# BCCX.EXE's loader: the spec for ../../../tools/genloop.py (and exegen.py). TLINKX's loader
# with a longer main and three more library routines; the same layout at other addresses.
import os
PROG = 'BCCX'
B = [(0x2BF, 0x2BFD), (0x32C, 0x32C1), (0x41D, 0x41DC), (0x438, 0x438C), (0x46C, 0x46C0), (0x47C, 0x47C0),
     (0x47E, 0x47E0), (0x557, 0x5579), (0x5AD, 0x5AD0), (0x6BE, 0x6BE6), (0x6F2, 0x6F20), (0x736, 0x7360),
     (0x737, 0x7370), (0x73F, 0x73F0)]
DG, DATA_END, ENTRY, TABLE = 0x7440, 0x448, 0x2BFD, 0x7360
CUTS = ['3FD']        # the far pointer at 3FDh starts BCC's second data record
NODD = {0x3D5C}       # a far pointer to S32C:0000, before that segment's first byte: two words
exec(open(os.path.join(SPEC_DIR, 'loader_common.py')).read())
