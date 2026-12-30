"""Build BGIOBJ.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py [ORIGINAL]    Borland C++ 2.0's
    python3 tools/build.py tc101         that of Turbo C++ 1.01 and 1.00 (one file), with TC101 defined
    python3 tools/build.py bc30          Borland C++ 3.0's, with BC30 defined

1. src/BGIOBJ.C with the switches of its /* opts: */ line: Turbo C 2.01's TCC, small model. It has
   inline assembler, so TCC starts TASM.
2. Turbo C 2.01's TLINK 2.0 (/c), with Turbo C 2.01's own startup module (C0S.OBJ) and library
   (CS.LIB): BGIOBJ.EXE.
3. A comparison with the original: ORIGINAL, else toolchains/BC20/IDE/BGIOBJ.EXE, else
   build/orig/BGIOBJ.EXE. Exit status 0 when they are identical."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
B = os.path.join(R, 'build', 'link')
ORIGINAL_SHA = '6dd2ca0cba512e9d22be1841db5a54d161a5839ef3e6808a8b6857e6e512ebd8'
SHA101 = '7b5adb4af3ae82ed5b073dca0ce5bb363f148027744fe8ffadb8e1d08fffc146'
SHA30 = 'df49015442db4c51d8801d93a1f033a13b8b1eb2ab9d5d27fe2a2da51d685b30'


def main():
    other = sys.argv[1].upper() if sys.argv[1:] in (['tc101'], ['bc30']) else ''
    places = [os.path.join(TC, other, 'IDE', 'BGIOBJ.EXE')] if other else sys.argv[1:] or [os.path.join(TC, 'BC20', 'IDE', 'BGIOBJ.EXE'), os.path.join(R, 'build', 'orig', 'BGIOBJ.EXE')]
    original = next((p for p in places if os.path.exists(p)), None)
    if not original:
        sys.exit('no BGIOBJ.EXE to compare with: it is in BGI.ZIP on the disks of Borland C++ 2.0 and Turbo C++ 1.01')
    tc201 = os.path.join(TC, 'TC201')
    for need in ('BIN/TCC.EXE', 'BIN/TLINK.EXE', 'LIB/C0S.OBJ', 'LIB/CS.LIB'):
        if not os.path.exists(os.path.join(tc201, need)):
            sys.exit(f'no toolchains/TC201/{need}: run scripts/setup-toolchains.py with --tc201 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    src = os.path.join(R, 'src', 'BGIOBJ.C')
    opts = re.search(r'/\* opts: (.*?) \*/', open(src, encoding='latin1').read()).group(1) + (' -D' + other if other else '')
    cmd = ['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '600',
           '-f', os.path.join(tc201, 'BIN', 'TCC.EXE'), '-f', os.path.join(tc201, 'BIN', 'TLINK.EXE'),
           '-f', os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE'), '-f', os.path.join(tc201, 'INCLUDE') + '=INCLUDE',
           '-f', os.path.join(tc201, 'LIB', 'C0S.OBJ'), '-f', os.path.join(tc201, 'LIB', 'CS.LIB'), '-f', src,
           '-c', f'TCC -c {opts} -IINCLUDE BGIOBJ.C', '-c', 'TLINK /c C0S BGIOBJ,BGIOBJ,BGIOBJ,CS',
           '-o', 'BGIOBJ.OBJ', '-o', 'BGIOBJ.EXE', '-o', 'BGIOBJ.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log, exe = os.path.join(B, 'out', 'RUN.LOG'), os.path.join(B, 'out', 'BGIOBJ.EXE')
    if r.returncode or not os.path.exists(exe):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('bc20/bgiobj: the build failed')
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if sha(original) != {'TC101': SHA101, 'BC30': SHA30}.get(other, ORIGINAL_SHA):
        print(f'note: {original} is not the expected file (SHA-256 {sha(original)})')
    if open(exe, 'rb').read() == open(original, 'rb').read():
        print(f'BGIOBJ.EXE: byte-identical to the original (SHA-256 {sha(exe)})')
        return 0
    print(f'BGIOBJ.EXE: differs from the original (cmp {exe} {original})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
