"""Padded-build tests of TASM.EXE: proof that src/ survives code and data added anywhere.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make padtest

Each configuration copies src/ to a scratch directory, puts in pads (nops in the code,
bytes in DGROUP's data, `?` bytes in its BSS) at the points below, builds the copy with
tools/build.py, and runs the padded TASM.EXE beside Borland's TASM.EXE (toolchains/BC20/BIN)
in one DOS session on the sources in tests/ (one session, so the source files' times in the
objects are the same). The objects, listings, cross-reference files and console logs must be
the same, with dates, times and the memory left masked.

    control    no pads: the comparison itself (and whether the build is byte-identical)
    odd        1, 2, 3 or 5 bytes at every point, odd sizes in the data
    p16        16 bytes at every point
    p300       about 300 bytes at every point (CODE0 has room for about 1.6 KB in all)
    negative   3 bytes inside the listing texts after TXT_COMMON, which the code addresses as
               TXT_COMMON+k: the listings must come out wrong (it passes when they differ)

The tests (tests/): T1 macros, structures, records, an include file, a cross-reference, /zi
and .386, once plainly and once with /dEXTRA /m2 /w2; T2 errors, warnings and false
conditionals with /x; T3 .model large,c procedures with arguments and locals, Ideal mode,
ELSEIF, .fardata and real numbers with /la /m3 /mx; T4 explicit segments, groups and ORG
with /s /n /zd. Needs what tools/build.py needs (node, exhume, toolchains BC20 and TC201)."""
import os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import padlib
from padlib import Pad, Config

BIN = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN')
if os.path.isdir(os.path.join(R, 'toolchain', 'BC20')):
    BIN = os.path.join(R, 'toolchain', 'BC20', 'BIN')

# Where the pads go. The anchors are the ;@ address comments of Borland's layout, which a
# rename does not touch. Code pads go at the start of a module's part of a segment (no short
# jump crosses them); not after PARSE_THREE_OPERANDS in CODE0, nor before the start of M1's
# C0F9B (README: what is not position-independent).
POINTS = {
    'M1 CODE0':  Pad('M1.ASM', r';@00000$'),            # the first byte of the program
    'M1 C1455':  Pad('M1.ASM', r';@14551$'),            # after C1455's lone RET
    'M1 C1459':  Pad('M1.ASM', r';@1459C$'),            # the start-up code segment
    'M2 C0F9B':  Pad('M2.ASM', r';@0FA44$'),
    'M3 C0F9B':  Pad('M3.ASM', r';@1119A$'),
    'M3 CODE0':  Pad('M3.ASM', r'^\tassume\tcs:CODE0', where='after'),
    'M4 CODE0':  Pad('M4.ASM', r';@03208$'),
    'M4 C0F9B':  Pad('M4.ASM', r';@121FD$'),
    'M5 CODE0':  Pad('M5.ASM', r';@03226$'),
    'M5 C0F9B':  Pad('M5.ASM', r';@13ADA$'),
    'M6 CODE0':  Pad('M6.ASM', r';@033D6$'),            # before 0F944h, as it must be
    'DATA start':         Pad('M7.ASM', r';@15F61$', 'data'),   # DATA_START
    'layout records':     Pad('M7.ASM', r';@162EC$', 'data'),   # among the listing layouts
    'after SYMTAB_SECTIONS': Pad('M7.ASM', r';@1635E$', 'data'),
    'before TXT_ORG_100H':   Pad('M7.ASM', r';@17D77$', 'data'),
    'before STATEMENT_KEYWORDS': Pad('M7.ASM', r';@184C8$', 'data'),
    'BSS start':          Pad('M7.ASM', r';@19819$', 'bss'),
    # negative control: inside the run of texts after TXT_COMMON (TXT_COMMON+9 and on)
    'inside TXT_COMMON run': Pad('M7.ASM', r';@16417$', 'data', where='after'),
}
CODE = [p for p in POINTS if POINTS[p].kind == 'code']
DATA = ['DATA start', 'layout records', 'after SYMTAB_SECTIONS', 'before TXT_ORG_100H',
        'before STATEMENT_KEYWORDS']


def cycle(points, sizes):
    return [(p, sizes[i % len(sizes)]) for i, p in enumerate(points)]


CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', cycle(CODE, [1, 3, 5, 2]) + cycle(DATA, [3, 5, 9, 11, 7]) + [('BSS start', 7)],
           note='1-11 bytes everywhere'),
    Config('p16', [(p, 16) for p in CODE + DATA + ['BSS start']], note='16 bytes everywhere'),
    Config('p300', [('M1 CODE0', 301), ('M6 CODE0', 299), ('M3 CODE0', 301), ('M4 CODE0', 299),
                    ('M5 CODE0', 301)] +
           cycle([p for p in CODE if 'CODE0' not in p], [299, 301]) +
           cycle(DATA, [301, 299]) + [('BSS start', 301)], note='about 300 bytes everywhere'),
    Config('negative', [('inside TXT_COMMON run', 3)], expect='differ',
           note='3 bytes inside an item addressed as NAME+k: must differ'),
]

# (name, options with {o} for the output prefix, outputs)
TESTS = [
    ('1', '/c /zi /l T1.ASM,{o}1.OBJ,{o}1.LST,{o}1.XRF', ['OBJ', 'LST', 'XRF']),
    ('1E', '/dEXTRA /m2 /w2 /c /l T1.ASM,{o}1E.OBJ,{o}1E.LST', ['OBJ', 'LST']),
    ('2', '/x /l T2.ASM,{o}2.OBJ,{o}2.LST', ['OBJ', 'LST']),
    ('3', '/la /m3 /mx T3.ASM,{o}3.OBJ,{o}3.LST', ['OBJ', 'LST']),
    ('4', '/s /n /zd /l T4.ASM,{o}4.OBJ,{o}4.LST', ['OBJ', 'LST']),
]
REQUIRED = ['1.OBJ', '1.LST', '1.XRF', '1E.OBJ', '2.LST', '3.OBJ', '4.OBJ'] + ['%s.LOG' % t[0] for t in TESTS]


def run_tests(padded, original, work, shared):
    tests = os.path.join(work, 'tests')
    names = padlib.crlf_tests(os.path.join(R, 'tests'), tests)
    files = [(original, 'TASM.EXE'), (padded, 'TASMP.EXE')] + [(os.path.join(tests, n), n) for n in names]
    lines, outs = [], []
    for exe, o in (('TASM', 'O_'), ('TASMP', 'P_')):    # the original first: a padded TASM that hangs
        for name, opts, exts in TESTS:                   # leaves the original's outputs whole
            lines.append('%s %s > %s%s.LOG' % (exe, opts.format(o=o), o, name))
            outs += ['%s%s.%s' % (o, name, e) for e in exts + ['LOG']]
    out = os.path.join(work, 'run')
    padlib.dosrun(out, files, lines, outs, timeout=300, retries=2)
    return {n[2:]: (padlib.read(os.path.join(out, 'P_' + n[2:])), padlib.read(os.path.join(out, n)))
            for n in outs if n.startswith('O_')}


SUITE = padlib.Suite('tasm', R, os.path.join('out', 'TASM.EXE'), os.path.join(BIN, 'TASM.EXE'),
                     POINTS, CONFIGS, run_tests, required=REQUIRED)

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
