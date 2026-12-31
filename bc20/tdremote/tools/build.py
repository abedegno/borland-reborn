"""Build TDREMOTE.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py          Borland C++ 2.0's
    ../../.venv/bin/python tools/build.py bc30     Borland C++ 3.0's: see build30()

1. The compiler, the start-up module and the library are those of ../tdstrip (its tools/library.py says what
   they are), with two more library modules of this program's age: MEMSET, from rtl/, and PUTS, whose
   source is Borland C++ 2.0's.
2. The changed TCC compiles the C files. It hands the ones with inline assembler to Borland C++ 2.0's TASM,
   with the directive NOSMART.
3. Turbo C++ 1.00's TLINK 3.0 links them.
4. SHA-256 of build/link/out/TDREMOTE.EXE against toolchains/BC20/IDE/TDREMOTE.EXE. Exit status 0 when they
   are identical.

../tfremote and ../tdconvrt import build() from here, ../tfremote also build30()."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TOOLS = os.path.join(R, '..', 'tdstrip', 'tools')
sys.path.insert(0, TOOLS)
import build as tdstrip
import library as lib

EXTRA = [os.path.join(R, 'rtl', 'MEMSET.C'), os.path.join(R, '..', 'rtl', 'lib', 'clib', 'PUTS.C')]
# The start-up module's word at DS:96h is the variable _8087: CHILD.C and CPU.C use it. FIDRQQ is what the
# linker adds to the opcode of an emulated 8087 instruction like CPU.C's FSAVE, to make an interrupt of it.
# No library that defines it was linked, so some module of the program's own must; here it is this one.
NOT_USED = b'                dw      0               ; not used\r\nexitNotice'
_8087 = (b'PubSym@         _8087,          <dw   0>,               __CDECL__\r\n'
         b'                PUBLIC  FIDRQQ\r\nFIDRQQ          equ     5C32h\r\nexitNotice')
ERROR = re.compile(r'\*\*(Error|Fatal)|^(Error|Fatal)[: ](?!messages)|Undefined symbol', re.M)


def with_8087(startup):
    if startup.count(NOT_USED) != 1:
        sys.exit('../tdstrip/tools/startup.py has changed')
    return startup.replace(NOT_USED, _8087)


def dos(out, args, commands, wanted):
    """run COMMANDS in DOS with the files of ARGS; the log's text. Leaves when a file of WANTED is not made"""
    os.makedirs(out, exist_ok=True)
    args = list(args)
    for c in commands:
        args += ['-c', c]
    for w in wanted:
        args += ['-O', w]
    r = subprocess.run(['node', os.path.join(lib.rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '300', *args],
                       capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    if r.returncode or ERROR.search(text) or not all(os.path.exists(os.path.join(out, w)) for w in wanted):
        print(re.sub(r'(?m)^\+.*\n', '', text))       # without TLIB's list of modules
        sys.exit('the build failed')
    return text


def library(b, extra=()):
    """make C0M.OBJ and CM.LIB in B/lib; the modules in EXTRA, and in the caller's list of .C, .ASM and .OBJ
    files, take the places of Turbo C++ 1.01's"""
    os.makedirs(b)
    args, commands = lib.prepare(b)
    startup = open(os.path.join(b, 'C0.ASM'), 'rb').read()
    open(os.path.join(b, 'C0.ASM'), 'wb').write(with_8087(startup))
    rsp = os.path.join(b, 'CM.RSP')
    names = open(rsp, newline='').read()
    make = commands.pop()
    for src in EXTRA + list(extra):
        n, kind = os.path.basename(src).split('.')
        if '+M\\' + n + '.OBJ' not in names:
            sys.exit('no module ' + n + ' in the library')
        names = names.replace('+M\\' + n + '.OBJ', '+' + n + '.OBJ')
        args += ['-f', src]
        if kind != 'OBJ':
            commands.append(('TASM /MX %s %s' if kind == 'ASM' else
                             'TC100\\TCC -c -mm -zC_TEXT %s -ILIBINC -IINCLUDE %s.C') % (lib.opts(src), n))
    open(rsp, 'w', newline='').write(names)
    dos(os.path.join(b, 'lib'), args, commands + [make], ['C0M.OBJ', 'CM.LIB'])
    return os.path.join(b, 'lib')


def build(root, name, sha, modules, headers, options='', extra=()):
    """link NAME.EXE from MODULES, paths of .C and .ASM files in the order of the link, and compare it. The C
    files are compiled with the switches in their first line and then OPTIONS, the assembler ones with those in
    theirs. HEADERS are files, or
    file=directory; EXTRA is library()'s"""
    original = os.path.join(lib.TC, 'BC20', 'IDE', name + '.EXE')
    if not os.path.exists(original):
        sys.exit('no ' + os.path.relpath(original, lib.TC) + ' in toolchains/ (docs/SETUP.md)')
    b = os.path.join(root, 'build', 'link')
    shutil.rmtree(b, ignore_errors=True)
    made = library(b, extra)
    out = os.path.join(b, 'out')
    stems = [os.path.basename(m).split('.')[0] for m in modules]
    args = ['-f', os.path.join(made, 'C0M.OBJ'), '-f', os.path.join(made, 'CM.LIB'), '-f', lib.compiler(b),
            '-f', lib.tool('BC20', 'TASM.EXE'), '-f', lib.tool('TC100', 'TLINK.EXE'), '-f', os.path.join(lib.TC, 'TC100', 'INCLUDE') + '=INCLUDE']
    for f in headers + modules:
        args += ['-f', f]
    commands = []
    for m in modules:
        f = os.path.basename(m)
        commands.append('TASM /jNOSMART %s %s' % (lib.opts(m), f) if f.endswith('.ASM') else
                        'TCC -c -TjNOSMART %s %s -IINCLUDE %s' % (lib.opts(m), options, f))
    open(os.path.join(b, 'LINK.RSP'), 'w', newline='\r\n').write(
        '+\n'.join(['C0M'] + stems) + f'\n{name},{name},CM\n')
    args += ['-f', os.path.join(b, 'LINK.RSP')]
    dos(out, args, commands + ['TLINK /c /m @LINK.RSP'], [s + '.OBJ' for s in stems] + [name + '.EXE', name + '.MAP'])
    digest = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    exe = os.path.join(out, name + '.EXE')
    if digest(original) != sha:
        print(f'note: {original} is not the expected file (SHA-256 {digest(original)})')
    if open(exe, 'rb').read() == open(original, 'rb').read():
        print(f'{name}.EXE: byte-identical to the original (SHA-256 {digest(exe)})')
        return 0
    print(f'{name}.EXE: differs from the original (cmp {exe} {original})')
    return 1


def build30(root, name, sha, own, options='', **more):
    """Borland C++ 3.0's NAME.EXE, of the files OWN in src/ and three of TDRF's. What is done is build30() in
    ../tdstrip/tools/build.py. MORE is for that"""
    tdrf = os.path.join(R, '..', 'tdrf', 'src')
    return tdstrip.build30(root, name, sha, [os.path.join(R, 'src', n) for n in own] +
                           [os.path.join(tdrf, n) for n in ('WRITEOPT.C', 'SERIAL.C', 'NETBIOS.C')],
                           [os.path.join(R, 'src', 'include', 'TDREMOTE.H')] +
                           [os.path.join(tdrf, 'include', n) for n in ('REMOTE.H', 'NETBIOS.H', 'NETERROR.H')],
                           options='-DREMOTE -TjNOSMART ' + options, startup=with_8087, **more)


if __name__ == '__main__':
    if sys.argv[1:] == ['bc30']:
        sys.exit(build30(R, 'TDREMOTE', '7d89facb0c3d0bea69b1cabb1b68846a80d1eef47dfd4b2ca2b49c0297190fb2', ['TDREMOTE.C', 'CHILD.C', 'CPU.C']))
    src = lambda *names: [os.path.join(R, 'src', n) for n in names]
    tdrf = os.path.join(R, '..', 'tdrf', 'src')
    sys.exit(build(R, 'TDREMOTE', '9e2767bb256a15dcddddf9db0cb56614eea6b624a712d85c753333eb4a45e09c',
                   src('TDREMOTE.C', 'CHILD.C', 'CPU.C') + [os.path.join(tdrf, 'WRITEOPT.C'), os.path.join(tdrf, 'SERIAL.C')],
                   src('include/TDREMOTE.H') + [os.path.join(tdrf, 'include', n) for n in ('REMOTE.H', 'NETERROR.H')]))
