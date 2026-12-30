"""Build TRIGRAPH.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py            Borland C++ 2.0's
    python3 tools/build.py bc30       Borland C++ 3.0's, into build/bc30: as 2.0's, with BC30 defined
    python3 tools/build.py tc101      Turbo C++ 1.01's, into build/tc101

Borland C++ 2.0's:

1. The library: every module of Borland C++ 2.0's CS.LIB, in that library's order, with
   FFLUSH, PUTC, GETC and OPEN taken from Turbo C++ 1.01's CS.LIB instead, and FREAD, which
   neither library has, compiled from src/FREAD.C (Turbo C++ 1.01's fread built by Borland
   C++ 2.0's BCC); TLIB puts them together as CSI.LIB. (Each module's code was found in
   TRIGRAPH.EXE with its fixups masked.)
2. Borland C++ 2.0's BCC compiles FILEIO.CPP and TRIGRAPH.CPP, as C++, small model, each
   with the switches of its /* opts: */ line.
3. The startup module: the interim C0S, Borland C++ 2.0's C0.ASM with Turbo C++ 1.01's banner
   (../../scripts/interim_rtl.py), assembled for the small model as BUILD-C0.BAT does. Its code
   is Turbo C++ 1.01's C0S, but its segments come in Borland C++ 2.0's order, which puts the
   _INIT_ table after _DATA as in TRIGRAPH.EXE.
4. Borland C++ 2.0's TLINK 4.0 links the startup module, FILEIO, TRIGRAPH,
   Borland C++ 2.0's WILDARGS.OBJ (wildcards in the command line, which brings in the WILD
   module) and the library.
5. SHA-256 of build/link/out/TRIGRAPH.EXE against toolchains/BC20/BIN/TRIGRAPH.EXE. Exit status 0
   when they are identical.

Turbo C++ 1.01's: its TCC compiles both files with TC101 defined, and its TLINK links them with
Turbo C++ 1.00's C0S.OBJ, WILDARGS.OBJ and CS.LIB. TRIGRAPH.CPP was compiled by an older
compiler that is not known; TCC writes it as assembly, older_compiler() gives that the older
one's three rules, and TASM assembles it."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
EXHUME = rtl.EXHUME
OLD = sys.argv[1:] == ['tc101']
NEW = sys.argv[1:] == ['bc30']
B = os.path.join(R, 'build', 'tc101' if OLD else 'bc30' if NEW else 'link')
ORIGINAL = os.path.join(TC, 'TC101' if OLD else 'BC30' if NEW else 'BC20', 'BIN', 'TRIGRAPH.EXE')
ORIGINAL_SHA = 'c7022392f593719654e218f1d69388eb3b8e2447ea0b4b54818f0ee4f3297f28' if OLD else \
               '269ac613eb9d75c681b5bbe090641a220713bd76c9d9dd4eff4a55f5ae72632b' if NEW else \
               'b9810f093f6a279845547fcb4d03ef538ad7a18f2160fb1fe5d8e650cb741e1b'
TC101_MODULES = ('FFLUSH', 'PUTC', 'GETC', 'OPEN')


def opts(path):
    m = re.search(r'/\* opts: (.*?) \*/', open(path, encoding='latin1').read())
    return m.group(1).split() if m else []


def command_bc20():
    """what builds Borland C++ 2.0's TRIGRAPH.EXE"""
    os.makedirs(os.path.join(B, 'M'))
    old = dict(rtl.lib_modules(os.path.join(TC, 'TC101', 'LIB', 'CS.LIB')))
    names = []
    for name, data in rtl.lib_modules(os.path.join(TC, 'BC20', 'LIB', 'CS.LIB')):
        if name in TC101_MODULES:
            data = old[name]
        if name != 'FREAD':
            open(os.path.join(B, 'M', name + '.OBJ'), 'wb').write(data)
        names.append(name)
    open(os.path.join(B, 'CSI.RSP'), 'w', newline='\r\n').write(
        ' &\n'.join('+' + ('' if n == 'FREAD' else 'M\\') + n + '.OBJ' for n in names) + '\n')
    srcs = [os.path.join(R, 'src', f + '.CPP') for f in ('FILEIO', 'TRIGRAPH')]
    open(os.path.join(B, 'C0.ASM'), 'wb').write(rtl.c0_source(TC))
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '300',
           '-f', os.path.join(TC, 'BC20', 'BIN', 'BCC.EXE'), '-f', os.path.join(TC, 'BC20', 'BIN', 'TLINK.EXE'),
           '-f', os.path.join(TC, 'BC20', 'BIN', 'TLIB.EXE'), '-f', os.path.join(TC, 'BC20', 'INCLUDE') + '=INCLUDE',
           '-f', os.path.join(B, 'C0.ASM'), '-f', os.path.join(TC, 'BC20', 'STARTUP', 'RULES.ASI'),
           '-f', os.path.join(B, 'M') + '=M',
           '-f', os.path.join(B, 'CSI.RSP'), '-f', os.path.join(TC, 'BC20', 'LIB', 'WILDARGS.OBJ'),
           '-f', os.path.join(R, 'src', 'include', 'TRIGRAPH.H'),
           '-f', os.path.join(R, 'src', 'FREAD.C'),
           '-c', 'BCC -c ' + ' '.join(opts(os.path.join(R, 'src', 'FREAD.C'))) + ' -IINCLUDE FREAD.C',
           '-f', os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE'),
           '-c', 'TLIB CSI.LIB @CSI.RSP', '-c', rtl.TASM_C0.format(model='SMALL', obj='C0S')]
    for src in srcs:
        cmd += ['-f', src, '-c', 'BCC -c ' + ('-DBC30 ' if NEW else '') + ' '.join(opts(src)) + ' -IINCLUDE ' + os.path.basename(src)]
    cmd += [
           '-c', 'TLINK /c /m C0S FILEIO TRIGRAPH WILDARGS,TRIGRAPH,TRIGRAPH,CSI', '-o', 'TRIGRAPH.EXE', '-o', 'TRIGRAPH.MAP']
    return cmd


def older_compiler(asm):
    """gives the assembly that Turbo C++ 1.01 wrote the three rules of the compiler that made the
    original: a switch's table stands in front of the function, a table that is searched is
    compared with AX, not SI, and a char argument is pushed from its place on the stack"""
    out, start = [], 0
    lines = asm.replace('\r\n', '\n').split('\n')
    i = 0
    while i < len(lines):
        if re.match(r'\S+\tproc\t', lines[i]):
            start = len(out)
        if re.match(r'@\d+@C\d+\tlabel\tword', lines[i]):
            end = i + 1
            while re.match(r'\t(db|dw)\t', lines[end]):
                end += 1
            out[start:start] = lines[i:end]
            i = end
        else:
            out.append(lines[i])
            i += 1
    asm = '\n'.join(out)
    asm = re.sub(r'\tcmp\tword ptr cs:\[bx\],si\n', '\tcmp\tword ptr cs:[bx],ax\n', asm)
    asm = re.sub(r'\tmov\tal,byte ptr (\[bp-\d+\])\n\tpush\tax\n', r'\tpush\tword ptr \1\n', asm)
    return asm.replace('\n', '\r\n')


def command_tc101():
    """what builds Turbo C++ 1.01's TRIGRAPH.EXE"""
    tcc = ['-f', os.path.join(TC, 'TC101', 'BIN', 'TCC.EXE'), '-f', os.path.join(TC, 'TC101', 'INCLUDE') + '=INCLUDE',
           '-f', os.path.join(R, 'src', 'include', 'TRIGRAPH.H')]
    run = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs')]
    src = {f: os.path.join(R, 'src', f + '.CPP') for f in ('FILEIO', 'TRIGRAPH')}
    line = lambda f, how: f'TCC {how} -DTC101 ' + ' '.join(opts(src[f])) + f' -IINCLUDE {f}.CPP'
    r = subprocess.run(run + [os.path.join(B, 'asm'), '-t', '300'] + tcc + ['-f', src['TRIGRAPH'],
                       '-c', line('TRIGRAPH', '-S'), '-o', 'TRIGRAPH.ASM'], capture_output=True, text=True)
    asm = os.path.join(B, 'asm', 'TRIGRAPH.ASM')
    if not os.path.exists(asm):
        sys.exit('bc20/trigraph: no TRIGRAPH.ASM\n' + r.stdout + r.stderr)
    text = older_compiler(open(asm, encoding='latin1', newline='').read())
    open(os.path.join(B, 'TRIGRAPH.ASM'), 'w', encoding='latin1', newline='').write(text)
    lib = os.path.join(TC, 'TC100', 'LIB')
    return run + [os.path.join(B, 'out'), '-t', '300'] + tcc + [
        '-f', os.path.join(TC, 'TC101', 'BIN', 'TLINK.EXE'), '-f', os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE'),
        '-f', os.path.join(lib, 'C0S.OBJ'), '-f', os.path.join(lib, 'WILDARGS.OBJ'), '-f', os.path.join(lib, 'CS.LIB'),
        '-f', src['FILEIO'], '-f', os.path.join(B, 'TRIGRAPH.ASM'),
        '-c', line('FILEIO', '-c'), '-c', 'TASM /ml TRIGRAPH;',
        '-c', 'TLINK /c /m C0S FILEIO TRIGRAPH WILDARGS,TRIGRAPH,TRIGRAPH,CS', '-o', 'TRIGRAPH.EXE', '-o', 'TRIGRAPH.MAP']


def main():
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    cmd = command_tc101() if OLD else command_bc20()
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(B, 'out', 'RUN.LOG')
    out = os.path.join(B, 'out', 'TRIGRAPH.EXE')
    if r.returncode or not os.path.exists(out):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('bc20/trigraph: the build failed')
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if sha(ORIGINAL) != ORIGINAL_SHA:
        print(f'note: {ORIGINAL} is not the expected file (SHA-256 {sha(ORIGINAL)})')
    if open(out, 'rb').read() == open(ORIGINAL, 'rb').read():
        print(f'TRIGRAPH.EXE: byte-identical to the original (SHA-256 {sha(out)})')
        return 0
    print(f'TRIGRAPH.EXE: differs from the original (cmp {out} {ORIGINAL})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
