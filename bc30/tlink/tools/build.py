"""Build TLINK.EXE 5.0 (Borland C++ 3.0) from src/ with the original tools, then compare it with
Borland's.

    python3 tools/build.py [-j N]

1. The sources are compiled and assembled, several at a time (-j, 10 by default): the linker's own
   modules with TASM 3.0, the C++ name demangler with BCC 2.0, the string routines with Turbo C 2.01.
   Files that did not change since TLINK 4.0 are taken from ../../bc20/tlink/src.
2. The DOS stub is linked with Turbo C++ 1.01's TLINK (its header has that version's bytes).
3. TLINK 5.0 links everything with /Tb, for Borland's DOS extender.
4. SHA-256 of build/link/out/TLINK.EXE against toolchains/BC30/BIN/TLINK.EXE. Exit status 0 when
   they are identical."""
import argparse, hashlib, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
SRC = os.path.join(R, 'src')
OLD = os.path.join(R, '..', '..', 'bc20', 'tlink', 'src')
B = os.path.join(R, 'build', 'link')
ORIGINAL = os.path.join(TC, 'BC30', 'BIN', 'TLINK.EXE')
TASM = os.path.join(TC, 'BC30', 'BIN', 'TASM.EXE')
TASM25 = os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')        # for the C files' inline assembler
EXTENDER = [os.path.join(TC, 'BC30', 'BIN', f) for f in ('DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')]

CORE = ['TLSTART', 'CMDLINE', 'PASS1', 'PASS2', 'EXTDICT', 'DEBUGINF', 'POOLS', 'LINK', 'SUPPORT', 'TEXTOUT', 'NEWEXE',
        'DEFFILE', 'REPORT', 'LASTERR', 'BUILTIN', 'MSGTEXT', 'TABLES']
# the DOS stub; it is linked by itself
STUB = ['STUB', 'STUBOPT']
# in link order: ORDER fixes the order of the segments. F_LXMUL is from the library of Borland C++ 2.0.
MODULES = ['ORDER'] + CORE + ['ABORT5', 'F_LXMUL', 'BREAK', 'SETJMP', 'UNMANGLE', 'CTYPE', 'RSCMP', 'RSLEN', 'RSNCMP',
                              'CHARCASE', 'RMSET', 'RSCPY', 'RMMOVE', 'RSCAT', 'YOMCLNT']
ASM = {m: (os.path.join(SRC, 'core'), '/ml /m5') for m in CORE}
ASM.update({m: (os.path.join(SRC, 'stub'), '/ml /m5') for m in STUB})
ASM.update({'ORDER': (SRC, '/ml'), 'ABORT5': (os.path.join(SRC, 'asm'), '/ml'), 'BREAK': (os.path.join(SRC, 'asm'), '/ml /m2'),
            'SETJMP': (os.path.join(SRC, 'asm'), '/ml /m2'), 'CTYPE': (os.path.join(OLD, 'data'), '/ml /m2'),
            'YOMCLNT': (os.path.join(SRC, 'asm'), '/ml')})   # one pass: its forward jumps keep their spare byte
TC201 = '-mm -G -O -Z -p'
C = {'UNMANGLE': (SRC, 'BC20', '-mc -p -zCDEMANGLER_TEXT'), 'CHARCASE': (OLD, 'TC201', '-ml -p -O'),
     'RSNCMP': (os.path.join(SRC, 'rtl'), 'TC201', TC201)}
C.update({m: (os.path.join(OLD, 'rtl'), 'TC201', TC201) for m in ('RSCMP', 'RSLEN', 'RMSET', 'RSCPY', 'RMMOVE', 'RSCAT')})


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


def compile_one(m):
    """compile or assemble one module; (its name, the log if it failed)"""
    out, src = os.path.join(B, m), os.path.join(B, 'src', m)
    if m == 'F_LXMUL':
        log = dos(out, [os.path.join(TC, 'BC20', 'BIN', 'TLIB.EXE'), os.path.join(TC, 'BC20', 'LIB', 'CL.LIB')], 'TLIB CL.LIB *F_LXMUL', [m + '.OBJ'])
    elif m in C:
        folder, compiler, options = C[m]
        cc = 'BCC' if compiler == 'BC20' else 'TCC'
        files = [os.path.join(TC, compiler, 'BIN', cc + '.EXE'), TASM25, os.path.join(TC, compiler, 'INCLUDE') + '=INCLUDE',
                 text(os.path.join(folder, m + '.C'), src)]
        log = dos(out, files, '%s -c %s -IINCLUDE %s.C' % (cc, options, m), [m + '.OBJ'])
    else:
        folder, options = ASM[m]
        files = [TASM + '=TASM30.EXE', text(os.path.join(folder, m + '.ASM'), src)]
        files += [text(os.path.join(folder, f), src) for f in sorted(os.listdir(folder)) if f.upper().endswith('.INC')]
        log = dos(out, files, 'TASM30 %s /kh20000 %s.ASM' % (options, m), [m + '.OBJ'])
    ok = os.path.exists(os.path.join(out, m + '.OBJ')) and '**Error' not in log and '**Fatal' not in log and not re.search(r'^Error \S+ \d+:', log, re.M)
    return m, None if ok else log


def obj(m): return os.path.join(B, m, m + '.OBJ')


def fail(what, log):
    print(log)
    sys.exit('bc30/tlink: ' + what + ' failed')


def main(argv=()):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('-j', type=int, default=10)
    jobs = p.parse_args(list(argv)).j
    if not all(os.path.exists(f) for f in [ORIGINAL, TASM, TASM25] + EXTENDER + [os.path.join(TC, d, 'BIN') for d in ('TC101', 'TC201')]):
        sys.exit('needs toolchains/BC30, BC20, TC201 and TC101: run scripts/setup-toolchains.py (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    with ThreadPoolExecutor(jobs) as pool:
        failed = [(m, log) for m, log in pool.map(compile_one, STUB + MODULES) if log is not None]
    for m, log in failed: print('%s:\n%s' % (m, log))
    if failed: sys.exit('bc30/tlink: the compilation failed')

    out = os.path.join(B, 'stub')
    log = dos(out, [os.path.join(TC, 'TC101', 'BIN', 'TLINK.EXE')] + [obj(m) for m in STUB], 'TLINK /c %s,STUB,STUB' % '+'.join(STUB), ['STUB.EXE', 'STUB.MAP'])
    if not os.path.exists(os.path.join(out, 'STUB.EXE')) or 'rror' in log: fail("the stub's link", log)

    rsp, objects = os.path.join(B, 'LINK.RSP'), os.path.join(B, 'objects')     # the command line would be too long for DOS
    open(rsp, 'w', newline='\r\n').write('/Tb/c/m/s ' + '+\n'.join('O\\' + m for m in MODULES) + '\ntlinkd.exe\ntlinkd.map\n\nTLINK.DEF\n')
    os.makedirs(objects)
    for m in MODULES: shutil.copy(obj(m), objects)
    out = os.path.join(B, 'out')
    log = dos(out, [ORIGINAL + '=TLINK50.EXE'] + EXTENDER + [os.path.join(B, 'stub', 'STUB.EXE'), text(os.path.join(SRC, 'TLINK.DEF'), os.path.join(B, 'src')), rsp, objects + '=O'],
              'TLINK50 @LINK.RSP', ['TLINKD.EXE', 'TLINKD.MAP'])
    exe = os.path.join(out, 'TLINK.EXE')
    if not os.path.exists(os.path.join(out, 'TLINKD.EXE')) or 'rror' in log or 'Fatal' in log: fail('the link', log)
    os.replace(os.path.join(out, 'TLINKD.EXE'), exe)
    built, original = open(exe, 'rb').read(), open(ORIGINAL, 'rb').read()
    if built == original:
        print('TLINK.EXE 5.0: byte-identical to the original (SHA-256 %s)' % hashlib.sha256(built).hexdigest())
        return 0
    print('TLINK.EXE 5.0: differs from the original (cmp %s %s)' % (exe, ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
