"""List the numbers in the code of the program's own sources that could be addresses: what the assembler or the compiler wrote, and not the linker.

    ../../.venv/bin/python tools/numbers.py [-v]

It reads the objects of the last tools/link.py. Four kinds:
- a word or byte of memory at a fixed place ([1234]) without a fixup: always listed, with its segment register;
- a place [register + number] with a number that is the address of a variable in TDW.EXE (symbols.tsv), or lies between 700h and 9C00h;
- a number of 16 bits in the code that is such an address. Most of these are sizes, masks, messages of Windows and the like.
- the other numbers of that size, for an address in the middle of an array.
For the second and the third the numbers under 200h are only counted (-v lists them): an address there looks like any small number.
A table between functions is decoded as code, too, and gives nonsense: those lines are no accesses."""
import collections, os, re, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, 'tools'), os.path.join(R, '..', '..', 'exhume', 'tools')]
from iced_x86 import Decoder, Formatter, FormatterSyntax, OpKind, Register
from fixups import fixups

PROLOGUE = 0x90D0, 0x5545                                  # of a function behind such a table: mov ax, ss / nop; inc bp / push bp
SIZE = {0: 1, 1: 2, 2: 2, 3: 4, 4: 1, 5: 2}


def main(a):
    named = collections.defaultdict(list)
    for l in open(os.path.join(R, 'symbols.tsv')):
        m = re.match(r'(\S+)\tDS:([0-9A-F]{4})', l)
        if m:
            named[int(m[2], 16)].append(m[1])
    form = Formatter(FormatterSyntax.MASM); found = collections.defaultdict(list); total = files = 0
    top = os.path.join(R, 'build', 'program', 'obj')
    for stem in sorted(os.listdir(top)):
        path = os.path.join(top, stem, stem + '.OBJ')
        if not os.path.exists(path):
            continue
        o = fixups(open(path, 'rb').read()); files += 1
        for i, s in enumerate(o['segs']):
            if not s or s[1] != 'CODE' or not s[2]:
                continue
            code = bytes(o['data'].get(i, b'')).ljust(s[2], b'\0')
            fixed = {f['off'] + k for f in o['fixups'] if f['seg'] == i for k in range(SIZE[f['loc']])}
            for x in Decoder(16, code, ip=0):
                total += 1
                c = Decoder(16, code[x.ip:x.ip + x.len], ip=x.ip); y = c.decode(); at = c.get_constant_offsets(y)
                where = '%s:%04X' % (stem, x.ip)
                if at.has_displacement and at.displacement_size == 2 and x.ip + at.displacement_offset not in fixed:
                    v = x.memory_displacement & 0xFFFF
                    if x.memory_base == Register.NONE and x.memory_index == Register.NONE and any(x.op_kind(k) == OpKind.MEMORY for k in range(x.op_count)):
                        found['1 fixed places'].append((v, where, form.format(x), ''))
                    elif v not in PROLOGUE and (v in named or 0x700 <= v < 0x9C00):
                        found['2 places by a register'].append((v, where, form.format(x), named[v][0] if v in named else ''))
                if at.has_immediate and at.immediate_size == 2 and x.ip + at.immediate_offset not in fixed:
                    v = x.immediate(next(k for k in range(x.op_count) if x.op_kind(k) in (OpKind.IMMEDIATE16, OpKind.IMMEDIATE8TO16))) & 0xFFFF \
                        if any(x.op_kind(k) == OpKind.IMMEDIATE16 for k in range(x.op_count)) else 0
                    if v in named:
                        found['3 numbers'].append((v, where, form.format(x), named[v][0]))
                    elif 0x700 <= v < 0x9C00:
                        found['4 numbers between 700h and 9C00h that no variable has as its address'].append((v, where, form.format(x), ''))
    print('%d objects, %d instructions' % (files, total))
    for kind in sorted(found):
        l = found[kind]; big = [t for t in l if '-v' in a or kind[0] == '1' or t[0] >= 0x200]
        print('== %s: %d, listed %d' % (kind[2:], len(l), len(big)))
        for t in big:
            print('   %-15s %-40s %s' % t[1:])


if __name__ == '__main__':
    main(sys.argv[1:])
