"""Padded-build tests of TLINK.EXE 5.0: proof that src/ survives code and data added anywhere.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make tlink-padtest        (in bc30)

As ../../bc20/tlink/tools/padtest.py, whose link jobs and tests/ it uses: each configuration copies
src/ to a scratch directory, puts in pads (nops in the code, bytes in the data) at the points below,
builds the copy with tools/build.py, and runs the padded TLINK.EXE and Borland's TLINK.EXE
(toolchains/BC30/BIN) on the same jobs. The programs, maps and console logs must be the same, byte
for byte.

    control    no pads: the comparison itself (and whether the build is byte-identical)
    odd        1, 3, 5 or 7 bytes at every point
    p16        16 bytes at every point
    p300       299 or 301 bytes at every point, and TLINK's tables (TLBSS) 112h bytes larger
    tlbss      only the tables made larger
    negative   3 bytes between a table's name and its first entry: it passes when the outputs differ

The last job is TLINK itself: the padded build's own objects, linked for the DOS extender (/Tb)."""
import glob, importlib.util, os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'bc20', 'tools'))
import padlib
from padlib import Pad, Edit, Config

spec = importlib.util.spec_from_file_location('padtest40', os.path.join(R, '..', '..', 'bc20', 'tlink', 'tools', 'padtest.py'))
old = importlib.util.module_from_spec(spec)
spec.loader.exec_module(old)

BIN = os.path.join(R, '..', '..', 'toolchains', 'BC30', 'BIN')
ORIGINAL = os.path.join(BIN, 'TLINK.EXE')
EXTENDER = [(os.path.join(BIN, f), f) for f in ('DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')]
MODULES = ['TLSTART', 'CMDLINE', 'PASS1', 'PASS2', 'EXTDICT', 'DEBUGINF', 'POOLS', 'LINK', 'SUPPORT', 'TEXTOUT', 'NEWEXE',
           'DEFFILE', 'REPORT']


def data(file, segment): return Pad(file, r'^%s\s+segment\b' % segment, 'data', 'after')


# the start of each module's code, and places in the data
POINTS = {m: Pad('core/%s.ASM' % m, r'^CODE_BEGIN$', where='after') for m in MODULES}
POINTS.update({
    'SUPPORT 2':         Pad('core/SUPPORT.ASM', r'^HEAP_CALLBACK:'),
    'DEF keywords':      Pad('core/DEFFILE.ASM', r'^FIND_DEF_KEYWORD:'),
    'YOMCLNT':           Pad('asm/YOMCLNT.ASM', r'^YOM_NOT_LOADED\s+proc'),
    'BREAK':             Pad('asm/BREAK.ASM', r'^HOOK_CTRL_BREAK\s+proc'),
    'LOAD_SERVER':       Pad('stub/STUB.ASM', r'^LOAD_SERVER:'),
    'SHOW_NOTE':         Pad('stub/STUB.ASM', r'^SHOW_NOTE:'),
    'stub START':        Pad('stub/STUB.ASM', r'^START:'),
    'messages':          data('core/MSGTEXT.ASM', 'MESSAGES'),
    'names':             data('core/BUILTIN.ASM', 'BUILTIN_TEXT'),
    'DGROUP':            data('asm/BREAK.ASM', '_BSS'),
    'YOM_DATA':          data('asm/YOMCLNT.ASM', 'YOM_DATA'),
    'stub options':      Pad('stub/STUB.ASM', r'^STUB_OPTIONS\s', 'data'),
    'stub buffer':       Pad('stub/STUB.ASM', r'^PATH_VARIABLE\s', 'data'),
    # negative control: between a table's name and its first entry
    'inside a table':    Pad('core/BUILTIN.ASM', r'^PREDEFINED_NAMES\t', 'data', 'after'),
})
CODE = [p for p in POINTS if POINTS[p].kind == 'code']
DATA = [p for p in POINTS if POINTS[p].kind == 'data' and p != 'inside a table']
TLBSS = [Edit('core/TABLES.INC', r'^(TLBSS_SIZE\tequ\t)0BBC0h', r'\g<1>0BCD2h', 'TLBSS_SIZE 0BCD2h')]

CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', old.cycle(CODE + DATA, [3, 5, 7, 1]), note='1, 3, 5 or 7 bytes everywhere'),
    Config('p16', [(p, 16) for p in CODE + DATA], note='16 bytes everywhere'),
    Config('p300', old.cycle(CODE + DATA, [299, 301]), TLBSS, note='about 300 bytes everywhere, larger tables'),
    Config('tlbss', [], TLBSS, note='larger tables'),
    Config('negative', [('inside a table', 3)], expect='differ', note='3 bytes before the first entry of a table: must differ'),
]
# one point at a time, to find which one breaks a padded copy; run only when named
CONFIGS += [Config('at-' + p.replace(' ', '-'), [(p, 3)], note='3 bytes at one point', default=False) for p in CODE + DATA]
REQUIRED = [n for n in old.REQUIRED if n != 'self/TLINK.EXE'] + ['self/TLINKD.EXE']


def run_job(linker, job, out, inp, timeout=300, retries=2):
    files, line, outs = old.JOBS[job]
    if os.path.samefile(linker, os.path.join(old.BC20, 'BIN', 'TLINK.EXE')): linker = ORIGINAL     # from old.prepare()
    staged = [(linker, 'TLINK.EXE')] + EXTENDER
    for f in files:
        p = os.path.join(old.PRODUCT, f) if f.startswith('LIB/') else os.path.join(inp, f)
        if not os.path.exists(p): return      # the job's outputs are missing too, which the check reports
        staged.append((p, os.path.basename(f)))
    padlib.dosrun(out, staged, [line], outs, timeout=timeout, retries=retries)


old.run_job = run_job


def run_self(linker, build, out, timeout=300, retries=2):
    """the padded build's own objects, linked as tools/build.py links them"""
    staged = [(linker, 'LINKER.EXE'), (os.path.join(build, 'LINK.RSP'), 'LINK.RSP'), (os.path.join(build, 'stub', 'STUB.EXE'), 'STUB.EXE'),
              (os.path.join(build, 'src', 'TLINK.DEF'), 'TLINK.DEF'), (os.path.join(build, 'objects'), 'O')]
    padlib.dosrun(out, staged + EXTENDER, ['LINKER @LINK.RSP'], ['TLINKD.EXE', 'TLINKD.MAP'], timeout=timeout, retries=retries)


def run_tests(padded, original, work, shared):
    res = {}
    for job, (files, line, outs) in old.JOBS.items():
        p = os.path.join(work, 'p', job)
        run_job(padded, job, p, os.path.join(shared, 'in'), timeout=15, retries=1)      # a padded copy may hang
        for n in outs + ['RUN.LOG']:
            res['%s/%s' % (job, n)] = (padlib.read(os.path.join(p, n)), padlib.read(os.path.join(shared, 'orig', job, n)))
    build = os.path.dirname(os.path.dirname(padded))
    run_self(padded, build, os.path.join(work, 'p', 'self'), timeout=20, retries=1)
    run_self(original, build, os.path.join(work, 'o', 'self'))
    for n in ('TLINKD.EXE', 'TLINKD.MAP', 'RUN.LOG'):
        res['self/' + n] = tuple(padlib.read(os.path.join(work, d, 'self', n)) for d in ('p', 'o'))
    return res


SUITE = padlib.Suite('tlink', R, os.path.join('out', 'TLINK.EXE'), ORIGINAL, POINTS, CONFIGS, run_tests, required=REQUIRED, prepare=old.prepare)

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
