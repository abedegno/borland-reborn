"""Tests of TLINK for Windows programs. usage: tlwin.py write|check DIR"""
import struct, sys
from omf import *
how, d = sys.argv[1:]
HEAP = {'HEAPDEC': '12', 'HEAPZERO': '012', 'HEAPHEX': '0x12', 'HEAP08': '08'}
ORDS = {'ORDGAP': (1, 2, 250), 'ORDLOW': (1, 2, 300), 'ORDHIGH': (1, 2, 40000)}
SEGS = {'SEGPLAIN': "SEGMENTS\r\n  _TEXT CLASS 'CODE' PRELOAD FIXED\r\n",
        'SEGNUM': "SEGMENTS\r\n  _TEXT CLASS 'CODE' 99 PRELOAD FIXED\r\n"}
EXPS = {'EXPNAME': 0, 'EXPORD': 0x80, 'EXPRES': 0x80 | 0x40}        # EXPDEF: by name; with ordinal 7; the same and a resident name


def ne(path):
    data = open(path, 'rb').read()
    at = struct.unpack('<H', data[0x3C:0x3E])[0]
    word = lambda o: struct.unpack('<H', data[at + o:at + o + 2])[0]
    def names(p):
        out = []
        while data[p]:
            n = data[p]
            out.append((data[p + 1:p + 1 + n].decode('latin1'), struct.unpack('<H', data[p + 1 + n:p + 3 + n])[0]))
            p += n + 3
        return out
    segs = [struct.unpack('<4H', data[at + word(0x22) + 8 * i:][:8]) for i in range(word(0x1C))]
    return dict(heap=word(0x10), entries=data[at + word(4):at + word(4) + word(6)], segments=segs, align=word(0x32),
                resident=names(at + word(0x26)), other=names(struct.unpack('<I', data[at + 0x2C:at + 0x30])[0]), data=data)


def module(file, expdef=None):
    m = Module(file)
    m.lnames('', '_TEXT', 'CODE', '_DATA', 'DATA', 'DGROUP')
    m.segdef(16, 2, 3, combine=2)
    m.segdef(16, 4, 5, combine=2)
    m.grpdef(6, 2)
    m.pubdef(0, 1, ('ONE', 1), ('TWO', 2), ('THREE', 3))
    if expdef is not None:
        m.coment(0xA0, bytes([2, expdef]) + name('ONE') + b'\0' + (struct.pack('<H', 7) if expdef & 0x80 else b''))
    m.ledata(1, bytes(16))
    m.ledata(2, bytes(16))
    m.modend((1, 1, 0))
    m.write(f'{d}/{file}.OBJ')


def deffile(file, text):
    open(f'{d}/{file}.DEF', 'w', newline='').write(
        f"LIBRARY {file}\r\nDESCRIPTION 'x'\r\nEXETYPE WINDOWS\r\nCODE PRELOAD FIXED\r\nDATA PRELOAD FIXED SINGLE\r\n" + text)


if how == 'write':
    module('W')
    for f, n in HEAP.items():
        deffile(f, f'HEAPSIZE {n}\r\n')
    for f, o in ORDS.items():
        deffile(f, 'HEAPSIZE 16\r\nEXPORTS\r\n' + ''.join(f'  {n} @{i} RESIDENTNAME\r\n' for n, i in zip(('ONE', 'TWO', 'THREE'), o)))
    for f, t in SEGS.items():
        deffile(f, 'HEAPSIZE 16\r\n' + t)
    for f, x in EXPS.items():
        module(f, x)
        deffile(f, 'HEAPSIZE 16\r\n')
    # Frame threads. A word gets the offset of a place in segment 3, counted from group 1 (segments 2 and 3; 20h + 5).
    for f, thread in (('THR0F1', (0, 1)), ('THR1F1', (1, 1)), ('NOTHR', None), ('THR0F0', (0, 0)), ('THR1F0', (1, 0))):
        m = Module(f)
        m.lnames('', '_TEXT', 'CODE', '_DATA', 'DATA', 'DGROUP', '_BSS')
        m.segdef(16, 2, 3, combine=2)
        m.segdef(32, 4, 5, combine=2)
        m.segdef(16, 7, 5, combine=2)
        m.grpdef(6, 2, 3)
        m.ledata(1, bytes(16))
        fix = offset16(4)
        if thread:
            n, method = thread
            # the thread's index: group 1, or segment 3
            m.fixupp(bytes([0x40 | method << 2 | n]) + index(1 if method else 3) + fix + bytes([0x80 | n << 4 | 0]) + index(3) + struct.pack('<H', 5))
        else:
            m.fixupp(fix + bytes([0x10]) + index(1) + index(3) + struct.pack('<H', 5))
        m.ledata(2, bytes(32))
        m.modend((1, 1, 0))
        m.write(f'{d}/{f}.OBJ')
        deffile(f, 'HEAPSIZE 16\r\n')
else:
    show = lambda f: ne(f'{d}/{f}.EXE')
    for f in list(HEAP) + list(ORDS) + list(SEGS) + list(EXPS) + ['NOTHR', 'THR0F1', 'THR1F1', 'THR0F0', 'THR1F0']:
        try:
            x = show(f)
        except (FileNotFoundError, struct.error) as e:
            print(f, 'no EXE')
            continue
        if f in HEAP: print(f'HEAPSIZE {HEAP[f]}: the header has {x["heap"]}')
        elif f in SEGS: print(f, 'segment table:', [tuple(map(hex, s)) for s in x['segments']])
        elif f in ORDS: print(f, ORDS[f], 'entry table:', x['entries'].hex(' '), 'names:', x['resident'], x['other'])
        elif f in EXPS: print(f, 'resident:', x['resident'], 'not resident:', x['other'], 'entry table:', x['entries'].hex(' '))
        else:
            s = x['segments'][0]
            print(f, 'the word is', x['data'][(s[0] << x['align']) + 4:][:2].hex())
    for f in ('NOTHR', 'THR0F1', 'THR1F1', 'THR0F0', 'THR1F0'):
        try: print(f, 'as a DOS program: the word is', image(f'{d}/{f}D.EXE')[0][4:6].hex())
        except FileNotFoundError: print(f, 'no DOS EXE')
