"""Build the graphics drivers from src/ with the original tools, then compare them with Borland's.

    python3 tools/build.py [CGA ATT HERC PC3270 EGAVGA IBM8514]

For each driver, without a name for all:

1. Borland C++ 2.0's TASM 2.51 assembles its modules, with DRIVER set to its number (src/BGI.INC).
2. Borland C++ 2.0's TLINK 4.0 links them, HEADER first.
3. The .BGI file is the program without the .EXE file's own header: there are no addresses to relocate
   (EXE2BIN's work; the tools of 1991 did not include one).
4. SHA-256 against the original, in toolchains/BC20/BGI or in build/orig. Exit status 0 when all are
   identical."""
import hashlib, os, shutil, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
SRC = os.path.join(R, 'src')
TC = os.path.join(R, '..', '..', 'toolchains', 'BC20')
EXHUME = os.path.join(R, '..', '..', 'exhume')
B = os.path.join(R, 'build')
BANK = ['HEADER', 'BANKDEV', 'BANKLINE', 'PATTERNS', 'BANKTEXT', 'BANKFILL']
# name: the driver's number, its modules, the original's SHA-256
DRIVERS = {
    'CGA': (0, BANK, '39f62d350c5d08402f719716a39fc2b9a5b883d8f5b5d426583c3f4708d50d31'),
    'ATT': (4, BANK, '7c1cc00032c38406c0e5d116d8485d436b2e6ecba8147a7b88fc47941809b6cb'),
    'HERC': (3, BANK, '6c603cfd4a86906b478172232266a814b8bb363002fb12ef6f0445ba1469686e'),
    'PC3270': (5, BANK, '18138fd677dfbd57561abedbbabc2de5959b0958c2b6ea69f9ae01c8f25cd03c'),
    'EGAVGA': (1, ['HEADER', 'EGADEV', 'EGALINE', 'PATTERNS', 'EGATEXT', 'EGAFILL'],
               '7ae39c91fc70ca387209ee3c7b407df4d0a8354ab3e6cbf2db1af0c7fc463c97'),
    'IBM8514': (2, ['HEADER', 'IBM8514', 'PATTERNS', 'IBMARC', 'IBMTEXT', 'SINE'],
                'f724107746702f6c51f676d1ee242a050bc2edc58f9f5f05afd0000328517f04'),
}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def original(name):
    for d in (os.path.join(TC, 'BGI'), os.path.join(B, 'orig')):
        f = os.path.join(d, name + '.BGI')
        if os.path.exists(f):
            return f
    sys.exit(f'no {name}.BGI in toolchains/BC20/BGI or build/orig: run scripts/setup-toolchains.py with '
             '--bc20 (docs/SETUP.md)')


def build(name, quiet=False):
    """build one driver; True if it is identical. quiet: a changed build, no comparison"""
    number, modules, expected = DRIVERS[name]
    out = os.path.join(B, name)
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    rsp = os.path.join(out, 'LINK.RSP')
    with open(rsp, 'w', newline='\r\n') as f:
        f.write('+\n'.join(modules) + f'\n{name}.EXE\n{name}.MAP\n\n')
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '120',
           '-f', os.path.join(TC, 'BIN', 'TASM.EXE'), '-f', os.path.join(TC, 'BIN', 'TLINK.EXE'), '-f', rsp]
    for f in sorted(os.listdir(SRC)):
        if f.endswith('.INC') or f[:-4] in modules:
            cmd += ['-f', os.path.join(SRC, f)]
    for m in modules:
        cmd += ['-c', f'TASM /ml /t /dDRIVER={number} {m}']
    cmd += ['-c', 'TLINK /s @LINK.RSP', '-o', name + '.EXE', '-o', name + '.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log, exe = os.path.join(out, 'RUN.LOG'), os.path.join(out, name + '.EXE')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    if r.returncode or not os.path.exists(exe) or '**' in text or 'Error:' in text:
        print(text)
        sys.exit(f'bc20/bgi: the build of {name} failed')
    data = open(exe, 'rb').read()
    last, pages, relocations, header = struct.unpack_from('<4H', data, 2)
    if relocations:
        sys.exit(f'bc20/bgi: {name} has addresses to relocate')
    data = data[header * 16:pages * 512 - (512 - last if last else 0)]
    file = os.path.join(out, name + '.BGI')
    with open(file, 'wb') as f:
        f.write(data)
    if quiet:
        return False
    if sha(data) == expected:
        print(f'{name}.BGI: byte-identical to the original (SHA-256 {expected})')
        return True
    print(f'{name}.BGI: differs from the original (cmp {file} {original(name)})')
    return False


def main():
    names = [n.upper() for n in sys.argv[1:]] or list(DRIVERS)
    for n in names:
        if n not in DRIVERS:
            sys.exit(f'no driver {n}: {" ".join(DRIVERS)}')
        if sha(open(original(n), 'rb').read()) != DRIVERS[n][2]:
            print(f'note: {original(n)} is not the expected file')
    return 0 if all([build(n) for n in names]) else 1


if __name__ == '__main__':
    sys.exit(main())
