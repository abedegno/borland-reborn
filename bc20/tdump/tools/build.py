"""Build TDUMP.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py          Borland C++ 2.0's
    ../../.venv/bin/python tools/build.py bc30     Borland C++ 3.0's: see build30()

1. Turbo C++ 1.00's TCC compiles the twelve modules, each with the switches of its opts: line.
2. Its TLINK 3.0 links them with its start-up module C0L.OBJ and its library CL.LIB, all as sold.
3. SHA-256 of build/link/out/TDUMP.EXE against toolchains/BC20/IDE/TDUMP.EXE. Exit status 0 when they are
   identical."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl

TC = rtl.toolchains(R)
NAME = 'TDUMP'
SHA = 'a475261d4b68acdb452f07ee581d9af81abeec41aaeb94969e36df95096d7624'
# in the order of their code in TDUMP.EXE
MODULES = ['TDUMP', 'OLDEXE', 'TDINFO', 'CODEVIEW', 'PLINK', 'ASCII', 'OBJDUMP', 'HEXDUMP', 'NEWEXE', 'RECNAMES',
           'UNMANGLE', 'YALTA']


def tool(*path):
    p = os.path.join(TC, *path)
    if not os.path.exists(p):
        sys.exit('no toolchains/%s: run scripts/setup-toolchains.py (docs/SETUP.md)' % '/'.join(path))
    return p


def opts(path):
    """the switches in a source's opts: comment"""
    return re.search(r'opts: (.*?)(?: \*/|\n)', open(path, encoding='latin1').read()).group(1)


def build():
    original = tool('BC20', 'IDE', NAME + '.EXE')
    b = os.path.join(R, 'build', 'link')
    shutil.rmtree(b, ignore_errors=True)
    os.makedirs(b)
    args, commands = [], []
    for f in (('BIN', 'TCC.EXE'), ('BIN', 'TLINK.EXE'), ('LIB', 'C0L.OBJ'), ('LIB', 'CL.LIB')):
        args += ['-f', tool('TC100', *f)]
    args += ['-f', tool('TC100', 'INCLUDE') + '=INCLUDE']
    for h in ('TDUMP.H', 'DEBUGTAB.H', 'OBJREC.H'):
        args += ['-f', os.path.join(R, 'src', 'include', h)]
    for m in MODULES:
        src = os.path.join(R, 'src', m + '.C')
        args += ['-f', src]
        commands.append('TCC -c %s -IINCLUDE %s.C' % (opts(src), m))
    open(os.path.join(b, 'LINK.RSP'), 'w', newline='\r\n').write(
        '+\n'.join(['C0L'] + MODULES) + f'\n{NAME},{NAME},CL\n')
    args += ['-f', os.path.join(b, 'LINK.RSP')]
    commands.append('TLINK /c /m @LINK.RSP')
    for c in commands:
        args += ['-c', c]
    out = os.path.join(b, 'out')
    r = subprocess.run(['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '300', *args,
                        '-o', NAME + '.EXE', '-o', NAME + '.MAP'], capture_output=True, text=True)
    exe, log = os.path.join(out, NAME + '.EXE'), os.path.join(out, 'RUN.LOG')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    if r.returncode or not os.path.exists(exe) or re.search(r'^Error[: ](?!messages)', text, re.M):
        print(text)
        sys.exit(NAME + ': the build failed')
    digest = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if digest(original) != SHA:
        print(f'note: {original} is not the expected file (SHA-256 {digest(original)})')
    if open(exe, 'rb').read() == open(original, 'rb').read():
        print(f'{NAME}.EXE: byte-identical to the original (SHA-256 {digest(exe)})')
        return 0
    print(f'{NAME}.EXE: differs from the original (cmp {exe} {original})')
    return 1


# 3.0's: PLINK and YALTA are gone, LINEXE and MAPSYM are new. All but the first are overlays
MODULES30 = ['TDUMP', 'OLDEXE', 'TDINFO', 'CODEVIEW', 'ASCII', 'OBJDUMP', 'HEXDUMP', 'NEWEXE', 'RECNAMES', 'UNMANGLE',
             'LINEXE', 'MAPSYM']
SHA30 = '886ddcdca06b7489f86302d5ac8442514f87bd7edeac258c041eb0dbf28a9458'
# TLINK writes the day of the link behind the program's name in the overlay manager's segment _EXEINFO_. This is Borland's
LINK_DAY = '10/28/1991'


def build30():
    """Borland C++ 3.0's TDUMP.EXE: Borland C++ 2.0's BCC, TLINK, start-up module and libraries, all as sold. BC30 is
    defined, and the switches are those of the opts30: lines"""
    sys.path.insert(0, os.path.join(R, '..', 'tools'))
    import bc30build, padlib
    original = tool('BC30', 'IDE', NAME + '.EXE')
    out = os.path.join(R, 'build', 'bc30')
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    rsp = os.path.join(out, 'LINK.RSP')
    with open(rsp, 'w', newline='\r\n') as f:
        f.write('C0L TDUMP /o +\n' + ' +\n'.join(MODULES30[1:]) + ' /o-\nTDUMP,TDUMP,OVERLAY CL\n')
    src = lambda *n: os.path.join(R, 'src', *n)
    put = [(tool('BC20', 'INCLUDE'), 'INCLUDE'), (rsp, 'LINK.RSP')]
    put += [(tool('BC20', 'LIB', n), n) for n in ('C0L.OBJ', 'CL.LIB', 'OVERLAY.LIB')]
    put += [(src(m + '.C'), m + '.C') for m in MODULES30]
    put += [(src('include', h), h) for h in ('TDUMP.H', 'DEBUGTAB.H', 'OBJREC.H')]
    lines = ['BCC -c -DBC30 %s -IINCLUDE %s.C' % (bc30build.switches(src(m + '.C')), m) for m in MODULES30]
    lines += ['DATE ' + LINK_DAY, 'TLINK /c /m /s @LINK.RSP']
    _, log = padlib.dosrun(os.path.join(out, 'out'), put, lines, [NAME + '.EXE', NAME + '.MAP'],
                           stage=[tool('BC20', 'BIN', n) for n in ('BCC.EXE', 'TLINK.EXE')])
    ours = padlib.read(os.path.join(out, 'out', NAME + '.EXE'))
    if ours is None or re.search(r'^Error[: ](?!messages)', log, re.M):
        print(log)
        sys.exit(NAME + ' of Borland C++ 3.0: the build failed')
    return 0 if bc30build.compare(NAME + '.EXE', ours, original, SHA30) else 1


if __name__ == '__main__':
    sys.exit(build30() if sys.argv[1:] == ['bc30'] else build())
