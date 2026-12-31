"""Build TASM.EXE (Turbo Assembler 3.0, Borland C++ 3.0) from src/ with the original tools,
then compare it with Borland's.

    python3 tools/build.py [-j N]

1. TASM 3.0 assembles the files of MODULES (/ml /m5), several at a time (-j, 8 by default).
   TASM 2.51 cannot: the source uses 3.0's TESTFLAG, SETFLAG, MASKFLAG and FLIPFLAG.
2. TLINK 5.0 links them in that order (the header has TLINK 5.0's version bytes).
3. SHA-256 of build/link/out/TASM.EXE against toolchains/BC30/BIN/TASM.EXE. Exit status 0
   when they are identical."""
import argparse, hashlib, os, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
B = os.path.join(R, 'build', 'link')
BIN = os.path.join(TC, 'BC30', 'BIN')
ORIGINAL = os.path.join(BIN, 'TASM.EXE')
LINKER = ['TLINK.EXE', 'DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL']
# in link order; the relocation table gives Borland's nine modules (README.md, "How Borland built it")
MODULES = ['MAIN', 'MEMORY', 'LISTING', 'SYMTAB', 'SYMBOLS', 'MACROS', 'LEXER', 'NAMES', 'DOSCALLS', 'SOURCE',
           'ERRORS', 'OBJECT', 'OMF', 'LOCATION', 'NUMBERS', 'OPERANDS', 'PROLOG', 'ENCODE', 'EXPRESS',
           'OPERTEXT', 'DATADEFS', 'INSTRUCT', 'DIRECTIV', 'TABLES', 'ASSEMBLE', 'DATA']


def dos(out, files, command, outputs, timeout):
    """run one command in headless DOS; the console log"""
    cmd = ['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', str(timeout)]
    for f in files: cmd += ['-f', f]
    cmd += ['-c', command]
    for o in outputs: cmd += ['-o', o]
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    return open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr


def assemble(m):
    """assemble one module; (its name, the log if it failed)"""
    src, out = os.path.join(R, 'src'), os.path.join(B, m)
    files = [ORIGINAL + '=TASM30.EXE'] + [os.path.join(src, f) for f in sorted(os.listdir(src)) if f.upper().endswith('.INC')]
    log = dos(out, files + [os.path.join(src, m + '.ASM')], 'TASM30 /ml /m5 %s.ASM' % m, [m + '.OBJ'], 300)
    return m, None if os.path.exists(os.path.join(out, m + '.OBJ')) and '**' not in log else log


def main(argv=()):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('-j', type=int, default=8)
    jobs = p.parse_args(list(argv)).j
    if not all(os.path.exists(os.path.join(BIN, f)) for f in ['TASM.EXE'] + LINKER):
        sys.exit('needs toolchains/BC30: run scripts/setup-toolchains.py (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    with ThreadPoolExecutor(jobs) as pool:
        failed = [(m, log) for m, log in pool.map(assemble, MODULES) if log is not None]
    for m, log in failed: print('%s.ASM:\n%s' % (m, log))
    if failed: sys.exit('bc30/tasm: the assembly failed')
    rsp = os.path.join(B, 'LINK.RSP')     # the command line would be too long for DOS
    open(rsp, 'w', newline='\r\n').write('+\n'.join(MODULES) + '\nTASM\nTASM\n\n')
    out = os.path.join(B, 'out')
    log = dos(out, [os.path.join(BIN, f) for f in LINKER] + [os.path.join(B, m, m + '.OBJ') for m in MODULES] + [rsp],
              'TLINK @LINK.RSP', ['TASM.EXE', 'TASM.MAP'], 300)
    exe = os.path.join(out, 'TASM.EXE')
    if not os.path.exists(exe) or 'rror' in log:
        print(log)
        sys.exit('bc30/tasm: the link failed')
    built, original = open(exe, 'rb').read(), open(ORIGINAL, 'rb').read()
    if built == original:
        print('TASM.EXE 3.0: byte-identical to the original (SHA-256 %s)' % hashlib.sha256(built).hexdigest())
        return 0
    print('TASM.EXE 3.0: differs from the original (cmp %s %s)' % (exe, ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
