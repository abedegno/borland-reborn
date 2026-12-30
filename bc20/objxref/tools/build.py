"""Build OBJXREF.COM from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py            Borland C++ 2.0's
    python3 tools/build.py tc101      Turbo C++ 1.01's (and 1.00's, the same file), with TC101 defined
    python3 tools/build.py bc30       Borland C++ 3.0's, with BC30 defined: see build30()

1. OBJXREF's three files, each with the switches of its /* opts: */ line: Turbo C 2.01's
   TCC, compact model.
2. Turbo C 2.01's TLINK 2.0 (/c /m), with Turbo C 2.01's own startup module (C0C.OBJ) and
   library (CC.LIB): OBJXREF.EXE.
3. tools/compack.py packs the EXE into a .COM the way Borland packed OBJXREF.COM.
4. SHA-256 of build/link/out/OBJXREF.COM (build/tc101/out) against the original,
   toolchains/BC20/BIN/OBJXREF.COM. Exit status 0 when they are identical."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
sys.path.insert(0, os.path.join(R, 'tools'))
import interim_rtl as rtl
import compack
TC = rtl.toolchains(R)
EXHUME = rtl.EXHUME
OLD = sys.argv[1:] == ['tc101']
B = os.path.join(R, 'build', 'tc101' if OLD else 'link')

ORIGINAL = os.path.join(TC, 'TC101' if OLD else 'BC20', 'BIN', 'OBJXREF.COM')
ORIGINAL_SHA = '362161ad0b04b6d70a0584974befd4a3438da6ebeddf8efc1d5afd7d4560ecdf' if OLD else \
               '835a536ac3c01b2f8633fb6e98980f45b55dfa924215023fc2087d494d1152e1'

# OBJXREF's object files in link order: its own file, then the demangler (TLIB's file, compiled with OBJXREF's
# switches) and the reader of Turbo C project files
FILES = ['OBJXREF', 'DEMANGLE', 'PRJ']


def source(name):
    return os.path.join(R, '..', 'tlib', 'src', 'DEMANGLE.C') if name == 'DEMANGLE' else os.path.join(R, 'src', name + '.C')


def opts(key='opts'):
    """the switches, which are the same for the three files, from OBJXREF.C"""
    return re.search(r'/\* %s: (.*?) \*/' % key, open(source('OBJXREF'), encoding='latin1').read()).group(1).split()


def build30(sha):
    """Borland C++ 3.0's OBJXREF.COM: made with Borland C++ 2.0's BCC and TLINK and its library, all as sold, then
    packed like the others"""
    sys.path.insert(0, os.path.join(R, '..', 'tools'))
    import bc30build, padlib
    bc20 = lambda *n: os.path.join(TC, 'BC20', *n)
    original = os.path.join(TC, 'BC30', 'BIN', 'OBJXREF.COM')
    if not os.path.exists(original):
        sys.exit('no toolchains/BC30: run scripts/setup-toolchains.py with --bc30 (docs/SETUP.md)')
    out = os.path.join(R, 'build', 'bc30')
    shutil.rmtree(out, ignore_errors=True)
    put = [(bc20('INCLUDE'), 'INCLUDE'), (bc20('LIB', 'C0C.OBJ'), 'C0C.OBJ'), (bc20('LIB', 'CC.LIB'), 'CC.LIB')]
    put += [(source(f), f + '.C') for f in FILES]
    lines = ['BCC -c -DBC30 %s -IINCLUDE %s.C' % (' '.join(opts('opts30')), f) for f in FILES]
    lines.append('TLINK /c /m C0C %s,OBJXREF,OBJXREF,CC' % ' '.join(FILES))
    _, log = padlib.dosrun(os.path.join(out, 'out'), put, lines, ['OBJXREF.EXE', 'OBJXREF.MAP'],
                           stage=[bc20('BIN', n) for n in ('BCC.EXE', 'TLINK.EXE')])
    exe = padlib.read(os.path.join(out, 'out', 'OBJXREF.EXE'))
    if exe is None:
        print(log)
        sys.exit('OBJXREF of Borland C++ 3.0: the build failed')
    com = compack.pack(exe)
    with open(os.path.join(out, 'out', 'OBJXREF.COM'), 'wb') as f:
        f.write(com)
    return 0 if bc30build.compare('OBJXREF.COM', com, original, sha) else 1


def main():
    tc201 = os.path.join(TC, 'TC201')
    for need in ('BIN/TCC.EXE', 'BIN/TLINK.EXE', 'LIB/C0C.OBJ', 'LIB/CC.LIB'):
        if not os.path.exists(os.path.join(tc201, need)):
            sys.exit(f'no toolchains/TC201/{need}: run scripts/setup-toolchains.py with --tc201 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '600',
           '-f', os.path.join(tc201, 'BIN', 'TCC.EXE'), '-f', os.path.join(tc201, 'BIN', 'TLINK.EXE'),
           '-f', os.path.join(tc201, 'INCLUDE') + '=INCLUDE',
           '-f', os.path.join(tc201, 'LIB', 'C0C.OBJ'), '-f', os.path.join(tc201, 'LIB', 'CC.LIB')]
    for f in FILES:
        cmd += ['-f', source(f), '-c', 'TCC -c ' + ('-DTC101 ' if OLD else '') + ' '.join(opts()) + ' -IINCLUDE ' + f + '.C']
    cmd += ['-c', 'TLINK /c /m C0C ' + ' '.join(FILES) + ',OBJXREF,OBJXREF,CC',
            '-o', 'OBJXREF.EXE', '-o', 'OBJXREF.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(B, 'out', 'RUN.LOG')
    exe = os.path.join(B, 'out', 'OBJXREF.EXE')
    if r.returncode or not os.path.exists(exe):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('bc20/objxref: the build failed')
    out = os.path.join(B, 'out', 'OBJXREF.COM')
    open(out, 'wb').write(compack.pack(open(exe, 'rb').read()))
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if ORIGINAL_SHA and sha(ORIGINAL) != ORIGINAL_SHA:
        print(f'note: {ORIGINAL} is not the expected file (SHA-256 {sha(ORIGINAL)})')
    if open(out, 'rb').read() == open(ORIGINAL, 'rb').read():
        print(f'OBJXREF.COM: byte-identical to the original (SHA-256 {sha(out)})')
        return 0
    print(f'OBJXREF.COM: differs from the original (cmp {out} {ORIGINAL})')
    return 1


if __name__ == '__main__':
    if sys.argv[1:] == ['bc30']:
        sys.exit(build30('5ab01d60357aff7607cd82322f45bbc7419408e804f94772331dd3bbc0677726'))
    sys.exit(main())
