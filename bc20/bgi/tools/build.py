"""Build the graphics drivers from src/ with the original tools, then compare them with Borland's.

    python3 tools/build.py [CGA ATT HERC PC3270 EGAVGA IBM8514]
    python3 tools/build.py bc30 [...]    Borland C++ 3.0's, into build/bc30, with BC30 1 instead of 0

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
SHA30 = {
    'CGA': 'd753efe92ac6d7801367b7437431a912d7567e80a8375e63864e93f21af3b409',
    'ATT': '0c86772a0cf5923069a7f06d91db3e0b61bc39aba6445fa6449acc38fa9136d9',
    'HERC': '7afd8c492dbc355a9db10f9cdd8f59e9bcbe7a13664545acb95a0fce05f2ee69',
    'PC3270': DRIVERS['PC3270'][2],
    'EGAVGA': 'ce8426c306e2cb1f2af357be9fdc2d5cb3526aa9b9832b039d90d361d9c4495c',
    'IBM8514': DRIVERS['IBM8514'][2],
}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def original(name, bc30=False):
    if bc30:
        return os.path.join(TC, '..', 'BC30', 'BGI', name + '.BGI')
    for d in (os.path.join(TC, 'BGI'), os.path.join(B, 'orig')):
        f = os.path.join(d, name + '.BGI')
        if os.path.exists(f):
            return f
    sys.exit(f'no {name}.BGI in toolchains/BC20/BGI or build/orig: run scripts/setup-toolchains.py with '
             '--bc20 (docs/SETUP.md)')


def build(name, quiet=False, bc30=False):
    """build one driver; True if it is identical. quiet: a changed build, no comparison"""
    number, modules, expected = DRIVERS[name]
    if bc30:
        expected = SHA30[name]
    out = os.path.join(B, 'bc30', name) if bc30 else os.path.join(B, name)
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
        cmd += ['-c', f'TASM /ml /t /dDRIVER={number} /dBC30={int(bc30)} {m}']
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
    print(f'{name}.BGI: differs from the original (cmp {file} {original(name, bc30)})')
    return False


def main():
    bc30 = sys.argv[1:2] == ['bc30']
    names = [n.upper() for n in sys.argv[1 + bc30:]] or list(DRIVERS)
    for n in names:
        if n not in DRIVERS:
            sys.exit(f'no driver {n}: {" ".join(DRIVERS)}')
        if sha(open(original(n, bc30), 'rb').read()) != (SHA30[n] if bc30 else DRIVERS[n][2]):
            print(f'note: {original(n, bc30)} is not the expected file')
    return 0 if all([build(n, bc30=bc30) for n in names]) else 1


if __name__ == '__main__':
    sys.exit(main())
