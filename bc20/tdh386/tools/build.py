"""Build TDH386.SYS from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py          Borland C++ 2.0's
    python3 tools/build.py bc30     Borland C++ 3.0's, with the same tools and BC30 defined

1. Borland C++ 2.0's TASM 2.51 assembles TDH386.ASM (/ml).
2. Borland C++ 2.0's TLINK 4.0 links it as a memory image that begins at 0 (/t), with 32-bit offsets allowed (/3).
3. SHA-256 of build/<version>/out/TDH386.SYS against the original, toolchains/<version>/IDE/TDH386.SYS. Exit
   status 0 when they are identical."""
import hashlib, os, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TC = os.path.join(R, '..', '..', 'toolchains', 'BC20')
EXHUME = os.path.join(R, '..', '..', 'exhume')
B = os.path.join(R, 'build', 'bc30' if sys.argv[1:] == ['bc30'] else 'bc20')
BC30 = sys.argv[1:] == ['bc30']
ORIGINAL = os.path.join(TC, '..', 'BC30', 'IDE', 'TDH386.SYS') if BC30 else os.path.join(TC, 'IDE', 'TDH386.SYS')
ORIGINAL_SHA = ('8ee3660c94337eb5b7eeb434c26c1706fe9de787586a6241799570298afc35ad' if BC30 else
                '58e8f3504e5c42638e52ac5b98d5987e6017022f4d2d3ad37a713a978b847c4e')


def main():
    tasm, tlink = (os.path.join(TC, 'BIN', t) for t in ('TASM.EXE', 'TLINK.EXE'))
    for need in (ORIGINAL, tasm, tlink):
        if not os.path.exists(need):
            sys.exit(f'no {need}: see docs/SETUP.md')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '120',
           '-f', tasm, '-f', tlink, '-f', os.path.join(R, 'src', 'TDH386.ASM'),
           '-c', f'TASM /ml{" /dBC30=1" * BC30} TDH386', '-c', 'TLINK /t /3 TDH386,TDH386.SYS,TDH386',
           '-o', 'TDH386.SYS', '-o', 'TDH386.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(B, 'out', 'RUN.LOG')
    out = os.path.join(B, 'out', 'TDH386.SYS')
    if r.returncode or not os.path.exists(out):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('bc20/tdh386: the build failed')
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if sha(ORIGINAL) != ORIGINAL_SHA:
        print(f'note: {ORIGINAL} is not the expected file (SHA-256 {sha(ORIGINAL)})')
    if sha(out) == ORIGINAL_SHA:
        print(f'TDH386.SYS: byte-identical to the original (SHA-256 {sha(out)})')
        return 0
    print(f'TDH386.SYS: differs from the original (cmp {out} {ORIGINAL})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
