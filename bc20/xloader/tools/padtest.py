"""Padded-build tests of TLINKX.OVY: proof that its core (../tlink/src/core, with /dTLINKX) survives
code and data added anywhere.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make padtest

Each configuration copies src/ and the core to a scratch directory, puts pads in the core at the
points below, builds TLINKX.OVY with tools/build.py, and runs it under Borland's TKERNEL.EXE and
TLINKX.EXE in QEMU on the jobs of ../tools/pmjobs.py. Every program, map and log must be what
Borland's TLINKX.OVY gives. The core's modules start at paragraphs, so TLINK itself rounds the
core up to a multiple of 16 bytes, which its far entry points into the C code need.

    control    no pads
    odd        3, 5 or 7 bytes at every point
    p16        16 bytes at every point
    p300       299 or 301 bytes at every point
    corestart  301 bytes before CORE_START and DATA_SEGMENT
    tables     256 more bytes of TLINK's variables (TLBSS_SIZE) and of its tables (TABLES_SIZE)
    negative   3 bytes inside BUILTIN_SYMBOLS, whose names are addressed as BUILTIN_SYMBOLS+k: the
               links must go wrong (it passes when the outputs differ)
"""
import os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import padlib, pmjobs, qemudos
from padlib import Pad, Edit, Config

CORE = os.path.join(R, '..', 'tlink', 'src', 'core')
HERE = 'ovy/tlinkx/'              # where the core's files are copied; ;= marks are addresses in TLINKX, ;@ in TLINK.EXE
POINTS = {
    'core start':       Pad(HERE + 'TLSTART.ASM', r'^CODE_BEGIN$', where='after'),    # CORE_START
    'code start':       Pad(HERE + 'TLSTART.ASM', r';@00012$'),           # SET_DEFAULTS
    'EXTENSIONS':       Pad(HERE + 'CMDLINE.ASM', r'^EXTENSIONS\tdb\b'),
    'BUILTIN_NAMES':    Pad(HERE + 'LINK.ASM', r';@05780$'),
    'READ_MODULE':      Pad(HERE + 'LINK.ASM', r';@05942$'),
    'DEFAULT_STUB':     Pad(HERE + 'NEWEXE.ASM', r'^DEFAULT_STUB\tdb\b'),
    'DEF_CHAR_CLASSES': Pad(HERE + 'DEFFILE.ASM', r';@0A7DA$'),
    'FIND_DEF_KEYWORD': Pad(HERE + 'DEFFILE.ASM', r';@0AC53$'),
    'BUILTIN_SYMBOLS':  Pad(HERE + 'LINK.ASM', r'^BUILTIN_SYMBOLS\tdb\b', 'data'),      # in a segment of its own
    'inside BUILTIN_SYMBOLS': Pad(HERE + 'LINK.ASM', r'^BUILTIN_SYMBOLS\tdb\b', 'data', 'after'),
}
CODE = [p for p in POINTS if p not in ('core start', 'inside BUILTIN_SYMBOLS')]
TABLES = [Edit(HERE + 'TABLES.INC', r'^(TLBSS_SIZE\tequ\t)0B8C0h', r'\g<1>0B9C0h', 'TLBSS_SIZE 0B9C0h'),
          Edit(HERE + 'TLXVARS.INC', r'^(TABLES_SIZE\tequ\t)0FCD8h', r'\g<1>0FDD8h', 'TABLES_SIZE 0FDD8h')]


def cycle(sizes):
    return [(p, sizes[i % len(sizes)]) for i, p in enumerate(CODE)]


CONFIGS = [
    Config('control', note='no pads'),
    Config('odd', cycle([3, 5, 7]), note='3, 5 or 7 bytes everywhere'),
    Config('p16', cycle([16]), note='16 bytes everywhere'),
    Config('p300', cycle([299, 301]), note='about 300 bytes everywhere'),
    Config('corestart', [('core start', 301)], note='301 bytes before CORE_START and DATA_SEGMENT'),
    Config('tables', [], TABLES, note='tables 256 bytes bigger'),
    Config('negative', [('inside BUILTIN_SYMBOLS', 3)], expect='differ', note='inside an item addressed as NAME+k: must differ'),
]


def prepare(shared):
    """the jobs' inputs, and the results of Borland's programs"""
    import pickle
    inputs = pmjobs.prepare(shared)
    r = pmjobs.run(os.path.join(shared, 'pm'), inputs)
    if not r.finished: sys.exit('xloader padtest: the jobs with Borland\'s programs: ' + r.why)
    pickle.dump(r.out, open(os.path.join(shared, 'pm.pickle'), 'wb'))


def run_tests(padded, original, work, shared):
    import pickle
    ref = pickle.load(open(os.path.join(shared, 'pm.pickle'), 'rb'))
    r = pmjobs.run(os.path.join(work, 'q'), os.path.join(shared, 'in'), {'TLINKX.OVY': padded}, timeout=45)
    outs = {n: (pmjobs.masked(n, r.out[n]), pmjobs.masked(n, d)) for n, d in ref.items()}
    outs['session'] = (r.why.encode() or b'finished', b'finished')
    return outs


SUITE = padlib.Suite('xloader', R, os.path.join('tlinkx_ovy', 'TLINKX.OVY'),
                     os.path.join(pmjobs.TC, 'BIN', 'TLINKX.OVY'), POINTS, CONFIGS, run_tests,
                     required=pmjobs.outputs(), prepare=prepare, requirements=qemudos.missing,
                     build_args=(['tlinkx.ovy'],),
                     borrowed=[(os.path.join(CORE, f), HERE + f) for f in sorted(os.listdir(CORE)) if f[-4:].upper() in ('.ASM', '.INC')])

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
