"""Run TKERNEL.EXE in DOSBox-X: Borland's, ours (from src/), and builds with pads put into a copy
of src/, and compare what each one prints.

    python3 tools/padtest.py [--no-workload] [--only NAME] [-j N] [--keep]

Needs: DOSBox-X (`dosbox-x` on the PATH, or EXHUME_DOSBOX_X naming the binary), QEMU and the
FreeDOS boot floppy for the workload (../tools/qemudos.py), and what
tools/build.py needs (toolchains/BC20 and toolchains/TC201, Node.js). Work files go to
build/padtest/ (never into tests/).

The variants:
- borland: toolchains/BC20/BIN/TKERNEL.EXE, the reference;
- ours: built from src/ as tools/build.py builds it (it must be identical to Borland's);
- odd, p16, big: built from a copy of src/ with pads (`db N dup (0)`) at the points in PADS:
  odd sizes, 16 bytes, and about 300 bytes, at the end of each segment piece and between
  routines, in the driver (DRV_CODE, DRV_PM_CODE, DRV_DATA, DRV_STRINGS, TMSG_TEXT_SEG,
  DRV_BANNER, DRV_START, MACHINE_DB_SEG) and the kernel (KDATA, KSTUBS, KCODE);
- break: one pad of 301 bytes in DRV_CODE after ENTER_PROTECTED's `jmp near ptr $+65Ah`, one of
  the three jumps that stay numbers (README, "Changing the source"). It moves PROTECTED_START
  away from the jump's fixed target, so it is expected to hang (it does, in both modes; the same
  build with the jump's number corrected runs).

DRV_CODE before that jump (M2's piece and M3's up to ENTER_PROTECTED) gets pads of multiples of
16 bytes only: DRV_PM_CODE starts on a paragraph, so such a pad moves the jump and its target
together. MACHINE_DB_CODE (FIND_MACHINE's two `jmp short $+n` into DRV_STACK) is not padded.
Nor are the places fixed by an interface: the starts of KCODE, KDATA, TMSG_SEG and DRV_START,
DRV_CODE up to the AIA_OS header at 50h, the GDT, IDT, stacks and the communication area.

Each variant runs twice, in DOSBox-X with its EMS driver on and with it off (TKERNEL takes
ENTER_PROTECTED's own switch in both: the break variant hangs in both). The batch installs the
kernel, starts it again (already installed), removes it, and removes it again (not installed):
the driver's start-up, its machine database, the switch to protected mode, the kernel's load
and start-up, the resident driver found again through INT 2Fh and AIA_OS, and its removal. Each
variant's output must be Borland's, in both modes; the break variant's must not be.

Each variant also runs the workload, in QEMU (../tools/pmjobs.py): with the kernel installed,
BCCX compiles C and C++ programs and TLINKX links six programs, so the kernel creates and
switches tasks, loads the overlay files and serves DOS, memory and disk requests from protected
mode. Every object, program, map and log must be what Borland's TKERNEL gives; with Borland's,
BCCX's objects and TLINKX's programs are also compared with the real-mode BCC's and TLINK's.
DOSBox-X cannot run this: CREATE_TASK and JUMP_TO_TASK switch tasks by a far jump to a 286 TSS
(descriptor type 1), at which it stops ("E_Exit: JMP Illegal descriptor type 1"). The break
variant is not run there (the DOSBox-X runs show it hangs). --no-workload leaves this out.

Exit status 0 when every comparison came out as expected."""
import argparse, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import pmjobs, qemudos
from concurrent.futures import ThreadPoolExecutor

WORK = os.path.join(R, 'build', 'padtest')

# (file, anchor, size per variant): the pad goes on a line of its own before the last line
# that starts with anchor (for `SEG ends`, the end of the module's piece, not the declaration
# of the segments at the top). Sizes: odd, p16, big. Points between routines follow an
# unconditional jump or return (or data), so no code falls into a pad.
PADS = [
    # DRV_CODE before ENTER_PROTECTED's jump: multiples of 16 only (see above)
    ('driver/M2.ASM', '; VECTOR_SAVE_ONE:', (32, 16, 304)),
    ('driver/M2.ASM', 'DRV_CODE\tends', (48, 16, 304)),
    # DRV_START in each module (M0's piece, the far entry, stays first)
    ('driver/M1.ASM', '; FIND_NUL_DEVICE:', (7, 16, 301)),
    ('driver/M1.ASM', 'DRV_START\tends', (3, 16, 299)),
    ('driver/M2.ASM', '; CONFIG_READ_CHAR:', (5, 16, 301)),
    ('driver/M2.ASM', 'DRV_START\tends', (9, 16, 303)),
    ('driver/M3.ASM', 'DRV_START\tends', (11, 16, 301)),
    # DRV_PM_CODE after PROTECTED_START
    ('driver/M3.ASM', 'DRV_PM_CODE\tends', (13, 16, 301)),
    # M4's data segments
    ('driver/M4.ASM', 'DRV_DATA\tends', (1, 16, 301)),
    ('driver/M4.ASM', 'DRV_STRINGS\tends', (3, 16, 301)),
    ('driver/M4.ASM', 'TMSG_TEXT_SEG\tends', (5, 16, 301)),
    ('driver/M4.ASM', 'DRV_BANNER\tends', (7, 16, 301)),
    ('driver/M4.ASM', 'MACHINE_DB_SEG\tends', (9, 16, 301)),
    # the kernel
    ('kernel/KERNEL.ASM', 'KDATA\tends', (3, 16, 301)),
    ('kernel/KERNEL.ASM', 'KSTUBS\tends', (5, 16, 301)),
    ('kernel/KERNEL.ASM', '; ADD_MEMORY_REGION:', (7, 16, 301)),
    ('kernel/KERNEL.ASM', '; JUMP_TO_TASK:', (9, 16, 301)),
    ('kernel/KERNEL.ASM', 'KCODE\tends', (11, 16, 301)),
]
BREAK = [('driver/M4.ASM', 'DRV_CODE\tends', 301)]

DOSBOX_CONF = """[sdl]
output=surface
[cpu]
core=dynamic
cycles=max
[mixer]
nosound=true
[speaker]
pcspeaker=false
[dos]
lfn=false
hard drive data rate limit=0
keyboardlayout=us
ems=%s
"""

SMOKE = ['TKERNEL > T1.LOG', 'TKERNEL > T2.LOG', 'TKERNEL REMOVE > T3.LOG', 'TKERNEL REMOVE > T4.LOG']
SMOKE_LOGS = ['T1.LOG', 'T2.LOG', 'T3.LOG', 'T4.LOG']


def dosbox():
    exe = os.environ.get('EXHUME_DOSBOX_X') or shutil.which('dosbox-x')
    if not exe:
        sys.exit('padtest: DOSBox-X is needed (dosbox-x on the PATH, or EXHUME_DOSBOX_X)')
    return exe


def pad_tree(dst, pads):
    """A copy of src/ in dst with the pads put in (CRLF kept)."""
    shutil.copytree(os.path.join(R, 'src'), dst)
    for f, anchor, n in pads:
        p = os.path.join(dst, f)
        s = open(p, newline='').read()
        i = s.rfind('\r\n' + anchor)
        if i < 0:
            sys.exit('padtest: %s has no line starting %r' % (f, anchor))
        s = s[:i + 2] + '\tdb\t%d dup (0)\t; padtest\r\n' % n + s[i + 2:]
        open(p, 'w', newline='').write(s)


def build_tree(src, out):
    os.makedirs(out, exist_ok=True)
    drv = build.link(os.path.join(out, 'driver'),
                     [os.path.join(src, 'driver', m + '.ASM') for m in build.DRIVER], 'DRIVER')
    krn = build.link(os.path.join(out, 'kernel'), [os.path.join(src, 'kernel', 'KERNEL.ASM')], 'KERNEL')
    exe = os.path.join(out, 'TKERNEL.EXE')
    open(exe, 'wb').write(build.bind(drv, krn))
    return exe


def run_dos(exe, run, ems, lines, timeout):
    """TKERNEL.EXE exe and the batch lines run in DOSBox-X in a fresh directory run (C:)."""
    shutil.rmtree(run, ignore_errors=True)
    os.makedirs(run)
    shutil.copy(exe, os.path.join(run, 'TKERNEL.EXE'))
    with open(os.path.join(run, 'RUN.BAT'), 'w', newline='') as f:
        f.write('\r\n'.join(['@echo off'] + lines + ['echo done > DONE.TXT', '']))
    conf = run + '.conf'
    open(conf, 'w').write(DOSBOX_CONF % ('true' if ems else 'false'))
    env = dict(os.environ, SDL_VIDEODRIVER='dummy', SDL_AUDIODRIVER='dummy')
    args = [dosbox(), '-defaultconf', '-conf', conf, '-silent', '-fastlaunch', '-nogui', '-nomenu',
            '-c', 'mount c "%s"' % run, '-c', 'c:', '-c', 'call RUN.BAT', '-c', 'exit']
    with open(run + '.out', 'w') as log:
        p = subprocess.Popen(args, cwd=run, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            p.wait(timeout)
        except subprocess.TimeoutExpired:
            p.kill(); p.wait()
    out = open(run + '.out', errors='replace').read()
    stop = re.findall(r'^E_Exit: .*$', out, re.M)
    finished = os.path.exists(os.path.join(run, 'DONE.TXT'))
    return finished, (stop[-1] if stop else ('' if finished else 'timed out after %d s' % timeout))


def read(run, name):
    p = os.path.join(run, name)
    return open(p, 'rb').read() if os.path.exists(p) else None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    ap.add_argument('--no-workload', action='store_true', help='leave out the BCCX and TLINKX jobs in QEMU')
    ap.add_argument('-j', '--jobs', type=int, default=4, help='builds and DOS sessions at once (default 4)')
    ap.add_argument('--only', help='run only this variant (and borland)')
    ap.add_argument('--keep', action='store_true', help='keep build/padtest afterwards')
    ap.add_argument('--timeout', type=int, default=30)
    a = ap.parse_args()
    dosbox()
    if not a.no_workload and qemudos.missing():
        sys.exit('padtest: %s (or use --no-workload)' % qemudos.missing())
    pool = ThreadPoolExecutor(a.jobs)
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(WORK)

    variants = [('ours', []),
                ('odd', [(f, an, n[0]) for f, an, n in PADS]),
                ('p16', [(f, an, n[1]) for f, an, n in PADS]),
                ('big', [(f, an, n[2]) for f, an, n in PADS]),
                ('break', BREAK)]
    variants = [v for v in variants if a.only in (None, v[0]) or v[0] == 'ours']

    def make(name, pads):
        src = os.path.join(R, 'src')
        if pads:
            src = os.path.join(WORK, name, 'src')
            pad_tree(src, pads)
        return build_tree(src, os.path.join(WORK, name))
    built = [(name, pads, pool.submit(make, name, pads)) for name, pads in variants]
    workload = pool.submit(pmjobs.prepare, os.path.join(WORK, 'jobs')) if not a.no_workload else None
    exes = {'borland': build.ORIGINAL}
    original = open(build.ORIGINAL, 'rb').read()
    for name, pads, f in built:
        exes[name] = f.result()
        print('built %s: %d pads, %d bytes' % (name, len(pads), sum(p[2] for p in pads)))
        if (open(exes[name], 'rb').read() == original) != (not pads):
            sys.exit('padtest: ' + ('the %s build did not change (were the pads put in?)' % name if pads else
                                    'our build is not byte-identical to Borland\'s (run tools/build.py)'))
    names = [n for n in exes if a.only in (None, n) or n == 'borland']

    failures = 0
    ref = {}
    runs = {}
    for name in names:
        for ems in (True, False):
            run = os.path.join(WORK, 'run', '%s_%s' % (name, 'ems' if ems else 'raw'))
            runs[name, ems] = run, pool.submit(run_dos, exes[name], run, ems, SMOKE, a.timeout)
    for name in names:
        for ems in (True, False):
            mode = 'EMS on' if ems else 'EMS off'
            run, f = runs[name, ems]
            finished, stop = f.result()
            logs = [read(run, l) for l in SMOKE_LOGS]
            if name == 'borland':
                ref[ems] = logs
                ok = finished and b'Kernel installed' in (logs[0] or b'') and b'Kernel removed' in (logs[2] or b'')
                expect = 'installs and removes'
            else:
                same = finished and logs == ref[ems]
                if name == 'break':
                    ok, expect = not same, 'differs (expected)'
                else:
                    ok, expect = same, "same as Borland's"
            failures += not ok
            print('%-8s %-8s %-4s %s%s' % (name, mode, 'ok' if ok else 'FAIL', expect,
                  '' if finished else '; stopped: ' + stop))
            if not finished or (name == 'borland' and not ok):
                for l, b in zip(SMOKE_LOGS, logs):
                    if b:
                        print('    %s: %s' % (l, b.decode('latin1').strip().replace('\r\n', ' | ')))

    if workload:
        inputs = workload.result()
        job = lambda name, **k: pool.submit(pmjobs.run, os.path.join(WORK, 'run', name + '_workload'), inputs, **k)
        real = job('real', real=True)
        jobs = {n: job(n, programs={'TKERNEL.EXE': exes[n]}) for n in names if n != 'break'}
        first = jobs['borland'].result()
        for name, f in jobs.items():
            r = f.result()
            if name == 'borland':
                bad = [n for n, d in r.out.items() if d is None]
                bad += pmjobs.differ(real.result(), r, pmjobs.same_as_real())
                expect = "%d outputs, objects and programs as BCC's and TLINK's" % len(r.out)
            else:
                bad, expect = pmjobs.differ(first, r), "same as with Borland's"
            ok = r.finished and not bad
            failures += not ok
            print('%-8s workload %-4s %s' % (name, 'ok' if ok else 'FAIL', expect if ok else
                  '; '.join(x for x in (r.why, 'missing or different: ' + ', '.join(bad) if bad else '') if x)))

    if not a.keep:
        shutil.rmtree(os.path.join(WORK, 'run'), ignore_errors=True)
    print('padtest: %s' % ('every comparison as expected' if not failures else '%d failed' % failures))
    return 1 if failures else 0


if __name__ == '__main__':
    sys.exit(main())
