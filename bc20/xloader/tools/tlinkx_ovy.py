"""TLINKX.OVY's YO layout for ../../tools/mz2yo.py, computed from the DOS program TLINK links.

    python3 tools/tlinkx_ovy.py IMAGE.MAP SRC_DIR OUT.py

build.py links src/ovy/tlinkx/ (TLINKX.ASM first: it declares every segment in image order) as
a DOS program with TLINK 4.0; this reads TLINK's map of it and writes the descriptors, the
image size and the header's start-up values for mz2yo.py (tools/ovylayout.py does the work).
What is fixed is SEGMENTS below: 30 segments in selector order, each a data and a code
descriptor (selectors k*10h+7 and k*10h+0Fh, numbers in the code). The bases and limits come
from the map, so when the core (CORE_TEXT) changes size its limit and the base of
every later segment follow. Read from the program and the source:
  - each base: the segment's frame (the paragraph it starts in) plus 100h (README's
    coordinates: base = image address + 100h); the overlay library's selectors (107h..187h)
    start inside OVRGROUP_DATA, from OVRGROUP_DATA+700h;
  - each limit: the segment's last byte less its frame. Two descriptors do not follow
    TLINKX.ASM's segments: the stack (0F7h, 800h bytes) starts at TLDATA's last 100h bytes
    (which TLDATA's own descriptor leaves out) and ends 100h before OVRGROUP_DATA's end; and
    57h/5Fh is a segment of no bytes at RSCMP_TEXT's start. TLINK's tables (1D7h) have
    TABLES_SIZE bytes (the equate in ../tlink/src/core/TLXVARS.INC); the rest of the limits are the original's
    numbers (FFFFh, FFFEh, 1D7h, 2);
  - the image: the program up to FBOV_HEADER (the overlay block);
  - the start-up values: DS = ES = 7, SS = 0F7h and ESP = its size (800h), CS:EIP the map's
    entry point (1Fh:282h).
For the source as Borland built it this gives the original's table: CORE_TEXT 0..0BC9Fh at
base 100h, _TEXT at base 0BDA0h, ..., CODE2 at 0CE30h, TLDATA at 0FCF0h, DGROUP at 111E0h,
TLINK's tables at 11810h, an image of 213F0h bytes."""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ovylayout

SEGMENTS = [
    (None, 0, 0xFF),                                          # 07h: the 100h-byte block before the image
    ('CORE_TEXT', 0, 'END'),                                  # 17h/1Fh: the core (../tlink/src/core)
    ('_TEXT', 0, 'END'),                                      # 27h/2Fh
    ('SETJMP_TEXT', 0, 'END'),                                # 37h/3Fh
    ('UNMANGLE_TEXT', 0, 'END'),                              # 47h/4Fh
    ('RSCMP_TEXT', 0, ('LEN', 0)),                            # 57h/5Fh: no bytes, at RSCMP_TEXT's start
    ('RSCMP_TEXT', 0, 'END'),                                 # 67h/6Fh
    ('RSLEN_TEXT', 0, 'END'),                                 # 77h/7Fh
    ('CHARCASE_TEXT', 0, 'END'),                              # 87h/8Fh
    ('RMSET_TEXT', 0, 'END'),                                 # 97h/9Fh
    ('RSCPY_TEXT', 0, 'END'),                                 # 0A7h/0AFh
    ('RMMOVE_TEXT', 0, 'END'),                                # 0B7h/0BFh
    ('RSCAT_TEXT', 0, 'END'),                                 # 0C7h/0CFh
    ('CODE2', 0, 'END'),                                      # 0D7h/0DFh: the heap
    ('TLDATA', 0, ('END', -0x100)),                           # 0E7h: the messages
    ('OVRGROUP_DATA', -0x100, ('END', -0x100)),               # 0F7h: the stack: TLDATA's last 100h bytes on
    ('OVRGROUP_DATA', 0x700, 0xFFFF),                         # 107h: the overlay library's, to 187h
    ('OVRGROUP_DATA', 0x700, 0xFFFF),                         # 117h
    ('OVRGROUP_DATA', 0x700, 0xFFFF),                         # 127h
    ('OVRGROUP_DATA', 0x700, 0x1D7),                          # 137h
    ('OVRGROUP_DATA', 0x770, 0xFFFE),                         # 147h
    ('OVRGROUP_DATA', 0x770, 0xFFFE),                         # 157h
    ('OVRGROUP_DATA', 0x780, 0xFFFE),                         # 167h
    ('OVRGROUP_DATA', 0x790, 0xFFFE),                         # 177h
    ('OVRGROUP_DATA', 0x7E0, 0xFFFE),                         # 187h
    (('BUILTIN_NAME_TEXT', 'BUILTIN_NAME_TABLE'), 0, 'END'),  # 197h: the built-in names
    (('_DATA', '_BSS'), 0, 'END'),                            # 1A7h: DGROUP
    ('_BSS', 0, 2),                                           # 1B7h
    ('TABLES_IMAGE', 0, 0xFFFF),                              # 1C7h
    ('TABLES_IMAGE', 0, 'TABLES_SIZE-1'),                     # 1D7h: TLINK's tables (DS)
]
STACK, ESP = 15, None       # SS = 0F7h, ESP = its size
IMAGE_END = 'FBOV_HEADER'


def layout(map_path, src):
    own = os.path.join(src, 'TLXVARS.INC')      # tools/padtest.py has a copy in src/
    core = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tlink', 'src', 'core', 'TLXVARS.INC')
    text = open(own if os.path.exists(own) else core, encoding='latin1').read()
    m = re.search(r'^TABLES_SIZE\s+equ\s+([0-9A-F]+)h', text, re.M | re.I)
    if not m: sys.exit('tlinkx_ovy.py: no TABLES_SIZE in TLXVARS.INC')
    return ovylayout.layout(SEGMENTS, map_path, STACK, ESP, IMAGE_END, {'TABLES_SIZE-1': int(m[1], 16) - 1})


if __name__ == '__main__':
    ovylayout.write(sys.argv[3], 'tlinkx', *layout(sys.argv[1], sys.argv[2]))
