"""A communal name of two kinds. usage: tlcomdef.py write|check DIR"""
import struct, sys
from omf import *
how, d = sys.argv[1:]
if how == 'write':
    a = Module('defs')
    a.lnames('', 'CODE', 'CODE', 'DATA', 'DATA', 'DGROUP')
    a.segdef(0, 2, 3, combine=2)
    a.segdef(0x40, 4, 5, combine=2)
    a.grpdef(6, 2)
    a.comdef('_shared', 0x62, 2)                 # near, two bytes
    a.pubdef(1, 2, ('_one', 0x11), ('_two', 0x22), ('_three', 0x33))
    a.ledata(2, bytes(0x40))
    a.modend()
    a.write(d + '/DEFS.OBJ')
    for file, kind in (('SAME', 0x62), ('OTHER', 2)):
        m = Module('user')
        m.lnames('', 'CODE', 'CODE', 'DATA', 'DATA', 'DGROUP')
        m.segdef(8, 2, 3, combine=2)
        m.segdef(0, 4, 5, combine=2)
        m.grpdef(6, 2)
        m.comdef('_shared', kind, 2)             # OTHER: a communal in this module's segment 2
        m.extdef('_one', '_two', '_three')       # externals 2, 3, 4
        m.ledata(1, bytes(6) + b'\xeb\xfe')
        # frame = the group, target = external, no displacement
        m.fixupp(b''.join(offset16(2 * i) + b'\x16' + index(1) + index(2 + i) for i in range(3)))
        m.modend((1, 1, 6))
        m.write(d + f'/{file}.OBJ')
else:
    for file in 'SAME', 'OTHER':
        try:
            im, rel = image(f'{d}/{file}.EXE')
            print(file, 'the offsets of _one, _two, _three:', [hex(x) for x in struct.unpack('<3H', im[:6])])
        except FileNotFoundError:
            print(file, 'no EXE')
