"""Build WINSTUB.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py

1. Borland C++ 2.0's TASM 2.51 assembles WINSTUB.ASM (/ml).
2. Borland C++ 2.0's TLINK 4.0 links it.
3. SHA-256 of build/out/WINSTUB.EXE against the original, toolchains/BC20/IDE/WINSTUB.EXE. Exit
   status 0 when they are identical."""
import hashlib, os, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TC = os.path.join(R, '..', '..', 'toolchains', 'BC20')
EXHUME = os.path.join(R, '..', '..', 'exhume')
B = os.path.join(R, 'build')
ORIGINAL = os.path.join(TC, 'IDE', 'WINSTUB.EXE')
ORIGINAL_SHA = 'e2f123dddba236861c1a8ad2c5b94e8504c7275419f0fac53e7b390943f6763b'


def main():
    tasm, tlink = (os.path.join(TC, 'BIN', t) for t in ('TASM.EXE', 'TLINK.EXE'))
    for need in (ORIGINAL, tasm, tlink):
        if not os.path.exists(need):
            sys.exit(f'no {need}: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '120',
           '-f', tasm, '-f', tlink, '-f', os.path.join(R, 'src', 'WINSTUB.ASM'),
           '-c', 'TASM /ml WINSTUB', '-c', 'TLINK WINSTUB,WINSTUB.EXE,WINSTUB',
           '-o', 'WINSTUB.EXE', '-o', 'WINSTUB.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(B, 'out', 'RUN.LOG')
    out = os.path.join(B, 'out', 'WINSTUB.EXE')
    if r.returncode or not os.path.exists(out):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('bc20/winstub: the build failed')
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if sha(ORIGINAL) != ORIGINAL_SHA:
        print(f'note: {ORIGINAL} is not the expected file (SHA-256 {sha(ORIGINAL)})')
    if sha(out) == ORIGINAL_SHA:
        print(f'WINSTUB.EXE: byte-identical to the original (SHA-256 {sha(out)})')
        return 0
    print(f'WINSTUB.EXE: differs from the original (cmp {out} {ORIGINAL})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
