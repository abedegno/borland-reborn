"""Padded-build tests of TLINKX.OVY: proof that its core (src/ovy/tlinkx/TLINKX.ASM) survives
code and data added anywhere, as long as the whole core grows by a multiple of 16 bytes.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep] [--list]
    make padtest

Each configuration copies src/ to a scratch directory, puts pads in CORE_TEXT at the points
below, makes the total a multiple of 16 with a last pad at the core's end, builds TLINKX.OVY
with tools/build.py, and runs it under Borland's TKERNEL.EXE and TLINKX.EXE in QEMU on the jobs
of ../tools/pmjobs.py. Every program, map and log must be what Borland's TLINKX.OVY gives.

    control    no pads
    odd        3, 5 or 7 bytes at every point
    p16        16 bytes at every point
    p300       299 or 301 bytes at every point
    corestart  301 bytes before CORE_START and DATA_SEGMENT
    tables     256 more bytes of TLINK's variables (TLBSS_SIZE) and of its tables (TABLES_SIZE)
    stale      3 bytes only: the size is not a multiple of 16, so the core's far entry points
               into the C code are wrong and the links must fail (negative control)
"""
import os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import padlib, pmjobs, qemudos
from padlib import Pad, Edit, Config

SRC = 'ovy/tlinkx/TLINKX.ASM'
CORE = 'ovy/tlinkx/TLINK.ASM'     # a copy of ../tlink/src/core/TLINK.ASM; ;= marks are addresses in TLINKX, ;@ in TLINK.EXE
POINTS = {
    'core start':       Pad(CORE, r';=00000$'),           # CORE_START
    'code start':       Pad(CORE, r';@00012$'),           # SET_DEFAULTS
    'EXTENSIONS':       Pad(CORE, r';=0106B$'),
    'BUILTIN_NAMES':    Pad(CORE, r';=05750$'),
    'READ_MODULE':      Pad(CORE, r';@05942$'),
    'DEFAULT_STUB':     Pad(CORE, r'^DEFAULT_STUB\tdb\b'),
    'DEF_CHAR_CLASSES': Pad(CORE, r';@0A7DA$'),
    'FIND_DEF_KEYWORD': Pad(CORE, r';@0AC53$'),
    'core end':         Pad(CORE, r'^CORE_TEXT\tends'),
}
CODE = [p for p in POINTS if p not in ('core start', 'core end')]
TABLES = [Edit(CORE, r'^(TLBSS_SIZE\tequ\t)0B8C0h', r'\g<1>0B9C0h', 'TLBSS_SIZE 0B9C0h'),
          Edit(SRC, r'^(TABLES_SIZE\tequ\t)0FCD8h', r'\g<1>0FDD8h', 'TABLES_SIZE 0FDD8h')]


def whole(pads):
    """the pads and one at the core's end that makes them a multiple of 16"""
    rest = -sum(n for _, n in pads) % 16
    return pads + ([('core end', rest)] if rest else [])


def cycle(sizes):
    return [(p, sizes[i % len(sizes)]) for i, p in enumerate(CODE)]


CONFIGS = [
    Config('control', note='no pads'),
    Config('odd', whole(cycle([3, 5, 7])), note='3, 5 or 7 bytes everywhere'),
    Config('p16', cycle([16]), note='16 bytes everywhere'),
    Config('p300', whole(cycle([299, 301])), note='about 300 bytes everywhere'),
    Config('corestart', whole([('core start', 301)]), note='301 bytes before CORE_START and DATA_SEGMENT'),
    Config('tables', [], TABLES, note='tables 256 bytes bigger'),
    Config('stale', [('code start', 3)], expect='differ', note='not a multiple of 16: must fail'),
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
                     borrowed=[(os.path.join(R, '..', 'tlink', 'src', 'core', 'TLINK.ASM'), CORE)])

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
