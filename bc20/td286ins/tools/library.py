"""What TD286INS is built with: the compiler, the start-up module and the library.

compiler(out)   writes OUT/TCC.EXE, Turbo C++ 1.00's compiler with one byte changed. Borland compiled
                TD286INS.C with a build of the compiler that was never sold. Every instruction it made is one
                Turbo C++ 1.00 makes too, but for one thing: for the segment of an uninitialised or
                external variable whose address is taken it writes the segment's number (mov ax, seg x /
                push ax), where every released compiler knows that it is in DGROUP and pushes DS. The pass that
                puts DS in place of such segments has one test for the initialised data's segment and
                one for the uninitialised data's; the change makes the second always fail. No switch gives that
                code: -zG gives the segment too, but reads the variables through it as well.
                The library's modules match with the compiler as it was sold.
prepare(out)    writes everything that DOS needs to build the library, and gives the file arguments for
                dosrun.mjs and the commands that make C0L.OBJ and CL.LIB: Turbo C++ 1.00's CL.LIB with the modules
                in REPLACED instead, from rtl/, from ../tdstrip/rtl where TDSTRIP's are the same, or from
                ../rtl/lib/clib where Borland C++ 2.0's source is."""
import hashlib, os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, '..', '..', 'scripts'), os.path.dirname(os.path.abspath(__file__))]
import interim_rtl as rtl
import startup

TC = rtl.toolchains(R)
TCC_SHA = '1d08bb9fbd575782fee50391573e2e0c73747b823c7d8cbe9f7b2f13f751e7d4'
PATCH_AT = 0x39A53          # cmp ax, [bssSegment] / jne next; the change is JNE to JMP
OLD, NEW = b'\x75', b'\xEB'
# the modules and their switches; READ, PUTC and FARHEAP are built with those of their opts: comments
SWITCHES = '-B -Tm2 -O'
REPLACED = {'EXIT': SWITCHES + ' -k-', 'FARHEAP': None, 'FCLOSE': SWITCHES, 'FFLUSH': SWITCHES, 'FOPEN': SWITCHES,
            'FSEEK': SWITCHES, 'PUTC': None, 'READ': None, 'SETUPIO': SWITCHES + ' -k-', 'SETVBUF': SWITCHES,
            'TMPNAM': SWITCHES, 'WRITE': SWITCHES}


def tool(tc, name):
    return os.path.join(TC, tc, 'BIN', name)


def compiler(out):
    d = open(tool('TC100', 'TCC.EXE'), 'rb').read()
    if hashlib.sha256(d).hexdigest() != TCC_SHA or d[PATCH_AT:PATCH_AT + 1] != OLD:
        sys.exit('toolchains/TC100/BIN/TCC.EXE is not the expected file')
    path = os.path.join(out, 'TCC.EXE')
    open(path, 'wb').write(d[:PATCH_AT] + NEW + d[PATCH_AT + 1:])
    return path


def opts(path):
    """the switches in a source's opts: comment"""
    return re.search(r'opts: (.*?)(?: \*/|\n)', open(path, encoding='latin1').read()).group(1)


def prepare(out):
    """OUT must exist. The files go to DOS's current directory, the compiler as sold to TC100."""
    args, commands, names = [], [], []
    add = lambda path, name=None: args.extend(['-f', path + ('=' + name if name else '')])
    os.makedirs(os.path.join(out, 'M'))
    for name, data in rtl.lib_modules(os.path.join(TC, 'TC100', 'LIB', 'CL.LIB')):
        if name not in REPLACED:
            open(os.path.join(out, 'M', name + '.OBJ'), 'wb').write(data)
        names.append(name)
    open(os.path.join(out, 'CL.RSP'), 'w', newline='\r\n').write(
        ' &\n'.join('+' + ('' if n in REPLACED else 'M\\') + n + '.OBJ' for n in names) + '\n')
    open(os.path.join(out, 'C0.ASM'), 'wb').write(startup.source(TC))
    os.makedirs(os.path.join(out, 'TC100'))
    shutil.copy(tool('TC100', 'TCC.EXE'), os.path.join(out, 'TC100'))
    add(os.path.join(out, 'TC100'))
    for t in ('TASM.EXE', 'TLIB.EXE'):
        add(tool('BC20', t))
    add(os.path.join(TC, 'TC100', 'INCLUDE'), 'INCLUDE')
    add(os.path.join(R, '..', 'rtl', 'lib', 'include'), 'LIBINC')
    add(os.path.join(TC, 'TC100', 'STARTUP', 'RULES.ASI'))
    for f in ('M', 'CL.RSP', 'C0.ASM'):
        add(os.path.join(out, f), f)
    commands.append(startup.ASSEMBLE)
    for n, switches in REPLACED.items():
        src = next(p for p in (os.path.join(R, 'rtl', n + '.C'), os.path.join(R, 'rtl', n + '.ASM'),
                               os.path.join(R, '..', 'tdstrip', 'rtl', n + '.C'),
                               os.path.join(R, '..', 'rtl', 'lib', 'clib', n + '.C')) if os.path.exists(p))
        add(src)
        o = switches or opts(src)
        commands.append('TASM %s %s' % (o, n) if src.endswith('.ASM') else
                        'TC100\\TCC -c -ml -zC_TEXT %s -ILIBINC -IINCLUDE %s.C' % (o, n))
    commands.append('TLIB CL.LIB /C @CL.RSP')
    return args, commands
