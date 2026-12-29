"""Build TLINKX.EXE, BCCX.EXE and BCX.EXE (the real-mode loaders of Borland C++ 2.0's
protected-mode linker, compiler and IDE) from src/ with the original tools, then compare them with Borland's.

    python3 tools/build.py [tlinkx|bccx|bcx|tlinkx.ovy|bccx.ovy ...]

For each program:
1. The library: every module of Borland C++ 2.0's CL.LIB (large model), in that library's
   order, with PUTC compiled from ../trancopy/src/PUTC.C instead (the loaders have the
   same fputc as TRANCOPY.EXE); TLIB puts them together as CLI.LIB.
2. BCC 2.0 compiles src/MAIN.C, main and the function after it (with -DBCCX for BCCX, -DBCX for BCX), as
   M1.OBJ; TASM 2.51 assembles ORDER.ASM (the code segments, declared empty in image order)
   and the four assembler modules of src/<program>/.  BCX has BCCX's (assembled with /dBCX) and
   two of its own in src/bcx/: FIRST.ASM, linked before C0L, and KEYS.ASM, before M3B.
3. (gone: the draft's M1 was assembler, and ../tools/revfix.py re-cut its records as BCC does.)
4. TLINK 4.0 links C0L.OBJ, M1, ORDER, M2, M2B, M3, M3B and CLI.LIB.
5. SHA-256 against toolchains/BC20/BIN/<program>.EXE (BCX.EXE: BC20/IDE). Exit status 0 when all are identical."""
import hashlib, os, re, shutil, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
import interim_rtl as rtl
TC = rtl.toolchains(R)
B = os.path.join(R, 'build', 'link')
CORE = os.path.join(R, '..', 'tlink', 'src', 'core')
BIN = os.path.join(TC, 'BC20', 'BIN')
MODULES = ['M1', 'ORDER', 'M2', 'M2B', 'M3', 'M3B']
LOADERS = ['tlinkx', 'bccx', 'bcx']
IDE = os.path.join(TC, 'BC20', 'IDE')
DOSRUN = os.path.join(rtl.EXHUME, 'tools', 'dosrun.mjs')


def run(out, args):
    r = subprocess.run(['node', DOSRUN, out, '-t', '300'] + args, capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    return r, (open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr)


def library():
    lib = os.path.join(B, 'lib')
    os.makedirs(os.path.join(lib, 'M'))
    names = []
    for name, data in rtl.lib_modules(os.path.join(TC, 'BC20', 'LIB', 'CL.LIB')):
        if name != 'PUTC':
            open(os.path.join(lib, 'M', name + '.OBJ'), 'wb').write(data)
        names.append(name)
    open(os.path.join(lib, 'CLI.RSP'), 'w', newline='\r\n').write(
        ' &\n'.join('+' + ('' if n == 'PUTC' else 'M\\') + n + '.OBJ' for n in names) + '\n')
    putc = os.path.join(R, '..', 'trancopy', 'src', 'PUTC.C')
    opts = re.search(r'/\* opts: (.*?) \*/', open(putc, encoding='latin1').read()).group(1)
    r, log = run(os.path.join(lib, 'out'), [
        '-f', os.path.join(BIN, 'BCC.EXE'), '-f', os.path.join(BIN, 'TLINK.EXE'), '-f', os.path.join(BIN, 'TLIB.EXE'),
        '-f', os.path.join(TC, 'BC20', 'INCLUDE') + '=INCLUDE', '-f', os.path.join(lib, 'M') + '=M',
        '-f', os.path.join(lib, 'CLI.RSP'), '-f', putc,
        '-c', 'BCC -c %s -IINCLUDE PUTC.C' % opts, '-c', 'TLIB CLI.LIB @CLI.RSP', '-o', 'CLI.LIB'])
    out = os.path.join(lib, 'out', 'CLI.LIB')
    if not os.path.exists(out):
        print(log)
        sys.exit('bc20/xloader: building CLI.LIB failed')
    return out


def build(prog, cli):
    name = prog.upper()
    # each module and the directory of its source; the first list is linked before C0L
    dirs = {m: prog for m in MODULES[1:]}
    before, after, defines = [], list(MODULES), ''
    if prog == 'bcx':
        dirs = {m: 'bccx' for m in MODULES[1:]}
        dirs.update(FIRST='bcx', KEYS='bcx')
        before, defines = ['FIRST'], ' /dBCX'
        after.insert(after.index('M3B'), 'KEYS')
    w = os.path.join(B, prog)
    main = os.path.join(R, 'src', 'MAIN.C')
    opts = re.search(r'/\* opts: (.*?) \*/', open(main, encoding='latin1').read()).group(1)
    if prog != 'tlinkx': opts += ' -D' + name
    args = ['--stage', BIN, '-f', os.path.join(TC, 'BC20', 'INCLUDE') + '=INCLUDE',
            '-f', main, '-c', 'BCC %s -IINCLUDE -oM1.OBJ MAIN.C' % opts, '-o', 'M1.OBJ']
    for m, d in dirs.items():
        args += ['-f', os.path.join(R, 'src', d, m + '.ASM'), '-c', 'TASM /ml%s %s.ASM' % (defines, m), '-o', m + '.OBJ']
    r, log = run(os.path.join(w, 'obj'), args)
    objs = [os.path.join(w, 'obj', m + '.OBJ') for m in before + after]
    if not all(os.path.exists(o) for o in objs):
        print(log)
        sys.exit('bc20/xloader: building %s failed' % prog)
    args = ['-f', os.path.join(BIN, 'TLINK.EXE'), '-f', os.path.join(TC, 'BC20', 'LIB', 'C0L.OBJ'), '-f', cli]
    for o in objs:
        args += ['-f', o]
    args += ['-c', 'TLINK /c /m %s,%s,%s,CLI' % (' '.join(before + ['C0L'] + after), name, name), '-o', name + '.EXE', '-o', name + '.MAP']
    r, log = run(os.path.join(w, 'out'), args)
    exe = os.path.join(w, 'out', name + '.EXE')
    if not os.path.exists(exe):
        print(log)
        sys.exit('bc20/xloader: linking %s failed' % prog)
    orig = os.path.join(IDE if prog == 'bcx' else BIN, name + '.EXE')
    if open(exe, 'rb').read() == open(orig, 'rb').read():
        print('%s.EXE: byte-identical to the original (SHA-256 %s)' % (name, hashlib.sha256(open(exe, 'rb').read()).hexdigest()))
        return True
    print('%s.EXE: differs from the original (cmp %s %s)' % (name, exe, orig))
    return False


OVY = {'tlinkx.ovy': 'tlinkx', 'bccx.ovy': 'bccx'}


def build_ovy(prog):
    """the protected-mode image: TASM 2.51 assembles src/ovy/<program>/*.ASM, TLINK 4.0 links
    them as a DOS program (the image, then the overlay block), tools/<program>_ovy.py computes
    the descriptors and header values from TLINK's map of it, and ../tools/mz2yo.py writes the
    YO file"""
    name = OVY[prog]
    src = os.path.join(R, 'src', 'ovy', name)
    w = os.path.join(B, name + '_ovy')
    args = ['-f', os.path.join(BIN, 'TASM.EXE'), '-f', os.path.join(BIN, 'TLINK.EXE')]
    # include files the modules share (OVRDATA.INC)
    for f in sorted(os.listdir(src)):
        if f.upper().endswith('.INC'): args += ['-f', os.path.join(src, f)]
    # TLINKX's core is TLINK's own source, with its include files (tools/padtest.py has a copy in src/)
    if name == 'tlinkx':
        for f in sorted(os.listdir(CORE)):
            if f.upper().endswith('.INC') and not os.path.exists(os.path.join(src, f)): args += ['-f', os.path.join(CORE, f)]
    if os.path.exists(os.path.join(src, 'LINK.LST')):
        # C objects compiled from source and converted (tools/bccx_link.py, tools/tlinkx_link.py)
        # with the assembler
        sys.path.insert(0, os.path.join(R, 'tools'))
        link = __import__(name + '_link')
        link.R = R          # tools/padtest.py builds a copy of the project
        order = link.prepare(os.path.join(B, name + '_objects'))
        mods = []
        for kind, m, path in order:
            if kind == 'ASM': args += ['-f', path, '-c', 'TASM /ml %s.ASM' % m]
            elif kind == 'CORE': args += ['-f', path, '-c', 'TASM /ml /dTLINKX %s.ASM' % m]
            else: args += ['-f', path]
            mods.append(m)
    else:
        mods = sorted(f[:-4] for f in os.listdir(src) if f.upper().endswith('.ASM'))
        for m in mods:
            args += ['-f', os.path.join(src, m + '.ASM'), '-c', 'TASM /ml %s.ASM' % m]
    open(os.path.join(B, name + '_ovy.rsp'), 'w', newline='\r\n').write(' +\n'.join(mods) + ',IMAGE,IMAGE\n')
    args += ['-f', os.path.join(B, name + '_ovy.rsp') + '=IMAGE.RSP', '-c', 'TLINK @IMAGE.RSP', '-o', 'IMAGE.EXE', '-o', 'IMAGE.MAP']
    r, log = run(w, args)
    exe = os.path.join(w, 'IMAGE.EXE')
    if not os.path.exists(exe):
        print(log)
        sys.exit('bc20/xloader: building %s failed' % prog)
    out = os.path.join(w, name.upper() + '.OVY')
    cfg = os.path.join(w, 'YO.PY')
    subprocess.run([sys.executable, os.path.join(R, 'tools', name + '_ovy.py'), os.path.join(w, 'IMAGE.MAP'), src, cfg], check=True)
    subprocess.run([sys.executable, os.path.join(R, '..', 'tools', 'mz2yo.py'), cfg, exe, out], check=True)
    orig = os.path.join(BIN, name.upper() + '.OVY')
    if open(out, 'rb').read() == open(orig, 'rb').read():
        print('%s.OVY: byte-identical to the original (SHA-256 %s)' % (name.upper(), hashlib.sha256(open(out, 'rb').read()).hexdigest()))
        return True
    print('%s.OVY: differs from the original (cmp %s %s)' % (name.upper(), out, orig))
    return False


def main(progs=None):
    progs = progs or ['tlinkx', 'bccx', 'bcx', 'tlinkx.ovy', 'bccx.ovy']
    if not os.path.exists(os.path.join(BIN, 'TLINKX.EXE')):
        sys.exit('no toolchains/BC20: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(B)
    cli = library() if any(p in LOADERS for p in progs) else None
    ok = [build(p, cli) for p in progs if p in LOADERS]
    ok += [build_ovy(p) for p in progs if p in OVY]
    return 0 if all(ok) else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
