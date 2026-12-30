"""Build TEMC.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py            Borland C++ 2.0's
    python3 tools/build.py tc101      Turbo C++ 1.01's, into build/tc101
    python3 tools/build.py tc100      Turbo C++ 1.00's, into build/tc100

Borland C++ 2.0's:

1. The library: every module of Borland C++ 2.0's CC.LIB, in that library's order, with PUTC
   compiled from ../trancopy/src/PUTC.C instead, as TRANCOPY.EXE and the IDE's other programs
   have it; TLIB puts them together as CLI.LIB.
2. Borland C++ 2.0's BCC compiles the sources, each with the switches of its /* opts: */ line.
3. Borland C++ 2.0's TLINK 4.0 (/i: the uninitialised data is in the file) links C0C.OBJ, the
   modules in FILES' order, and the library.
4. SHA-256 of build/link/out/TEMC.EXE against toolchains/BC20/IDE/TEMC.EXE. Exit status 0 when
   they are identical.

Turbo C++ 1.01's, with TC101 defined, and 1.00's, with TC100 defined too: Turbo C 2.01's TCC with
the switches of the opts101: lines, Turbo C 2.01's C0C.OBJ, Turbo C 2.0's CC.LIB, and Turbo C++
1.01's TLINK 3.01."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
EXHUME = rtl.EXHUME
B = os.path.join(R, 'build', 'link')
ORIGINAL = os.path.join(TC, 'BC20', 'IDE', 'TEMC.EXE')
ORIGINAL_SHA = '228da27315263c51f67ede5a018172d9a403e781f41ee63e60d590c707ed2005'
FILES = ['PARSER', 'ACTIONS', 'MAIN', 'SCANNER', 'KEYS', 'CONFIG']
OLD = {     # version, SHA-256, defines
    'tc101': ('1.01', '0389a0361dd7f294f69ffcee31383cda5211a0b477c75e1cc2a45315f0b54322', '-DTC101'),
    'tc100': ('1.00', '27f8a88315a6980c47957591389124943c34b904825f6c737c5d612366e84a4c', '-DTC101 -DTC100'),
}


def opts(path):
    return re.search(r'/\* opts: (.*?) \*/', open(path, encoding='latin1').read()).group(1)


def build_old(which):
    """Turbo C++ 1.01's (tc101) or 1.00's (tc100)"""
    sys.path.insert(0, os.path.join(R, '..', 'tools'))
    import padlib, tc101build
    number, sha, defines = OLD[which]
    original = os.path.join(TC, which.upper(), 'BIN', 'TEMC.EXE')
    if not os.path.exists(original):
        sys.exit(f'no toolchains/{which.upper()}: run scripts/setup-toolchains.py with --{which} (docs/SETUP.md)')
    b = os.path.join(R, 'build', which)
    shutil.rmtree(b, ignore_errors=True)
    os.makedirs(os.path.join(b, 'src'))
    tool = lambda *path: os.path.join(TC, *path)
    put = [(tool('TC201', 'BIN', 'TCC.EXE'), 'TCC.EXE'), (tool('TC201', 'INCLUDE'), 'INCLUDE'),
           (tool('TC101', 'BIN', 'TLINK.EXE'), 'TLINK.EXE'), (tool('TC201', 'LIB', 'C0C.OBJ'), 'C0C.OBJ'),
           (tool('TC20', 'LIB', 'CC.LIB'), 'CC.LIB')]
    src = os.path.join(R, 'src')
    sources = [(os.path.join(src, 'include', h), h) for h in sorted(os.listdir(os.path.join(src, 'include')))]
    sources += [(os.path.join(src, f + '.C'), f + '.C') for f in FILES]
    for path, name in sources:      # Turbo C 2.01 needs CR LF
        dos = os.path.join(b, 'src', name)
        open(dos, 'wb').write(re.sub(rb'\r?\n', b'\r\n', open(path, 'rb').read()))
        put.append((dos, name))
    open(os.path.join(b, 'LINK.RSP'), 'w', newline='\r\n').write(' +\n'.join(['C0C'] + FILES) + '\nTEMC,TEMC,CC\n')
    put.append((os.path.join(b, 'LINK.RSP'), 'LINK.RSP'))
    lines = [f'TCC -c {tc101build.switches(os.path.join(src, f + ".C"))} {defines} -IINCLUDE {f}.C' for f in FILES]
    out = os.path.join(b, 'out')
    rc, log = padlib.dosrun(out, put, lines + ['TLINK /c /m /s @LINK.RSP'],
                            ['TEMC.EXE', 'TEMC.MAP'] + [f + '.OBJ' for f in FILES])
    ours, theirs = padlib.read(os.path.join(out, 'TEMC.EXE')), padlib.read(original)
    if ours is None:
        print(log)
        sys.exit(f'TEMC.EXE of Turbo C++ {number}: the build failed')
    digest = lambda data: hashlib.sha256(data).hexdigest()
    if digest(theirs) != sha:
        print(f'note: {original} is not the expected file (SHA-256 {digest(theirs)})')
    if ours != theirs:
        print(f'TEMC.EXE of Turbo C++ {number}: differs from the original (cmp {os.path.join(out, "TEMC.EXE")} {original})')
        return 1
    print(f'TEMC.EXE of Turbo C++ {number}: byte-identical to the original (SHA-256 {digest(ours)})')
    return 0


def main():
    if sys.argv[1:] and sys.argv[1] in OLD:
        return build_old(sys.argv[1])
    if sys.argv[1:]:
        sys.exit('no version %s: tc101 or tc100' % sys.argv[1])
    if not os.path.exists(ORIGINAL):
        sys.exit('no toolchains/BC20: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(os.path.join(B, 'M'))
    names = []
    for name, data in rtl.lib_modules(os.path.join(TC, 'BC20', 'LIB', 'CC.LIB')):
        if name != 'PUTC':
            open(os.path.join(B, 'M', name + '.OBJ'), 'wb').write(data)
        names.append(name)
    open(os.path.join(B, 'CLI.RSP'), 'w', newline='\r\n').write(
        ' &\n'.join('+' + ('' if n == 'PUTC' else 'M\\') + n + '.OBJ' for n in names) + '\n')
    open(os.path.join(B, 'LINK.RSP'), 'w', newline='\r\n').write(
        ' +\n'.join(['C0C'] + FILES) + '\nTEMC,TEMC,CLI\n')
    putc = os.path.join(R, '..', 'trancopy', 'src', 'PUTC.C')
    putc_opts = opts(putc).replace('-ml', '-mc')
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '300',
           '-f', os.path.join(TC, 'BC20', 'BIN', 'BCC.EXE'), '-f', os.path.join(TC, 'BC20', 'BIN', 'TLINK.EXE'),
           '-f', os.path.join(TC, 'BC20', 'BIN', 'TLIB.EXE'), '-f', os.path.join(TC, 'BC20', 'INCLUDE') + '=INCLUDE',
           '-f', os.path.join(TC, 'BC20', 'LIB', 'C0C.OBJ'), '-f', os.path.join(B, 'M') + '=M',
           '-f', os.path.join(B, 'CLI.RSP'), '-f', os.path.join(B, 'LINK.RSP')]
    for h in sorted(os.listdir(os.path.join(R, 'src', 'include'))):
        cmd += ['-f', os.path.join(R, 'src', 'include', h)]
    cmd += ['-f', putc, '-c', 'BCC -c ' + putc_opts + ' -IINCLUDE PUTC.C', '-c', 'TLIB CLI.LIB @CLI.RSP']
    for f in FILES:
        src = os.path.join(R, 'src', f + '.C')
        cmd += ['-f', src, '-c', 'BCC -c ' + opts(src) + ' -IINCLUDE ' + f + '.C', '-O', f + '.OBJ']
    cmd += ['-c', 'TLINK /c /m /i @LINK.RSP', '-o', 'TEMC.EXE', '-o', 'TEMC.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(B, 'out', 'RUN.LOG')
    out = os.path.join(B, 'out', 'TEMC.EXE')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    if r.returncode or not os.path.exists(out):
        print(text)
        sys.exit('bc20/temc: the build failed')
    if re.search(r'^Error', text, re.M) or 'Error:' in open(os.path.join(B, 'out', 'TEMC.MAP'), encoding='latin1').read():
        print(text)
        sys.exit('bc20/temc: errors in the build')
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if sha(ORIGINAL) != ORIGINAL_SHA:
        print(f'note: {ORIGINAL} is not the expected file (SHA-256 {sha(ORIGINAL)})')
    if open(out, 'rb').read() == open(ORIGINAL, 'rb').read():
        print(f'TEMC.EXE: byte-identical to the original (SHA-256 {sha(out)})')
        return 0
    print(f'TEMC.EXE: differs from the original (cmp {out} {ORIGINAL})')
    return 1


if __name__ == '__main__':
    sys.exit(main())
