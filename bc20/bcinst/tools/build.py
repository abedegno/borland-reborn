"""Build BCINST.EXE from src/ with Turbo Pascal 5.5, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py               BCINST.EXE of Borland C++ 2.0
    ../../.venv/bin/python tools/build.py tc101         TCINST.EXE of Turbo C++ 1.01
    ../../.venv/bin/python tools/build.py tc100         TCINST.EXE of Turbo C++ 1.00

../tdmem/tools/tpbuild.py builds the first; build_tc() below does the same for the other two, with TC101 (and
TC100) defined. Exit status 0 when the files are identical."""
import os, re, shutil, sys

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(R, '..', 'tdmem', 'tools'))
import tpbuild

# the SHA-256 of the original, and what is defined: 1.00 is 1.01 with a few differences
TC = {
    'tc101': ('1.01', '4d76b89aa6a09839c63c270bfe39a0c98d6bfd3ace04d555ed83326995481e42', '/DTC101'),
    'tc100': ('1.00', 'c69afa3f1f364e96d1e516f36e1f5908ebfaba4a392180e6d1ab6574dbace609', '/DTC101 /DTC100'),
}


def build_tc(which):
    number, sha, defines = TC[which]
    original = os.path.join(tpbuild.TOOLCHAINS, which.upper(), 'BIN', 'TCINST.EXE')
    if not os.path.exists(original):
        sys.exit('no toolchains/%s: run scripts/setup-toolchains.py with --%s (docs/SETUP.md)' % (which.upper(), which))
    b = os.path.join(R, 'build', which)
    shutil.rmtree(b, ignore_errors=True)
    os.makedirs(os.path.join(b, 'src'))
    files = [(p, '') for p in tpbuild.compiler('TP55')]
    files.append((os.path.join(tpbuild.TOOLCHAINS, 'BC20', 'BIN', 'TASM.EXE'), ''))
    asm = []
    for f in sorted(os.listdir(os.path.join(R, 'src'))):
        if f.endswith(('.PAS', '.ASM')):
            dos = os.path.join(b, 'src', f)
            open(dos, 'wb').write(re.sub(rb'\r?\n', b'\r\n', open(os.path.join(R, 'src', f), 'rb').read()))
            files.append((dos, ''))
            if f.endswith('.ASM'):
                asm.append(f[:-4])
    out = os.path.join(b, 'out')
    _, text = tpbuild.padlib.dosrun(out, files, ['TASM %s %s' % (defines, a) for a in asm] +
                                    ['TPC /M /GD %s BCINST' % defines], ['BCINST.EXE', 'BCINST.MAP'])
    exe, log = os.path.join(out, 'TCINST.EXE'), os.path.join(out, 'RUN.LOG')
    if os.path.exists(os.path.join(out, 'BCINST.EXE')):     # the program's name in the sources
        os.replace(os.path.join(out, 'BCINST.EXE'), exe)
    if not os.path.exists(exe):
        print(open(log, encoding='latin1').read()[-1500:] if os.path.exists(log) else text)
        sys.exit('TCINST: the build failed')
    if tpbuild.digest(original) != sha:
        print('note: %s is not the expected file (SHA-256 %s)' % (original, tpbuild.digest(original)))
    same = open(exe, 'rb').read() == open(original, 'rb').read()
    print('TCINST.EXE of Turbo C++ %s: %s' % (number, 'byte-identical to the original (SHA-256 %s)' % tpbuild.digest(exe)
                                              if same else 'differs from the original (cmp %s %s)' % (exe, original)))
    return not same


if __name__ == '__main__':
    if sys.argv[1:]:
        sys.exit(build_tc(sys.argv[1].lower()))
    sys.exit(tpbuild.build(R, 'BCINST', 'TP55',
                           '6a43bdc8483956c282545699a9a1064adef1466d139248b03702d9b65fd2ce03'))
