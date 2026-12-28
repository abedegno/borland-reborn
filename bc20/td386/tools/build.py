"""Build TD386.EXE and TF386.EXE from src/ with the original tools, then compare them with Borland's.

    python3 tools/build.py

1. Borland C++ 2.0's TASM 2.51 assembles TD386.ASM twice (/ml): as it is, and with TPROF defined.
2. Borland C++ 2.0's TLINK 4.0 links each, with 32-bit offsets allowed (/3).
3. SHA-256 of build/<NAME>/<NAME>.EXE against the originals, toolchains/BC20/IDE. Exit status 0
   when both are identical."""
import hashlib, os, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TC = os.path.join(R, '..', '..', 'toolchains', 'BC20')
EXHUME = os.path.join(R, '..', '..', 'exhume')
B = os.path.join(R, 'build')
IDE = os.path.join(TC, 'IDE')
PROGRAMS = {   # switches for TASM, and the original's SHA-256
    'TD386': ('', '60a5d2d5bb307af344d9be83e610eab78ac248f5754c933ca01db555d9e8f10e'),
    'TF386': (' /dTPROF', '65e4b20b3211e9dc839e4b3be42e72ef3d40c47e6d77ca8e4bcb22c3074540eb'),
}


def sha(f):
    return hashlib.sha256(open(f, 'rb').read()).hexdigest()


def build(name, define, want, tasm, tlink):
    d = os.path.join(B, name)
    exe = name + '.EXE'
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), d, '-t', '120',
           '-f', tasm, '-f', tlink, '-f', os.path.join(R, 'src', 'TD386.ASM'),
           '-c', f'TASM /ml{define} TD386', '-c', f'TLINK /3 TD386,{exe},{name}',
           '-o', exe, '-o', f'{name}.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(d, 'RUN.LOG')
    out = os.path.join(d, exe)
    if r.returncode or not os.path.exists(out):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit(f'bc20/td386: the build of {exe} failed')
    original = os.path.join(IDE, exe)
    if sha(original) != want:
        print(f'note: {original} is not the expected file (SHA-256 {sha(original)})')
    if sha(out) == want:
        print(f'{exe}: byte-identical to the original (SHA-256 {want})')
        return True
    print(f'{exe}: differs from the original (cmp {out} {original})')
    return False


def main():
    tasm, tlink = (os.path.join(TC, 'BIN', t) for t in ('TASM.EXE', 'TLINK.EXE'))
    for need in [tasm, tlink] + [os.path.join(IDE, n + '.EXE') for n in PROGRAMS]:
        if not os.path.exists(need):
            sys.exit(f'no {need}: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    ok = [build(n, define, want, tasm, tlink) for n, (define, want) in PROGRAMS.items()]
    return 0 if all(ok) else 1


if __name__ == '__main__':
    sys.exit(main())
