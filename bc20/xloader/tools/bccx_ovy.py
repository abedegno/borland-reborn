"""BCCX.OVY's YO layout for ../../tools/mz2yo.py, computed from the DOS program TLINK links.

    python3 tools/bccx_ovy.py IMAGE.MAP SRC_DIR OUT.py

build.py links BCCX's objects and src/ovy/bccx/ as a DOS program with TLINK 4.0 (tools/
bccx_link.py); this reads TLINK's map of it and writes the descriptors, the image size and the
header's start-up values for mz2yo.py (tools/ovylayout.py does the work). What is fixed is
SEGMENTS below: 189 segments in selector order, each a data and a code descriptor (selectors
k*10h+7 and k*10h+0Fh, the numbers of FARENTRY.ASM's entry points). The bases and limits come from
the map:
  - each base: the segment's frame (the paragraph it starts in) plus 100h; the resident code
    segments are named for their original frames (F00410 ...), the overlay stubs STUB_Onnn;
  - each limit: the segment's last byte less its frame. Not one map segment each: 127h is
    RDOSAH alone, the first 0Ch bytes of F0A660 (13Fh is all of it); 197h is a segment of no
    bytes at F0AA10's start; DGROUP (0B87h) runs from _DATA to the end of _STACK; the overlay
    manager's selectors (307h..387h) start inside OVRGROUP_DATA, whose last 10h bytes have
    their own (387h); the stack's selectors (0BA7h..0BC7h) are 10h before _STACK, _STACK, and
    its last paragraph. The rest of the limits are the original's numbers (FFFFh, FFFEh, 4, 8);
  - the image: the program up to G181A0 (OVERLAYS.ASM, the overlay block's header);
  - the start-up values: DS = ES = 7, SS = 0BB7h and ESP = _STACK's length (1194h), CS:EIP the
    map's entry point (1Fh:0).
For the source as Borland built it this gives the original's table (F00000 at base 100h,
OVRGROUP_DATA at 0B4F0h, DGROUP at 0E290h) and an image of 181A0h bytes."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ovylayout

SEGMENTS = [
    (None, 0, 0xFF),                                # 07h: the 100h-byte block before the image
    ('F00000', 0, 'END'),                           # 17h/1Fh: the entry point
    ('F00410', 0, 'END'),
    ('F00940', 0, 'END'),
    ('F05BB0', 0, 'END'),
    ('F05C90', 0, 'END'),
    ('F05E60', 0, 'END'),
    ('F06030', 0, 'END'),
    ('F06180', 0, 'END'),
    ('F07960', 0, 'END'),
    ('F09910', 0, 'END'),
    ('F09FB0', 0, 'END'),
    ('F0A020', 0, 'END'),
    ('F0A1F0', 0, 'END'),
    ('F0A3B0', 0, 'END'),
    ('F0A430', 0, 'END'),
    ('F0A550', 0, 'END'),
    ('F0A600', 0, 'END'),
    ('F0A660', 0, ('LEN', 0x0C)),                   # 127h: RDOSAH, the first 0Ch bytes of F0A660
    ('F0A660', 0, 'END'),
    ('F0A680', 0, 'END'),
    ('F0A930', 0, 'END'),
    ('F0A9A0', 0, 'END'),
    ('F0A9D0', 0, 'END'),
    ('F0A9F0', 0, 'END'),
    ('F0AA10', 0, ('LEN', 0)),                      # 197h: no bytes, at F0AA10's start
    ('F0AA10', 0, 'END'),
    ('F0AA70', 0, 'END'),
    ('F0AAC0', 0, 'END'),
    ('F0AAF0', 0, 'END'),
    ('F0AB80', 0, 'END'),
    ('F0ABB0', 0, 'END'),
    ('F0ABD0', 0, 'END'),
    ('F0ABF0', 0, 'END'),
    ('F0AC10', 0, 'END'),
    ('F0AC90', 0, 'END'),
    ('F0ACB0', 0, 'END'),
    ('F0AD20', 0, 'END'),
    ('F0AD30', 0, 'END'),
    ('F0AD80', 0, 'END'),
    ('F0ADA0', 0, 'END'),
    ('F0ADC0', 0, 'END'),
    ('F0B050', 0, 'END'),
    ('F0B130', 0, 'END'),
    ('F0B160', 0, 'END'),
    ('F0B280', 0, 'END'),
    ('F0B300', 0, 'END'),
    ('F0B350', 0, 'END'),
    ('OVRGROUP_DATA', 0, 0xFFFF),                   # 307h: the overlay manager's data, to 387h
    ('OVRGROUP_DATA', 0, ('END', -0x10)),
    ('OVRGROUP_DATA', 0x1B0, 0xFFFE),
    ('OVRGROUP_DATA', 0x1D0, 0xFFFE),
    ('OVRGROUP_DATA', 0x1E0, 0xFFFE),
    ('OVRGROUP_DATA', 0x1F0, 0xFFFE),
    ('OVRGROUP_DATA', 0x1F0, 0xFFFE),
    ('OVRGROUP_DATA', 0x240, 0xFFFE),
    ('OVRGROUP_DATA', 0x830, 'END'),
    ('STUB_O056', 0, 'END'),                        # 397h: the overlay stubs, to 0B77h
    ('STUB_O057', 0, 'END'),
    ('STUB_O058', 0, 'END'),
    ('STUB_O059', 0, 'END'),
    ('STUB_O060', 0, 'END'),
    ('STUB_O061', 0, 'END'),
    ('STUB_O062', 0, 'END'),
    ('STUB_O063', 0, 'END'),
    ('STUB_O064', 0, 'END'),
    ('STUB_O065', 0, 'END'),
    ('STUB_O066', 0, 'END'),
    ('STUB_O067', 0, 'END'),
    ('STUB_O068', 0, 'END'),
    ('STUB_O069', 0, 'END'),
    ('STUB_O070', 0, 'END'),
    ('STUB_O071', 0, 'END'),
    ('STUB_O072', 0, 'END'),
    ('STUB_O073', 0, 'END'),
    ('STUB_O074', 0, 'END'),
    ('STUB_O075', 0, 'END'),
    ('STUB_O076', 0, 'END'),
    ('STUB_O077', 0, 'END'),
    ('STUB_O078', 0, 'END'),
    ('STUB_O079', 0, 'END'),
    ('STUB_O080', 0, 'END'),
    ('STUB_O081', 0, 'END'),
    ('STUB_O082', 0, 'END'),
    ('STUB_O083', 0, 'END'),
    ('STUB_O084', 0, 'END'),
    ('STUB_O085', 0, 'END'),
    ('STUB_O086', 0, 'END'),
    ('STUB_O087', 0, 'END'),
    ('STUB_O088', 0, 'END'),
    ('STUB_O089', 0, 'END'),
    ('STUB_O090', 0, 'END'),
    ('STUB_O091', 0, 'END'),
    ('STUB_O092', 0, 'END'),
    ('STUB_O093', 0, 'END'),
    ('STUB_0C830', 0, 'END'),
    ('STUB_O095', 0, 'END'),
    ('STUB_O096', 0, 'END'),
    ('STUB_O097', 0, 'END'),
    ('STUB_O098', 0, 'END'),
    ('STUB_O099', 0, 'END'),
    ('STUB_O100', 0, 'END'),
    ('STUB_O101', 0, 'END'),
    ('STUB_O102', 0, 'END'),
    ('STUB_O103', 0, 'END'),
    ('STUB_O104', 0, 'END'),
    ('STUB_O105', 0, 'END'),
    ('STUB_O106', 0, 'END'),
    ('STUB_O107', 0, 'END'),
    ('STUB_O108', 0, 'END'),
    ('STUB_O109', 0, 'END'),
    ('STUB_O110', 0, 'END'),
    ('STUB_O111', 0, 'END'),
    ('STUB_O112', 0, 'END'),
    ('STUB_O113', 0, 'END'),
    ('STUB_O114', 0, 'END'),
    ('STUB_O115', 0, 'END'),
    ('STUB_O116', 0, 'END'),
    ('STUB_O117', 0, 'END'),
    ('STUB_O118', 0, 'END'),
    ('STUB_O119', 0, 'END'),
    ('STUB_O120', 0, 'END'),
    ('STUB_O121', 0, 'END'),
    ('STUB_O122', 0, 'END'),
    ('STUB_0D0D0', 0, 'END'),
    ('STUB_O124', 0, 'END'),
    ('STUB_0D140', 0, 'END'),
    ('STUB_O126', 0, 'END'),
    ('STUB_O127', 0, 'END'),
    ('STUB_O128', 0, 'END'),
    ('STUB_O129', 0, 'END'),
    ('STUB_O130', 0, 'END'),
    ('STUB_O131', 0, 'END'),
    ('STUB_O132', 0, 'END'),
    ('STUB_O133', 0, 'END'),
    ('STUB_O134', 0, 'END'),
    ('STUB_O135', 0, 'END'),
    ('STUB_O136', 0, 'END'),
    ('STUB_O137', 0, 'END'),
    ('STUB_0D570', 0, 'END'),
    ('STUB_O139', 0, 'END'),
    ('STUB_O140', 0, 'END'),
    ('STUB_0D600', 0, 'END'),
    ('STUB_O142', 0, 'END'),
    ('STUB_0D690', 0, 'END'),
    ('STUB_O144', 0, 'END'),
    ('STUB_O145', 0, 'END'),
    ('STUB_O146', 0, 'END'),
    ('STUB_O147', 0, 'END'),
    ('STUB_O148', 0, 'END'),
    ('STUB_O149', 0, 'END'),
    ('STUB_0D8F0', 0, 'END'),
    ('STUB_O151', 0, 'END'),
    ('STUB_O152', 0, 'END'),
    ('STUB_O153', 0, 'END'),
    ('STUB_O154', 0, 'END'),
    ('STUB_O155', 0, 'END'),
    ('STUB_O156', 0, 'END'),
    ('STUB_O157', 0, 'END'),
    ('STUB_O158', 0, 'END'),
    ('STUB_O159', 0, 'END'),
    ('STUB_O160', 0, 'END'),
    ('STUB_O161', 0, 'END'),
    ('STUB_O162', 0, 'END'),
    ('STUB_0DCA0', 0, 'END'),
    ('STUB_0DCD0', 0, 'END'),
    ('STUB_O165', 0, 'END'),
    ('STUB_O166', 0, 'END'),
    ('STUB_O167', 0, 'END'),
    ('STUB_O168', 0, 'END'),
    ('STUB_O169', 0, 'END'),
    ('STUB_O170', 0, 'END'),
    ('STUB_O171', 0, 'END'),
    ('STUB_O172', 0, 'END'),
    ('STUB_O173', 0, 'END'),
    ('STUB_0DF30', 0, 'END'),
    ('STUB_O175', 0, 'END'),
    ('STUB_O176', 0, 'END'),
    ('STUB_O177', 0, 'END'),
    ('STUB_O178', 0, 'END'),
    ('STUB_O179', 0, 'END'),
    ('STUB_O180', 0, 'END'),
    ('STUB_O181', 0, 'END'),
    ('STUB_O182', 0, 'END'),
    (('_DATA', '_STACK'), 0, 'END'),                # 0B87h: DGROUP
    ('_BSS', 0, 4),                                 # 0B97h
    ('_STACK', -0x10, 8),                           # 0BA7h
    ('_STACK', 0, 0xFFFE),                          # 0BB7h: the stack
    ('_STACK', 0x1190, 'END'),                      # 0BC7h
]
STACK, ESP = 187, '_STACK'      # SS = 0BB7h, ESP = _STACK's length
IMAGE_END = 'G181A0'


def layout(map_path, src=None):
    return ovylayout.layout(SEGMENTS, map_path, STACK, ESP, IMAGE_END)


if __name__ == '__main__':
    ovylayout.write(sys.argv[3], 'bccx', *layout(sys.argv[1]))
