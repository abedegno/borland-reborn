"""Padded-build tests of the protected-mode MAKE.EXE 3.0, as padtest.py has them for MAKER.EXE.

    ../../.venv/bin/python tools/padtest_protected.py [CONFIG ...] [-j N] [--keep] [--list]
    make make-padtest        (in bc30)

The C files and SWAP.ASM get the same pads, and there are more in FAULT.ASM, BREAK.ASM and the library modules in
src/rtl. The program is built with tools/build.py --protected and runs under Borland's DOS extender. -S does nothing
in this MAKE, so its jobs are left out.

    negative   2 bytes between the two words of the entry that makes the start-up code call the function for argv:
               it passes when the outputs differ"""
import os, sys
import padtest as real
from padtest import padlib, Pad, Config, R

BIN = os.path.join(R, '..', '..', 'toolchains', 'BC30', 'BIN')
EXTENDER = [(os.path.join(BIN, f), f) for f in ('DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')]
POINTS = {k: v for k, v in real.POINTS.items() if k != 'parameters'}
POINTS.update({
    'hook_fault':   Pad('FAULT.ASM', r'^_hook_fault\t+proc'),
    'fault':        Pad('FAULT.ASM', r'^fault\t+proc'),
    'old_segment':  Pad('FAULT.ASM', r'^old_segment\t', 'data'),
    'hook break':   Pad('BREAK.ASM', r'^_hook_ctrl_break proc'),
    'ctrl_break':   Pad('BREAK.ASM', r'^ctrl_break\t+proc'),
    'old_break':    Pad('BREAK.ASM', r'^old_break\t', 'data'),
    'heap':         Pad('rtl/FARHEAP.ASM', r'^freeLast\t+PROC'),
    'moveBlock':    Pad('rtl/FARHEAP.ASM', r'^moveBlock\t+PROC'),
    'spawn':        Pad('rtl/SPAWN.ASM', r'^\tPUBLIC\t__spawn'),
    'returnAddr':   Pad('rtl/SETARGV.ASM', r'^returnAddr\t', 'data'),
    'setenvp':      Pad('rtl/SETENVP.ASM', r'^setEnv\t+PROC'),
    # negative control
    'entry':        Pad('rtl/SETARGV.ASM', r'^\tDW\tOFFSET _TEXT:setArguments', 'data'),
})
PLACES = [p for p in POINTS if p not in ('entry', 'reload')]


def cycle(sizes): return [(p, sizes[i % len(sizes)]) for i, p in enumerate(PLACES)]


CONFIGS = [
    Config('control', [], note='no pads'),
    Config('odd', cycle([3, 5, 7, 1]), real.c_pads([3, 5, 7, 1]), note='1, 3, 5 or 7 bytes everywhere'),
    Config('p16', cycle([16]), real.c_pads([16]), note='16 bytes everywhere'),
    Config('p300', cycle([299, 301]), real.c_pads([299, 301]), note='about 300 bytes everywhere'),
    Config('negative', [('entry', 2)], expect='differ', note='2 bytes inside an entry of the start-up table: must differ'),
]
JOBS = {k: v.replace('MAKER ', 'MAKE ') for k, v in real.JOBS.items() if not k.startswith('swap')}
WRITTEN = ['ONE.OUT', 'LIST.TXT', 'COPY.TXT']


def run(program, out, tests, timeout):
    files = [(program, 'MAKE.EXE')] + EXTENDER + [(os.path.join(tests, n), n) for n in sorted(os.listdir(tests))]

    def job(name):
        d = os.path.join(out, name)
        padlib.dosrun(d, files, [JOBS[name]], WRITTEN, timeout=timeout, retries=1)
        return {name + '/' + n: padlib.read(os.path.join(d, n)) for n in ['RUN.LOG'] + WRITTEN}

    with real.ThreadPoolExecutor(3) as pool:
        return {k: v for r in pool.map(job, JOBS) for k, v in r.items()}


def run_tests(padded, original, work, shared):
    tests = os.path.join(shared, 'tests')
    p, o = run(padded, os.path.join(work, 'p'), tests, 15), run(original, os.path.join(work, 'o'), tests, 60)
    return {n: (p[n], o[n]) for n in o if p[n] is not None or o[n] is not None}


SUITE = padlib.Suite('make', R, os.path.join('..', 'protected', 'out', 'MAKE.EXE'), os.path.join(BIN, 'MAKE.EXE'), POINTS, CONFIGS, run_tests,
                     prepare=real.prepare, mask=real.mask, build_args=('--protected',),
                     required=[j + '/RUN.LOG' for j in JOBS] + ['basic/LIST.TXT', 'rules/COPY.TXT'])

if __name__ == '__main__':
    sys.exit(padlib.main(SUITE))
