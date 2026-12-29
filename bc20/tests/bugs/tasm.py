"""Tests of TASM. usage: tasm.py write|check DIR"""
import os, struct, sys
how, d = sys.argv[1:]


def text(file, *lines):
    open(f'{d}/{file}', 'w', newline='').write(''.join(l + '\r\n' for l in lines))


def records(path):
    b = open(path, 'rb').read()
    at = 0
    while at < len(b):
        n = struct.unpack('<H', b[at + 1:at + 3])[0]
        yield b[at], b[at + 3:at + 2 + n]
        at += 3 + n


if how == 'write':
    # line numbers in a segment of a group: below 64 KB (LINELOW), and above it (LINEHIGH), 400 lines
    for file, start in ('LINELOW', 0), ('LINEHIGH', 0x10000):
        text(file + '.ASM', '\t.386', 'GRP\tgroup\tCODE', "CODE\tsegment para public use32 'CODE'", '\tassume\tcs:GRP',
             f'\tdb\t{start} dup (90h)' if start else '', *(['\tnop'] * 400), 'CODE\tends', '\tend')
    # an @file in an @file. The outer one goes on after it with a short rest (NESTS) or a long one (NESTL).
    text('ONE.ASM', '\tifdef\tLAST', '\t%out\tLAST is defined', '\telse', '\t%out\tLAST is NOT defined', '\tendif', '\tend')
    text('INNER.RSP', '/dINSIDE')
    for file, n in ('NESTS', 10), ('NESTL', 100):
        text(file + '.RSP', '@INNER.RSP', *([f'/dA{i:02}=1' for i in range(n)]), '/dLAST', 'ONE')
    text('PLAINL.RSP', '/dINSIDE', *([f'/dA{i:02}=1' for i in range(100)]), '/dLAST', 'ONE')
    # comment records in hexadecimal: E9h 'A' 'B', and one of a single digit
    code = "_TEXT\tsegment byte public 'CODE'", '\tnop', '_TEXT\tends'
    text('COMENT0.ASM', '\t?debug\tS "x.c"', *code, '\t?debug\tC E94142', '\tend')
    text('COMENT1.ASM', '\t?debug\tS "x.c"', *code, '\t?debug\tC E', '\tend')
else:
    for file in 'LINELOW', 'LINEHIGH':
        print(file)
        for kind, r in records(f'{d}/{file}.OBJ'):
            if kind in (0x94, 0x95):
                n = 2 if r[0] & 0x80 else 1
                group = (r[0] & 0x7F) << 8 | r[1] if n == 2 else r[0]
                print(f'   record {kind:02X}h, group {group:04X}h, segment {r[n]}, {(len(r) - n - 1) // (6 if kind & 1 else 4)} lines')
    for file in 'COMENT0', 'COMENT1':
        if not os.path.exists(f'{d}/{file}.OBJ'):
            print(file, 'no object file')
            continue
        print(file, *[f'{k:02X}: {r.hex(" ")}' for k, r in records(f'{d}/{file}.OBJ')], sep='\n   ')
