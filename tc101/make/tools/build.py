"""Build Turbo C++ 1.01's MAKE.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py            Turbo C++ 1.01's
    python3 tools/build.py tc100      Turbo C++ 1.00's, which differs in one byte (MAIN.C, idblock)

1. Turbo C 2.01's TCC compiles each C file with the switches of its /* opts: */ line, and
   TASM assembles SWAP.ASM.
2. Turbo C 2.01's TLINK links them in the order of their code in MAKE.EXE, with Turbo C
   2.01's C0C.OBJ in front and Turbo C 2.0's CC.LIB behind.
3. The result, build/link/out/MAKE.EXE, is compared with BIN/MAKE.EXE of the
   same product in toolchains/.
   Exit status 0 when they are identical."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ROOT = os.path.join(R, '..', '..')
TC = os.path.join(ROOT, 'toolchains')
PRODUCT = 'TC100' if sys.argv[1:] == ['tc100'] else 'TC101'
B = os.path.join(R, 'build', 'link' if PRODUCT == 'TC101' else 'link100')
ORIGINAL = os.path.join(TC, PRODUCT, 'BIN', 'MAKE.EXE')
NEEDS = ['TC201/BIN/TCC.EXE', 'TC201/BIN/TLINK.EXE', 'BC20/BIN/TASM.EXE', 'TC201/LIB/C0C.OBJ', 'TC20/LIB/CC.LIB']

# MAKE's own files in the order of their code in MAKE.EXE. MSGS.C has no code; its data comes
# after IFEXPR.C's.
FILES = ['IFEXPR', 'MSGS', 'MACRO', 'EXEC', 'PARSE', 'TABLES', 'MAIN', 'MAKEIN', 'BUILD', 'CONFIG', 'ERRORS', 'VMSG', 'FNSPLIT',
         'SPAWN']


def crlf(path):
    """Turbo C 2.01 compiles nothing, without a message, from a source with bare line feeds."""
    return open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')


def main():
    for f in NEEDS + [PRODUCT + '/BIN/MAKE.EXE']:
        if not os.path.exists(os.path.join(TC, f)):
            sys.exit(f'no toolchains/{f}: run scripts/setup-toolchains.py (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    cmd = ['node', os.path.join(ROOT, 'exhume', 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '600']
    for f in NEEDS:
        cmd += ['-f', os.path.join(TC, *f.split('/'))]
    cmd += ['-f', os.path.join(TC, 'TC201', 'INCLUDE') + '=INC']
    for d, n in [('src/include', 'MAKE.H')] + [('src', f + '.C') for f in FILES] + [('src', 'SWAP.ASM')]:
        text = crlf(os.path.join(R, d, n))
        open(os.path.join(B, n), 'wb').write(text)
        cmd += ['-f', os.path.join(B, n)]
        if n.endswith('.C'):
            cmd += ['-c', 'TCC -c %s%s -IINC %s' % (re.search(rb'/\* opts: (.*?) \*/', text)[1].decode(),
                                                  ' -DTC100' if PRODUCT == 'TC100' else '', n)]
    open(os.path.join(B, 'LINK.RSP'), 'w', newline='\r\n').write(
        ' +\n'.join(['C0C'] + FILES + ['SWAP']) + '\nMAKE\nMAKE\nCC\n')
    cmd += ['-c', 'TASM /ml SWAP.ASM', '-f', os.path.join(B, 'LINK.RSP'), '-c', 'TLINK /c /m @LINK.RSP',
            '-o', 'MAKE.EXE', '-o', 'MAKE.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log, out = os.path.join(B, 'out', 'RUN.LOG'), os.path.join(B, 'out', 'MAKE.EXE')
    if r.returncode or not os.path.exists(out):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('tc101/make: the build failed')
    if open(out, 'rb').read() == open(ORIGINAL, 'rb').read():
        print(f'MAKE.EXE of {PRODUCT}: byte-identical to the original (SHA-256 {hashlib.sha256(open(out, "rb").read()).hexdigest()})')
        return 0
    print(f'MAKE.EXE of {PRODUCT}: differs from the original (cmp {out} {ORIGINAL})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
