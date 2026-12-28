"""An .ICO file from a picture in text, for the resource compiler.

    icon.py PICTURE.PIC OUT.ICO

A picture is 32 lines of 32 characters, the top line first: a hexadecimal digit is one of the 16
standard colours, and a dot lets the screen through. Lines that start with a semicolon are
comments. The .ICO file is what Microsoft's SDKPAINT writes for one icon of 32 by 32 in 16
colours: the directory, the bitmap's header and palette, the colours and the mask, both from the
bottom line up."""
import struct, sys

SIZE = 32
PALETTE = [(0, 0, 0), (0x80, 0, 0), (0, 0x80, 0), (0x80, 0x80, 0), (0, 0, 0x80), (0x80, 0, 0x80), (0, 0x80, 0x80),
           (0x80, 0x80, 0x80), (0xC0, 0xC0, 0xC0), (0xFF, 0, 0), (0, 0xFF, 0), (0xFF, 0xFF, 0), (0, 0, 0xFF),
           (0xFF, 0, 0xFF), (0, 0xFF, 0xFF), (0xFF, 0xFF, 0xFF)]        # red, green, blue


def icon(text):
    rows = [l.strip() for l in text.splitlines() if l.strip() and not l.startswith(';')]
    if len(rows) != SIZE or any(len(r) != SIZE for r in rows):
        sys.exit('icon.py: a picture has %d lines of %d characters' % (SIZE, SIZE))
    rows.reverse()
    colours = b''.join(bytes.fromhex(r.replace('.', '0')) for r in rows)
    mask = b''.join(int(''.join('01'[c == '.'] for c in r), 2).to_bytes(SIZE // 8, 'big') for r in rows)
    bitmap = struct.pack('<IiiHHIIiiII', 40, SIZE, 2 * SIZE, 1, 4, 0, len(colours) + len(mask), 0, 0, 0, 0)
    bitmap += b''.join(bytes((b, g, r, 0)) for r, g, b in PALETTE) + colours + mask
    return struct.pack('<HHHBBHHHII', 0, 1, 1, SIZE, SIZE, 16, 0, 0, len(bitmap), 22) + bitmap


if __name__ == '__main__':
    open(sys.argv[2], 'wb').write(icon(open(sys.argv[1]).read()))
