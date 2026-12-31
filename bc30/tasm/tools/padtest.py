"""Padded-build tests of TASM.EXE 3.0: proof that src/ survives code and data added anywhere.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make tasm-padtest        (in bc30)

As ../../bc20/tasm/tools/padtest.py: each configuration copies src/ to a scratch directory, puts
in pads (nops in the code, bytes in DGROUP's data, `?` bytes in its BSS) at the points below,
builds the copy with tools/build.py, and runs the padded TASM.EXE beside Borland's TASM.EXE
(toolchains/BC30/BIN) in one DOS session. The objects, listings, cross-reference files and console
logs must be the same, with dates, times and the memory left masked.

    control    no pads: the comparison itself (and whether the build is byte-identical)
    odd        1, 2, 3 or 5 bytes at every point, odd sizes in the data
    p16        16 bytes at every point
    p300       about 300 bytes at every point, as far as CODE0 and DGROUP have room for them
    negative   2 bytes inside STATEMENT_HANDLER_TABLE, which the code indexes as a whole (it
               passes when the outputs differ)

The tests: T1 to T4 of ../../bc20/tasm/tests (macros, structures, records, errors, procedures with
arguments, segments); T5 the new statements of 3.0, without and with errors; T6 VERSION, the MASM
directives, a USE32 segment and errors in the new statements. Needs what tools/build.py needs."""
import os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'bc20', 'tools'))
import padlib
from padlib import Pad, Config

BIN = os.path.join(R, '..', '..', 'toolchains', 'BC30', 'BIN')
TESTDIRS = [os.path.join(R, '..', '..', 'bc20', 'tasm', 'tests'), os.path.join(R, 'tests')]


def code(module, segment):
    """the start of a module's part of a segment: before its first line after the assume"""
    return Pad(module + '.ASM', r'^\tassume\tcs:%s\b' % segment, where='after')


# Where the pads go: at the start of a module's part of a segment (no short jump crosses it), and
# before a named item of the data.
POINTS = {'%s %s' % (m, s): code(m, s) for m, s in [
    ('SYMBOLS', 'CODE0'), ('MACROS', 'CODE0'), ('LEXER', 'CODE0'), ('OBJECT', 'CODE0'), ('OMF', 'CODE0'),
    ('LOCATION', 'CODE0'), ('OPERANDS', 'CODE0'), ('PROLOG', 'CODE0'), ('ENCODE', 'CODE0'), ('EXPRESS', 'CODE0'),
    ('DATADEFS', 'CODE0'), ('INSTRUCT', 'CODE0'), ('DIRECTIV', 'CODE0'), ('ASSEMBLE', 'CODE0'),
    ('MEMORY', 'C0F9B'), ('LISTING', 'C0F9B'), ('SYMTAB', 'C0F9B'), ('NAMES', 'C0F9B'), ('DOSCALLS', 'C0F9B'),
    ('SOURCE', 'C0F9B'), ('ERRORS', 'C0F9B'), ('OBJECT', 'C0F9B'), ('OMF', 'C0F9B'), ('LOCATION', 'C0F9B'),
    ('NUMBERS', 'C0F9B'), ('OPERTEXT', 'C0F9B'), ('ASSEMBLE', 'C0F9B'), ('MAIN', 'C1459')]}
POINTS.update({
    'DATA start':         Pad('TABLES.ASM', r"^\tdb\t'\$\*\$\*\$\*'", 'data'),
    'layout records':     Pad('TABLES.ASM', r'^LAYOUT_SYMBOL_TABLE\b', 'data'),   # among the listing layouts
    'after SYMTAB_SECTIONS': Pad('TABLES.ASM', r'^SEGMENT_ALIGN_NAMES\b', 'data'),
    'before TXT_ORG_100H':   Pad('TABLES.ASM', r'^TXT_ORG_100H\b', 'data'),
    'before TXT_END_STARTUP': Pad('TABLES.ASM', r'^TXT_END_STARTUP\b', 'data'),
    'before KEYWORD_LISTS': Pad('DATA.ASM', r'^KEYWORD_LISTS\b', 'data'),
    'BSS start':          Pad('DATA.ASM', r'^FREE_LIST\b', 'bss'),
    # negative control: inside the dispatch table of the directives
    'inside STATEMENT_HANDLER_TABLE': Pad('DATA.ASM', r'^STATEMENT_HANDLER_TABLE\b', 'data', 'after'),
})
CODE = [p for p in POINTS if POINTS[p].kind == 'code']
DATA = ['DATA start', 'layout records', 'after SYMTAB_SECTIONS', 'before TXT_ORG_100H',
        'before TXT_END_STARTUP', 'before KEYWORD_LISTS']


def cycle(points, sizes):
    return [(p, sizes[i % len(sizes)]) for i, p in enumerate(points)]


CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', cycle(CODE, [1, 3, 5, 2]) + cycle(DATA, [3, 5, 9, 11, 7]) + [('BSS start', 7)],
           note='1-11 bytes everywhere'),
    Config('p16', [(p, 16) for p in CODE + DATA + ['BSS start']], note='16 bytes everywhere'),
    Config('p300', [(p, 251) for p in CODE if 'CODE0' in p][:7] + cycle([p for p in CODE if 'CODE0' not in p], [299, 301]) +
           [('DATA start', 301), ('before KEYWORD_LISTS', 299), ('BSS start', 301)], note='about 300 bytes in many places'),
    Config('negative', [('inside STATEMENT_HANDLER_TABLE', 2)], expect='differ',
           note='2 bytes inside a dispatch table: must differ'),
]

# (name, options with {o} for the output prefix, outputs)
TESTS = [
    ('1', '/c /zi /l T1.ASM,{o}1.OBJ,{o}1.LST,{o}1.XRF', ['OBJ', 'LST', 'XRF']),
    ('1E', '/dEXTRA /m2 /w2 /c /l T1.ASM,{o}1E.OBJ,{o}1E.LST', ['OBJ', 'LST']),
    ('2', '/x /l T2.ASM,{o}2.OBJ,{o}2.LST', ['OBJ', 'LST']),
    ('3', '/la /m3 /mx T3.ASM,{o}3.OBJ,{o}3.LST', ['OBJ', 'LST']),
    ('5', '/c /zi /la T5.ASM,{o}5.OBJ,{o}5.LST,{o}5.XRF', ['OBJ', 'LST', 'XRF']),
    ('5V', '/dVIRTUALS /m3 /la T5.ASM,{o}5V.OBJ,{o}5V.LST', ['OBJ', 'LST']),
    ('6', '/m3 /la /w2 T6.ASM,{o}6.OBJ,{o}6.LST', ['OBJ', 'LST']),
    ('4', '/s /n /zd /l T4.ASM,{o}4.OBJ,{o}4.LST', ['OBJ', 'LST']),
]
REQUIRED = ['1.OBJ', '1.LST', '1.XRF', '1E.OBJ', '2.LST', '3.OBJ', '4.OBJ', '5.OBJ', '5V.LST', '6.LST'] + ['%s.LOG' % t[0] for t in TESTS]


def run_tests(padded, original, work, shared):
    files = [(original, 'TASM.EXE'), (padded, 'TASMP.EXE')]
    for k, d in enumerate(TESTDIRS):
        tests = os.path.join(work, 'tests%d' % k)
        files += [(os.path.join(tests, n), n) for n in padlib.crlf_tests(d, tests)]
    lines, outs = [], []
    for exe, o in (('TASM', 'O_'), ('TASMP', 'P_')):    # the original first: a padded TASM that hangs
        for name, opts, exts in TESTS:                   # leaves the original's outputs whole
            lines.append('%s %s > %s%s.LOG' % (exe, opts.format(o=o), o, name))
            outs += ['%s%s.%s' % (o, name, e) for e in exts + ['LOG']]
    out = os.path.join(work, 'run')
    padlib.dosrun(out, files, lines, outs, timeout=20, retries=1)
    return {n[2:]: (padlib.read(os.path.join(out, 'P_' + n[2:])), padlib.read(os.path.join(out, n)))
            for n in outs if n.startswith('O_')}


SUITE = padlib.Suite('tasm', R, os.path.join('out', 'TASM.EXE'), os.path.join(BIN, 'TASM.EXE'),
                     POINTS, CONFIGS, run_tests, required=REQUIRED)

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
