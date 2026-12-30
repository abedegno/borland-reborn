"""Build PRJ2MAK.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py          PRJ2MAK.EXE 2.0, of Borland C++ 2.0
    python3 tools/build.py tc101    PRJ2MAK.EXE 1.0, of Turbo C++ 1.01

1. The library: every module of Borland C++ 2.0's CS.LIB, in that library's order, with PUTC
   compiled from ../trancopy/src/PUTC.C instead, for the small model (PRJ2MAK.EXE's __fputn
   differs from the released library's in one instruction, as TRANCOPY.EXE's does); TLIB puts
   them together as CSI.LIB.
2. Borland C++ 2.0's BCC compiles the sources, each with the switches of its /* opts: */ line.
3. Borland C++ 2.0's TLINK 4.0 links C0S.OBJ, the objects and the library.
4. SHA-256 of build/link/out/PRJ2MAK.EXE against toolchains/BC20/IDE/PRJ2MAK.EXE. Exit status 0
   when they are identical.

Turbo C++ 1.01's is built by ../tools/tc101build.py from the files of FILES101 with 1.01's own TCC,
C0L.OBJ, CL.LIB and TLINK: the large model, with TC101 defined."""
import hashlib, os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, '..', 'tools'), os.path.join(R, '..', '..', 'scripts')]
import padlib, tc101build
from interim_rtl import lib_modules

BC20 = os.path.join(padlib.ROOT, 'toolchains', 'BC20')
B = os.path.join(R, 'build', 'link')
ORIGINAL = os.path.join(BC20, 'IDE', 'PRJ2MAK.EXE')
ORIGINAL_SHA = '3bb9c85337a1b1fe848326738547d998920f2fbbca61098e02468774b8f400f6'
FILES = ['PRJ2MAK', 'CONFIG', 'PROJECT', 'TARGETS', 'MAKEFILE', 'MESSAGES', 'UTIL', 'OPTTABLE',
         'SETTINGS', 'SWITCHES', 'SWTABLE']
# Turbo C++ 1.01's: those in src/tc101 stand for the ones of the same name in src
FILES101 = ['COMPOPTS', 'MAKEFILE', 'TARGETS', 'PROJECT', 'CONFIG', 'PRJ2MAK', 'MESSAGES', 'SWITCHES',
            'UTIL', 'OPTTABLE', 'SETTINGS']
SHA101 = '13013fc3eef94f30c9d5da910c990b80b5a8086ebc208b4fceb19fd715bb26c7'
EXT = '.C'
PUTC = os.path.join(R, '..', 'trancopy', 'src', 'PUTC.C')


def opts(path):
    m = re.search(r'/\* opts: (.*?) \*/', open(path, encoding='latin1').read())
    return m.group(1) if m else ''


def main():
    if sys.argv[1:] == ['tc101']:
        return tc101build.build(R, 'PRJ2MAK', FILES101, SHA101)
    if not os.path.exists(ORIGINAL):
        sys.exit('no toolchains/BC20/IDE: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(os.path.join(B, 'M'))
    rsp = []
    for name, data in lib_modules(os.path.join(BC20, 'LIB', 'CS.LIB')):
        if name == 'PUTC':
            rsp.append('+PUTC.OBJ')
            continue
        with open(os.path.join(B, 'M', name + '.OBJ'), 'wb') as f:
            f.write(data)
        rsp.append('+M\\' + name + '.OBJ')
    with open(os.path.join(B, 'CSI.RSP'), 'w', newline='\r\n') as f:
        f.write(' &\n'.join(rsp) + '\n')
    src = os.path.join(R, 'src')
    files = [(os.path.join(src, f + EXT), f + EXT) for f in FILES]
    inc = os.path.join(src, 'include')
    files += [(os.path.join(inc, h), h) for h in sorted(os.listdir(inc)) if h.endswith('.H')]
    files += [(os.path.join(BC20, 'INCLUDE'), 'INCLUDE'), (os.path.join(BC20, 'LIB', 'C0S.OBJ'), 'C0S.OBJ'),
              (os.path.join(B, 'M'), 'M'), (os.path.join(B, 'CSI.RSP'), 'CSI.RSP'), (PUTC, 'PUTC.C')]
    files += [(os.path.join(BC20, 'BIN', t), t) for t in ('BCC.EXE', 'TLINK.EXE', 'TLIB.EXE')]
    lines = ['BCC -c -ms -O -zC_TEXT -IINCLUDE PUTC.C', 'TLIB CSI.LIB @CSI.RSP']
    lines += ['BCC -c %s -IINCLUDE %s%s' % (opts(os.path.join(src, f + EXT)), f, EXT) for f in FILES]
    lines.append('TLINK /c /m C0S %s,PRJ2MAK,PRJ2MAK,CSI' % ' '.join(FILES))
    rc, log = padlib.dosrun(os.path.join(B, 'out'), files, lines,
                            ['PRJ2MAK.EXE', 'PRJ2MAK.MAP'] + [f + '.OBJ' for f in FILES])
    ours = padlib.read(os.path.join(B, 'out', 'PRJ2MAK.EXE'))
    if ours is None:
        print(log)
        sys.exit('bc20/prj2mak: the build failed')
    sha = lambda d: hashlib.sha256(d).hexdigest()
    original = padlib.read(ORIGINAL)
    if sha(original) != ORIGINAL_SHA:
        print('note: %s is not the expected file (SHA-256 %s)' % (ORIGINAL, sha(original)))
    if ours == original:
        print('PRJ2MAK.EXE: byte-identical to the original (SHA-256 %s)' % sha(ours))
        return 0
    print('PRJ2MAK.EXE: differs from the original (cmp %s %s)' % (os.path.join(B, 'out', 'PRJ2MAK.EXE'), ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main())
