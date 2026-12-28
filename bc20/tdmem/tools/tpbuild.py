"""Build a Turbo Pascal program from src/ with the original tools and compare it with Borland's.

Used by tools/build.py of tdmem, tddev, tdmap and tdpack. build() assembles the .ASM files with Borland
C++ 2.0's TASM 2.51, compiles the main program and its units with TPC /M, and compares the .EXE file
with the one in toolchains/BC20/IDE."""
import hashlib, os, re, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
BC20 = os.path.dirname(os.path.dirname(HERE))
TOOLCHAINS = os.path.join(os.path.dirname(BC20), 'toolchains')
sys.path.insert(0, os.path.join(BC20, 'tools'))
import padlib

# SHA-256 of the compiler and its library
COMPILERS = {
    'TP55': ('Turbo Pascal 5.5', {
        'TPC.EXE': '3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909',
        'TURBO.TPL': '98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949'}),
    'TP60': ('Turbo Pascal 6.0 (10-23-1990)', {
        'TPC.EXE': '2feaeb1bb125eccc44470755440098500fae8239fc74291da71b233f9445473d',
        'TURBO.TPL': '65079b04179d219cc7ef02ba6c4c344f43c8ab3e741b61eb1e992f4dc3156b33'}),
}


def digest(path):
    return hashlib.sha256(open(path, 'rb').read()).hexdigest()


def compiler(version):
    """the paths of TPC.EXE and TURBO.TPL: in toolchains/, or in tdmem/build/tc/"""
    title, files = COMPILERS[version]
    for d in (os.path.join(TOOLCHAINS, version), os.path.join(BC20, 'tdmem', 'build', 'tc', version.lower())):
        paths = [os.path.join(d, f) for f in files]
        if all(map(os.path.exists, paths)):
            for p, sha in zip(paths, files.values()):
                if digest(p) != sha:
                    print(f'note: {os.path.basename(p)} is not that of {title}')
            return paths
    sys.exit(f'no toolchains/{version}: copy TPC.EXE and TURBO.TPL of {title} there (see README.md)')


def build(root, name, version, sha, shared=()):
    """NAME.PAS and the other files of ROOT/src, with the files SHARED of other projects"""
    original = os.path.join(TOOLCHAINS, 'BC20', 'IDE', name + '.EXE')
    if not os.path.exists(original):
        sys.exit('no toolchains/BC20: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    b = os.path.join(root, 'build', 'link')
    shutil.rmtree(b, ignore_errors=True)
    os.makedirs(os.path.join(b, 'src'))
    src = os.path.join(root, 'src')
    files, asm = [(p, '') for p in compiler(version)], []
    for p in [os.path.join(src, f) for f in sorted(os.listdir(src))] + [os.path.join(BC20, s) for s in shared]:
        f = os.path.basename(p)
        if not f.endswith(('.PAS', '.ASM')):
            continue
        dos = os.path.join(b, 'src', f)
        open(dos, 'wb').write(re.sub(rb'\r?\n', b'\r\n', open(p, 'rb').read()))
        files.append((dos, ''))
        if f.endswith('.ASM'):
            asm.append(f[:-4])
    if asm:
        files.append((os.path.join(TOOLCHAINS, 'BC20', 'BIN', 'TASM.EXE'), ''))
    out = os.path.join(b, 'out')
    _, text = padlib.dosrun(out, files, ['TASM ' + a for a in asm] + ['TPC /M ' + name], [name + '.EXE'])
    exe, log = os.path.join(out, name + '.EXE'), os.path.join(out, 'RUN.LOG')
    if not os.path.exists(exe):
        print(open(log, encoding='latin1').read() if os.path.exists(log) else text)
        sys.exit(name + ': the build failed')
    if digest(original) != sha:
        print(f'note: {original} is not the expected file (SHA-256 {digest(original)})')
    if open(exe, 'rb').read() == open(original, 'rb').read():
        print(f'{name}.EXE: byte-identical to the original (SHA-256 {digest(exe)})')
        return 0
    print(f'{name}.EXE: differs from the original (cmp {exe} {original})')
    return 1
