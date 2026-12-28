"""Build README.COM from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py

1. Borland C++ 2.0's TASM 2.51 assembles README.ASM (/ml).
2. Borland C++ 2.0's TLINK 4.0 links it as a .COM file (/t).
3. SHA-256 of build/out/README.COM against the original, toolchains/BC20/IDE/README.COM. Exit
   status 0 when they are identical."""
import hashlib, os, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TC = os.path.join(R, '..', '..', 'toolchains', 'BC20')
EXHUME = os.path.join(R, '..', '..', 'exhume')
B = os.path.join(R, 'build')
ORIGINAL = os.path.join(TC, 'IDE', 'README.COM')
ORIGINAL_SHA = '0424eab73745ebe628da2cfae80936c3585042d1170f761234c7f6e9bf1d4bfe'


def main():
    tasm, tlink = (os.path.join(TC, 'BIN', t) for t in ('TASM.EXE', 'TLINK.EXE'))
    for need in (ORIGINAL, tasm, tlink):
        if not os.path.exists(need):
            sys.exit(f'no {need}: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '120',
           '-f', tasm, '-f', tlink, '-f', os.path.join(R, 'src', 'README.ASM'),
           '-c', 'TASM /ml README', '-c', 'TLINK /t README,README.COM,README',
           '-o', 'README.COM', '-o', 'README.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(B, 'out', 'RUN.LOG')
    out = os.path.join(B, 'out', 'README.COM')
    if r.returncode or not os.path.exists(out):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('bc20/readme: the build failed')
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if sha(ORIGINAL) != ORIGINAL_SHA:
        print(f'note: {ORIGINAL} is not the expected file (SHA-256 {sha(ORIGINAL)})')
    if sha(out) == ORIGINAL_SHA:
        print(f'README.COM: byte-identical to the original (SHA-256 {sha(out)})')
        return 0
    print(f'README.COM: differs from the original (cmp {out} {ORIGINAL})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
