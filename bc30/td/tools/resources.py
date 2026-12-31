"""The resources of TDW.EXE and TPROFW.EXE of Borland C++ 3.0, a .RES file for the resource compiler, from pictures in text.

    resources.py PICTURES.PIC OUT.RES

Each program has one icon, ICON_1, in three pictures: 32 by 32 in 16 colours and in black and white, and 32 by 16 for a CGA. The numbers of the
pictures have gaps in TDW.EXE (1, 5 and 6), which RC never makes from an .ICO file: so a resource editor had saved the icon.

A picture begins with a line `picture NUMBER WIDTHxHEIGHT COLOURS`. Its rows follow, the top one first: a hexadecimal digit is a colour (1 is white
when there are two), and a dot lets the screen through. Lines that start with a semicolon are comments. A line `flags NUMBER` gives the pictures other flags than 1030h."""
import os, re, struct, sys

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'bc20', 'wrsetup', 'tools'))
from icon import PALETTE

RT_ICON, RT_GROUP_ICON, RT_NAME_TABLE = 3, 14, 15
GROUP, NAME = 1, b'ICON_1'      # the program loads the icon by its number; the table of names says which name it had
FLAGS = 0x1030                  # movable, pure, discardable


def pictures(text):
    """[(number, width, height, colours, rows)]"""
    out = []
    for l in text.splitlines():
        m = re.match(r'picture (\d+) (\d+)x(\d+) (\d+)$', l.strip())
        if m:
            out.append((*map(int, m.groups()), []))
        elif l.strip() and l[0] != ';' and not l.startswith('flags '):
            out[-1][4].append(l.strip())
    for n, w, h, c, rows in out:
        if len(rows) != h or any(len(r) != w for r in rows) or c not in (2, 16):
            sys.exit('resources.py: picture %d is not %d by %d in 2 or 16 colours' % (n, w, h))
    return out


def bitmap(w, h, colours, rows):
    """what Windows keeps for a picture: header, palette, the colours and the mask, both from the bottom line up"""
    bits = {2: 1, 16: 4}[colours]; rows = rows[::-1]
    line = lambda r: int(''.join(format(int(c.replace('.', '0'), 16), '0%db' % bits) for c in r), 2).to_bytes(w * bits // 8, 'big')
    colour = b''.join(map(line, rows)); mask = b''.join(int(''.join('01'[c == '.'] for c in r), 2).to_bytes(w // 8, 'big') for r in rows)
    table = PALETTE if colours == 16 else [PALETTE[0], PALETTE[15]]
    return struct.pack('<IiiHHIIiiII', 40, w, 2 * h, 1, bits, 0, len(colour) + len(mask), 0, 0, 0, 0) + b''.join(bytes((b, g, r, 0)) for r, g, b in table) + colour + mask


def resource(kind, number, flags, data):
    return b'\xff' + struct.pack('<H', kind) + b'\xff' + struct.pack('<HHI', number, flags, len(data)) + data


def res(text):
    picture_flags = int((re.search(r'(?m)^flags ([0-9A-F]+)$', text) or [0, '1030'])[1], 16)
    every = [(n, w, h, c, bitmap(w, h, c, rows)) for n, w, h, c, rows in pictures(text)]
    group = struct.pack('<HHH', 0, 1, len(every)) + b''.join(
        struct.pack('<BBBBHHIH', w, h, c, 0, {2: 1, 16: 4}[c], 1, len(d), n) for n, w, h, c, d in every)
    entry = struct.pack('<HH', RT_GROUP_ICON, 0x8000 + GROUP) + b'\0' + NAME + b'\0'
    names = struct.pack('<H', len(entry) + 2) + entry + b'\0\0'
    # the group is the .ICO file, whose directory became shorter in its place by two bytes for each picture. So the pictures are here once more:
    # nothing reads them
    rest = bytes(2 * len(every)) + b''.join(e[4] for e in every)
    return resource(RT_NAME_TABLE, 1, FLAGS, names) + resource(RT_GROUP_ICON, GROUP, FLAGS, group + rest) + \
        b''.join(resource(RT_ICON, n, picture_flags, d) for n, _, _, _, d in every)


if __name__ == '__main__':
    open(sys.argv[2], 'wb').write(res(open(sys.argv[1]).read()))
