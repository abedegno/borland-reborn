"""Build PRJCNVT.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py          PRJCNVT.EXE 2.0, of Borland C++ 2.0
    python3 tools/build.py tc101    PRJCNVT.EXE 1.0, of Turbo C++ 1.01
    python3 tools/build.py bc30     PRJCNVT.EXE 2.0, of Borland C++ 3.0

1. The library: every module of Borland C++ 2.0's CS.LIB, in that library's order, with PUTC
   compiled from ../trancopy/src/PUTC.C instead, for the small model (PRJCNVT.EXE's __fputn
   differs from the released library's in one instruction, as TRANCOPY.EXE's does); TLIB puts
   them together as CSI.LIB.
2. Borland C++ 2.0's BCC compiles the sources, each with the switches of its /* opts: */ line.
3. Borland C++ 2.0's TLINK 4.0 links C0S.OBJ, the objects and the library.
4. SHA-256 of build/link/out/PRJCNVT.EXE against toolchains/BC20/IDE/PRJCNVT.EXE. Exit status 0
   when they are identical.

Turbo C++ 1.01's is built by ../tools/tc101build.py from the files of FILES101 with 1.01's own TCC,
C0L.OBJ, CL.LIB and TLINK: the large model, with TC101 defined. Borland C++ 3.0's is built by ../tools/bc30build.py, with BC30 defined."""
import hashlib, os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, '..', 'tools'), os.path.join(R, '..', '..', 'scripts')]
import padlib
from interim_rtl import lib_modules

BC20 = os.path.join(padlib.ROOT, 'toolchains', 'BC20')
B = os.path.join(R, 'build', 'link')
ORIGINAL = os.path.join(BC20, 'IDE', 'PRJCNVT.EXE')
ORIGINAL_SHA = '487a2078cad527332e43cad050652ce9d32b9835fa5e58464130e759f6a39c02'
FILES = ['PRJCNVT', 'CONFIG', 'CONVERT', 'STAMP', 'PRJREAD', 'PRJWRITE', 'MESSAGES', 'UTIL']
# Turbo C++ 1.01's, in the order of its link
FILES101 = ['PRJCNVT', 'PRJREAD', 'UTIL', 'MESSAGES', 'STAMP', 'CONFIG', 'CONVERT', 'PRJWRITE']
SHA101 = '3e67c10afa580590f65d29457e69654145231de6eb5b38d85837bd3ed6326d3f'
SHA30 = 'd7650faadf1b653b1515cb27eb9b319a5bd92ecfea71976398896fefe676d0de'
EXT = '.C'
PUTC = os.path.join(R, '..', 'trancopy', 'src', 'PUTC.C')


def opts(path):
    m = re.search(r'/\* opts: (.*?) \*/', open(path, encoding='latin1').read())
    return m.group(1) if m else ''


def main():
    if sys.argv[1:] == ['tc101']:
        import tc101build
        return tc101build.build(R, 'PRJCNVT', FILES101, SHA101)
    if sys.argv[1:] == ['bc30']:
        import bc30build
        return bc30build.build(R, 'PRJCNVT', FILES, SHA30, 's', place='IDE', without_z=['SETUPIO', 'PUTC'])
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
    lines.append('TLINK /c /m C0S %s,PRJCNVT,PRJCNVT,CSI' % ' '.join(FILES))
    rc, log = padlib.dosrun(os.path.join(B, 'out'), files, lines,
                            ['PRJCNVT.EXE', 'PRJCNVT.MAP'] + [f + '.OBJ' for f in FILES])
    ours = padlib.read(os.path.join(B, 'out', 'PRJCNVT.EXE'))
    if ours is None:
        print(log)
        sys.exit('bc20/prjcnvt: the build failed')
    sha = lambda d: hashlib.sha256(d).hexdigest()
    original = padlib.read(ORIGINAL)
    if sha(original) != ORIGINAL_SHA:
        print('note: %s is not the expected file (SHA-256 %s)' % (ORIGINAL, sha(original)))
    if ours == original:
        print('PRJCNVT.EXE: byte-identical to the original (SHA-256 %s)' % sha(ours))
        return 0
    print('PRJCNVT.EXE: differs from the original (cmp %s %s)' % (os.path.join(B, 'out', 'PRJCNVT.EXE'), ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main())
