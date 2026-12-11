"""Run TKERNEL.EXE in DOSBox-X: Borland's, ours (from src/), and builds with pads put into a copy
of src/, and compare what each one prints.

    python3 tools/padtest.py [--workload] [--only NAME] [--keep]

Needs: DOSBox-X (`dosbox-x` on the PATH, or EXHUME_DOSBOX_X naming the binary), and what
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

--workload adds a compile and link through the protected-mode tools: BCC and TLINK (real mode)
compile and link tests/HELLO.C, then BCCX and TLINKX (on the installed TKERNEL) do the same, and
the objects and programs are compared, with each other and with Borland's TKERNEL's. DOSBox-X
cannot run this yet: when the loader creates its task, TKERNEL's CREATE_TASK (and JUMP_TO_TASK)
switch tasks by a far jump to a 286 TSS (descriptor type 1), which DOSBox-X does not emulate; it
stops with "E_Exit: JMP Illegal descriptor type 1". DOSBox Staging stops the same way.

Exit status 0 when every comparison came out as expected."""
import argparse, os, re, shutil, subprocess, sys, time

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build

WORK = os.path.join(R, 'build', 'padtest')
BIN = os.path.join(build.TC, 'BC20', 'BIN')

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
WORKLOAD = ['BCC -c -IINCLUDE -oHELLOR.OBJ HELLO.C > BCC.LOG',
            'TLINK LIB\\C0S HELLOR,HELLOR,,LIB\\CS > TLINK.LOG',
            'TKERNEL > W1.LOG',
            'BCCX -c -IINCLUDE -oHELLOX.OBJ HELLO.C > BCCX.LOG',
            'TLINKX LIB\\C0S HELLOX,HELLOX,,LIB\\CS > TLINKX.LOG',
            'HELLOX > HELLOX.OUT',
            'TKERNEL REMOVE > W2.LOG']
WORKLOAD_OUT = ['HELLOR.OBJ', 'HELLOR.EXE', 'HELLOX.OBJ', 'HELLOX.EXE', 'HELLOX.OUT', 'BCCX.LOG', 'TLINKX.LOG']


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
    if any('BCC' in l for l in lines):
        for f in ['BCC.EXE', 'TLINK.EXE', 'BCCX.EXE', 'BCCX.OVY', 'TLINKX.EXE', 'TLINKX.OVY']:
            shutil.copy(os.path.join(BIN, f), run)
        shutil.copytree(os.path.join(build.TC, 'BC20', 'INCLUDE'), os.path.join(run, 'INCLUDE'))
        os.makedirs(os.path.join(run, 'LIB'))
        for f in ['C0S.OBJ', 'CS.LIB']:
            shutil.copy(os.path.join(build.TC, 'BC20', 'LIB', f), os.path.join(run, 'LIB'))
        shutil.copy(os.path.join(R, 'tests', 'HELLO.C'), run)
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
    ap.add_argument('--workload', action='store_true', help='also compile and link tests/HELLO.C with BCCX and TLINKX')
    ap.add_argument('--only', help='run only this variant (and borland)')
    ap.add_argument('--keep', action='store_true', help='keep build/padtest afterwards')
    ap.add_argument('--timeout', type=int, default=30)
    a = ap.parse_args()
    dosbox()
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(WORK)

    exes = {'borland': build.ORIGINAL}
    print('building ours from src/')
    exes['ours'] = build_tree(os.path.join(R, 'src'), os.path.join(WORK, 'ours'))
    if open(exes['ours'], 'rb').read() != open(build.ORIGINAL, 'rb').read():
        sys.exit('padtest: our build is not byte-identical to Borland\'s (run tools/build.py)')
    variants = [('odd', [(f, an, n[0]) for f, an, n in PADS]),
                ('p16', [(f, an, n[1]) for f, an, n in PADS]),
                ('big', [(f, an, n[2]) for f, an, n in PADS]),
                ('break', BREAK)]
    for name, pads in variants:
        if a.only and name != a.only:
            continue
        print('building %s: %d pads, %d bytes' % (name, len(pads), sum(p[2] for p in pads)))
        tree = os.path.join(WORK, name, 'src')
        pad_tree(tree, pads)
        exes[name] = build_tree(tree, os.path.join(WORK, name))
        if open(exes[name], 'rb').read() == open(build.ORIGINAL, 'rb').read():
            sys.exit('padtest: the %s build did not change (were the pads put in?)' % name)

    failures = 0
    ref = {}
    for name, exe in exes.items():
        if a.only and name not in ('borland', a.only):
            continue
        for ems in (True, False):
            mode = 'EMS on' if ems else 'EMS off'
            run = os.path.join(WORK, 'run', '%s_%s' % (name, 'ems' if ems else 'raw'))
            t = time.time()
            finished, stop = run_dos(exe, run, ems, SMOKE, a.timeout)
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
            print('%-8s %-8s %-4s %s%s (%.0f s)' % (name, mode, 'ok' if ok else 'FAIL', expect,
                  '' if finished else '; stopped: ' + stop, time.time() - t))
            if not finished or (name == 'borland' and not ok):
                for l, b in zip(SMOKE_LOGS, logs):
                    if b:
                        print('    %s: %s' % (l, b.decode('latin1').strip().replace('\r\n', ' | ')))

    if a.workload:
        wref = None
        for name, exe in exes.items():
            if a.only and name not in ('borland', a.only):
                continue
            run = os.path.join(WORK, 'run', '%s_workload' % name)
            finished, stop = run_dos(exe, run, True, WORKLOAD, a.timeout * 3)
            outs = {o: read(run, o) for o in WORKLOAD_OUT}
            if not finished:
                failures += 1
                print('%-8s workload FAIL: stopped: %s' % (name, stop))
                continue
            note = []
            if outs['HELLOR.OBJ'] != outs['HELLOX.OBJ']:
                note.append('BCCX object differs from BCC\'s')
            if outs['HELLOR.EXE'] != outs['HELLOX.EXE']:
                note.append('TLINKX program differs from TLINK\'s')
            if wref is None:
                wref = outs
                ok = all(outs[o] for o in ('HELLOX.OBJ', 'HELLOX.EXE'))
            else:
                ok = outs == wref
            failures += not ok
            print('%-8s workload %s %s' % (name, 'ok' if ok else 'FAIL', '; '.join(note)))

    if not a.keep:
        shutil.rmtree(os.path.join(WORK, 'run'), ignore_errors=True)
    print('padtest: %s' % ('every comparison as expected' if not failures else '%d failed' % failures))
    return 1 if failures else 0


if __name__ == '__main__':
    sys.exit(main())
