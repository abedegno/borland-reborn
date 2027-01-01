"""Build CPP.EXE of Borland C++ 3.0 from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py [-j N]

1. Every source is compiled or assembled by itself, several at a time (-j, 10 by default). A source says with what:
   /* cc: BC20 */, /* cc: TC201 */, /* opts: ... */, or ; opts: ... in assembler; tools/match.py explains the lines.
   Files that did not change since 2.0 are taken from ../../bc20, and YOMCLNT from the TLINK of 3.0.
2. The DOS stub is the one of TLINK.EXE (../tlink/src/stub), linked with Turbo C++ 1.01's TLINK.
3. TLINK 5.0 links everything; src/CPP.DEF says that it is a program for Borland's DOS extender. It needs no /Tb then.
4. SHA-256 of build/link/out/CPP.EXE against toolchains/BC30/BIN/CPP.EXE. Exit status 0 when they are identical."""
import argparse, glob, hashlib, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ROOT = os.path.abspath(os.path.join(R, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
B = os.path.join(R, 'build', 'link')
tc = lambda *n: os.path.join(TC, *n)
ORIGINAL = tc('BC30', 'BIN', 'CPP.EXE')
EXTENDER = [tc('BC30', 'BIN', f) for f in ('DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')]
OPTIONS = '-ml -2 -Y -O2 -p'
OLDER = {'BC20': ('BCC', '-ml -2 -Y -p'), 'TC201': ('TCC', ''), 'TC15': ('TCC', '')}         # /* cc: ... */: the compiler, its usual switches

RTL20 = os.path.join(ROOT, 'bc20', 'cpp', 'src', 'rtl')
FLOAT20 = os.path.join(ROOT, 'bc20', 'cpp', 'src', 'float')
TD20 = os.path.join(ROOT, 'bc20', 'td', 'src')
TLINK30 = os.path.join(ROOT, 'bc30', 'tlink', 'src')

# in link order: the folder in src/, or another one; the modules
MODULES = [
    ('driver', 'ORDER C0'), (RTL20, 'RDIV RLSHL RSHAR RLMUL'), ('rtl', 'RPSBP'), (RTL20, 'RLSHR RCOPY'),
    ('driver', 'CPPMAIN'), ('heap', 'HEAPLIST MEMORY'), ('driver', 'FILETIME'),
    ('driver', 'CTRLC CRITERR FAULT'),
    ('driver', 'DRIVER'), ('lexer', 'TOKENS LEXER SCANNER'), ('parser', 'DECLSPEC LMULCHK'), ('expr', 'EXPRPARS ASSIGN'),
    ('types', 'TYPEREC TYPECOMP TYPESIZE CPPTYPE FINDTYPE'), ('expr', 'EXPRPOOL'), ('diag', 'DIAG'), ('driver', 'PREPFILE'), 
    ('parser', 'PARSVARS'), ('expr', 'SIMPLIFY'), ('driver', 'CONFIG EMPTY OUTPUT SRCNAMES'), ('lexer', 'PEEK'),
    ('driver', 'OPTIONS GLOBALS COMPEND'), ('parser', 'CDECLR'), ('diag', 'TEXTS MESSAGES'), ('driver', 'NOBACK'), ('types', 'PROMOTE'),
    ('driver', 'SEGNAMES'), ('types', 'KINDS'),
    # the library: memory, real numbers, files, strings
    ('heap', 'LOCKSEG'), (os.path.join(TLINK30, 'asm'), 'YOMCLNT'), ('float', 'LDUNPACK'), (FLOAT20, 'LDISNAN'), ('float', 'LDARITH RSTRTOD'),
    (FLOAT20, 'LDCMP LDRNDFLT LD2FLOAT'), ('float', 'LDRNDDBL'), (FLOAT20, 'LD2DBL'), (os.path.join(TD20, 'float'), 'FLTTOLD'),
    (FLOAT20, 'I642LD LD2I64'), ('float', 'LD2LONG LD2ULONG'), (FLOAT20, 'LONG2LD ULONG2LD'), ('float', 'RPOW10'),
    (RTL20, 'RATOL RADDSL RDOSAH RDOSPTR RFNSPLIT RCLOSE RCREAT RFFIND RDATE RVECT C45JUMP RLSEEK ROPEN RREAD RSTRCHR RSCMP RSTRICMP'),
    (RTL20, 'RSLEN TOLOWER RTOUPPER RUNLINK RWRITE'), ('rtl', 'CTYPE'), (RTL20, 'DVPRINTF ULDIV10 RAHELP RLTOA RMSET0 RMSET RSCPY RMMOVE RSCAT'), ('rtl', 'CODEEND')]
MODULES = [(f, m) for f, ms in MODULES for m in ms.split()]
STUB = ['STUB', 'STUBOPT']
# files of other programs that do not say their switches
OTHER = {'FLTTOLD': '/* cc: TC201 */ /* opts: -mm -d */', 'YOMCLNT': '; opts: /ml', 'LDISNAN': '/* cc: BC20 */ /* opts: -Y- -zCCODE9 */',
         'RSTRICMP': '/* cc: BC20 */ /* opts: -Y- -1- -mm -G -O -Z */', 'STUB': '; opts: /ml /m5', 'STUBOPT': '; opts: /ml /m5'}


def dos(out, files, commands, outputs, timeout=200):
    """run commands in headless DOS; the console's log"""
    cmd = ['node', os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', str(timeout), '--retries', '1']
    for f in files: cmd += ['-f', f]
    for c in commands: cmd += ['-c', c]
    for o in outputs: cmd += ['-o', o]
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    return open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr


def crlf(path, folder, name=None):
    """a copy with DOS line ends"""
    os.makedirs(folder, exist_ok=True)
    copy = os.path.join(folder, name or os.path.basename(path))
    open(copy, 'wb').write(open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n'))
    return copy


def compile_one(module):
    """compile or assemble one module; (its name, the log if it failed)"""
    folder, m = os.path.join(R, 'src', module[0]), module[1]       # R can be a copy (tools/padtest.py)
    out, src = os.path.join(B, m), os.path.join(B, 'src', m)
    path = next((p for p in (os.path.join(folder, m + e) for e in ('.C', '.ASM')) if os.path.exists(p)), None)
    if not path: return m, 'there is no source'
    text = open(path, encoding='latin1').read()
    head = OTHER.get(m, text)
    cc = re.search(r'/\* cc: (\w+) \*/', head)
    opts = re.search(r'opts: (.*?) *(?:\*/|$)', head, re.M)
    opts = opts[1] if opts else ''
    files = [crlf(path, src)]
    if path.endswith('.ASM'):
        files += [crlf(f, src) for f in sorted(glob.glob(os.path.join(folder, '*.INC')))] + [tc('BC30', 'BIN', 'TASM.EXE') + '=TASM30.EXE'] + EXTENDER
        command = 'TASM30 %s /kh20000 %s.ASM' % (opts or '/ml', m)
    else:
        older = cc[1] if cc else 'TC201' if folder in (RTL20, FLOAT20) else None
        name, usual = OLDER[older] if older else ('BCC', OPTIONS)
        include = os.path.join(TD20, 'include') if folder.startswith(TD20) else os.path.join(R, 'src', 'include')
        files += [crlf(f, src) for f in sorted(glob.glob(os.path.join(include, '*.H')))]
        files += [tc(older or 'BC30', 'BIN', name + '.EXE'), tc('BC20' if older else 'BC30', 'BIN', 'TASM.EXE')] + ([] if older else EXTENDER)
        if older: files.append(tc(older, 'INCLUDE') + '=INCLUDE')
        command = '%s -c %s %s %s%s.C' % (name, usual, opts, '-IINCLUDE ' if older else '', m)
    log = dos(out, files, [command], [m + '.OBJ'])
    ok = os.path.exists(os.path.join(out, m + '.OBJ')) and not re.search(r'\*\*(Error|Fatal)|^(Error|Fatal) \S+ \d+:', log, re.M)
    return m, None if ok else log


def obj(m): return os.path.join(B, m, m + '.OBJ')


def main(argv=()):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('-j', type=int, default=10)
    p.add_argument('--link', action='store_true', help='only link again, with the objects of the last run')
    a = p.parse_args(list(argv))
    if not all(os.path.exists(f) for f in [ORIGINAL] + EXTENDER + [tc(d, 'BIN') for d in ('BC20', 'TC101', 'TC201')]):
        sys.exit('needs toolchains/BC30, BC20, TC201 and TC101: run scripts/setup-toolchains.py (docs/SETUP.md)')
    if not a.link:
        shutil.rmtree(B, ignore_errors=True)
        os.makedirs(B)
        with ThreadPoolExecutor(a.j) as pool:
            failed = [x for x in pool.map(compile_one, [(os.path.join(TLINK30, 'stub'), m) for m in STUB] + MODULES) if x[1] is not None]
        for m, log in failed: print('%s:\n%s' % (m, log))
        if failed: sys.exit('bc30/cpp: the compilation failed')
        log = dos(os.path.join(B, 'stub'), [tc('TC101', 'BIN', 'TLINK.EXE')] + [obj(m) for m in STUB], ['TLINK /c %s,STUB,STUB' % '+'.join(STUB)], ['STUB.EXE'])
        if not os.path.exists(os.path.join(B, 'stub', 'STUB.EXE')): sys.exit(log)

    objects, out = os.path.join(B, 'objects'), os.path.join(B, 'out')
    for d in (objects, out): shutil.rmtree(d, ignore_errors=True)
    os.makedirs(objects)
    for _, m in MODULES: shutil.copy(obj(m), objects)
    rsp = os.path.join(B, 'LINK.RSP')               # the command line would be too long for DOS
    open(rsp, 'w', newline='\r\n').write('/c/m/s ' + '+\n'.join('O\\' + m for _, m in MODULES) + '\ncpp.exe\ncpp.map\n\nCPP.DEF\n')
    log = dos(out, [tc('BC30', 'BIN', 'TLINK.EXE')] + EXTENDER + [os.path.join(B, 'stub', 'STUB.EXE'), crlf(os.path.join(R, 'src', 'CPP.DEF'), os.path.join(B, 'src')),
              rsp, objects + '=O'], ['TLINK @LINK.RSP'], ['CPP.EXE', 'CPP.MAP'])
    exe = os.path.join(out, 'CPP.EXE')
    if not os.path.exists(exe) or re.search(r'rror:|Fatal', log): sys.exit(log + '\nbc30/cpp: the link failed')
    built, original = open(exe, 'rb').read(), open(ORIGINAL, 'rb').read()
    if built == original:
        print('CPP.EXE 3.0: byte-identical to the original (SHA-256 %s)' % hashlib.sha256(built).hexdigest())
        return 0
    print('CPP.EXE 3.0: differs from the original (cmp %s %s)' % (exe, ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
