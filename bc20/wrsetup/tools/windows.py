"""What WRSETUP and WREMOTE are both built with: the compiler, the start-up module, the library, the DOS stub
and the steps of the build.

compiler()   Borland C++ 2.0's BCC with three small changes. Borland compiled the two programs with a build of
             it that was not released. CHANGES has the reason of each change.
startup()    Borland C++ 2.0's C0W.ASM with Turbo C++'s copyright line and without __WinAllocFlag.
library      CWINS.LIB of Borland C++ 2.0 with older HEAP and IOCTL modules (../rtl) and with its first
             modules in the original's order, and CS.LIB with VPRINTER and OPEN from Turbo C++ 1.01.
stub()       src/STUB.ASM's code with the header of Microsoft's LINK, which our tools do not write.
build()      compiles, links, adds the resources and compares."""
import hashlib, os, re, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, '..', '..', 'scripts'), os.path.join(R, '..', 'tools'), os.path.dirname(os.path.abspath(__file__))]
import interim_rtl as rtl
import icon

TC = rtl.toolchains(R)
BC = os.path.join(TC, 'BC20')
BCC_SHA = 'dd5744b9'

# The changes to BCC.EXE: (offset in the file, old bytes, new bytes).
CHANGES = [
    # 1. When two variables have the same score for a register, the last one gets it and not the first
    #    (a jump if above instead of one if above or equal). bc20/implib and bc20/impdef need the same byte.
    (0x6BF44, '73', '77'),

    # 2. MARK_REDUNDANT_OPERAND looks for a register that already has the value of a variable. The released
    #    compiler finds it and then asks again whether the instruction's own register has it; the number
    #    that it has found is not used any more, but is still kept. Turbo C++ 1.00 uses it. With it a value
    #    that is still in ax is compared or pushed from there: "cmp ax, 3" and not "cmp word ptr [x], 3".
    (0x771A5, 'ff7608e850ff', '8a46fd909090'),       # push [bp+8]; call -> mov al, [bp-3]; nops

    # 3. EMIT_FRAME_SETUP: in a function that Windows calls, "mov ds, ax" comes after si and di have been
    #    pushed, not directly after "push ds". The code is moved to where the check of the stack was
    #    prepared (-N), so -N does not work in the changed compiler.
    (0x6E4E1, '53', '5a'), (0x6E50C, '28', '2f'), (0x6E514, '20', '27'),
    (0x6E526, 'b89c', 'eb14'), (0x6E535, '803eff', 'e9f100'), (0x6E617, '11', '0f'),
    (0x6E624, '8306b68802', 'eb8390eb8c'),
    (0x6E5A9, '5733c050b01050', '8306b68802eb05'),
    (0x6E5B5, None, 'f706f3860100746cb89c0050b00d50b00050e966ff'),
]


# modules of CWINS.LIB that were older in the originals: their sources are in rtl
OLDER = ['HEAP', 'IOCTL']


def tool(name, where='BIN'):
    return os.path.join(BC, where, name)


def compiler(out):
    d = bytearray(open(tool('BCC.EXE'), 'rb').read())
    if not hashlib.sha256(d).hexdigest().startswith(BCC_SHA):
        sys.exit('toolchains/BC20/BIN/BCC.EXE is not the expected file')
    for at, old, new in CHANGES:
        new = bytes.fromhex(new)
        assert old is None or d[at:at + len(new)] == bytes.fromhex(old)
        d[at:at + len(new)] = new
    path = os.path.join(out, 'BCC.EXE')
    open(path, 'wb').write(d)
    return path


def startup():
    s = open(os.path.join(BC, 'STARTUP', 'C0W.ASM'), 'rb').read()
    for old, new in ((b'Borland C++ - Copyright 1991 Borland Intl.', b'Turbo C++ - Copyright 1990 Borland Intl.'),
                     (b'                public __WinAllocFlag   ;Used by malloc to get additional flags\r\n'
                      b'__WinAllocFlag  dw      0               ;to pass to GlobalAlloc (for DLL use)\r\n', b'')):
        assert s.count(old) == 1
        s = s.replace(old, new)
    return s


def windows_file(name):
    path = tool(name, 'LIB' if name.endswith('.LIB') else 'IDE')
    if not os.path.exists(path):
        sys.exit(f'no {name}: run scripts/setup-toolchains.py with --bc20 again (docs/SETUP.md)')
    return path


def stub(image):
    """The .EXE that Microsoft's LINK made of the stub: a header of 512 bytes, all memory, ss:sp 7:100h, and
    a checksum. TLINK gives the length anew when it puts the stub in front of the program."""
    size = 0x200 + len(image)
    header = struct.pack('<2s13H', b'MZ', size % 512, (size + 511) // 512, 0, 0x20, 0, 0xFFFF, 7, 0x100,
                         0x4065, 0, 0, 0x40, 0) + struct.pack('<H', 1)
    return header.ljust(0x200, b'\0') + image


def opts(path, key='opts'):
    """the switches in a source's opts: comment"""
    return re.search(key + r': (.*?)(?: \*/|\n)', open(path, encoding='latin1').read()).group(1)


def dos_text(source, target):
    text = open(source, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
    open(target, 'wb').write(text)


def dos(out, args, timeout=300):
    r = subprocess.run(['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', str(timeout), *args],
                       capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    return r.returncode, text


def fail(name, text):
    print(re.sub(r'(?m)^\+.*\n', '', text))         # without TLIB's list of modules
    sys.exit(name + ': the build failed')


def library(b, commands):
    """the modules of the two libraries in B/ML, and the commands that make CWINS.LIB and CS.LIB of them"""
    first = ['IOCTL', 'REALCVT', 'HEAP', 'EXIT', 'N_SCOPY']
    win = dict(rtl.lib_modules(windows_file('CWINS.LIB')))
    old = dict(rtl.lib_modules(os.path.join(TC, 'TC101', 'LIB', 'CS.LIB')))
    new = dict(rtl.lib_modules(os.path.join(BC, 'LIB', 'CS.LIB')))
    names = first + [n for n in win if n not in first and not n.startswith('NOTIMP')]     # stubs of missing ones
    for d, modules in (('W', {n: win[n] for n in names if n not in OLDER}),
                       ('C', {n: old[n] if n in ('VPRINTER', 'OPEN') else m for n, m in new.items()})):
        os.makedirs(os.path.join(b, 'ML', d), exist_ok=True)
        for n, m in modules.items():
            open(os.path.join(b, 'ML', d, n + '.OBJ'), 'wb').write(m)
    for d, lib, names in (('W', 'CWINS', names), ('C', 'CS', list(new))):
        open(os.path.join(b, 'ML', d + '.RSP'), 'w', newline='\r\n').write(
            ' &\n'.join('+' + (n if d == 'W' and n in OLDER else f'ML\\{d}\\{n}') for n in names) + '\n')
        commands.append(f'TLIB {lib}.LIB @ML\\{d}.RSP')


def dos30(out, args, stage):
    """dos() for the programs of Borland C++ 3.0, which need DOSBox-X: the same arguments, but STAGE are the programs"""
    import padlib
    pairs = list(zip(args[::2], args[1::2]))
    put = [(v.split('=')[0], v.split('=')[-1] if '=' in v else os.path.basename(v)) for k, v in pairs if k == '-f']
    return padlib.dosrun(out, put, [v for k, v in pairs if k == '-c'], [v for k, v in pairs if k in ('-o', '-O')], stage=stage)


def sort_names(path):
    """The table of names in a .RES file, in the order of the alphabet. RC writes it by the types of the resources. 3.0's WRSETUP
    has it sorted, so another program made its .RES file: probably 3.0's Resource Workshop (inferred)"""
    d = open(path, 'rb').read()
    at = d.index(b'\xFF\x0F\x00\xFF\x01\x00')            # type 15, number 1
    start = at + 12                                       # then two bytes of flags and four of the length
    entries, p = [], start
    while struct.unpack_from('<H', d, p)[0]:
        n = struct.unpack_from('<H', d, p)[0]
        entries.append(d[p:p + n])
        p += n
    entries.sort(key=lambda e: e[7:])                     # the name, after the length, the type, the number and a 0
    open(path, 'wb').write(d[:start] + b''.join(entries) + d[p:])


def build(root, name, sha, modules, headers, rc='', bc30=False):
    """make NAME.EXE from ROOT/src: MODULES, NAME.DEF, NAME.RC and the picture NAME.PIC; and compare it.
    rc has switches for the resource compiler's second step.
    bc30: Borland C++ 3.0's program: from the same files with BC30 defined, but with NAME3.DEF. 3.0's own BCC compiles
    MODULES, with the switches after opts30:, and 3.0's TLINK links them; everything else is as for 2.0's, with the headers.
    The HIWORD() of 2.0's WINDOWS.H has an `& 0xFFFF' that shows in WRSETUP; that of 3.0's does not have it"""
    define = '-DBC30 ' if bc30 else ''
    original = os.path.join(TC, 'BC30' if bc30 else 'BC20', 'IDE', name + '.EXE')
    if not os.path.exists(original):
        sys.exit(f'no {original}: run scripts/setup-toolchains.py with --bc20 --bc30 (docs/SETUP.md)')
    b = os.path.join(root, 'build', 'bc30' if bc30 else 'link')
    text = os.path.join(b, 'text')
    os.makedirs(text, exist_ok=True)
    out = os.path.join(b, 'out')
    exe = os.path.join(out, name + '.EXE')
    if os.path.exists(exe):
        os.remove(exe)

    code, log = dos(os.path.join(b, 'stub'), ['-f', tool('TASM.EXE'), '-f', tool('TLINK.EXE'), '-f',
                    os.path.join(R, 'src', 'STUB.ASM'), '-c', 'TASM /ml STUB', '-c', 'TLINK STUB,STUB.EXE', '-o', 'STUB.EXE'])
    if code:
        fail(name, log)
    image = open(os.path.join(b, 'stub', 'STUB.EXE'), 'rb').read()
    open(os.path.join(text, 'WINSTUB.EXE'), 'wb').write(stub(image[struct.unpack_from('<H', image, 8)[0] * 16:]))
    open(os.path.join(text, 'C0W.ASM'), 'wb').write(startup())
    open(os.path.join(text, name + '.ICO'), 'wb').write(icon.icon(open(os.path.join(root, 'src', name + '.PIC')).read()))
    older = {n: os.path.join(R, 'rtl', n + '.C') for n in OLDER}
    for n, path in older.items():
        dos_text(path, os.path.join(text, n + '.C'))
    dos_text(os.path.join(root, 'src', name + ('3.DEF' if bc30 else '.DEF')), os.path.join(text, name + '.DEF'))
    for f in [name + '.RC', *modules, *(os.path.join('include', h) for h in headers)]:
        dos_text(os.path.join(root, 'src', f), os.path.join(text, os.path.basename(f)))

    args = [] if bc30 else ['-f', compiler(b)]
    args += ['-f', tool('BCC.EXE') + '=BCC20.EXE', '-f', tool('RULES.ASI', 'STARTUP'),
            '-f', tool('IMPORT.LIB', 'LIB'), '-f', tool('INCLUDE', '') + '=INCLUDE', '-f', os.path.join(b, 'ML'),
            '-f', tool('RC.EXE', 'IDE'), '-f', tool('RCPP.EXE', 'IDE'), '-f', windows_file('RCPP.ERR')]
    for f in ('TASM.EXE', 'TLIB.EXE') + (() if bc30 else ('TLINK.EXE',)):
        args += ['-f', tool(f)]
    for f in ['C0W.ASM', 'WINSTUB.EXE', *(n + '.C' for n in OLDER), name + '.ICO', name + '.DEF', name + '.RC', *modules, *headers]:
        args += ['-f', os.path.join(text, f)]
    commands = ['TASM /M /MX /Q /T /D__SMALL__ /D__WINDOWS__ C0W,C0WS',
                *(f'BCC20 -c -ms -IINCLUDE {opts(path)} {n}.C' for n, path in older.items())]
    library(b, commands)
    for m in modules:
        commands.append(f'BCC -c {define}-IINCLUDE {opts(os.path.join(root, "src", m), "opts30" if bc30 else "opts")} {m}')
    open(os.path.join(text, 'LINK.RSP'), 'w', newline='\r\n').write(
        '+\n'.join(['C0WS'] + [m.split('.')[0] for m in modules]) + f'\n{name},{name},CWINS CS IMPORT,{name}\n')
    args += ['-f', os.path.join(text, 'LINK.RSP')]
    # RC in two steps: in one, it puts the table of names behind the other resources
    commands += ['TLINK /Tw /c /m @LINK.RSP', f'RC -r {define}-IINCLUDE {name}.RC']
    second = f'RC {rc}{name}.RES'
    if not bc30:
        commands.append(second)
    for c in commands:
        args += ['-c', c]
    for m in ['C0WS', *OLDER] + [m.split('.')[0] for m in modules]:
        args += ['-O', m + '.OBJ']
    args += ['-o', name + '.EXE', '-o', name + '.MAP']
    if bc30:
        import bc30build
        code, log = dos30(out, args + ['-o', name + '.RES'], [os.path.join(TC, 'BC30', 'BIN', n) for n in bc30build.NEW])
        if os.path.exists(exe):
            res = os.path.join(out, name + '.RES')
            sort_names(res)
            code, more = dos(os.path.join(b, 'rc'), ['-f', exe, '-f', res, '-f', tool('RC.EXE', 'IDE'), '-f', windows_file('RCPP.ERR'),
                                   '-c', second, '-o', name + '.EXE'])
            log += more
            exe = os.path.join(b, 'rc', name + '.EXE')
    else:
        code, log = dos(out, args)
    if code or not os.path.exists(exe) or re.search(r'\*\*Error|^Error[: ](?!messages)|fatal error|errors in Compile', log, re.M):
        fail(name, log)

    digest = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if digest(original) != sha:
        print(f'note: {original} is not the expected file (SHA-256 {digest(original)})')
    if open(exe, 'rb').read() == open(original, 'rb').read():
        print(f'{name}.EXE: byte-identical to the original (SHA-256 {digest(exe)})')
        return 0
    print(f'{name}.EXE: differs from the original (cmp {exe} {original})')
    return 1
