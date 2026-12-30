"""Builds a program of Borland C++ 3.0 whose source it shares with Borland C++ 2.0's, and compares it with
Borland's file. Used by the tools/build.py of the small programs.

Most were compiled with Borland C++ 2.0's BCC and linked by its TLINK, with a library from shortly before 3.0's
release: 3.0's own, except for three modules that changed once more. EARLY30 marks what they were like in
../rtl/lib/clib: READA, WRITEA and VPRINTER, the core of printf().
IMPLIB came later: 3.0's own compiler and linker made it (compiler='BC30'), and of the library only VPRINTER is
older than the release, in a third version, LATE30.
PRJCNVT, the only one in the small model, shows two more, SETUPIO and PUTC: 3.0's BCC compiled them with -O1 as for the
release, but without -Z, which does not use a value again that is still in a register (without_z). The other modules
it uses are the same either way, or were not tried.
IMPDEF was made like IMPLIB, but its stream classes were compiled without expanding the inline functions (streams)."""
import hashlib, os, re, shutil, sys
import padlib
sys.path.insert(0, os.path.join(padlib.ROOT, 'scripts'))
import interim_rtl as rtl

TC = os.path.join(padlib.ROOT, 'toolchains')
LIB = os.path.join(padlib.ROOT, 'bc20', 'rtl', 'lib')
MODELS = {'t': 's'}        # the tiny model has the small one's library


# what 3.0's BCC and TLINK need beside them, and 2.0's TASM for -B
NEW = ['BCC.EXE', 'TLINK.EXE', 'DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL']


# 3.0's stream modules (../rtl/lib/iostream) are compiled with -O1 -Vs
STREAMS = '-O1 -Vs'


def library(out, model, older=(), source=('READA', 'WRITEA', 'VPRINTER'), version='EARLY30', streams=(), without_z=()):
    """the library as C?.LIB in the DOS directory LIB: what to put in the DOS machine, and the lines that make it.
    older: modules taken from 2.0's library; source: those compiled from bc20/rtl; streams: sources of stream modules, to
    compile with 3.0's BCC and without expanding the inline functions; without_z: modules from bc20/rtl compiled without -Z, for programs made
    with 2.0's BCC"""
    model = MODELS.get(model, model)
    name = 'C%s.LIB' % model.upper()
    before = dict(rtl.lib_modules(os.path.join(TC, 'BC20', 'LIB', name)))
    os.makedirs(os.path.join(out, 'M'))
    modules = list(rtl.lib_modules(os.path.join(TC, 'BC30', 'LIB', name)))
    # these stood elsewhere: TRANCOPY shows it for PRINTF, PRJCNVT for all three
    for moved, following in (('PRINTF', 'REALCVT'), ('PUTS', 'REALCVT'), ('VPRINTF', 'ACCESS')):
        module = modules.pop([n for n, _ in modules].index(moved))
        modules.insert([n for n, _ in modules].index(following), module)
    names = []
    made = list(source) + list(without_z) + [os.path.basename(p).split('.')[0] for p in streams]
    for n, data in modules:
        names.append(n)
        if n not in made:
            with open(os.path.join(out, 'M', n + '.OBJ'), 'wb') as f:
                f.write(before[n] if n in older else data)
    with open(os.path.join(out, 'LIB.RSP'), 'w', newline='\r\n') as f:
        f.write(' &\n'.join('+' + ('' if n in made else 'M\\') + n + '.OBJ' for n in names) + '\n')
    put = [(os.path.join(out, 'M'), 'M'), (os.path.join(out, 'LIB.RSP'), 'LIB.RSP'), (os.path.join(LIB, 'include'), 'RTLINC')]
    lines = []
    for n in source:
        path = os.path.join(LIB, 'clib', n + '.C')
        put.append((path, n + '.C'))
        lines.append('BCC -c -m%s -zC_TEXT -DBC30 -D%s %s -IRTLINC -IINCLUDE %s.C' % (model, version, switches(path), n))
    if without_z:
        put += [(os.path.join(TC, 'BC30', 'BIN', n), 'NEW/' + n) for n in NEW if n != 'TLINK.EXE']
        put.append((os.path.join(TC, 'BC30', 'INCLUDE'), 'NEWINC'))
    for n in without_z:
        path = os.path.join(LIB, 'clib', n + '.C')
        put.append((path, n + '.C'))
        lines.append('NEW\\BCC -c -m%s -zC_TEXT -DBC30 %s -Z- -IRTLINC -INEWINC %s.C' % (model, switches(path), n))
    for p in streams:
        put.append((p, os.path.basename(p)))
        lines.append('BCC -c -m%s -DBC30 -D%s %s -vi- -IRTLINC;INCLUDE %s' % (model, version, STREAMS, os.path.basename(p)))
    for n in ('EMU.LIB', 'MATH%s.LIB' % model.upper()):
        put.append((os.path.join(TC, 'BC30', 'LIB', n), 'LIB/' + n))
    return put, lines + ['TLIB LIB\\%s @LIB.RSP' % name]


def switches(path):
    """the switches of a file: its opts30: line, or its opts: line"""
    text = open(path, encoding='latin1').read()
    m = re.search(r'/\* opts30: (.*?) \*/', text) or re.search(r'/\* opts: (.*?) \*/', text)
    return m[1] if m else ''


def run(where, model, sources, lines, names, startup=None, headers=(), compiler='BC20', **lib):
    """the files called names, made by the DOS commands lines from sources, with the library and the programs of
    compiler; the library is always made with 2.0's"""
    if not os.path.exists(os.path.join(TC, 'BC30', 'LIB', 'CL.LIB')):
        sys.exit('no toolchains/BC30: run scripts/setup-toolchains.py with --bc30 (docs/SETUP.md)')
    out = os.path.join(where, 'build', 'bc30')
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    put, before = library(out, model, **lib)
    startup = startup or 'C0%s.OBJ' % model.upper()
    stage = [os.path.join(TC, 'BC20', 'BIN')]
    if compiler == 'BC30':
        put += [(os.path.join(stage[0], n), 'OLD/' + n) for n in ('BCC.EXE', 'TLIB.EXE', 'TASM.EXE')]
        before = [l if STREAMS in l else 'OLD\\' + l for l in before]
        stage = [os.path.join(TC, 'BC30', 'BIN', n) for n in NEW] + [os.path.join(stage[0], 'TASM.EXE')]
    put += [(os.path.join(TC, compiler, 'INCLUDE'), 'INCLUDE'), (os.path.join(TC, 'BC30', 'LIB', startup), 'LIB/' + startup)]
    put += [(p, os.path.basename(p)) for p in list(sources) + list(headers)]
    rc, log = padlib.dosrun(os.path.join(out, 'out'), put, before + lines, names, stage=stage)
    made = {n: padlib.read(os.path.join(out, 'out', n)) for n in names}
    for n in names:
        if made[n] is None:
            print(log)
            sys.exit('%s of Borland C++ 3.0: the build failed' % n)
    return made


def compare(name, ours, original, sha):
    """says whether ours is Borland's file; True when it is"""
    theirs = padlib.read(original)
    digest = lambda d: hashlib.sha256(d).hexdigest()
    if digest(theirs) != sha:
        print('note: %s is not the expected file (SHA-256 %s)' % (original, digest(theirs)))
    if ours == theirs:
        print('%s of Borland C++ 3.0: byte-identical to the original (SHA-256 %s)' % (name, digest(ours)))
        return True
    print('%s of Borland C++ 3.0: differs from the original (%d bytes, the original has %d)' % (name, len(ours), len(theirs)))
    return False


def build(where, name, files, sha, model, place='BIN', objects=(), **lib):
    """compiles src/FILE.CPP or FILE.C of the directory where, in the order of the link, and links them as name.
    objects: modules of 3.0's LIB directory to link after them; returns the exit status"""
    src = os.path.join(where, 'src')
    path = lambda f: next(p for p in (os.path.join(src, f + x) for x in ('.CPP', '.C')) if os.path.exists(p))
    inc = os.path.join(src, 'include')
    headers = [os.path.join(inc, h) for h in sorted(os.listdir(inc))] if os.path.isdir(inc) else []
    headers += [os.path.join(TC, 'BC30', 'LIB', o + '.OBJ') for o in objects]
    lines = ['BCC -c -DBC30 %s -IINCLUDE %s' % (switches(path(f)), os.path.basename(path(f))) for f in files]
    lines.append('TLINK /c /m LIB\\C0%s %s,%s,%s,LIB\\C%s' % (model.upper(), ' '.join(list(files) + list(objects)), name, name,
                                                         MODELS.get(model, model).upper()))
    made = run(where, model, [path(f) for f in files], lines, [name + '.EXE', name + '.MAP'], headers=headers, **lib)
    return 0 if compare(name + '.EXE', made[name + '.EXE'], os.path.join(TC, 'BC30', place, name + '.EXE'), sha) else 1
