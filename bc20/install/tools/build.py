"""Build INSTALL.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py           INSTALL.EXE of Borland C++ 2.0
    ../../.venv/bin/python tools/build.py tc101     INSTALL.EXE of Turbo C++ 1.01

1. The library: ../../scripts/interim_rtl.py writes the modules of Borland C++ 2.0's CS.LIB to build/link/M,
   but FFLUSH and SEARCHP from Turbo C++ 1.01's. TLIB puts them together again, in Borland C++ 2.0's order,
   as CSI.LIB.
2. The start-up module: Borland C++ 2.0's C0.ASM with Turbo C++ 1.01's banner, for the small model.
3. INSTALL's own files: Borland C++ 2.0's BCC and TASM, each with the switches of its opts: line.
4. TLINK links them in the order of their code in INSTALL.EXE.
5. SHA-256 of build/link/out/INSTALL.EXE against toolchains/BC20/IDE/INSTALL.EXE. Exit status 0 when they
   are identical.

Turbo C++ 1.01's is built in the same way with the same tools and library, in build/tc101, with TC101 defined and
the script src/tc101/SCRIPT.C; it is compared with toolchains/TC101/IDE/INSTALL.EXE."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl

TC = rtl.toolchains(R)
# the directory below build/, the original's product, its SHA-256 and the compiler's switch
VERSIONS = {
    '': ('link', 'BC20', '10a339e8dae4d98c10f60a4a5197af2dbe97f61ca35d31dac5af91644612b378', ''),
    'tc101': ('tc101', 'TC101', 'f6edfb4846409ebe55a248b96e88594af2b5a63940d1b27abd9b9352e53114f8', '-DTC101 '),
}
# SCRIPT and MESSAGES have only data; the others are in the order of their code
FILES = ['SCRIPT.C', 'MESSAGES.C', 'PATCHCFG.C', 'BRAND.C', 'INTERP.C', 'ASK.C', 'EDIT.C', 'RULES.C', 'DOSCALLS.ASM',
         'MAKEPATH.C', 'SEARCH.C', 'COPY.C', 'INT21.ASM', 'FILEIO.C', 'BREAK.C', 'GUARD.C', 'TEXT.C', 'CATCHOUT.ASM', 'WINCALLS.ASM',
         'VIDEO.ASM', 'WINMAN.ASM']
TC101_MODULES = ('FFLUSH', 'SEARCHP')


def source(version, f):
    """the file of the sources; a file of the version's own stands in src/VERSION"""
    own = os.path.join(R, 'src', version, f)
    return own if version and os.path.exists(own) else os.path.join(R, 'src', f)


def tool(*path):
    p = os.path.join(TC, 'BC20', *path)
    if not os.path.exists(p):
        sys.exit('no toolchains/BC20/%s: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)' % '/'.join(path))
    return p


def opts(path):
    """the switches in a source's opts: comment"""
    return re.search(r'opts: (.*?)(?: \*/|\n)', open(path, encoding='latin1').read()).group(1)


def library(out):
    """write the modules to OUT, and return TLIB's list of them"""
    saved = dict(rtl.INTERIM)
    rtl.INTERIM.clear()         # INSTALL has none of TLIB.EXE's modules from source
    names = rtl.library(TC, 'small', out, TC101_MODULES)
    rtl.INTERIM.update(saved)
    return ' &\n'.join('+M\\' + n + '.OBJ' for n in names) + '\n'


def main():
    version = sys.argv[1] if len(sys.argv) > 1 else ''
    if version not in VERSIONS:
        sys.exit('usage: build.py [tc101]')
    where, product, sha, define = VERSIONS[version]
    B = os.path.join(R, 'build', where)
    original = os.path.join(TC, product, 'IDE', 'INSTALL.EXE')
    if not os.path.exists(original):
        sys.exit('no toolchains/%s/IDE/INSTALL.EXE: run scripts/setup-toolchains.py (docs/SETUP.md)' % product)
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    put = lambda name, text: open(os.path.join(B, name), 'w', newline='\r\n').write(text)
    put('CSI.RSP', library(os.path.join(B, 'M')))
    open(os.path.join(B, 'C0.ASM'), 'wb').write(rtl.c0_source(TC))
    put('LINK.RSP', ' +\n'.join(['C0S'] + [f.split('.')[0] for f in FILES]) + '\nINSTALL\nINSTALL\nCSI\n')

    args, commands = [], []
    for t in ('BCC.EXE', 'TASM.EXE', 'TLIB.EXE', 'TLINK.EXE'):
        args += ['-f', tool('BIN', t)]
    args += ['-f', tool('INCLUDE') + '=BCINC', '-f', tool('STARTUP', 'RULES.ASI'),
             '-f', os.path.join(R, 'src', 'include') + '=INCLUDE', '-f', os.path.join(R, 'src', 'WINMAN.INC')]
    for f in ('M', 'CSI.RSP', 'LINK.RSP', 'C0.ASM'):
        args += ['-f', os.path.join(B, f)]
    commands += ['TLIB CSI.LIB @CSI.RSP', rtl.TASM_C0.format(model='SMALL', obj='C0S')]
    for f in FILES:
        src = source(version, f)
        args += ['-f', src]
        commands.append(f'TASM {opts(src)} {f}' if f.endswith('.ASM') else f'BCC -c {opts(src)} {define}-IINCLUDE;BCINC {f}')
    commands.append('TLINK /c /m @LINK.RSP')
    for c in commands:
        args += ['-c', c]
    out = os.path.join(B, 'out')
    r = subprocess.run(['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '900', *args,
                        '-o', 'INSTALL.EXE', '-o', 'INSTALL.MAP'], capture_output=True, text=True)
    exe, log = os.path.join(out, 'INSTALL.EXE'), os.path.join(out, 'RUN.LOG')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    if r.returncode or not os.path.exists(exe) or re.search(r'\*\*Error|^Error[: ](?!messages)|^Undefined', text, re.M):
        print(re.sub(r'(?m)^\+.*\n', '', text))         # without TLIB's list of modules
        sys.exit('bc20/install: the build failed')
    digest = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if digest(original) != sha:
        print(f'note: {original} is not the expected file (SHA-256 {digest(original)})')
    if open(exe, 'rb').read() == open(original, 'rb').read():
        print(f'INSTALL.EXE: byte-identical to the original (SHA-256 {digest(exe)})')
        return 0
    print(f'INSTALL.EXE: differs from the original (cmp {exe} {original})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
