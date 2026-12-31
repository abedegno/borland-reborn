"""Build TASMX.EXE (the protected-mode Turbo Assembler 3.0, Borland C++ 3.0) from src/ with the
original tools, then compare it with Borland's.

    python3 tools/build.py [-j N]

1. TASM 3.0 assembles the files of MODULES and the DOS stub (/ml /m5), several at a time (-j, 10 by
   default). The stub is ../tlink's, with other options (src/stub/STUBOPT.ASM).
2. The stub is linked with Turbo C++ 1.01's TLINK (its header has that version's bytes).
3. TLINK 5.0 links everything with /Tb, for Borland's DOS extender.
4. SHA-256 of build/link/out/TASMX.EXE against toolchains/BC30/BIN/TASMX.EXE. Exit status 0 when
   they are identical."""
import argparse, hashlib, os, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
B = os.path.join(R, 'build', 'link')
BIN = os.path.join(TC, 'BC30', 'BIN')
ORIGINAL = os.path.join(BIN, 'TASMX.EXE')
LINKER = [os.path.join(BIN, f) for f in ('TLINK.EXE', 'DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')]
OLD_LINKER = os.path.join(TC, 'TC101', 'BIN', 'TLINK.EXE')
COMMON_STUB = os.path.join(R, '..', 'tlink', 'src', 'stub')
STUB = ['STUB', 'STUBOPT']
# in link order; MESSAGE also gives the order of the segments
MODULES = ['MESSAGE', 'MAIN', 'MEMORY', 'LISTING', 'SYMTAB', 'SYMBOLS', 'MACROS', 'LEXER', 'NAMES', 'DOSCALLS', 'SOURCE',
           'ERRORS', 'OBJECT', 'OMF', 'LOCATION', 'NUMBERS', 'OPERANDS', 'PROLOG', 'OPERTEXT', 'ENCODE', 'EXPRESS',
           'DATADEFS', 'INSTRUCT', 'DIRECTIV', 'TABLES', 'ASSEMBLE', 'DATA']


def src(*names): return os.path.join(R, 'src', *names)


def dos(out, files, command, outputs, timeout=200):
    """run one command in headless DOS; the console log"""
    cmd = ['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', str(timeout)]
    for f in files: cmd += ['-f', f]
    cmd += ['-c', command]
    for o in outputs: cmd += ['-o', o]
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    return open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr


def text(path, folder):
    """a copy with DOS line ends"""
    os.makedirs(folder, exist_ok=True)
    data = open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
    copy = os.path.join(folder, os.path.basename(path))
    open(copy, 'wb').write(data)
    return copy


def assemble(m):
    """assemble one module; (its name, the log if it failed)"""
    out = os.path.join(B, m)
    folder = COMMON_STUB if m == 'STUB' else src('stub') if m in STUB else src()
    includes = COMMON_STUB if m in STUB else src()
    copies = os.path.join(B, 'src', m)
    files = [text(os.path.join(folder, m + '.ASM'), copies)]
    files += [text(os.path.join(includes, f), copies) for f in sorted(os.listdir(includes)) if f.upper().endswith('.INC')]
    log = dos(out, [os.path.join(BIN, 'TASM.EXE') + '=TASM30.EXE'] + files, 'TASM30 /ml /m5 /kh20000 %s.ASM' % m, [m + '.OBJ'])
    return m, None if os.path.exists(os.path.join(out, m + '.OBJ')) and '**' not in log else log


def obj(m): return os.path.join(B, m, m + '.OBJ')


def fail(what, log):
    print(log)
    sys.exit('bc30/tasmx: ' + what + ' failed')


def main(argv=()):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('-j', type=int, default=10)
    jobs = p.parse_args(list(argv)).j
    if not all(os.path.exists(f) for f in [ORIGINAL, os.path.join(BIN, 'TASM.EXE'), OLD_LINKER] + LINKER):
        sys.exit('needs toolchains/BC30 and TC101: run scripts/setup-toolchains.py (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(os.path.join(B, 'objects'))
    with ThreadPoolExecutor(jobs) as pool:
        failed = [(m, log) for m, log in pool.map(assemble, STUB + MODULES) if log is not None]
    for m, log in failed: print('%s.ASM:\n%s' % (m, log))
    if failed: sys.exit('bc30/tasmx: the assembly failed')

    stub = os.path.join(B, 'stub', 'STUB.EXE')
    log = dos(os.path.dirname(stub), [OLD_LINKER] + [obj(m) for m in STUB], 'TLINK /c %s,STUB,STUB' % '+'.join(STUB), ['STUB.EXE'])
    if not os.path.exists(stub) or 'rror' in log: fail("the stub's link", log)

    rsp, objects = os.path.join(B, 'LINK.RSP'), os.path.join(B, 'objects')     # the command line would be too long for DOS
    open(rsp, 'w', newline='\r\n').write('/Tb/c/m/s ' + '+\n'.join('O\\' + m for m in MODULES) + '\nTASMX.EXE\nTASMX.MAP\n\nTASMX.DEF\n')
    for m in MODULES: shutil.copy(obj(m), objects)
    exe = os.path.join(B, 'out', 'TASMX.EXE')
    log = dos(os.path.dirname(exe), LINKER + [stub, text(src('TASMX.DEF'), os.path.join(B, 'src')), rsp, objects + '=O'],
              'TLINK @LINK.RSP', ['TASMX.EXE', 'TASMX.MAP'])
    if not os.path.exists(exe) or 'rror' in log or 'Fatal' in log: fail('the link', log)
    built, original = open(exe, 'rb').read(), open(ORIGINAL, 'rb').read()
    if built == original:
        print('TASMX.EXE 3.0: byte-identical to the original (SHA-256 %s)' % hashlib.sha256(built).hexdigest())
        return 0
    print('TASMX.EXE 3.0: differs from the original (cmp %s %s)' % (exe, ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
