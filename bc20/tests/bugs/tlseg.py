"""More tests of TLINK for DOS programs. usage: tlseg.py write|check DIR"""
import struct, sys
from omf import *
how, d = sys.argv[1:]
if how == 'write':
    # 300 segments: each gets its number as a word
    with open(d + '/MANY.ASM', 'w', newline='') as f:
        for i in range(1, 301):
            f.write(f"S{i}\tsegment word public 'CODE'\r\nL{i}\tdw\t{i}\r\nS{i}\tends\r\n")
        f.write("T\tsegment word public 'CODE'\r\nstart:\tnop\r\nT\tends\r\n\tend\tstart\r\n")
    # two repeated blocks: 40h zeros once, and 200 times 8 bytes with a segment address. In SECOND the address is after
    # the 64th byte of the record's data; in FIRST the block with it comes first.
    for file in 'FIRST', 'SECOND':
        m = Module(file)
        m.lnames('', 'CODE', 'CODE', 'TAB', 'DATA')
        m.segdef(4, 2, 3, align=3)
        m.segdef(0x40 + 200 * 8, 4, 5, align=3)
        m.ledata(1, b'\xeb\xfe\x34\x12')
        zeros = struct.pack('<HH', 1, 0) + b'\x40' + bytes(0x40)
        table = struct.pack('<HH', 200, 0) + b'\x08' + bytes(8)
        body = zeros + table if file == 'SECOND' else table + zeros
        m.record(0xA2, index(2) + struct.pack('<H', 0) + body)
        m.fixupp(base16(5 + 2 + (len(zeros) if file == 'SECOND' else 0)) + b'\x54' + index(1))
        m.modend((1, 1, 0))
        m.write(f'{d}/{file}.OBJ')
    # a record type that does not exist, in the place of the data (EA for A0)
    m = Module('odd')
    m.lnames('', 'CODE', 'CODE')
    m.segdef(4, 2, 3)
    m.record(0xEA, index(1) + b'\0\0' + b'\xeb\xfe\x11\x22')
    m.modend((1, 1, 0))
    m.write(d + '/ODD.OBJ')
    # a small group, and then a segment without a group that two modules make larger than 64 KB
    for n, grouped in (('GROUP', 1), ('ALONE', 0)):
        m = Module(n)
        m.lnames('', 'CODE', 'CODE', 'SMALL', 'BIG', 'BIGCLASS', 'GRP')
        m.segdef(4, 2, 3, combine=2)
        m.segdef(40000, 5, 6, combine=2)
        if grouped:
            m.grpdef(7, 1)
        m.ledata(1, b'\xeb\xfe\0\0')
        m.modend((1, 1, 0))
        m.write(f'{d}/{n}.OBJ')
    m = Module('more')
    m.lnames('', 'BIG', 'BIGCLASS')
    m.segdef(40000, 2, 3, combine=2)
    m.modend()
    m.write(d + '/MORE.OBJ')
else:
    im, rel = image(d + '/MANY.EXE')
    words = struct.unpack(f'<{len(im) // 2}H', im)
    print('MANY: segments 1 to 4:', words[:4], ' segments 256 to 260:', words[255:260])
    for f in 'FIRST', 'SECOND':
        try:
            im, rel = image(f'{d}/{f}.EXE')
            first = open(f'{d}/{f}.EXE', 'rb').read()
            print(f, 'relocations:', len(rel), ' bytes of the header:', struct.unpack('<H', first[8:10])[0] * 16,
                  ' the program starts with', im[:4].hex(' '))
        except Exception as e:
            print(f, e)
    im, rel = image(d + '/ODD.EXE')
    print('ODD: the image is', im.hex())
