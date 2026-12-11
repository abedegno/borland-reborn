"""Padded-build tests of TASMX.EXE: proof that src/ survives code and data added anywhere.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make padtest

Each configuration copies src/ to a scratch directory, puts in pads (nops in the code,
bytes in the data, `?` bytes in the uninitialized data, bytes in the stub's messages) at the
points below, builds the copy with tools/build.py (NE header included), and runs the padded
TASMX.EXE beside Borland's TASMX.EXE (toolchains/BC20/BIN) in one DOS session on the sources
in tests/. The objects, listings, cross-reference files and console logs must be the same,
with dates, times and the memory left masked.

    control    no pads: the comparison itself (and whether the build is byte-identical)
    odd        1 or 3 bytes at every point, 7 in the stub
    p16        16 bytes at every point
    p300       300 bytes at every point of SEG2, SEG3, SEG4 and the data, 134 in SEG1 (it has
               137 bytes of room)
    seg1max    137 bytes at the start of SEG1: SEG1 exactly 64K
    negative   2 bytes inside STATEMENT_HANDLER_TABLE, which the code indexes as a whole
               (and as STATEMENT_HANDLER_TABLE+22h): the directives after its first line go to
               the wrong handlers (it passes when the outputs differ)

TASMX is a protected-mode program: it needs a DPMI host. The tests run in DOSBox-X (on the
PATH, or EXHUME_DOSBOX_X), each assembly under Borland C++ 3.0's DPMIRES.EXE (with its
DPMI16BI.OVL and DPMILOAD.EXE in a directory D3\\), which runs TASMX's stub, which starts
BC 2.0's DPMILOAD.EXE. BC 3.0 is not one of the toolchains scripts/setup-toolchains.py sets
up: point BC30_BIN at its BIN directory, or put those three files in toolchains/BC30/BIN.
Every run ends with "Protected mode error 8003 ... Insufficient stack space" as TASMX exits
under this host, the original as much as the padded build; the outputs are written by then.

The tests (tests/) are bc20/tasm's: macros, structures, records, an include file, a
cross-reference, /zi and .386, with and without /dEXTRA /m2 /w2; errors and warnings with /x;
.model large,c procedures, Ideal mode, ELSEIF, .fardata and reals with /la /m3 /mx; explicit
segments, groups and ORG with /s /n /zd."""
import os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import padlib
from padlib import Pad, Config

TC = os.path.join(R, '..', '..', 'toolchains')
if os.path.isdir(os.path.join(R, 'toolchain', 'BC20')):
    TC = os.path.join(R, 'toolchain')
BIN = os.path.join(TC, 'BC20', 'BIN')
DPMI_FILES = ['DPMIRES.EXE', 'DPMI16BI.OVL', 'DPMILOAD.EXE']


def bc30_bin():
    for d in (os.environ.get('BC30_BIN'), os.path.join(TC, 'BC30', 'BIN')):
        if d and all(os.path.exists(os.path.join(d, f)) for f in DPMI_FILES):
            return d
    return None


def requirements():
    if not bc30_bin():
        return ('needs a DPMI host: Borland C++ 3.0\'s %s (set BC30_BIN to its BIN directory, or put them '
                'in toolchains/BC30/BIN)' % ', '.join(DPMI_FILES))
    if not shutil.which(os.environ.get('EXHUME_DOSBOX_X') or 'dosbox-x'):
        return 'needs DOSBox-X (dosbox-x on the PATH, or EXHUME_DOSBOX_X): docs/SETUP.md'
    return None


# Where the pads go (the README's points). The anchors are ;@ address comments where there is
# one; the uninitialized data has none, so its points are names.
POINTS = {
    'SEG1 start':              Pad('TASMX1.ASM', r';@00000$'),
    'SEG1 PARSE_HEX_LONG':     Pad('TASMX1.ASM', r';@04F91$'),
    'SEG1 DIR_INCLUDE':        Pad('TASMX2.ASM', r';@0DB21$'),
    'SEG2 HEADING_SYMBOLS':    Pad('TASMX2B.ASM', r';@114FC$'),
    'SEG3 start':              Pad('TASMX2B.ASM', r';@14F20$'),
    'SEG4 FIND_OPTION':        Pad('TASMX2B.ASM', r';@16399$'),
    'data start':              Pad('TASMX3.ASM', r';@1672B$', 'data'),        # EXIT_CODE
    'data middle':             Pad('TASMX3.ASM', r';@186B6$', 'data'),        # MEMBER_VALUE_ROUTINES
    'uninit start':            Pad('TASMX3.ASM', r';@19DB0$', 'bss', 'after'),  # after DATA_END
    'before LINE_BUFFER':      Pad('TASMX3.ASM', r'^LINE_BUFFER\b', 'bss'),
    'before the stack':        Pad('TASMX3.ASM', r'^STACK_BOTTOM\b', 'bss'),
    'stub messages':           Pad('STUB.ASM', r"\t'tasm\.exe', 0$", 'data'),
    # negative control: inside the dispatch table of the directives
    'inside STATEMENT_HANDLER_TABLE': Pad('TASMX3.ASM', r';@18852$', 'data', 'after'),
}
SEG1 = ['SEG1 start', 'SEG1 PARSE_HEX_LONG', 'SEG1 DIR_INCLUDE']
OTHER_CODE = ['SEG2 HEADING_SYMBOLS', 'SEG3 start', 'SEG4 FIND_OPTION']
DATA = ['data start', 'data middle']
BSS = ['uninit start', 'before LINE_BUFFER', 'before the stack']


def cycle(points, sizes):
    return [(p, sizes[i % len(sizes)]) for i, p in enumerate(points)]


CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', cycle(SEG1 + OTHER_CODE, [1, 3]) + cycle(DATA, [3, 1]) + cycle(BSS, [1, 3, 7]) +
           [('stub messages', 7)], note='1, 3 or 7 bytes everywhere'),
    Config('p16', [(p, 16) for p in SEG1 + OTHER_CODE + DATA + BSS] + [('stub messages', 16)],
           note='16 bytes everywhere'),
    Config('p300', list(zip(SEG1, [44, 45, 45])) + [(p, 300) for p in OTHER_CODE + DATA + BSS] +
           [('stub messages', 7)], note='300 bytes everywhere, 134 in SEG1'),
    Config('seg1max', [('SEG1 start', 137)], note='SEG1 grown to exactly 64K'),
    Config('negative', [('inside STATEMENT_HANDLER_TABLE', 2)], expect='differ',
           note='2 bytes inside a dispatch table: must differ'),
]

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
    d3 = bc30_bin()
    common = [(os.path.join(BIN, 'DPMILOAD.EXE'), 'DPMILOAD.EXE')]
    common += [(os.path.join(d3, f), 'D3/' + f) for f in DPMI_FILES]
    common += [(os.path.join(tests, n), n) for n in names]
    res = {}
    # Each assembly in a DOSBox-X session of its own, under a DPMIRES of its own. The host does
    # not survive TASMX's exit and seems to lose memory at each: with several TASMX runs in one
    # session, a padded TASMX hung at its exit, or listed a symbol's [BP+n] without the "+"
    # (probably because WRITE_OFFSET_OPERAND reads es:[OPND_VALUE_TOP] without BP, as Borland's
    # TASM does, a byte that depends on where the heap blocks lie). The source's time in the
    # objects then differs by session: padlib.mask ignores it.
    for name, opts, exts in TESTS:
        for exe, path, o in (('TASMX', original, 'O_'), ('TASMXP', padded, 'P_')):
            inp = os.path.join(tests, 'I_%s%s.TXT' % (o, name))
            open(inp, 'wb').write(('%s %s > %s%s.LOG\r\nEXIT\r\n' % (exe, opts.format(o=o), o, name)).encode())
            files = common + [(path, exe + '.EXE'), (inp, 'IN.TXT')]
            out = os.path.join(work, 'run', o + name)
            padlib.dosrun(out, files, ['D3\\DPMIRES < IN.TXT'], ['%s%s.%s' % (o, name, e) for e in exts + ['LOG']],
                          timeout=60, retries=1, dos='dosbox-x')
        for e in exts + ['LOG']:
            n = '%s.%s' % (name, e)
            res[n] = (padlib.read(os.path.join(work, 'run', 'P_' + name, 'P_' + n)),
                      padlib.read(os.path.join(work, 'run', 'O_' + name, 'O_' + n)))
    return res


def host_mask(name, data):
    """the DPMI host's complaint as TASMX exits ("Protected mode error 8003 ... Insufficient stack
    space to process software int"): BC 3.0's host with BC 2.0's loader. It comes or not with
    the offset of TASMX's stack, which a pad in DGROUP moves; it is not TASMX's output"""
    if data is None or not name.endswith('.LOG'):
        return data
    return re.sub(rb'Protected mode error 8003 at [0-9A-F ]+from [0-9A-F ]+-- DPMI: Insufficient stack '
                  rb'space to process software int *(\r\n)?', b'', data)


SUITE = padlib.Suite('tasmx', R, 'TASMX.EXE', os.path.join(BIN, 'TASMX.EXE'), POINTS, CONFIGS, run_tests,
                     required=REQUIRED, requirements=requirements, mask=host_mask)

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
