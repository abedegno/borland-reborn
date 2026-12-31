"""Build MAKE.EXE, the MAKE for protected mode, from src/ with the original tools, then compare it with Borland's.

    python3 tools/build_protected.py [-j N]

1. MAKE's own files are compiled with Borland C++ 2.0's BCC and -DPROTMODE; SWAP, FAULT and BREAK are assembled.
2. The library: the modules that no release has come from src/rtl and ../../bc20/rtl/lib/clib. The compiler is 3.0's BCC
   from before the release: see earlier_bcc(). The others are the released modules of 3.0's CL.LIB, and one of 2.0's.
   TLIB puts them together in the order of 3.0's CL.LIB.
3. The start-up module is 3.0's C0.ASM, for the large model and the DOS extender: see startup().
4. TLINK 5.0 links with /Tb. The DOS stub in front is the one of TLINK.EXE (../tlink/src/stub).
5. SHA-256 of build/protected/out/MAKE.EXE against toolchains/BC30/BIN/MAKE.EXE. Exit status 0 when they are identical."""
import argparse, hashlib, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
B = os.path.join(R, 'build', 'protected')
CLIB = os.path.join(rtl.ROOT, 'bc20', 'rtl', 'lib', 'clib')
RTLINC = os.path.join(rtl.ROOT, 'bc20', 'rtl', 'lib', 'include')
STUB = os.path.join(rtl.ROOT, 'bc30', 'tlink', 'src', 'stub')
tc = lambda *n: os.path.join(TC, *n)
ORIGINAL = tc('BC30', 'BIN', 'MAKE.EXE')
EXTENDER = [tc('BC30', 'BIN', f) for f in ('DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')]

# MAKE's own files, in link order
OWN = ['BUILD', 'MAKEIN', 'MAIN', 'PATHDUP', 'TABLES', 'PARSE', 'SKIP', 'EXEC', 'MACRO', 'MSGS', 'IFEXPR', 'CONFIG', 'ERRORS', 'VMSG', 'REDIRECT', 'FNAMES', 'SPAWN']
OWN_OPTIONS = '-ml -2 -O -Z -d -a -y -DPROTMODE'
INCLUDED = [os.path.join(rtl.RTL_SRC, 'FNSPLIT.C'), os.path.join(CLIB, 'FNMERGE.C')]        # by FNAMES.C
# modules of the library that are linked as objects before it, as they are special to the DOS extender
FIRST = ['DOSCMD', 'FARHEAP', 'FCORELFT', 'IOCTL', 'SETARGV', 'SPAWN']
# the library's modules in C and in assembler that are not as released
LIB_C = ['DOSCMD', 'FCORELFT', 'IOCTL', 'DOSENV', 'DOSGDRIV', 'EXIT', 'GETDATE', 'IOERROR', 'SETUPIO', 'STPCPY', 'VPRINTER', '_STPCPY', 'FBRK',
         'PUTS', 'BSEARCH', 'CTIME', 'FFLUSH', 'FLUSHALL', 'FSEEK', 'OPEN', 'PUTC', 'READ', 'SETVBUF', 'SPLITPTH', 'TZSET', 'WRITE', 'WRITEA', 'XFFLUSH']
LIB_ASM = ['FARHEAP', 'SETARGV', 'SPAWN', 'EXEC', 'SETENVP']
FROM_20 = ['READA']
MOVED = {'PUTS': 'RANDBLK', 'TOLOWER': 'TZSET'}      # module: the one it stands before in MAKE's version of the library, but not in the release
LATER = ['READU', 'WRITEU']         # read() and write() for programs; the library itself has other names for them since the release


def earlier_bcc(path):
    """3.0's BCC.EXE as it was before the release. The released one counts the jumps to a place in the code twice, once in
    the function that finds the place (FIND_REAL_TARGET in ../../bc20/bcc/src/codegen/JUMPOPT.C) and once more in its callers. So
    a place that nothing jumps to any more still has a count, and with -O alone the dead jumps there stay in the program.
    MAKE's library has none of them. The change takes the first of the two counts away."""
    data, at = bytearray(open(tc('BC30', 'BIN', 'BCC.EXE'), 'rb').read()), 0x70D18
    if data[at:at + 3] != bytes.fromhex('26FF04'):          # inc word ptr es:[si]
        sys.exit('toolchains/BC30/BIN/BCC.EXE is not the expected file')
    data[at:at + 3] = b'\x90' * 3
    open(path, 'wb').write(data)


def startup():
    """Borland's C0.ASM of 3.0 without two things that came later: the lines that set the BIOS's midnight flag again, and the
    variable __brklvl, which the large model does not use"""
    text = open(tc('BC30', 'STARTUP', 'C0.ASM'), encoding='latin1', newline='').read().replace('\r\n', '\n')
    for first, last in (('\t\tor\tal,al\t\t\t; was midnight', '@@NotMidnight:\n'), ('PubSym@         __brklvl,', '__CDECL__\n')):
        if text.count(first) != 1 or last not in text[text.index(first):]:
            sys.exit('toolchains/BC30/STARTUP/C0.ASM is not the expected file')
        at = text.index(first)
        text = text[:at] + text[text.index(last, at) + len(last):]
    return text.replace('\n', '\r\n').encode('latin1')


def crlf(path, name=None):
    """a copy with DOS line ends in the build's folder src"""
    copy = os.path.join(B, 'src', name or os.path.basename(path))
    os.makedirs(os.path.dirname(copy), exist_ok=True)
    data = open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
    open(copy, 'wb').write(data)
    return copy


def dos(out, files, commands, outputs, timeout=300):
    """run commands in headless DOS; the console's log"""
    cmd = ['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', str(timeout), '--retries', '2']
    for f in files: cmd += ['-f', f]
    for c in commands: cmd += ['-c', c]
    for o in outputs: cmd += ['-o', o]
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    log = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    if not all(os.path.exists(os.path.join(out, o)) for o in outputs) or re.search(r'\*\*(Error|Fatal)|^(Error|Fatal):? (?!messages)', log, re.M):
        sys.exit('%s\nbc30/make: %s failed' % (log, ' and '.join(commands[:2])))
    return log


def switches(path, less=()):
    m = re.search(r'/\* opts: (.*?) \*/', open(path, encoding='latin1').read(300))
    return ' '.join(o for o in m.group(1).split() if o not in less) if m else ''


def source(m):
    """a library module's source: MAKE's own version, 3.0's or 2.0's; EARLY30 in them is what is different before the release"""
    for p in (os.path.join(R, 'src', 'rtl', m + '.C'), os.path.join(CLIB, 'bc30', m + '.C'), os.path.join(CLIB, m + '.C')):
        if os.path.exists(p): return p
    sys.exit('no source of ' + m)


def compile_own(names):
    lines, files = [], []
    for m in names:
        files.append(crlf(os.path.join(R, 'src', m + '.C'), os.path.join('own', m + '.C')))
        if m == 'FNAMES': files += [crlf(f, os.path.join('own', os.path.basename(f))) for f in INCLUDED]
        lines.append('BCC -c %s -IINCLUDE %s.C' % (OWN_OPTIONS.replace('-a ', '') if m == 'VMSG' else OWN_OPTIONS, m))
    files += [crlf(os.path.join(R, 'src', 'include', 'MAKE.H')), tc('BC20', 'BIN', 'BCC.EXE'), tc('BC20', 'BIN', 'TASM.EXE'), tc('BC20', 'INCLUDE') + '=INCLUDE']
    return os.path.join(B, 'own_' + names[0]), files, lines, [m + '.OBJ' for m in names]


def compile_library(names):
    lines = []
    files = [os.path.join(B, 'BCC.EXE'), tc('BC20', 'BIN', 'TASM.EXE'), tc('BC30', 'INCLUDE') + '=INCLUDE', os.path.join(B, 'src', 'rtlinc') + '=RTLINC'] + EXTENDER
    for m in names:
        path = source(m)
        files.append(crlf(path, os.path.join('rtl', m + '.C')))
        if m == 'SPLITPTH': files.append(crlf(source('FNSPLIT'), os.path.join('rtl', 'FNSPLIT.C')))
        lines.append('BCC -c -ml -DBC30 -DEARLY30 -zC_TEXT -O %s -IRTLINC -IINCLUDE %s.C' % (switches(path, ('-O', '-Z', '-O1')), m))
    return os.path.join(B, 'rtl_' + names[0]), files, lines, [m + '.OBJ' for m in names]


def assemble():
    """every assembler module, the start-up module and the stub"""
    os.makedirs(os.path.join(B, 'src'), exist_ok=True)
    open(os.path.join(B, 'src', 'C0.ASM'), 'wb').write(startup())
    files = [tc('BC20', 'BIN', 'TASM.EXE'), tc('BC30', 'STARTUP', 'RULES.ASI'), crlf(os.path.join(RTLINC, 'CODERULE.ASI')),
             os.path.join(B, 'src', 'C0.ASM')]
    lines = ['TASM /D__LARGE__ /D__BOSS__ /MX /m2 C0,C0L', 'TASM /ml /DPROTMODE SWAP', 'TASM /mx FAULT', 'TASM /mx BREAK']
    files += [crlf(os.path.join(R, 'src', m + '.ASM')) for m in ('SWAP', 'FAULT', 'BREAK')]
    for m in LIB_ASM:
        files.append(crlf(os.path.join(R, 'src', 'rtl', m + '.ASM')))
        lines.append('TASM /T /D__LARGE__ /MX ' + m)
    return os.path.join(B, 'asm'), files, lines, [m + '.OBJ' for m in ['C0L', 'SWAP', 'FAULT', 'BREAK'] + LIB_ASM]


def stub():
    files = [tc('BC30', 'BIN', 'TASM.EXE') + '=TASM30.EXE', tc('TC101', 'BIN', 'TLINK.EXE')] + EXTENDER
    files += [crlf(os.path.join(STUB, f), os.path.join('stub', f)) for f in sorted(os.listdir(STUB))]
    lines = ['TASM30 /ml /m5 /kh20000 STUB', 'TASM30 /ml /m5 /kh20000 STUBOPT', 'TLINK /c STUB+STUBOPT,STUB,STUB']
    return os.path.join(B, 'stub'), files, lines, ['STUB.EXE']


def own(m):
    """the name of the object of one of MAKE's own files: the library has an EXEC and a SPAWN, too"""
    return 'MAKE' + m[:4] if m in LIB_ASM else m


def objects(folder):
    """the compiled objects, copied to one folder"""
    os.makedirs(folder)
    for d in sorted(os.listdir(B)):
        if d == 'asm' or d.startswith(('own_', 'rtl_')):
            for f in os.listdir(os.path.join(B, d)):
                if not f.endswith('.OBJ'): continue
                name = own(f[:-4]) + '.OBJ' if d.startswith('own_') else f
                shutil.copy(os.path.join(B, d, f), os.path.join(folder, name))


def library(folder):
    """MAKE's version of CL.LIB: its modules as files in FOLDER; their names, in order"""
    released = rtl.lib_modules(tc('BC30', 'LIB', 'CL.LIB'))
    names = [n for n, _ in released]
    for n, data in released + [(n, d) for n, d in rtl.lib_modules(tc('BC20', 'LIB', 'CL.LIB')) if n in FROM_20]:
        if n not in LIB_C + LIB_ASM:
            open(os.path.join(folder, n + '.OBJ'), 'wb').write(data)
    for n, before in MOVED.items():
        names.remove(n)
        names.insert(names.index(before), n)
    return [n for n in names if n not in FIRST + LATER]


def main(argv=()):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('-j', type=int, default=10)
    jobs = p.parse_args(list(argv)).j
    if not all(os.path.exists(f) for f in [ORIGINAL] + EXTENDER):
        sys.exit('needs toolchains/BC30, BC20 and TC101: run scripts/setup-toolchains.py (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    earlier_bcc(os.path.join(B, 'BCC.EXE'))
    for folder in (RTLINC, os.path.join(R, 'src', 'rtl', 'include')):
        for f in os.listdir(folder): crlf(os.path.join(folder, f), os.path.join('rtlinc', f))
    work = [assemble(), stub()] + [compile_own(OWN[i::4]) for i in range(4)] + [compile_library(LIB_C[i::6]) for i in range(6)]
    with ThreadPoolExecutor(jobs) as pool: list(pool.map(lambda w: dos(*w), work))
    O = os.path.join(B, 'objects')
    objects(O)
    names = library(O)
    open(os.path.join(B, 'MAKELIB.RSP'), 'w', newline='\r\n').write(' &\n'.join('+O\\' + n for n in names) + '\n')
    dos(os.path.join(B, 'library'), [tc('BC20', 'BIN', 'TLIB.EXE'), O + '=O', os.path.join(B, 'MAKELIB.RSP')], ['TLIB /P32 /C MAKELIB.LIB @MAKELIB.RSP'], ['MAKELIB.LIB'])
    order = ['C0L'] + [own(m) for m in OWN] + ['SWAP'] + FIRST + ['BREAK', 'FAULT']
    open(os.path.join(B, 'LINK.RSP'), 'w', newline='\r\n').write('/Tb/c/m/s ' + '+\n'.join('O\\' + m for m in order) + '\nmake.exe\nmake.map\nMAKELIB.LIB\nMAKE.DEF\n')
    out = os.path.join(B, 'out')
    dos(out, [tc('BC30', 'BIN', 'TLINK.EXE')] + EXTENDER + [os.path.join(B, 'stub', 'STUB.EXE'), os.path.join(B, 'library', 'MAKELIB.LIB'), os.path.join(B, 'LINK.RSP'), O + '=O',
              crlf(os.path.join(R, 'src', 'MAKE.DEF'))], ['TLINK @LINK.RSP'], ['MAKE.EXE', 'MAKE.MAP'])
    exe = os.path.join(out, 'MAKE.EXE')
    built, original = open(exe, 'rb').read(), open(ORIGINAL, 'rb').read()
    if built == original:
        print('MAKE.EXE 3.6: byte-identical to the original (SHA-256 %s)' % hashlib.sha256(built).hexdigest())
        return 0
    print('MAKE.EXE 3.6: differs from the original (cmp %s %s)' % (exe, ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
