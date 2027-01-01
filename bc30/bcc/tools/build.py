"""Build BCC.EXE of Borland C++ 3.0 from src/, ../cpp/src and the library, with the original tools, then compare it with Borland's.

    python3 tools/build.py [-j N] [--link] [MODULE ...]

1. Every source is compiled or assembled by itself, several at a time (-j, 10 by default), with BCC defined. A source says with what
   in its "cc:" and "opts:" lines; ../cpp/tools/match.py explains them. With names of modules only those are compiled again.
2. The DOS stub is the one of TLINK.EXE (../tlink/src/stub), linked with Turbo C++ 1.01's TLINK.
3. TLINK 5.0 links everything; src/driver/ORDER.ASM has the order of the segments, src/BCC.DEF their properties.
4. SHA-256 of build/link/out/BCC.EXE against toolchains/BC30/BIN/BCC.EXE. Exit status 0 when they are identical."""
import argparse, glob, hashlib, importlib.util, os, re, shutil, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
CPP = os.path.join(R, '..', 'cpp')
spec = importlib.util.spec_from_file_location('cpp_build', os.path.join(CPP, 'tools', 'build.py'))
cpp = importlib.util.module_from_spec(spec); spec.loader.exec_module(cpp)       # its helpers: dos(), crlf(), the places of the tools
tc, EXTENDER, RTL20, FLOAT20, TD20, TLINK30 = cpp.tc, cpp.EXTENDER, cpp.RTL20, cpp.FLOAT20, cpp.TD20, cpp.TLINK30
B = os.path.join(R, 'build', 'link')
ORIGINAL = tc('BC30', 'BIN', 'BCC.EXE')
SOURCES = [os.path.join(CPP, 'src'), os.path.join(R, 'src')]
LATE = 14               # segments from here on are behind the data, in the class LATE_CODE

# in link order
#MODULES-BEGIN
MODULES = [
    ('driver', 'ORDER C0'), (RTL20, 'RDIV RLSHL RSHAR RLMUL'), ('rtl', 'RPSBP'), (RTL20, 'RLSHR RCOPY'), ('driver', 'CPPMAIN'),
    ('heap', 'MEMORY'), ('driver', 'FILETIME'), ('cpp', 'MEMBPTR'), ('driver', 'CTRLC'), ('diag', 'MESSAGES'),
    ('driver', 'CRITERR'), ('expr', 'HOOKS'), ('lexer', 'TOKENS'), ('preproc', 'STRMFILE TOKCONV'), ('driver', 'COMPEND'),
    ('inlasm', 'INLINASM ASMENCOD ASMOPTAB ASMKEYTB'), ('lexer', 'LEXER SCANNER'), ('parser', 'DECLSPEC'), ('cpp', 'CTORBODY'),
    ('parser', 'INITLIST'), ('cpp', 'CPPINIT'), ('parser', 'LMULCHK STMT GOTOS'), ('expr', 'EXPRPARS ASSIGN'),
    ('cpp', 'CPPCALL'), ('types', 'TYPES BASES FINDTYPE'), ('expr', 'EXPRPOOL EXPRNOD2'), ('diag', 'DIAG'),
    ('driver', 'PREPFILE BUILTINS'), ('expr', 'SIMPLIFY'), ('types', 'NEWSYM'), ('output', 'SYMINFO'), ('parser', 'LOOKAHD'),
    ('codegen', 'BYTEPOOL VARUSES CODEOP BITFIELD NEXTBLK'), ('parser', 'PARSVARS'), ('driver', 'CONFIG'), ('parser', 'ASMSTMT'),
    ('preproc', 'PCH'), ('driver', 'OUTPUT SRCNAMES'), ('types', 'SYMBOLS'), ('lexer', 'TOKSTRM'), ('driver', 'OPTIONS'),
    ('cpp', 'OPNAMES'), ('diag', 'TEXTS'), ('output', 'ASMSYMS'), ('driver', 'GLOBALS'), ('preproc', 'KEEPCONV'),
    ('parser', 'CDECLR'), ('output', 'OBJPUBS DEBUGREC'), ('cpp', 'CPPFINAL INLINEBD ACCESS CLASSDEF CPPEXPR'),
    ('parser', 'FUNCDEF'), ('cpp', 'SPECMEMB OVERLOAD'), ('diag', 'TYPESPEL'), ('cpp', 'MANGLE'), ('expr', 'EXPRPACK'),
    ('cpp', 'TEMPLATE'), ('driver', 'DRIVER'), ('heap', 'HEAPLIST'), ('types', 'PROMOTE'), ('driver', 'SEGNAMES'),
    ('codegen', 'TABLE'), ('driver', 'BACKINIT'),
    ('codegen', 'CODEVARS FLOWBLK CGDRIVER SWITCHES JUMPOPT REGALLOC REGVARS CROSSJMP CODENODE'), ('output', 'SRCSEGS'),
    ('codegen', 'PEEPHOLE'), ('types', 'KINDS'), ('output', 'OUTVARS'), ('codegen', 'OUTINIT INITDATA'), ('heap', 'LOCKSEG'),
    ('float', 'LDUNPACK'), (FLOAT20, 'LDISNAN'), ('float', 'LDARITH'), (FLOAT20, 'LDCMP LDRNDFLT LD2FLOAT'),
    ('float', 'LDRNDDBL'), (FLOAT20, 'LD2DBL I642LD LD2I64'), ('float', 'LD2LONG LD2ULONG'), (FLOAT20, 'LONG2LD ULONG2LD'),
    (RTL20, 'RDOSAH RDOSPTR'), ('rtl', 'RBSRCH RCHMOD'),
    (RTL20, 'RCLOSE RCREAT RDATE RVECT RLSEEK ROPEN RREAD RSCMP RSLEN TOLOWER RTOUPPER RWRITE ULDIV10 RAHELP RLTOA RMSET0 RMSET RMMOVE'),
    (os.path.join(TD20, 'float'), 'FLTTOLD'), (RTL20, 'C45JUMP'), ('driver', 'FAULT'),
    ('codegen', 'CGOPER OPTABLE OWNREGS CGEXPR CGCALL SAVEREGS EMITFUNC FRAME REGMASKS CODEPASS SWITCH BLKLAYOT EMITINSN'),
    ('inlasm', 'ASMCODE'), ('output', 'OMFWRITE OBJSEGS ASMTEXT ASMDATA'), ('codegen', 'INTRINS'), ('inlasm', 'ASMOPND'),
    ('codegen', 'SUBEXPR FLOWLOOP LOOPVARS LIVEVARS'), ('float', 'RSTRTOD RPOW10'), (RTL20, 'RATOL RADDSL RFNSPLIT'),
    ('rtl', 'REXEC'), (RTL20, 'RFFIND'), ('rtl', 'RGETENV'), (RTL20, 'RSTRCHR RSTRICMP RUNLINK DVPRINTF RSCPY RSCAT'),
    (os.path.join(TLINK30, 'asm'), 'YOMCLNT'), ('rtl', 'CTYPE SEARCHP')]
#MODULES-END
MODULES = [(f, m) for f, ms in MODULES for m in ms.split()]


def source(folder, m):
    """the path of a module: folder is an absolute one, or one of ../cpp/src and src"""
    for root in [''] if os.path.isabs(folder) else SOURCES[::-1]:
        for e in ('.C', '.ASM'):
            p = os.path.join(root, folder, m + e)
            if os.path.exists(p): return p


def compile_one(module):
    """compile or assemble one module; (its name, the log if it failed)"""
    folder, m = module
    out, src = os.path.join(B, m), os.path.join(B, 'src', m)
    shutil.rmtree(out, ignore_errors=True); shutil.rmtree(src, ignore_errors=True)
    path = source(folder, m)
    if not path: return m, 'there is no source'
    text = open(path, encoding='latin1').read()
    ours = not os.path.isabs(folder)
    head = cpp.OTHER.get(m, text)
    cc = re.search(r'/\* cc: (\w+) \*/', head)
    opts = re.search(r'opts: (.*?) *(?:\*/|$)', head, re.M)
    opts = opts[1] if opts else ''
    place = re.search(r'in BCC: (\d+) at', text)
    files = [crlf(path, src)]
    if ours: files += [crlf(f, src) for root in SOURCES for f in sorted(glob.glob(os.path.join(root, folder, '*.INC')))]
    if path.endswith('.ASM'):
        files += [] if ours else [crlf(f, src) for f in sorted(glob.glob(os.path.join(folder, '*.INC')))]
        files += [tc('BC30', 'BIN', 'TASM.EXE') + '=TASM30.EXE'] + EXTENDER
        command = 'TASM30 %s /dBCC /kh20000 %s.ASM' % (opts or '/ml', m)
    else:
        older = cc[1] if cc else 'TC201' if folder in (RTL20, FLOAT20) else None
        name, usual = cpp.OLDER[older] if older else ('BCC', cpp.OPTIONS)
        if ours and older != 'TC201': usual += ' -DBCC' + (' -zALATE_CODE' if place and int(place[1]) >= LATE and '-zA' not in opts else '')
        if ours:                # the compiler has some files that CPP has in parts: they include each other
            include = [os.path.join(root, 'include', '*.H') for root in SOURCES] + [os.path.join(root, folder, '*.C') for root in SOURCES]
        else: include = [os.path.join(TD20, 'include', '*.H')] if folder.startswith(TD20) else []
        files += [crlf(f, src) for pattern in include for f in sorted(glob.glob(pattern)) if os.path.basename(f) != m + '.C']
        files += [tc(older or 'BC30', 'BIN', name + '.EXE'), tc('BC20' if older else 'BC30', 'BIN', 'TASM.EXE')] + ([] if older else EXTENDER)
        if older: files.append(tc(older, 'INCLUDE') + '=INCLUDE')
        command = '%s -c %s %s %s%s.C' % (name, usual, opts, '-IINCLUDE ' if older else '', m)
    log = cpp.dos(out, files, [command], [m + '.OBJ'])
    ok = os.path.exists(obj(m)) and not re.search(r'\*\*(Error|Fatal)|^(Error|Fatal) \S+ \d+:', log, re.M)
    return m, None if ok else log


crlf = cpp.crlf
def obj(m): return os.path.join(B, m, m + '.OBJ')


def main(argv=()):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('-j', type=int, default=10)
    p.add_argument('--link', action='store_true', help='only link again, with the objects of the last run')
    p.add_argument('module', nargs='*', help='compile only these again, and link')
    a = p.parse_args(list(argv))
    if not all(os.path.exists(f) for f in [ORIGINAL] + EXTENDER + [tc(d, 'BIN') for d in ('BC20', 'TC101', 'TC201')]):
        sys.exit('needs toolchains/BC30, BC20, TC201 and TC101: run scripts/setup-toolchains.py (docs/SETUP.md)')
    if not a.link:
        todo = [(os.path.join(TLINK30, 'stub'), m) for m in cpp.STUB] + MODULES
        if a.module: todo = [x for x in todo if x[1] in a.module]
        else: shutil.rmtree(B, ignore_errors=True)
        os.makedirs(B, exist_ok=True)
        with ThreadPoolExecutor(a.j) as pool: failed = [x for x in pool.map(compile_one, todo) if x[1] is not None]
        for m, log in failed: print('%s:\n%s' % (m, log[-1500:]))
        if failed: sys.exit('bc30/bcc: the compilation failed')
        if not a.module or 'STUB' in a.module:
            log = cpp.dos(os.path.join(B, 'stub'), [tc('TC101', 'BIN', 'TLINK.EXE')] + [obj(m) for m in cpp.STUB], ['TLINK /c %s,STUB,STUB' % '+'.join(cpp.STUB)], ['STUB.EXE'])
            if not os.path.exists(os.path.join(B, 'stub', 'STUB.EXE')): sys.exit(log)

    objects, out = os.path.join(B, 'objects'), os.path.join(B, 'out')
    for d in (objects, out): shutil.rmtree(d, ignore_errors=True)
    os.makedirs(objects)
    for _, m in MODULES: shutil.copy(obj(m), objects)
    rsp = os.path.join(B, 'LINK.RSP')               # the command line would be too long for DOS
    open(rsp, 'w', newline='\r\n').write('/c/m/s ' + '+\n'.join('O\\' + m for _, m in MODULES) + '\nbcc.exe\nbcc.map\n\nBCC.DEF\n')
    log = cpp.dos(out, [tc('BC30', 'BIN', 'TLINK.EXE')] + EXTENDER + [os.path.join(B, 'stub', 'STUB.EXE'), crlf(os.path.join(R, 'src', 'BCC.DEF'), os.path.join(B, 'src')),
                  rsp, objects + '=O'], ['TLINK @LINK.RSP'], ['BCC.EXE', 'BCC.MAP'])
    exe = os.path.join(out, 'BCC.EXE')
    if not os.path.exists(exe) or re.search(r'rror:|Fatal', log): sys.exit(log + '\nbc30/bcc: the link failed')
    built, original = open(exe, 'rb').read(), open(ORIGINAL, 'rb').read()
    if built == original:
        print('BCC.EXE 3.0: byte-identical to the original (SHA-256 %s)' % hashlib.sha256(built).hexdigest())
        return 0
    print('BCC.EXE 3.0: differs from the original (cmp %s %s)' % (exe, ORIGINAL))
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
