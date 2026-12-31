"""Padded-build tests of MAKER.EXE 3.0: proof that src/ survives code and data added anywhere.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make maker-padtest        (in bc30)

As ../../bc20/tools/padlib.py describes: each configuration copies src/ to a scratch directory, puts in
pads, builds the copy with tools/build.py, and runs the padded MAKER.EXE and Borland's
(toolchains/BC30/BIN) on the makefiles in tests/. What they print must be the same, but for the memory
that is left. A C file gets a function that nothing calls and an array that nothing uses after its
#include lines; SWAP.ASM gets nops and bytes at the points below.

    control    no pads: the comparison itself (and whether the build is byte-identical)
    odd        1, 3, 5 or 7 bytes at every point
    p16        16 bytes at every point
    p300       299 or 301 bytes at every point
    negative   2 bytes inside the block of parameters for DOS: it passes when the outputs differ"""
import os, re, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'bc20', 'tools'))
import padlib
from padlib import Pad, Edit, Config
from concurrent.futures import ThreadPoolExecutor

ORIGINAL = os.path.join(R, '..', '..', 'toolchains', 'BC30', 'BIN', 'MAKER.EXE')
CODE = ['BUILD', 'MAKEIN', 'MAIN', 'PATHDUP', 'TABLES', 'PARSE', 'SKIP', 'EXEC', 'MACRO', 'IFEXPR', 'CONFIG', 'ERRORS', 'VMSG', 'REDIRECT', 'SPAWN']
POINTS = {
    'stub':         Pad('SWAP.ASM', r'^stub\t+label'),
    'transfer':     Pad('SWAP.ASM', r'^transfer\t+proc'),
    'handle':       Pad('SWAP.ASM', r'^handle\t', 'data'),
    'savess':       Pad('SWAP.ASM', r'^savess\t', 'data'),
    'stubseg':      Pad('SWAP.ASM', r'^stubseg\t', 'data'),
    'linear':       Pad('SWAP.ASM', r'^linear\t+proc'),
    'DOSWAP':       Pad('SWAP.ASM', r'^DOSWAP\t+proc'),
    'reload':       Pad('SWAP.ASM', r'^reload:'),
    # negative control: between the first two fields of DOS's parameter block
    'parameters':   Pad('SWAP.ASM', r'^tailptr\t', 'data'),
}
ASM = [p for p in POINTS if p not in ('parameters', 'reload')]


def c_pads(sizes):
    """a function of about N bytes and an array of N in every C file"""
    edits = []
    for i, f in enumerate(CODE + ['MSGS']):
        n = sizes[i % len(sizes)]
        code = 'void __emit__();\nvoid pad%s(void)\n{\n%s}\n' % (f, '\t__emit__((char)0x90);\n' * n) if f != 'MSGS' else ''
        text = '\nchar padd%s[%d] = "%s";\nchar padb%s[%d];\n%s' % (f, n + 1, 'x' * min(n, 60), f, n, code)
        edits.append(Edit(f + '.C', r'(\A(?:.*\n)*?#include [^\n]*\n(?:\n|#include [^\n]*\n)*)(?!\n|#include)', lambda m, t=text: m.group(1) + t,
                          '%d bytes of code, data and variables' % n))
    return edits


def cycle(sizes): return [(p, sizes[i % len(sizes)]) for i, p in enumerate(ASM)]


CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', cycle([3, 5, 7, 1]), c_pads([3, 5, 7, 1]), note='1, 3, 5 or 7 bytes everywhere'),
    Config('p16', cycle([16]), c_pads([16]), note='16 bytes everywhere'),
    Config('p300', cycle([299, 301]), c_pads([299, 301]), note='about 300 bytes everywhere'),
    Config('negative', [('parameters', 2)], expect='differ', note='2 bytes in the parameter block: must differ'),
]
JOBS = {
    'help':     'MAKER -h',
    'basic':    'MAKER -fBASIC.MAK',
    'other':    'MAKER -K -m -DMODE=other -fBASIC.MAK',
    'expr':     'MAKER -fEXPR.MAK',
    'errors':   'MAKER -fERRORS.MAK',
    'circle':   'MAKER -fCIRCLE.MAK',
    'rules':    'MAKER -fRULES.MAK',
    'swap':     'MAKER -S -fBASIC.MAK',
    'swapdir':  'MAKER -S -dC:\\SW -fEXPR.MAK',
    'print':    'MAKER -p -n -r -fBASIC.MAK',
    'nmake':    'MAKER -N -fRULES.MAK',
}


def run(program, out, tests, timeout):
    """every job in a DOS session of its own, three at once; what each printed and wrote"""
    files = [(program, 'MAKER.EXE')] + [(os.path.join(tests, n), n) for n in sorted(os.listdir(tests))]
    written = ['ONE.OUT', 'LIST.TXT', 'COPY.TXT']

    def job(name):
        d = os.path.join(out, name)
        padlib.dosrun(d, files, [JOBS[name]], written, timeout=timeout, retries=1)
        return {name + '/' + n: padlib.read(os.path.join(d, n)) for n in ['RUN.LOG'] + written}

    with ThreadPoolExecutor(3) as pool:
        return {k: v for r in pool.map(job, JOBS) for k, v in r.items()}


def prepare(shared):
    padlib.crlf_tests(os.path.join(R, 'tests'), os.path.join(shared, 'tests'))


def run_tests(padded, original, work, shared):
    tests = os.path.join(shared, 'tests')
    p, o = run(padded, os.path.join(work, 'p'), tests, 8), run(original, os.path.join(work, 'o'), tests, 60)
    return {n: (p[n], o[n]) for n in o if p[n] is not None or o[n] is not None}


def mask(name, data):
    return data and re.sub(rb'Available memory \d+', b'Available memory xxx', data)


SUITE = padlib.Suite('make', R, os.path.join('out', 'MAKER.EXE'), ORIGINAL, POINTS, CONFIGS, run_tests, prepare=prepare, mask=mask,
                     required=[j + '/RUN.LOG' for j in JOBS] + ['basic/LIST.TXT', 'swap/LIST.TXT', 'rules/COPY.TXT'])

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
