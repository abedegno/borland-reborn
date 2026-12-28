"""What TDSTRIP and TDRF are both built with: the compiler, the start-up module and the library.

compiler(out)   writes OUT/TCC.EXE, Turbo C++ 1.00's compiler with six bytes changed. Borland compiled the
                two programs with a build of the compiler that was never sold. Every instruction it
                made is one Turbo C++ 1.00 makes too, but for one thing: it stores the high word of a
                long or a far pointer first, as Turbo C 2.01 and Borland C++ 2.0 do, and Turbo C++ 1.00
                and 1.01 store the low word first. The rule that makes the store builds two MOVs one
                after the other; the change swaps their operands. No switch and no way of writing the C
                gives that order. The library's modules need the compiler as it was sold.
prepare(out)    writes everything that DOS needs to build the library, and gives the file arguments for
                dosrun.mjs and the commands that make C0M.OBJ and CM.LIB: Turbo C++ 1.01's CM.LIB with the
                modules in REPLACED instead, from rtl/ or, where Borland C++ 2.0's source is the same, from
                ../rtl/lib/clib."""
import hashlib, os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, '..', '..', 'scripts'), os.path.dirname(os.path.abspath(__file__))]
import interim_rtl as rtl
import startup

TC = rtl.toolchains(R)
TCC_SHA = '1d08bb9fbd575782fee50391573e2e0c73747b823c7d8cbe9f7b2f13f751e7d4'
PATCH_AT = 0x6F1B
OLD = bytes.fromhex('b89b0050b00250ff76faff76f69a2500a8098946ecb89b0050b00250ff76fcff76f89a2500a8098946ee')
NEW = bytes.fromhex('b89b0050b00250ff76fcff76f89a2500a8098946eeb89b0050b00250ff76faff76f69a2500a8098946ec')
REPLACED = ['ACCESS', 'BIOSKEY', 'FINDFIRS', 'FSEEK', 'IOERROR', 'MKTEMP', 'NEARHEAP', 'PUTC', 'READ', 'SETUPIO', 'STRRCHR',
            'VPRINTER', 'WRITE']


def tool(tc, name):
    return os.path.join(TC, tc, 'BIN', name)


def compiler(out):
    d = open(tool('TC100', 'TCC.EXE'), 'rb').read()
    if hashlib.sha256(d).hexdigest() != TCC_SHA or d[PATCH_AT:PATCH_AT + len(OLD)] != OLD:
        sys.exit('toolchains/TC100/BIN/TCC.EXE is not the expected file')
    path = os.path.join(out, 'TCC.EXE')
    open(path, 'wb').write(d[:PATCH_AT] + NEW + d[PATCH_AT + len(OLD):])
    return path


def opts(path):
    """the switches in a source's opts: comment"""
    return re.search(r'opts: (.*?)(?: \*/|\n)', open(path, encoding='latin1').read()).group(1)


def prepare(out):
    """OUT must exist. The files go to DOS's current directory, the compiler as sold to TC100."""
    args, commands, names = [], [], []
    add = lambda path, name=None: args.extend(['-f', path + ('=' + name if name else '')])
    os.makedirs(os.path.join(out, 'M'))
    for name, data in rtl.lib_modules(os.path.join(TC, 'TC101', 'LIB', 'CM.LIB')):
        if name not in REPLACED:
            open(os.path.join(out, 'M', name + '.OBJ'), 'wb').write(data)
        names.append(name)
    open(os.path.join(out, 'CM.RSP'), 'w', newline='\r\n').write(
        ' &\n'.join('+' + ('' if n in REPLACED else 'M\\') + n + '.OBJ' for n in names) + '\n')
    open(os.path.join(out, 'C0.ASM'), 'wb').write(startup.source(TC))
    os.makedirs(os.path.join(out, 'TC100'))
    shutil.copy(tool('TC100', 'TCC.EXE'), os.path.join(out, 'TC100'))
    add(os.path.join(out, 'TC100'))
    for t in ('TASM.EXE', 'TLIB.EXE'):
        add(tool('BC20', t))
    add(os.path.join(TC, 'TC100', 'INCLUDE'), 'INCLUDE')
    add(os.path.join(R, '..', 'rtl', 'lib', 'include'), 'LIBINC')
    add(os.path.join(TC, 'TC101', 'STARTUP', 'RULES.ASI'))
    for f in ('M', 'CM.RSP', 'C0.ASM'):
        add(os.path.join(out, f), f)
    commands.append(startup.ASSEMBLE)
    for n in REPLACED:
        src = next(p for p in (os.path.join(R, 'rtl', n + '.C'), os.path.join(R, 'rtl', n + '.ASM'),
                               os.path.join(R, '..', 'rtl', 'lib', 'clib', n + '.C')) if os.path.exists(p))
        add(src)
        commands.append(('TASM /MX %s %s' if src.endswith('.ASM') else
                         'TC100\\TCC -c -mm -zC_TEXT %s -ILIBINC -IINCLUDE %s.C') % (opts(src), n))
    commands.append('TLIB CM.LIB /C @CM.RSP')
    return args, commands
