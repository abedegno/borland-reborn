"""Build TASMX.EXE (Borland C++ 2.0's protected-mode Turbo Assembler) from src/ with the
original tools and our NE writer, then compare it with Borland's.

    python3 tools/build.py

1. TASM 2.51 assembles src/STUB.ASM and TLINK 4.0 links it: the DOS stub (it starts
   DPMILOAD.EXE, or TASM.EXE when there is no DPMI host).
2. TASM 2.51 assembles the modules of src/ and TLINK 4.0 links
   them as a DOS program: the five segments of the protected-mode assembler, one after another
   (the modules have pieces of them; DATA is the data segment). TASM's "Remaining memory" for each module and the
   room left in SEG1 (at most FFFFh bytes: see README.md) are printed.
3. tools/necfg.py reads the segments, entry point and stack from TLINK's map and the program, and
   ../tools/mz2ne.py writes the New Executable from the program and the stub. TLINK 4.0 can write
   NE files itself (/Twe), but not this layout: TASMX.EXE's header is what Microsoft's LINK 5.10
   writes (the NE header at a 512-byte boundary, the stub's size field ending at the NE tables, a
   checksum). The NE writer is our own; it is the one step of the build that is not Borland's or
   Microsoft's.
4. SHA-256 against toolchains/BC20/BIN/TASMX.EXE. Exit status 0 when identical. When the source
   has been changed the build is still made (build/link/TASMX.EXE) and only the comparison fails."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
B = os.path.join(R, 'build', 'link')
BIN = os.path.join(TC, 'BC20', 'BIN')
TASM_SRC = os.path.join(R, '..', 'tasm', 'src')
ORIGINAL = os.path.join(BIN, 'TASMX.EXE')
MODULES = ['MAIN', 'MEMORY', 'LISTING', 'SYMTAB', 'SYMBOLS', 'MACROS', 'LEXER', 'DOSCALLS', 'SOURCE',
           'ERRORS', 'OBJECT', 'OMF', 'LOCATION', 'NUMBERS', 'OPERANDS', 'PROLOG', 'ENCODE', 'EXPRESS',
           'DATADEFS', 'INSTRUCT', 'DIRECTIV', 'ASSEMBLE', 'DATA']   # in link order


def link(name, modules):
    out = os.path.join(B, name)
    cmd = ['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '600',
           '-f', os.path.join(BIN, 'TASM.EXE'), '-f', os.path.join(BIN, 'TLINK.EXE')]
    # include files the modules share: RECORDS.INC here, and TASM's CONST.INC and ERRNUM.INC
    for f in sorted(os.listdir(os.path.join(R, 'src'))):
        if f.upper().endswith('.INC'): cmd += ['-f', os.path.join(R, 'src', f)]
    for f in ('CONST.INC', 'ERRNUM.INC'):
        cmd += ['-f', os.path.join(TASM_SRC, f)]
    for m in modules:
        cmd += ['-f', os.path.join(R, 'src', m + '.ASM'), '-c', 'TASM /ml %s.ASM' % m]
    rsp = os.path.join(B, 'LINK.RSP')     # the command line would be too long for DOS
    open(rsp, 'w', newline='\r\n').write('+\n'.join(modules) + '\n%s\n%s\n\n' % (name, name))
    cmd += ['-f', rsp, '-c', 'TLINK @LINK.RSP', '-o', name + '.EXE', '-o', name + '.MAP']
    r = subprocess.run(cmd, capture_output=True, text=True)
    exe = os.path.join(out, name + '.EXE')
    if not os.path.exists(exe):
        log = os.path.join(out, 'RUN.LOG')
        print(open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)
        sys.exit('bc20/tasmx: building %s failed' % name)
    return out, exe


def headroom(out, modules):
    """TASM's remaining memory for each module, and the bytes SEG1 can still grow by."""
    log = open(os.path.join(out, 'RUN.LOG'), encoding='latin1').read()
    mem = re.findall(r'Assembling file:\s+(\S+)\s.*?Remaining memory:\s+(\S+(?: bytes)?)', log, re.S)
    seg1 = re.search(r'^\s*[0-9A-F]{5}H\s+[0-9A-F]{5}H\s+([0-9A-F]{5})H\s+SEG1\s', open(os.path.join(out, 'TASMX.MAP'), encoding='latin1').read(), re.M)
    room = 0xFFFF - int(seg1[1], 16)
    print('DOS TASM memory left: %s; SEG1 room: %d bytes' % (', '.join('%s %s' % (f.split('.')[0], m) for f, m in mem), room))


def main():
    if not os.path.exists(ORIGINAL):
        sys.exit('no toolchains/BC20: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    stub = link('STUB', ['STUB'])[1]
    d, prog = link('TASMX', MODULES)
    headroom(d, MODULES)
    cfg = os.path.join(d, 'necfg.py')
    subprocess.run([sys.executable, os.path.join(R, 'tools', 'necfg.py'), os.path.join(d, 'TASMX.MAP'), prog, cfg], check=True)
    out = os.path.join(B, 'TASMX.EXE')
    subprocess.run([sys.executable, os.path.join(R, '..', 'tools', 'mz2ne.py'), cfg, prog, stub, out], check=True)
    if open(out, 'rb').read() == open(ORIGINAL, 'rb').read():
        print('TASMX.EXE: byte-identical to the original (SHA-256 %s)' % hashlib.sha256(open(out, 'rb').read()).hexdigest())
        return 0
    print('TASMX.EXE: differs from the original (cmp %s %s)' % (out, ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main())
