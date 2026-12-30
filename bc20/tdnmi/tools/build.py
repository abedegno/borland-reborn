"""Build TDNMI.COM from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py          Borland C++ 2.0's
    python3 tools/build.py bc30     Borland C++ 3.0's, which has another year in its banner

1. Borland C++ 2.0's TASM 2.51 assembles TDNMI.ASM (/ml).
2. Borland C++ 2.0's TLINK 4.0 links it as a .COM file (/t).
3. SHA-256 of build/out/TDNMI.COM against the original, toolchains/BC20/IDE/TDNMI.COM. Exit
   status 0 when they are identical."""
import hashlib, os, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TC = os.path.join(R, '..', '..', 'toolchains', 'BC20')
EXHUME = os.path.join(R, '..', '..', 'exhume')
BC30 = sys.argv[1:] == ['bc30']
B = os.path.join(R, 'build', 'bc30' if BC30 else 'bc20')
ORIGINAL = os.path.join(TC, '..', 'BC30' if BC30 else 'BC20', 'IDE', 'TDNMI.COM')
ORIGINAL_SHA = ('03bd814b6482d3f201d3d282b2188877d169f7c808de8acbce43467f9f67af53' if BC30 else
                '61eab1f6001588567316998875041c3693b6309abd3bbfb026c4e7146e42bec7')


def main():
    tasm, tlink = (os.path.join(TC, 'BIN', t) for t in ('TASM.EXE', 'TLINK.EXE'))
    for need in (ORIGINAL, tasm, tlink):
        if not os.path.exists(need):
            sys.exit(f'no {need}: run scripts/setup-toolchains.py with --bc20 and --bc30 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '120',
           '-f', tasm, '-f', tlink, '-f', os.path.join(R, 'src', 'TDNMI.ASM'),
           '-c', 'TASM /ml %sTDNMI' % ('/dBC30 ' if BC30 else ''), '-c', 'TLINK /t TDNMI,TDNMI.COM,TDNMI',
           '-o', 'TDNMI.COM', '-o', 'TDNMI.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(B, 'out', 'RUN.LOG')
    out = os.path.join(B, 'out', 'TDNMI.COM')
    if r.returncode or not os.path.exists(out):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('bc20/tdnmi: the build failed')
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if sha(ORIGINAL) != ORIGINAL_SHA:
        print(f'note: {ORIGINAL} is not the expected file (SHA-256 {sha(ORIGINAL)})')
    if sha(out) == ORIGINAL_SHA:
        print(f'TDNMI.COM: byte-identical to the original (SHA-256 {sha(out)})')
        return 0
    print(f'TDNMI.COM: differs from the original (cmp {out} {ORIGINAL})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
