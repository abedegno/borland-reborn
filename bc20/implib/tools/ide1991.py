"""The compiler and the run-time library that Borland built IMPLIB and IMPDEF with.

../../../scripts/interim_rtl.py describes the interim library, between Turbo C++ 1.01's and
Borland C++ 2.0's, that Borland linked its utilities with. IMPLIB.EXE and IMPDEF.EXE show the
compiler that belongs to it as well. In their own code, and in twenty or more library modules,
register variables are assigned by a rule that no released compiler has with the rest of
Borland C++ 2.0's code generation:

    Borland C++ 2.0's BCC gives SI to the variable with the highest score and keeps the first
    of two equal ones, so a parameter that is used once never gets a register.
    Turbo C++ 1.00's and 1.01's TCC take the last of two equal ones, so it does.

It is one jump in the function that ../../bcc/src/codegen/REGVARS.C calls
FIND_BEST_REGISTER_VARIABLE: `ja' in TCC, `jae' in BCC. bcc() makes a copy of toolchains/BC20's
BCC.EXE with TCC's jump (one byte, 73h to 77h). That copy compiles IMPLIB, IMPDEF and the
library modules from ordinary sources to the bytes in the two programs; the released compilers
did not, with some 25 sets of switches. So the interim compiler is an inference: no copy of it is
known. It had at least one other difference, which one library module of IMPDEF shows and which
that byte does not bring back; ../../impdef/lib/MANIP.CPP writes it out.

    bcc(tc, out)      writes the changed BCC.EXE to OUT and returns its path
    c0_source(tc)     the source of the startup module
    build(...)        builds one of the two programs and compares it: the steps of tools/build.py"""
import hashlib, os, re, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import interim_rtl as rtl

RTL_LIB = os.path.join(ROOT, 'bc20', 'rtl', 'lib')
JUMP = 0x6BF44                      # the offset in BCC.EXE of the jump after the comparison
CODE = bytes.fromhex('731e')        # jae, over the two assignments
CHANGED = bytes.fromhex('771e')     # ja


def bcc(tc, out):
    d = bytearray(open(os.path.join(tc, 'BC20', 'BIN', 'BCC.EXE'), 'rb').read())
    if d[JUMP:JUMP + 2] != CODE:
        sys.exit('toolchains/BC20/BIN/BCC.EXE is not the expected file')
    d[JUMP:JUMP + 2] = CHANGED
    os.makedirs(out, exist_ok=True)
    path = os.path.join(out, 'BCC.EXE')
    open(path, 'wb').write(d)
    return path


def c0_source(tc):
    """The startup module of the two programs: scripts/interim_rtl.py's (Borland C++ 2.0's C0.ASM
    with Turbo C++ 1.01's banner) with the stack size handled as Turbo C++ 1.01's C0.ASM does,
    through DS in the compact and large models too. TLIB.EXE has the later form of that code."""
    s = rtl.c0_source(tc).decode('latin1')

    def change(old, new, count):
        nonlocal s
        old, new = (x.replace('\n', '\r\n') for x in (old, new))
        if s.count(old) != count:
            sys.exit('toolchains/BC20/STARTUP/C0.ASM is not the expected file')
        s = s.replace(old, new)

    change('IF LDATA\n                mov     di, seg __stklen\n',
           'IFDEF __HUGE__\n                mov     di, seg __stklen\n', 1)
    change('IF LDATA\n                mov     es:__stklen, di ;',
           'IFDEF __HUGE__\n                mov     es:__stklen, di ;', 1)
    change('IFNDEF _DSSTACK_\n                mov     ax, seg __stklen\n                mov     es, ax\n'
           '                mov     es:__stklen, di ; If separate stack segment, save size\nENDIF\n', '', 1)
    change('                mov     sp, di\n                sti\n',
           '                mov     sp, di\nIF      LDATA\n                mov     __stklen, di    '
           '; save stack size\nENDIF\n                sti\n', 1)
    return s.encode('latin1')


def opts(path):
    m = re.search(r'/\* opts: (.*?) \*/', open(path, encoding='latin1').read())
    return m.group(1) if m else ''


# The library's stream classes, as the interim library has them: in eight modules with the names and
# the places of Turbo C++ 1.01's, each made of files of ../../rtl/lib/iostream (../../impdef/lib).
# Borland C++ 2.0's CC.LIB has a module for each of those files instead. The modules that follow
# DEL and OLDDEL in the library:
STREAMS = {'DEL': ('FSTREAM', 'IOSTREAM', 'IOS', 'ISTREAMN', 'MANIP'),
           'OLDDEL': ('OSTREAMN', 'OSTREAMI', 'STRMBFN')}


def library(tc, work, lib, tc101, rebuilt, own, streams):
    """The library: Borland C++ 2.0's CC.LIB in its own order, with some modules in another version.
    tc101     from Turbo C++ 1.01's CC.LIB
    rebuilt   compiled by the changed BCC from ../../rtl/lib, whose sources give Borland C++ 2.0's
              modules with the released one; {folder: names}
    own       sources with other differences, compiled by it too
    streams   whether the stream classes are wanted; they are in the folder LIB
    and the interim modules of ../../rtl/src, which the released BCC compiles. Returns the part of
    the DOS session that compiles the modules and puts CCI.LIB together."""
    names = rtl.library(tc, 'compact', os.path.join(work, 'M'), tc101)
    built, cmd = set(), []

    def compile(src, command):
        cmd.extend(['-f', src, '-c', command + ' ' + os.path.basename(src)])
        built.add(os.path.basename(src).split('.')[0])

    for n, o in rtl.INTERIM.items():
        compile(os.path.join(rtl.RTL_SRC, n + '.C'), 'BCC -c -mc %s -IBCINC' % o)
    sources = list(own)
    for folder, mods in rebuilt.items():
        for n in mods:
            path = os.path.join(RTL_LIB, folder, n)
            sources.append(path + ('.C' if os.path.exists(path + '.C') else '.CPP'))
    for src in sources:
        compile(src, 'IDE\\BCC -c -mc %s -ILIBINC;BCINC' % opts(src))
    if streams:
        parts = os.path.join(RTL_LIB, 'iostream')
        names = [n for n in names if not os.path.exists(os.path.join(parts, n + '.CPP'))]
        for before, mods in STREAMS.items():
            names[names.index(before) + 1:names.index(before) + 1] = mods
        # Turbo C++ 1.01's IOSTREAM.H: ipfx() is still an inline function there
        for h in ('IOSTREAM.H', 'FSTREAM.H'):
            cmd += ['-f', os.path.join(tc, 'TC101', 'INCLUDE', h) + '=TCINC/' + h]
        modules = [n for mods in STREAMS.values() for n in mods]
        cmd += ['-f', parts + '=PARTS']
        for f in sorted(os.listdir(lib)):
            if f.endswith('.CPP') and f[:-4] not in modules:
                cmd += ['-f', os.path.join(lib, f) + '=OWNPARTS/' + f]
        for n in modules:
            src = os.path.join(lib, n + '.CPP')
            compile(src, 'IDE\\BCC -c -mc %s -IOWNPARTS;TCINC;PARTS;LIBINC;BCINC' % opts(src))
    if built - set(names):
        sys.exit('CC.LIB lacks %s' % sorted(built - set(names)))
    rsp = ['+' + (n if n in built else 'M\\' + n) + '.OBJ' for n in names]
    open(os.path.join(work, 'CCI.RSP'), 'w', newline='\r\n').write(' &\n'.join(rsp) + '\n')
    return ['-f', os.path.join(RTL_LIB, 'include') + '=LIBINC', '-f', os.path.join(work, 'M') + '=M',
            '-f', os.path.join(work, 'CCI.RSP')] + cmd + ['-c', 'TLIB CCI.LIB @CCI.RSP']


def build(project, name, original_sha, files, headers, tc101, rebuilt, own, streams=False):
    """Builds NAME.EXE of the folder PROJECT and compares it with toolchains/BC20/IDE's; returns the
    exit status. FILES are the program's own sources in link order, HEADERS their include files."""
    tc = rtl.toolchains(project)
    bc = os.path.join(tc, 'BC20')
    work = os.path.join(project, 'build', 'link')
    exe = name + '.EXE'
    original = os.path.join(bc, 'IDE', exe)
    shutil.rmtree(work, ignore_errors=True)
    os.makedirs(work)
    bcc(tc, os.path.join(work, 'IDE'))
    open(os.path.join(work, 'C0.ASM'), 'wb').write(c0_source(tc))
    stems = [os.path.basename(f).split('.')[0] for f in files]
    open(os.path.join(work, 'LINK.RSP'), 'w', newline='\r\n').write(
        'C0C %s WILDARGS,%s,%s,CCI\n' % (' '.join(stems), name, name))

    cmd = ['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), os.path.join(work, 'out'), '-t', '600',
           '-f', os.path.join(work, 'IDE') + '=IDE', '-f', os.path.join(bc, 'INCLUDE') + '=BCINC']
    for f in ('BIN/BCC.EXE', 'BIN/TASM.EXE', 'BIN/TLIB.EXE', 'BIN/TLINK.EXE', 'STARTUP/RULES.ASI',
              'LIB/WILDARGS.OBJ'):
        cmd += ['-f', os.path.join(bc, f)]
    for f in ('C0.ASM', 'LINK.RSP'):
        cmd += ['-f', os.path.join(work, f)]
    cmd += library(tc, work, os.path.join(project, 'lib'), tc101, rebuilt, own, streams)
    cmd += ['-c', rtl.TASM_C0.format(model='COMPACT', obj='C0C')]
    for h in headers:
        cmd += ['-f', h + '=INCLUDE/' + os.path.basename(h)]
    for f in files:
        cmd += ['-f', f, '-c', 'IDE\\BCC -c %s -IINCLUDE;BCINC %s' % (opts(f), os.path.basename(f))]
    cmd += ['-c', 'TLINK /c /m @LINK.RSP', '-o', exe, '-o', name + '.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(work, 'out', 'RUN.LOG')
    out = os.path.join(work, 'out', exe)
    if r.returncode or not os.path.exists(out):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit(f'{name}: the build failed')
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if sha(original) != original_sha:
        print(f'note: {original} is not the expected file (SHA-256 {sha(original)})')
    if open(out, 'rb').read() == open(original, 'rb').read():
        print(f'{exe}: byte-identical to the original (SHA-256 {sha(out)})')
        return 0
    print(f'{exe}: differs from the original (cmp {out} {original})')
    return 1
