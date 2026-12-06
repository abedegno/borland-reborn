"""TASMX.EXE's NE layout for ../tools/mz2ne.py, computed from the DOS program TLINK links.

    python3 tools/necfg.py TASMX.MAP TASMX.EXE OUT.py

TLINK 4.0 links src/TASMX1.ASM .. TASMX3.ASM as a DOS program whose five segments lie one after
another, each at a paragraph: SEG1 to SEG4 (code) and SEG5 (DGROUP, class DATA). mz2ne.py needs
each one's start in the program image, its length in the file, its size in memory and whether it
is data; the entry point; and the stack. All of it is read here from TLINK's map and the program,
so that the NE file follows the source when it changes size:

- the segments: start and length from the map's segment list;
- DGROUP's length in the file: TLINK leaves the uninitialized data at the end of the program out
  of the image, so the image ends where TASMX3.ASM's initialized data ends (DATA_END); its size in
  memory is the map's length, which ends at the top of the stack (STACK_TOP);
- the entry point from the map ("Program entry point at"), as a segment number and offset;
- the stack: at the end of DGROUP, the auto data segment (SP = DGROUP's size).

For the source as Borland built it this gives SEG1 0..0FF77h, SEG2 at 0FF80h (4F92h bytes), SEG3
at 14F20h (3Dh), SEG4 at 14F60h (17A2h), DGROUP at 16710h (36A0h bytes in the file, 5CE0h in
memory) and the entry point 4:0ADDh."""
import re, struct, sys

NAME = 'Tasm'
DESCRIPTION = 'Turbo Assembler'


def layout(map_path, exe_path):
    """[(start, length in the file, size in memory, is data)], (entry segment number, offset)"""
    segs, entry = [], None
    for line in open(map_path, encoding='latin1'):
        m = re.match(r'\s*([0-9A-F]{5})H\s+([0-9A-F]{5})H\s+([0-9A-F]{5})H\s+(\S+)\s+(\S+)', line)
        if m: segs.append((int(m[1], 16), int(m[3], 16), m[4], m[5]))
        m = re.search(r'entry point at\s+([0-9A-F]{4}):([0-9A-F]{4})', line)
        if m: entry = int(m[1], 16) * 16 + int(m[2], 16)
    exe = open(exe_path, 'rb').read()
    last, pages, _, header = struct.unpack_from('<HHHH', exe, 2)
    image = (pages - 1) * 512 + (last or 512) - header * 16
    names = [s[2] for s in segs]
    if names != ['SEG1', 'SEG2', 'SEG3', 'SEG4', 'SEG5'] or segs[-1][3] != 'DATA' or entry is None:
        sys.exit('necfg.py: unexpected map %s (segments %s)' % (map_path, names))
    out = []
    for start, length, name, cls in segs:
        if cls == 'DATA':
            if not 0 < image - start <= length:
                sys.exit('necfg.py: the program image (%Xh bytes) does not end inside DGROUP' % image)
            out.append((start, image - start, length, 1))
        else:
            out.append((start, length, length, 0))
    k = max(i for i, s in enumerate(segs) if s[0] <= entry)
    if entry - segs[k][0] >= segs[k][1] or segs[k][3] == 'DATA':
        sys.exit('necfg.py: the entry point %Xh is not in a code segment' % entry)
    return out, (k + 1, entry - segs[k][0])


def main():
    map_path, exe_path, out_path = sys.argv[1:4]
    segs, (es, ip) = layout(map_path, exe_path)
    ds = len(segs)
    with open(out_path, 'w') as f:
        f.write('# TASMX.EXE\'s NE layout, written by tools/necfg.py from TLINK\'s map and program\n')
        f.write('SEGS=[%s]\n' % ','.join('(0x%X,0x%X,0x%X,%d)' % s for s in segs))
        f.write('ENTRY=(%d,0x%04X); STACK=(%d,0x%04X); AUTODATA=%d\n' % (es, ip, ds, segs[-1][2], ds))
        f.write('NAME=%r; DESCRIPTION=%r\n' % (NAME, DESCRIPTION))


if __name__ == '__main__':
    main()
