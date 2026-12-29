"""Build TLINK.EXE (Turbo Link 4.0, Borland C++ 2.0) from src/ with the original tools, then
compare it with Borland's.

    python3 tools/build.py            Borland C++ 2.0's, TLINK 4.0
    python3 tools/build.py tc101      Turbo C++ 1.01's, TLINK 3.01, into build/tc101
    python3 tools/build.py tc100      Turbo C++ 1.00's, TLINK 3.00, into build/tc100 (TC100 defined, too)

Borland C++ 2.0's:

1. Compile and assemble every module, in link order (LINK_ORDER below). Each C file's
   /* compiler: */ line picks Turbo C 2.01 (TC201) or Turbo C++ 1.0 (TC100); without one,
   Borland C++ 2.0's BCC. Its /* opts: */ line gives the switches (-B sends BCC's output
   through TASM 2.51, which BCC runs itself). TASM 2.51 assembles the .ASM files (/ml).
2. Two modules come from Borland C++ 2.0's own libraries, as they are: F_LXMUL from CL.LIB
   (the long multiply the core calls) and OVRHP from OVERLAY.LIB (__FAR_RETURN).
3. tools/fixorder.py puts the fixups of HPSHRINK.OBJ in TLINK.EXE's order (the one step
   that is not a plain compile or link; tools/fixorder.tsv gives the order and why).
4. TLINK 4.0 links the objects in LINK_ORDER (a response file: the list is too long for
   a DOS command line).
5. SHA-256 of build/link/out/TLINK.EXE against toolchains/BC20/BIN/TLINK.EXE. Exit status
   0 when they are identical.

Turbo C++ 1.01's is the same with TC101 defined and these differences: TASM makes a second
pass over the linker's own modules (/m2); Turbo C 2.0 compiles
all the C, but Turbo C++ 1.01 the heap files without a compiler: line; there is no F_LXMUL, and OVRHP is Turbo C++ 1.01's; the four modules for Windows
and OS/2 programs are left out; the heap is the older one that Turbo C++ 1.01's CPP.EXE has
too, from ../cpp/src/heap and ../cpp/src/overlay; its own TLINK 3.01 links it."""
import glob, hashlib, os, re, shutil, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', '..', 'scripts'))
sys.path.insert(0, os.path.join(R, 'tools'))
import interim_rtl as rtl
import fixorder
TC = rtl.toolchains(R)
EXHUME = rtl.EXHUME
B = os.path.join(R, 'build', 'link')


def select(version):
    """which TLINK: '' for Borland C++ 2.0's, 'tc101' for Turbo C++ 1.01's, 'tc100' for 1.00's"""
    global TC101, TC100, PRODUCT, ORIGINAL
    TC100 = version == 'tc100'
    TC101 = version in ('tc100', 'tc101')
    PRODUCT = version.upper() or 'BC20'
    ORIGINAL = os.path.join(TC, PRODUCT, 'BIN', 'TLINK.EXE')


CPP = os.path.join('..', '..', 'cpp')       # from src/

# Modules in link order: file under src/, or LIB:library:module for a library module.
LINK_ORDER = [
    'ORDER.ASM',            # the segment order
    # the linker (CODE0, 0000..BF90)
    'core/TLSTART.ASM', 'core/CMDLINE.ASM', 'core/PASS1.ASM', 'core/PASS2.ASM', 'core/EXTDICT.ASM', 'core/DEBUGINF.ASM',
    'core/POOLS.ASM', 'core/LINK.ASM', 'core/SUPPORT.ASM', 'core/TEXTOUT.ASM', 'core/NEWEXE.ASM', 'core/DEFFILE.ASM',
    'core/REPORT.ASM', 'core/LASTERR.ASM',
    'core/TLDATA.ASM',      # its data, the stack and its uninitialised data
    'data/HEAPHEAD.ASM',    # ACTIVE_HEAP: DGROUP:0
    'asm/SETJMP.ASM',       # BF90
    'UNMANGLE.C',           # BFFE: the C++ name demangler
    'data/CTYPE.ASM',       # _ctype
    'LIB:CL.LIB:F_LXMUL',   # CDF8
    'LIB:OVERLAY.LIB:OVRHP',  # CE0F: __FAR_RETURN
    'asm/STUB40.ASM',       # CE10
    'rtl/RSCMP.C', 'rtl/RSLEN.C', 'CHARCASE.C', 'rtl/RMSET.C', 'rtl/RSCPY.C',
    'rtl/RMMOVE.C', 'rtl/RSCAT.C',
    'HEAP',                 # D029..10185: the heap library, in address order (targets/H_*)
    'data/HEAPDATA.ASM',    # the heap's DGROUP variables
    'data/OVRDATA.ASM',     # FAR46, FAR50
]


# not in TLINK 3.01
NEW_IN_4 = ['core/NEWEXE.ASM', 'core/DEFFILE.ASM', 'core/REPORT.ASM', 'core/LASTERR.ASM', 'LIB:CL.LIB:F_LXMUL']


def header(path, key):
    m = re.search(r'/\* %s: (.*?) \*/' % key, open(path, encoding='latin1').read())
    return m.group(1) if m else None


def heap_files():
    """the heap sources in TLINK.EXE's address order"""
    if TC101:       # as in CPP.EXE of Turbo C++ 1.01, whose map has them in address order
        rows = [l.rstrip('\n').split('\t')[8] for l in open(os.path.join(R, 'src', CPP, 'tc101', 'map', 'modules.tsv'))
                if not l.startswith('#')]
        return [os.path.join(CPP, f) for f in rows if re.match(r'src/(heap|overlay)/', f)
                and not re.search(r'/(MEMINIT|POOLS)\.C$', f)]
    rows = []
    for t in glob.glob(os.path.join(R, 'targets', 'H_*.tsv')):
        org = int(re.search(r'org (0x[0-9A-F]+)', open(t).readline()).group(1), 16)
        stem = os.path.basename(t)[2:-4]
        f = [p for p in (os.path.join('heap', stem + '.C'), os.path.join('heap', stem + '.ASM'))
             if os.path.exists(os.path.join(R, 'src', p))][0]
        rows.append((org, f))
    return [f for _, f in sorted(rows)]


def modules():
    out = []
    for m in LINK_ORDER:
        if not (TC101 and m in NEW_IN_4):
            out += heap_files() if m == 'HEAP' else [m]
    return out


def dos_text(path, folder):
    """a copy of a source file with DOS line ends: the older compilers need them"""
    os.makedirs(folder, exist_ok=True)
    copy = os.path.join(folder, os.path.basename(path))
    text = open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
    open(copy, 'wb').write(text)
    return copy


def run(cmd, what):
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(cmd[3], 'RUN.LOG')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    if r.returncode:
        print(text); sys.exit('bc20/tlink: %s failed' % what)
    return text


def main(version=''):
    select(version)
    if not os.path.exists(ORIGINAL):
        sys.exit('no toolchains/BC20: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    os.makedirs(os.path.join(B, 'obj'))
    mods = modules()
    # 1. compile and assemble, one DOS run per compiler
    groups = {}
    for m in mods:
        if m.startswith('LIB:'): continue
        p = os.path.join(R, 'src', m)
        kind = 'ASM' if m.upper().endswith('.ASM') else (header(p, 'compiler') or 'BC20')
        if TC101 and kind != 'ASM':
            # five heap files are Borland C++'s in 4.0, and Turbo C++ 1.01's own here
            kind = 'TC101' if m.startswith(CPP) and kind == 'BC20' else 'TC20'
        if m.startswith(CPP):
            kind += ' CPP'      # these have CPP's include files, and word alignment
        groups.setdefault(kind, []).append(m)
    for group, files in groups.items():
        kind = group.split()[0]
        out = os.path.join(B, 'c_' + group.replace(' ', '_'))
        text = os.path.join(out + '_text')
        includes = os.path.join(R, 'src', os.path.join(CPP, 'src') if group.endswith('CPP') else '', 'include')
        cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '600']
        if kind == 'ASM':
            cmd += ['-f', os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')]
        elif kind == 'BC20':
            cmd += ['--stage', os.path.join(TC, 'BC20', 'BIN'), '-f', os.path.join(TC, 'BC20', 'INCLUDE') + '=INCLUDE']
        else:
            cmd += ['--stage', os.path.join(TC, kind, 'BIN'), '-f', os.path.join(TC, kind, 'INCLUDE') + '=INCLUDE',
                    '-f', os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')]
        for h in glob.glob(os.path.join(includes, '*.H')):
            cmd += ['-f', dos_text(h, text) if TC101 else h]
        if kind == 'ASM':
            for h in glob.glob(os.path.join(R, 'src', 'core', '*.INC')):    # what the linker's modules include
                cmd += ['-f', h]
        for m in files:
            p = os.path.join(R, 'src', m)
            name = os.path.basename(m).upper()
            stem = name.rsplit('.', 1)[0]
            cmd += ['-f', dos_text(p, text) if TC101 else p]
            if kind == 'ASM':
                cmd += ['-c', 'TASM /ml %s%s' % ('/dTC101 ' + '/dTC100 ' * TC100 + '/m2 ' * m.startswith('core/') if TC101 else '', name)]
            else:
                cc = 'BCC' if kind == 'BC20' else 'TCC'
                cmd += ['-c', '%s -c %s%s -IINCLUDE -IC:\\ %s' % (cc, '-DTC101 ' * TC101 + '-a ' * group.endswith('CPP'), header(p, 'opts') or '', name)]
            cmd += ['-o', stem + '.OBJ']
        log = run(cmd, 'compiling (%s)' % kind)
        for m in files:
            stem = os.path.basename(m).upper().rsplit('.', 1)[0]
            shutil.copy(os.path.join(out, stem + '.OBJ'), os.path.join(B, 'obj', stem + '.OBJ'))
    # 2. library modules
    for m in mods:
        if not m.startswith('LIB:'): continue
        _, lib, name = m.split(':')
        for n, data in rtl.lib_modules(os.path.join(TC, PRODUCT, 'LIB', lib)):
            if n == name:
                open(os.path.join(B, 'obj', name + '.OBJ'), 'wb').write(data); break
        else:
            sys.exit('bc20/tlink: %s has no module %s' % (lib, name))
    # 3. the fixup order of HPSHRINK
    p = os.path.join(B, 'obj', 'HPSHRINK.OBJ')
    table = os.path.join(R, 'src', CPP, 'tools', 'fixorder.tsv') if TC101 else fixorder.TABLE
    try:
        data = fixorder.reorder(open(p, 'rb').read(), fixorder.load_table(table)['HPSHRINK'])
    except ValueError as e:
        sys.exit('bc20/tlink: fixorder: HPSHRINK: %s' % e)
    open(p, 'wb').write(data)
    # 4. link
    stems = [(m.split(':')[2] if m.startswith('LIB:') else os.path.basename(m).upper().rsplit('.', 1)[0]) for m in mods]
    open(os.path.join(B, 'obj', 'LINK.RSP'), 'w', newline='\r\n').write(
        ' +\n'.join(stems) + '\nTLINK\nTLINK\n')
    cmd = ['node', os.path.join(EXHUME, 'tools', 'dosrun.mjs'), os.path.join(B, 'out'), '-t', '600',
           '-f', ORIGINAL + '=BTLINK.EXE']
    for s in stems:
        cmd += ['-f', os.path.join(B, 'obj', s + '.OBJ')]
    cmd += ['-f', os.path.join(B, 'obj', 'LINK.RSP'), '-c', 'BTLINK /m @LINK.RSP', '-o', 'TLINK.EXE', '-o', 'TLINK.MAP']
    log = run(cmd, 'linking')
    linked = os.path.join(B, 'out', 'TLINK.EXE')
    if re.search(r'(?i)error|undefined', log.replace('Error messages:    None', '')):
        print(log)
    sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()
    if open(linked, 'rb').read() == open(ORIGINAL, 'rb').read():
        print('TLINK.EXE: byte-identical to the original (SHA-256 %s)' % sha(linked))
        return 0
    print('TLINK.EXE: differs from the original (cmp %s %s)' % (linked, ORIGINAL))
    return 1


if __name__ == '__main__':
    if sys.argv[1:] not in ([], ['tc101'], ['tc100']):
        sys.exit('usage: build.py [tc101|tc100]')
    if sys.argv[1:]:
        B = os.path.join(R, 'build', sys.argv[1])
    sys.exit(main(*sys.argv[1:]))
