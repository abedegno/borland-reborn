"""The protected-mode jobs of tkernel's and xloader's tests: BCCX and TLINKX on TKERNEL.EXE, run
in QEMU (qemudos.py).

One DOS session installs TKERNEL, compiles with BCCX (C and C++ from Borland's examples and
class library, with debug information, optimization, large model, and one file with errors),
links with TLINKX (tlink's five link jobs, tlink/tools/padtest.py: TASM's seven modules, a
Windows program, a C program with debug information, a .COM program, a TLINK.CFG), links and
runs a program BCCX compiled, and removes TKERNEL. run() returns every object, program, map and
log. REAL runs the same jobs with BCC.EXE and TLINK.EXE: BCCX's objects must be BCC's, and
TLINKX's programs TLINK's (same_as_real()), except TASM's: TLINK 4.0 answers that link with
"Fixup overflow" errors and TLINKX does not (TLINK first tests the kind of the target's group,
TLINKX does not). The maps differ too: TLINK's has the detailed segment list without /s.

    inputs = pmjobs.prepare(shared)                once: the link jobs' inputs (Borland's tools)
    r = pmjobs.run(work, inputs, {'TKERNEL.EXE': path})     Borland's programs but for these"""
import importlib.util, os, re, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import padlib, qemudos

spec = importlib.util.spec_from_file_location('tlink_padtest', os.path.join(HERE, '..', 'tlink', 'tools', 'padtest.py'))
tlink = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tlink)
TC = os.path.join(qemudos.ROOT, 'toolchains', 'BC20')
PROGRAMS = ['TKERNEL.EXE', 'BCCX.EXE', 'BCCX.OVY', 'TLINKX.EXE', 'TLINKX.OVY']
HELLO = os.path.join(HERE, '..', 'tkernel', 'tests', 'HELLO.C')
EX = os.path.join(TC, 'EXAMPLES')
ERRORS = b'int f(int a)\r\n{\r\n    return a + undefined_name\r\n}\r\nint g( { return "x" * 2; }\r\n'

# name: (options, source); the object is NAME.OBJ
COMPILES = {
    'HELLO': ('-ms', 'HELLO.C'),
    'TCPARSER': ('-ml -v -ITCALC', 'TCALC\\TCPARSER.C'),
    'TCUTIL': ('-mc -O -G -Z -ITCALC', 'TCALC\\TCUTIL.C'),
    'BGIDEMO': ('-ml -O', 'BGIDEMO.C'),
    'HASHTBL': ('-ml -ICLASSINC', 'CLASSSRC\\HASHTBL.CPP'),
    'DBLLIST': ('-ms -v -ICLASSINC', 'CLASSSRC\\DBLLIST.CPP'),
    'ERRORS': ('-ms', 'ERRORS.C'),
}


def prepare(shared):
    """the link jobs' inputs, in shared/in (made once with Borland's real-mode tools)"""
    tlink.prepare(shared)
    return os.path.join(shared, 'in')


def outputs(logs=True):
    out = [n + '.OBJ' for n in COMPILES if n != 'ERRORS']
    for job, (_, _, outs) in tlink.JOBS.items(): out += ['%s/%s' % (job.upper(), n) for n in outs]
    out += ['HELLOX.EXE', 'HELLOX.MAP', 'HELLOX.OUT']
    if logs:
        out += [n + '.LOG' for n in COMPILES] + ['%s/RUN.LOG' % j.upper() for j in tlink.JOBS] + ['HELLOX.LOG']
    return out


def run(work, inputs, programs={}, real=False, timeout=90):
    """run the jobs; PROGRAMS {name: path} replace Borland's. REAL: BCC.EXE and TLINK.EXE, no
    TKERNEL. Returns qemudos.Result; the outputs' names are as outputs() gives them, and
    INSTALL.LOG and REMOVE.LOG"""
    cc, ld = ('BCC', 'TLINK') if real else ('BCCX', 'TLINKX')
    names = ['BCC.EXE', 'TLINK.EXE'] if real else PROGRAMS
    files = [(programs.get(n, os.path.join(TC, 'BIN', n)), n) for n in names]
    files += [(os.path.join(TC, 'INCLUDE'), 'INCLUDE'), (HELLO, 'HELLO.C'), (os.path.join(EX, 'TCALC'), 'TCALC'),
              (os.path.join(EX, 'BGI', 'BGIDEMO.C'), 'BGIDEMO.C'), (os.path.join(TC, 'CLASSLIB', 'SOURCE'), 'CLASSSRC'),
              (os.path.join(TC, 'CLASSLIB', 'INCLUDE'), 'CLASSINC')]
    files += [(os.path.join(TC, 'LIB', n), 'LIB/' + n) for n in ('C0S.OBJ', 'CS.LIB')]
    os.makedirs(os.path.dirname(work), exist_ok=True)
    errors = work + '.errors.c'
    open(errors, 'wb').write(ERRORS)
    files.append((errors, 'ERRORS.C'))
    lines = [] if real else ['TKERNEL > INSTALL.LOG']
    for n, (opts, src) in COMPILES.items():
        lines.append('%s -c %s -IINCLUDE -o%s.OBJ %s > %s.LOG' % (cc, opts, n, src, n))
    for job, (inp, line, _) in tlink.JOBS.items():
        d = job.upper()
        for f in inp:
            p = os.path.join(TC, f) if f.startswith('LIB/') else os.path.join(inputs, f)
            if not os.path.exists(p): raise RuntimeError('the link jobs\' input %s was not made' % f)
            files.append((p, '%s/%s' % (d, os.path.basename(f))))
        lines += ['CD \\' + d, line.replace('TLINK ', ld + ' ', 1) + ' > RUN.LOG']
    lines += ['CD \\', '%s /m LIB\\C0S HELLO,HELLOX,HELLOX,LIB\\CS > HELLOX.LOG' % ld]
    if not real: lines.append('TKERNEL REMOVE > REMOVE.LOG')
    lines.append('HELLOX > HELLOX.OUT')
    wanted = outputs() + ([] if real else ['INSTALL.LOG', 'REMOVE.LOG'])
    try:
        return qemudos.run(work, files, lines, wanted, timeout=timeout)
    finally:
        os.remove(errors)


def masked(name, data):
    """a log without the free memory, which depends on the program's size"""
    if data is None or not name.endswith('.LOG'): return data
    return re.sub(rb'(Available memory )\d+', rb'\1xxx', padlib.mask(name, data))


def differ(a, b, names=None):
    """the outputs (of A, or NAMES) that are not the same in the results A and B"""
    return [n for n in (names or a.out) if masked(n, a.out.get(n)) != masked(n, b.out.get(n))]


def same_as_real():
    """the outputs BCCX and TLINKX must make the same as BCC and TLINK"""
    return [n for n in outputs(logs=False) if n.endswith(('.OBJ', '.EXE', '.COM', '.OUT')) and n != 'TASM/TASM.EXE']
