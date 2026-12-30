"""Build TDSTRIP.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py          Borland C++ 2.0's
    ../../.venv/bin/python tools/build.py bc30     Borland C++ 3.0's: see build30()

1. The compiler is Turbo C++ 1.00's TCC with six bytes changed, which library.py explains and does.
2. The library is Turbo C++ 1.01's CM.LIB with the thirteen modules that library.py lists
   compiled from source, and the start-up module is startup.py's.
3. Borland C++ 2.0's TASM 2.51 assembles FULLPATH.ASM, the changed TCC compiles TDSTRIP.C, and Turbo
   C++ 1.00's TLINK 3.0 links them.
4. SHA-256 of build/link/out/TDSTRIP.EXE against toolchains/BC20/IDE/TDSTRIP.EXE. Exit status 0 when
   they are identical."""
import hashlib, os, re, shutil, subprocess, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import library as lib


def build(root, name, sha, modules, headers=()):
    """link NAME.EXE from ROOT/src's modules (.C or .ASM, in the order they are linked in) and compare it"""
    original = os.path.join(lib.TC, 'BC20', 'IDE', name + '.EXE')
    if not os.path.exists(original):
        sys.exit('no toolchains/BC20: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    b = os.path.join(root, 'build', 'link')
    shutil.rmtree(b, ignore_errors=True)
    os.makedirs(b)
    args, commands = lib.prepare(b)
    args += ['-f', lib.compiler(b), '-f', lib.tool('TC100', 'TLINK.EXE')]
    for h in headers:
        args += ['-f', os.path.join(root, 'src', 'include', h)]
    for m in modules:
        src = os.path.join(root, 'src', m)
        stem, ext = m.split('.')
        args += ['-f', src, '-O', stem + '.OBJ']
        commands.append('TASM %s %s' % (lib.opts(src), m) if ext == 'ASM' else
                        'TCC -c %s -IINCLUDE %s' % (lib.opts(src), m))
    open(os.path.join(b, 'LINK.RSP'), 'w', newline='\r\n').write(
        '+\n'.join(['C0M'] + [m.split('.')[0] for m in modules]) + f'\n{name},{name},CM\n')
    args += ['-f', os.path.join(b, 'LINK.RSP')]
    commands.append('TLINK /c /m @LINK.RSP')
    for c in commands:
        args += ['-c', c]
    out = os.path.join(b, 'out')
    r = subprocess.run(['node', os.path.join(lib.rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '300', *args,
                        '-O', 'C0M.OBJ', '-O', 'CM.LIB', '-o', name + '.EXE', '-o', name + '.MAP'],
                       capture_output=True, text=True)
    exe, log = os.path.join(out, name + '.EXE'), os.path.join(out, 'RUN.LOG')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    if r.returncode or not os.path.exists(exe) or re.search(r'\*\*Error|^Error[: ](?!messages)', text, re.M):
        print(re.sub(r'(?m)^\+.*\n', '', text))       # without TLIB's list of modules
        sys.exit(name + ': the build failed')
    digest = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if digest(original) != sha:
        print(f'note: {original} is not the expected file (SHA-256 {digest(original)})')
    if open(exe, 'rb').read() == open(original, 'rb').read():
        print(f'{name}.EXE: byte-identical to the original (SHA-256 {digest(exe)})')
        return 0
    print(f'{name}.EXE: differs from the original (cmp {exe} {original})')
    return 1


def build30(root, name, sha, modules, headers=()):
    """link Borland C++ 3.0's NAME.EXE from ROOT/src's modules (.C or .ASM, in the order they are linked in) and compare it: the
    same start-up module, but the C files compiled with 3.0's BCC, 2.0's released CM.LIB, and 3.0's TLINK"""
    sys.path.insert(0, os.path.join(lib.R, '..', 'tools'))
    import bc30build, padlib
    src = lambda *n: os.path.join(root, 'src', *n)
    tc = lambda *n: os.path.join(lib.TC, *n)
    original = tc('BC30', 'IDE', name + '.EXE')
    if not os.path.exists(original):
        sys.exit('no toolchains/BC30: run scripts/setup-toolchains.py with --bc30 (docs/SETUP.md)')
    out = os.path.join(root, 'build', 'bc30')
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    with open(os.path.join(out, 'C0.ASM'), 'wb') as f:
        f.write(lib.startup.source(lib.TC))
    put = [(os.path.join(out, 'C0.ASM'), 'C0.ASM'), (tc('TC101', 'STARTUP', 'RULES.ASI'), 'RULES.ASI'),
           (tc('BC30', 'INCLUDE'), 'INCLUDE'), (tc('BC20', 'LIB', 'CM.LIB'), 'CM.LIB')]
    put += [(src(m), m) for m in modules] + [(src('include', h), h) for h in headers]
    lines = [lib.startup.ASSEMBLE]
    for m in modules:
        lines.append('TASM %s %s' % (lib.opts(src(m)), m) if m.endswith('.ASM') else
                     'BCC -c -DBC30 %s -IINCLUDE %s' % (bc30build.switches(src(m)), m))
    with open(os.path.join(out, 'LINK.RSP'), 'w', newline='\r\n') as f:
        f.write('+\n'.join(['C0M'] + [m.split('.')[0] for m in modules]) + f'\n{name},{name},CM\n')
    put.append((os.path.join(out, 'LINK.RSP'), 'LINK.RSP'))
    lines.append('TLINK /c /m @LINK.RSP')
    stage = [tc('BC20', 'BIN', 'TASM.EXE')] + [tc('BC30', 'BIN', n) for n in bc30build.NEW]
    _, log = padlib.dosrun(os.path.join(out, 'out'), put, lines, [name + '.EXE', name + '.MAP'], stage=stage)
    ours = padlib.read(os.path.join(out, 'out', name + '.EXE'))
    if ours is None:
        print(log)
        sys.exit(name + ' of Borland C++ 3.0: the build failed')
    return 0 if bc30build.compare(name + '.EXE', ours, original, sha) else 1


if __name__ == '__main__':
    if sys.argv[1:] == ['bc30']:
        sys.exit(build30(lib.R, 'TDSTRIP', '80da3c18e588ce77dae045ac94a77866606ccbd941aacd6e425fceb83ce79e88',
                         ['FULLPATH.ASM', 'TDSTRIP.C'], ['DEBUGEXE.H']))
    sys.exit(build(lib.R, 'TDSTRIP', '9708a2c4b1757c9c147dd324e35c6472df9f3aaea9a3472aba06eb907d0f45a0', ['FULLPATH.ASM', 'TDSTRIP.C'], ['DEBUGEXE.H']))
