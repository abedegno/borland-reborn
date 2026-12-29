"""What TDSTRIP and TDRF are both built with: the compiler, the start-up module and the library.

compiler(out)   writes OUT/TCC.EXE, Turbo C++ 1.00's compiler with three rules changed. Borland compiled the
                two programs, and Turbo Debugger itself, with a build of the compiler that was never sold.
                Every instruction it made is one Turbo C++ 1.00 makes too, but for three things. It stores the high word of a
                long or a far pointer first, as Turbo C 2.01 and Borland C++ 2.0 do, and Turbo C++ 1.00
                and 1.01 store the low word first. The rule that makes the store builds two MOVs one
                after the other; the change swaps their operands. No switch and no way of writing the C
                gives that order. That is six bytes.
                The second rule is for joining equal ends of two branches (-O). In 1.00 and 1.01 two variables
                are the same only when it is one variable; here, as in Borland C++ 2.0 (OPERAND_TREES_EQUAL
                in ../bcc/src/codegen/CROSSJMP.C), also when both are in the same register. TAILS.ASM has the
                routine. Only quickSortNumbers() in ../td/src/symbols/SYMLOAD.C shows it so far, at two places, and
                nothing in the other sources is against it.
                The third chooses the variables that get SI and DI. Turbo C++ 1.00 counts the uses of each variable, and
                takes 1 off for a local one and 2 for a parameter, which has to be loaded first. Here nothing comes
                off for a parameter, as in Borland C++ 2.0 (REGISTER_VARIABLE_SCORE in ../bcc/src/codegen/REGVARS.C), so
                a parameter that is used once gets a register, too. That is one byte. Without it the sources of TD.EXE, TPROF.EXE,
                TDINST.EXE and TFINST.EXE need the keyword `register` in 3,972 places, with it in 79.
                (2.0 still takes 2 off when the parameter's preferred register is AX. No source shows whether that was so here.)
                The library's modules need the compiler as it was sold.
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
# TAILS.ASM, assembled: the comparison, and the call of it for the last instructions of two blocks
TAILS = {0x6BF30: bytes.fromhex(
    '558bec56578b76088b7e060bf674730bff7473d1e6d1e6d1e7d1e78e064c80268b04268b0d8adc0addf6c30174043bc17554268a4c02263a4d02'
    '754af6c301743cb400ba1400f7ea8bd88b9f723b8e066480f6c3017405e85700eb1f268b04263b059cf6c308740d9d751b268b4402263b4502eb'
    '06f6c32074169d7509b80100eb060bff74f733c05f5e8be55dca04009d26ff3426ff350ee865ff0bc074e78e06648026ff740226ff75020ee851'
    'ffebd78e066480268b1c268b4c02268b05263b4d029c938e064280268b570e268a4f07932622770ff6c60274069d263a4f07c39d75023bd8c3'), 0x6C1EB: bytes.fromhex(
    '56578b76fe8b7efce8ebfd5f5eeb14')}
PARAMETER_AT = 0x3AA38       # mov ax, 2: what a parameter costs
REPLACED = ['ACCESS', 'BIOSKEY', 'FINDFIRS', 'FSEEK', 'IOERROR', 'MKTEMP', 'NEARHEAP', 'PUTC', 'READ', 'SETUPIO', 'STRRCHR',
            'VPRINTER', 'WRITE']


def tool(tc, name):
    return os.path.join(TC, tc, 'BIN', name)


def compiler(out):
    d = open(tool('TC100', 'TCC.EXE'), 'rb').read()
    if hashlib.sha256(d).hexdigest() != TCC_SHA or d[PATCH_AT:PATCH_AT + len(OLD)] != OLD:
        sys.exit('toolchains/TC100/BIN/TCC.EXE is not the expected file')
    assert d[PARAMETER_AT - 1:PARAMETER_AT + 2] == b'\xB8\x02\x00'
    path = os.path.join(out, 'TCC.EXE')
    d = bytearray(d)
    for at, new in {PATCH_AT: NEW, PARAMETER_AT: b'\x00', **TAILS}.items():
        d[at:at + len(new)] = new
    open(path, 'wb').write(d)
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
