"""Padded-build tests of TLINK.EXE: proof that the core (src/core/*.ASM)
survives code and data added anywhere.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make padtest
    TLINK_VERSION=tc101 ../../.venv/bin/python tools/padtest.py     the same for TLINK 3.01 (or make padtest-tc101); tc100: 3.00

Each configuration copies src/ to a scratch directory, puts in pads (nops in CODE0, bytes in
TLDATA) at the points below, builds the copy with tools/build.py, and runs the padded
TLINK.EXE and Borland's TLINK.EXE (toolchains/BC20/BIN) on the same link jobs, each in a DOS
session of its own. The programs, maps and console logs must be the same, byte for byte.

    control    no pads: the comparison itself (and whether the build is byte-identical)
    odd        3, 5 or 7 bytes at every point
    p16        16 bytes at every point
    p300       299 or 301 bytes at every point, and TLINK's tables (TLBSS) 7BD2h bytes
               instead of 7AC0h (TLBSS_SIZE in TABLES.INC)
    tlbss      only the tables made 7BD2h bytes
    negative   3 bytes between a table's name and its first entry (PREDEFINED_NAMES; in 3.01
               DEBUG_OUTPUT_TABLES): it passes when the outputs differ

The link jobs: TASM's modules (bc20/tasm/src, assembled with TASM /ml) with /m /s /l, their
names in a response file;
a Windows program with a module definition file, a DOS stub, imports, exports and a segment
attribute (/Twe); a C program (BCC, C0S.OBJ and CS.LIB) with /v and /l, with an assembler
module that names a default library (INCLUDELIB LIBA), which TLINK finds by itself; a .COM
program from two modules (/t); a program whose libraries both define one symbol, linked with
/d /m /s /l from a TLINK.CFG; and TLINK itself, the padded build's own objects (LINK.RSP).
The inputs (tests/) are assembled, compiled and put in libraries once, with Borland's TASM,
BCC, TLIB and TLINK; the original TLINK's results for the fixed jobs are made once too."""
import ast, glob, os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import padlib
from padlib import Pad, Edit, Config

TC = os.path.join(R, '..', '..', 'toolchains')
if os.path.isdir(os.path.join(R, 'toolchain', 'BC20')):
    TC = os.path.join(R, 'toolchain')
BC20 = os.path.join(TC, 'BC20')
# TLINK 3.01 of Turbo C++ 1.01 has points of its own, no Windows programs, and Turbo C++ 1.01's run-time library in the C program
VERSION = os.environ.get('TLINK_VERSION', '')
TC101 = VERSION in ('tc100', 'tc101')
PRODUCT = os.path.join(TC, VERSION.upper()) if TC101 else BC20
TASM_SRC = os.path.join(R, '..', 'tasm', 'src')

# Where the pads go (the README's points), by the ;@ address comments of Borland's layout.
POINTS = {
    'code start':        Pad('core/TLSTART.ASM', r';@00012$'),          # SET_DEFAULTS, the first code
    # before CORE_START and DATA_SEGMENT (GET_OPTIONS stores offset DATA_SEGMENT)
    'core start':        Pad('core/TLSTART.ASM', r'^CODE_BEGIN$', where='after'),
    'EXTENSIONS':        Pad('core/CMDLINE.ASM', r';@01099$'),
    'BUILTIN_NAMES':     Pad('core/LINK.ASM', r';@05780$'),
    'READ_MODULE':       Pad('core/LINK.ASM', r';@05942$'),
    'DEFAULT_STUB':      Pad('core/NEWEXE.ASM', r';@0A451$'),
    'DEF_CHAR_CLASSES':  Pad('core/DEFFILE.ASM', r';@0A7DA$'),
    'FIND_DEF_KEYWORD':  Pad('core/DEFFILE.ASM', r';@0AC53$'),
    'TLDATA start':      Pad('core/TLDATA.ASM', r"^TLDATA\tsegment .*'TLDATA'", 'data', 'after'),
    # negative control: between a table's name and its first entry
    'inside a table': Pad('core/LINK.ASM', r'^PREDEFINED_NAMES\t', 'data', 'after'),
}
CODE = ['code start', 'EXTENSIONS', 'BUILTIN_NAMES', 'READ_MODULE', 'DEFAULT_STUB', 'DEF_CHAR_CLASSES',
        'FIND_DEF_KEYWORD']
if TC101:
    POINTS.update({
        'inside a table':      Pad('core/DEBUGINF.ASM', r'^DEBUG_OUTPUT_TABLES\t', 'data', 'after'),
        'READ_FIELD':          Pad('core/CMDLINE.ASM', r';~007B6$'),
        'DEBUG_OUTPUT_TABLES': Pad('core/DEBUGINF.ASM', r'^DEBUG_OUTPUT_TABLES\t'),
        'SUM_DEBUG_COUNTS':    Pad('core/DEBUGINF.ASM', r';~03FA2$'),
        'PREDEFINE_NAMES':     Pad('core/LINK.ASM', r';~06ED4$'),
        'BEGIN_ERROR':         Pad('core/SUPPORT.ASM', r';~07BCE$'),
        'FATAL_INLINE':        Pad('core/TEXTOUT.ASM', r';~082E6$'),
    })
    CODE = ['code start', 'READ_FIELD', 'EXTENSIONS', 'DEBUG_OUTPUT_TABLES', 'SUM_DEBUG_COUNTS', 'READ_MODULE',
            'PREDEFINE_NAMES', 'BEGIN_ERROR', 'FATAL_INLINE']
TLBSS = [Edit('core/TABLES.INC', r'^(TLBSS_SIZE\tequ\t)%s' % {'tc101': '7470h', 'tc100': '7460h', '': '7AC0h'}[VERSION], r'\g<1>7BD2h', 'TLBSS_SIZE 7BD2h')]


def cycle(points, sizes):
    return [(p, sizes[i % len(sizes)]) for i, p in enumerate(points)]


CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', cycle(CODE, [3, 5, 7]) + [('TLDATA start', 5)], note='3, 5 or 7 bytes everywhere'),
    Config('p16', [(p, 16) for p in CODE + ['TLDATA start']], note='16 bytes everywhere'),
    Config('p300', cycle(CODE, [299, 301]) + [('TLDATA start', 301)], TLBSS,
           note='about 300 bytes everywhere, tables 7BD2h bytes'),
    Config('tlbss', [], TLBSS, note='tables 7BD2h bytes'),
    Config('negative', [('inside a table', 3)], expect='differ',
           note='3 bytes before the first entry of a table: must differ'),
    Config('corestart', [('core start', 301)], note='301 bytes before CORE_START and DATA_SEGMENT'),
]

# TASM's modules in link order, as its own build has them
TASM_MODULES = ast.literal_eval(re.search(r'^MODULES = (\[[^\]]*\])', open(os.path.join(R, '..', 'tasm', 'tools', 'build.py')).read(), re.M)[1])
# name: (inputs: built (shared/in) or toolchain files, the command line, outputs)
JOBS = {
    'tasm': (['%s.OBJ' % m for m in TASM_MODULES] + ['TASM.RSP'],
             'TLINK /m /s /l @TASM.RSP', ['TASM.EXE', 'TASM.MAP']),
    'win': (['WINAPP.OBJ', 'WINSTUB.EXE', 'WINAPP.DEF'],
            'TLINK /Twe /m /s WINAPP,WINAPP,WINAPP,,WINAPP.DEF', ['WINAPP.EXE', 'WINAPP.MAP']),
    'cv': (['LIB/C0S.OBJ', 'LIB/CS.LIB', 'HELLO.OBJ', 'USELIB.OBJ', 'LIBA.LIB'],
           'TLINK /v /m /l C0S HELLO USELIB,HELLO,HELLO,CS', ['HELLO.EXE', 'HELLO.MAP']),
    'com': (['COMPROG.OBJ', 'COMLIB.OBJ'], 'TLINK /t /m COMPROG COMLIB,COMPROG,COMPROG',
            ['COMPROG.COM', 'COMPROG.MAP']),
    'cfg': (['MAIN.OBJ', 'LIBA.LIB', 'LIBB.LIB', 'TLINK.CFG'], 'TLINK MAIN,MAIN,MAIN,LIBA LIBB',
            ['MAIN.EXE', 'MAIN.MAP']),
}
REQUIRED = ['tasm/TASM.EXE', 'win/WINAPP.EXE', 'cv/HELLO.EXE', 'com/COMPROG.COM', 'cfg/MAIN.EXE',
            'self/TLINK.EXE']


if TC101:
    del JOBS['win']
    REQUIRED.remove('win/WINAPP.EXE')
    JOBS['cfg'] = (JOBS['cfg'][0], 'TLINK /d /m /s /l MAIN,MAIN,MAIN,LIBA LIBB', JOBS['cfg'][2])     # 3.01 reads no TLINK.CFG


def prepare(shared):
    """the jobs' inputs, made with Borland's tools, and the original TLINK's results"""
    src = os.path.join(shared, 'tests')
    names = padlib.crlf_tests(os.path.join(R, 'tests'), src)
    inp = os.path.join(shared, 'in')
    asm = [n for n in names if n.endswith('.ASM')]
    rc, log = padlib.dosrun(
        inp, [(os.path.join(PRODUCT, 'INCLUDE'), 'INCLUDE')] + [(os.path.join(src, n), n) for n in names if n != 'TLINK.CFG'],
        ['TASM /zi %s' % n for n in asm] + ['%s -c -v -ms -IINCLUDE HELLO.C' % ('TCC' if TC101 else 'BCC'), 'TLIB LIBA +DUPA', 'TLIB LIBB +DUPB',
                                           'TLINK WINSTUB'],
        [n[:-4] + '.OBJ' for n in asm] + ['HELLO.OBJ', 'LIBA.LIB', 'LIBB.LIB', 'WINSTUB.EXE'],
        stage=[os.path.join(BC20, 'BIN')] + [os.path.join(PRODUCT, 'BIN')] * TC101)
    for n in names:
        if not os.path.exists(os.path.join(inp, n)):
            shutil.copy(os.path.join(src, n), inp)
    # TASM's modules, as bc20/tasm/src has them now
    files = [(p, os.path.basename(p).upper()) for p in glob.glob(os.path.join(TASM_SRC, '*.ASM')) +
             glob.glob(os.path.join(TASM_SRC, '*.INC'))]
    padlib.dosrun(inp + '_tasm', [(os.path.join(BC20, 'BIN', 'TASM.EXE'), 'TASM.EXE')] + files,
                  ['TASM /ml %s.ASM' % m for m in TASM_MODULES], ['%s.OBJ' % m for m in TASM_MODULES], timeout=600)
    for m in TASM_MODULES:
        p = os.path.join(inp + '_tasm', m + '.OBJ')
        if os.path.exists(p):
            shutil.copy(p, inp)
    open(os.path.join(inp, 'TASM.RSP'), 'w', newline='\r\n').write('+\n'.join(TASM_MODULES) + '\nTASM\nTASM\n\n')
    for job in JOBS:
        run_job(os.path.join(PRODUCT, 'BIN', 'TLINK.EXE'), job, os.path.join(shared, 'orig', job), inp)


def run_job(linker, job, out, inp, timeout=300):
    files, line, outs = JOBS[job]
    staged = [(linker, 'TLINK.EXE')]
    for f in files:
        p = os.path.join(PRODUCT, f) if f.startswith('LIB/') else os.path.join(inp, f)
        if not os.path.exists(p):
            return      # the job's inputs are missing: its outputs are missing, which the check reports
        staged.append((p, os.path.basename(f)))
    padlib.dosrun(out, staged, [line], outs, timeout=timeout, retries=2)


def run_self(linker, obj, out):
    """the padded build's own objects, linked as tools/build.py links them"""
    staged = [(linker, 'LINKER.EXE')] + [(p, os.path.basename(p)) for p in glob.glob(os.path.join(obj, '*'))]
    padlib.dosrun(out, staged, ['LINKER /m @LINK.RSP'], ['TLINK.EXE', 'TLINK.MAP'], timeout=300, retries=2)


def run_tests(padded, original, work, shared):
    inp = os.path.join(shared, 'in')
    res = {}
    for job, (files, line, outs) in JOBS.items():
        p = os.path.join(work, 'p', job)
        run_job(padded, job, p, inp, timeout=120)
        for n in outs + ['RUN.LOG']:
            res['%s/%s' % (job, n)] = (padlib.read(os.path.join(p, n)), padlib.read(os.path.join(shared, 'orig', job, n)))
    obj = os.path.join(os.path.dirname(os.path.dirname(padded)), 'obj')
    run_self(padded, obj, os.path.join(work, 'p', 'self'))
    run_self(original, obj, os.path.join(work, 'o', 'self'))
    for n in ('TLINK.EXE', 'TLINK.MAP', 'RUN.LOG'):
        res['self/' + n] = (padlib.read(os.path.join(work, 'p', 'self', n)), padlib.read(os.path.join(work, 'o', 'self', n)))
    return res


SUITE = padlib.Suite('tlink', R, os.path.join('out', 'TLINK.EXE'), os.path.join(PRODUCT, 'BIN', 'TLINK.EXE'),
                     POINTS, CONFIGS, run_tests, required=REQUIRED, prepare=prepare,
                     build_args=(VERSION,))

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
