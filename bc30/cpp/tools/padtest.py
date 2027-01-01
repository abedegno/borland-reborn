"""Padded-build tests of CPP.EXE 3.0: proof that src/ can change its size.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make cpp-padtest        (in bc30)

Each configuration copies src/ to a scratch directory, puts a function, an initialized array and an array without a value into
every C file and pads into the assembler files, builds the copy with tools/build.py, and runs the padded CPP.EXE and Borland's
(toolchains/BC30/BIN) on tests/. What they print and the files they write must be the same.

    control    no pads
    odd        1, 3, 5 or 7 bytes everywhere
    p16        16 bytes everywhere
    p300       about 300 bytes everywhere, but not between routines of the scanner that reach each other with short jumps
    negative   2 bytes inside the table that gives the class of a character: it passes when the outputs differ"""
import glob, os, re, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'bc20', 'tools'))
import padlib
from padlib import Pad, Edit, Config

BC30 = os.path.join(R, '..', '..', 'toolchains', 'BC30')
ORIGINAL = os.path.join(BC30, 'BIN', 'CPP.EXE')
EXTENDER = [(os.path.join(BC30, 'BIN', f), f) for f in ('DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')]
C_FILES = [os.path.relpath(f, os.path.join(R, 'src')) for f in sorted(glob.glob(os.path.join(R, 'src', '*', '*.C')))
           if re.search(r'^#include "', open(f, encoding='latin1').read(), re.M)]

POINTS = {
    'HEAP_LIST_ALLOC':  Pad('heap/HEAPLIST.ASM', r'^HEAP_LIST_ALLOC\tproc'),
    'ALLOC_IN_CHUNK':   Pad('heap/HEAPLIST.ASM', r'^ALLOC_IN_CHUNK\tproc'),
    'ctrl_c_handler':   Pad('driver/CTRLC.ASM', r'^ctrl_c_handler\tproc'),
    'critical_error':   Pad('driver/CRITERR.ASM', r'^critical_error\tproc'),
    'fault':            Pad('driver/FAULT.ASM', r'^fault\t+proc'),
    'scanner':          Pad('lexer/SCANTOK.INC', r'^save_token_place\tproc'),
    'refill':           Pad('lexer/SCANTOK.INC', r'^refill\t+proc'),
    'end_line':         Pad('lexer/SCANTOK.INC', r'^end_line\tproc'),
    'READ_TOKEN':       Pad('lexer/SCANTOK.INC', r'^READ_TOKEN\tproc'),
    'trim_line':        Pad('lexer/MACROS.INC', r'^trim_line\tproc'),
    'store_macro':      Pad('lexer/MACROS.INC', r'^store_macro\tproc'),
    'ctrl_c data':      Pad('driver/CTRLC.ASM', r'^CTRLC_DATA\tsegment', 'data', 'after'),
    'critical data':    Pad('driver/CRITERR.ASM', r'^CRITERR_DATA\tsegment', 'data', 'after'),
    'scanner data':     Pad('lexer/SCANDATA.INC', r'^CLASS_TABLE\tdw', 'data'),
    'classes':          Pad('lexer/SCANDATA.INC', r'^DEFINE_CLASSES\tlabel', 'data'),
    # negative control
    'inside a table':   Pad('lexer/SCANDATA.INC', r'^\t\tdb\tC_BLANK, C_NOT, C_QUOTE', 'data'),
}
PLACES = [p for p in POINTS if p != 'inside a table']
SHORT_JUMPS = ['refill', 'end_line', 'READ_TOKEN']      # TASM refuses 300 bytes there: a jump over them is out of range
INCLUDES = r'(\A(?:.*\n)*?#include [^\n]*\n(?:\n|#include [^\n]*\n)*)(?!\n|#include)'


def everywhere(sizes):
    """(pads, edits): SIZES in turn at every place of the assembler files and in every C file"""
    pads = [(p, sizes[i % len(sizes)]) for i, p in enumerate(PLACES) if p not in SHORT_JUMPS or sizes[0] < 100]
    edits = []
    for i, f in enumerate(C_FILES):
        n, name = sizes[i % len(sizes)], os.path.basename(f)[:-2]
        code = 'void __emit__();\nvoid pad%s(void)\n{\n%s}\n' % (name, '    __emit__((char) 0x90);\n' * n)
        text = 'char padd%s[%d] = "%s";\nchar padb%s[%d];\n%s\n' % (name, n + 1, 'x' * min(n, 60), name, n, code)
        edits.append(Edit(f, INCLUDES, lambda m, t=text: m.group(1) + t, '%d bytes of code, data and variables' % n))
    return pads, edits


CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', *everywhere([3, 5, 7, 1]), note='1, 3, 5 or 7 bytes everywhere'),
    Config('p16', *everywhere([16]), note='16 bytes everywhere'),
    Config('p300', *everywhere([299, 301]), note='about 300 bytes everywhere'),
    Config('negative', [('inside a table', 2)], expect='differ', note='2 bytes inside a table: must differ'),
]
# name: (command, files that it writes)
JOBS = {
    'usage':    ('CPP', []),
    'macros':   ('CPP MACROS.C', ['MACROS.I']),
    'plain':    ('CPP -P- MACROS.C', ['MACROS.I']),
    'ansi':     ('CPP -A -P- MACROS.C TOKENS.C', ['MACROS.I', 'TOKENS.I']),
    'ifs':      ('CPP -DTHREE2 -UTWO IFS.C', ['IFS.I']),
    'tokens':   ('CPP -oOUT.TXT TOKENS.C', ['OUT.TXT']),
    'errors':   ('CPP -w ERRORS.C', ['ERRORS.I']),
    'few':      ('CPP -j2 ERRORS.C', ['ERRORS.I']),
    'fatal':    ('CPP FATAL.C MACROS.C', ['FATAL.I', 'MACROS.I']),
    'missing':  ('CPP NOFILE.C', []),
    'option':   ('CPP -Qz -9 MACROS.C', ['MACROS.I']),
    'classes':  ('CPP CLASSES.CPP', ['CLASSES.I']),
    'response': ('CPP @FILES.RSP', ['IFS.I', 'MACROS.I']),
    'wildcard': ('CPP -P- -ml ?A*.C', ['MACROS.I', 'FATAL.I']),
    'headers':  ('CPP HEADERS.C', ['HEADERS.I']),
    'windows':  ('CPP -ml -WE -D_X=1 WIN.CPP', ['WIN.I']),
}


def run(program, out, tests, timeout):
    """every job in a DOS session of its own, four at once"""
    files = [(program, 'CPP.EXE'), (os.path.join(BC30, 'INCLUDE'), 'INCLUDE')] + EXTENDER
    files += [(os.path.join(tests, n), n) for n in sorted(os.listdir(tests))]

    def job(name):
        line, written = JOBS[name]
        d = os.path.join(out, name)
        padlib.dosrun(d, files, [line], written, timeout=timeout, retries=1)
        return {name + '/' + n: padlib.read(os.path.join(d, n)) for n in ['RUN.LOG'] + written}

    with ThreadPoolExecutor(4) as pool:
        return {k: v for r in pool.map(job, JOBS) for k, v in r.items()}


def mask(name, data): return data and re.sub(rb'(Available memory )\d+', rb'\1xxx', data)


def prepare(shared): padlib.crlf_tests(os.path.join(R, 'tests'), os.path.join(shared, 'tests'))


def run_tests(padded, original, work, shared):
    tests = os.path.join(shared, 'tests')
    p, o = run(padded, os.path.join(work, 'p'), tests, 15), run(original, os.path.join(work, 'o'), tests, 60)
    return {n: (p[n], o[n]) for n in o if p[n] is not None or o[n] is not None}


REQUIRED = [j + '/RUN.LOG' for j in JOBS] + ['macros/MACROS.I', 'ifs/IFS.I', 'tokens/OUT.TXT', 'classes/CLASSES.I', 'response/IFS.I',
                                             'headers/HEADERS.I', 'windows/WIN.I']
SUITE = padlib.Suite('cpp', R, os.path.join('out', 'CPP.EXE'), ORIGINAL, POINTS, CONFIGS, run_tests, required=REQUIRED, prepare=prepare, mask=mask)

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
