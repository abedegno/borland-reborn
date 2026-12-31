"""Padded-build tests of TASMX.EXE 3.0: proof that src/ survives code and data added anywhere.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make tasmx-padtest        (in bc30)

As ../../tasm/tools/padtest.py, whose tests it uses: each configuration copies src/ to a scratch
directory, puts in pads (nops in the code, bytes in DGROUP's data, `?` bytes in its BSS) at the
points below, builds the copy with tools/build.py, and runs the padded TASMX.EXE and Borland's
(toolchains/BC30/BIN), each assembly in a DOS session of its own. The objects, listings,
cross-reference files and console logs must be the same, with dates, times and the memory left
masked.

    control    no pads: the comparison itself (and whether the build is byte-identical)
    odd        1 to 11 bytes at every point
    p16        16 bytes at every point
    p300       about 300 bytes at every point outside SEG1, and as much as SEG1 has room for
    negative   2 bytes inside STATEMENT_HANDLER_TABLE, which the code indexes as a whole (it
               passes when the outputs differ)

T6 is used without the line of HANGS: Borland's TASMX.EXE hangs on it (README.md, "Errors in
Borland's program"). TASM.EXE is not there, so a stub that finds no protected mode cannot run it in
the place of TASMX. Needs what tools/build.py needs."""
import importlib.util, os, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'bc20', 'tools'))
import padlib
from padlib import Pad, Config

spec = importlib.util.spec_from_file_location('padtest_tasm', os.path.join(R, '..', 'tasm', 'tools', 'padtest.py'))
tasm = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tasm)

BIN = tasm.BIN
HANGS = b'\tcall\tbx method nothing:else\r\n'
EXTENDER = [(os.path.join(BIN, f), f) for f in ('DPMI16BI.OVL', 'DPMILOAD.EXE')]

# the start of each module's part of a segment
POINTS = {'%s %s' % (m, s): tasm.code(m, s) for s, modules in [
    ('SEG1', ['MAIN', 'SYMBOLS', 'MACROS', 'LEXER', 'OBJECT', 'OMF', 'LOCATION', 'OPERANDS', 'PROLOG', 'ENCODE', 'EXPRESS',
              'DATADEFS', 'INSTRUCT', 'DIRECTIV', 'ASSEMBLE']),
    ('SEG2', ['MAIN', 'MEMORY', 'LISTING', 'SYMTAB', 'NAMES', 'DOSCALLS', 'SOURCE', 'ERRORS', 'OBJECT', 'OMF', 'LOCATION',
              'NUMBERS', 'OPERTEXT', 'ASSEMBLE']),
    ('SEG3', ['MESSAGE', 'MAIN', 'DOSCALLS'])] for m in modules}
POINTS.update({n: p for n, p in tasm.POINTS.items() if p.kind == 'data'})
POINTS.update({
    'BSS start':     Pad('DATA.ASM', r'^HEAP_SEGMENTS\b', 'bss'),
    'BSS middle':    Pad('DATA.ASM', r'^LEFT_OPERAND\b', 'bss'),
    'before the stack': Pad('DATA.ASM', r'^STACK_AREA\b', 'bss'),
    'stub name':     Pad('stub/STUBOPT.ASM', r"^REAL_MODE_EXE\b", 'data'),
})
SEG1 = [p for p in POINTS if p.endswith('SEG1')]
OTHER_CODE = [p for p in POINTS if p.endswith(('SEG2', 'SEG3'))]
DATA = tasm.DATA
BSS = ['BSS start', 'BSS middle', 'before the stack']
STUB = ['stub name']

CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', tasm.cycle(SEG1 + OTHER_CODE, [1, 3, 5, 2]) + tasm.cycle(DATA + BSS + STUB, [3, 5, 9, 11, 7]), note='1-11 bytes everywhere'),
    Config('p16', [(p, 16) for p in SEG1 + OTHER_CODE + DATA + BSS + STUB], note='16 bytes everywhere'),
    Config('p300', [(p, 600 // len(SEG1)) for p in SEG1] + tasm.cycle(OTHER_CODE + DATA + BSS + STUB, [299, 301]),
           note='about 300 bytes everywhere outside SEG1'),
    Config('negative', [('inside STATEMENT_HANDLER_TABLE', 2)], expect='differ',
           note='2 bytes inside a dispatch table: must differ'),
]
# one point at a time, to find which one breaks a padded copy; run only when named
CONFIGS += [Config('at-' + p.replace(' ', '-'), [(p, 3)], note='3 bytes at one point', default=False) for p in SEG1 + OTHER_CODE + DATA + BSS + STUB]


def run_tests(padded, original, work, shared):
    files = list(EXTENDER)
    for k, d in enumerate(tasm.TESTDIRS):
        tests = os.path.join(work, 'tests%d' % k)
        files += [(os.path.join(tests, n), n) for n in padlib.crlf_tests(d, tests)]
    t6 = os.path.join(work, 'tests1', 'T6.ASM')
    data = open(t6, 'rb').read()
    assert data.count(HANGS) == 1
    open(t6, 'wb').write(data.replace(HANGS, b''))

    def run(job):
        exe, o, (name, opts, exts) = job
        out = os.path.join(work, 'run', o + name)
        outs = ['%s%s.%s' % (o, name, e) for e in exts + ['LOG']]
        padlib.dosrun(out, files + [(exe, 'TASMX.EXE')], ['TASMX %s > %s%s.LOG' % (opts.format(o=o), o, name)], outs, timeout=20, retries=1)
        return {n: padlib.read(os.path.join(out, n)) for n in outs}
    got = {}
    with ThreadPoolExecutor(4) as pool:
        for r in pool.map(run, [(exe, o, t) for t in tasm.TESTS for exe, o in ((original, 'O_'), (padded, 'P_'))]): got.update(r)
    return {n[2:]: (got['P_' + n[2:]], got[n]) for n in got if n.startswith('O_')}


SUITE = padlib.Suite('tasmx', R, os.path.join('out', 'TASMX.EXE'), os.path.join(BIN, 'TASMX.EXE'),
                     POINTS, CONFIGS, run_tests, required=tasm.REQUIRED)

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
