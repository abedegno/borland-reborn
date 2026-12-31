"""Build Borland C++ 2.0's, 3.0's or Turbo C++ 1.01's libraries from lib/ with the original tools and compare
each .LIB file with Borland's, byte for byte.

    ../../.venv/bin/python tools/build.py [bc30 | tc101] [CS MATHL EMU STARTUP ...] [-j N]

1. Every source of the libraries asked for (default: all) is compiled or assembled in the models it
   is in, as tools/libmatch.py does (its text says how), and each module is compared with Borland's.
2. TLIB puts each library's modules together, in the order Borland's file has them.
3. STARTUP: the start-up objects C0*.OBJ come from the source Borland ships (STARTUP/C0.ASM and
   C0D.ASM), assembled with the commands in Borland's BUILD-C0.BAT; WILDARGS.OBJ from lib/startup.
4. SHA-256 against toolchains/BC20/LIB, BC30/LIB or TC101/LIB. The libraries stay in build/libs/, libs30/ or libs101/. OVERLAY.LIB and
   GRAPHICS.LIB have modules whose object files are arranged differently (libmatch's SAME LINK);
   they are reported as such, and count as right when nothing else differs. Exit status 0 when
   all are right."""
import argparse, hashlib, os, re, shutil, sys
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import libmatch as lm
import classlib

OUT = os.path.join(lm.R, 'build', 'libs')
LIBRARIES = [k + m for k in ('C', 'MATH', 'OLDSTRM') for m in 'SCMLH'] + ['CWIN' + m for m in 'SCML'] + ['EMU', 'FP87', 'OVERLAY', 'GRAPHICS']
STARTUP = 'STARTUP'
# TLIB's switches: /0 leaves the comment records out, /E adds the extended dictionary, /C: names
# differ in case
SWITCHES = {'CWIN': '/0', 'C': '/0 /C', 'OLDSTRM': '/0 /C', 'OVERLAY': '/C'}
WINDOWS_30 = [k + m for k in ('CW', 'MATHW') for m in 'SCML']
DLL_30 = 'CRTLDLL'            # for programs that use the library as a DLL
CLASSES_30 = [k + 'S' for k in classlib.KINDS] + classlib.DLLS      # from Borland's own source
SWITCHES_30 = {k: '/0 /C' for k in ('MATH', 'CW', 'MATHW', DLL_30)}
DEFAULT = '/0 /C /E'
# FP87.LIB is EMU.LIB with other start-up and no emulator: it has these modules of it
FROM_EMU = ['EMU087', 'E87TRAP', 'PROTFLAG', 'DEFLT87']


def kind(name):
    return re.sub(r'(CW|MATHW|C|MATH|OLDSTRM|CWIN)[SCMLH]$', r'\1', name)


def put_together(name, modules, commented=(), imports=()):
    """the .LIB file of [(module name, bytes)], or None. COMMENTED are the last modules, whose comment records stay in;
    IMPORTS are those of IMPLIB's library IMPORTS.LIB, which is added after the first ones"""
    w = os.path.join(OUT, name + '_work')
    src = w + '_in'
    for d in (w, src): shutil.rmtree(d, ignore_errors=True)
    os.makedirs(src)
    files = []
    modules = [(n, d) for n, d in modules if n not in imports or n == 'WEP']     # the compiled WEP is replaced
    for n, d in modules:
        p = os.path.join(src, n + '.OBJ')
        open(p, 'wb').write(d)
        files.append((p, n + '.OBJ'))
    lib = name + '.LIB'
    switches = (SWITCHES_30 if lm.NEW else {}).get(kind(name)) or SWITCHES.get(kind(name), DEFAULT)
    lines = []
    for rsp, sw, names in (('MODULES.RSP', switches, [n for n, _ in modules if n not in commented]),
                           ('LAST.RSP', switches.replace('/0', ''), [n for n, _ in modules if n in commented])):
        if not names: continue
        p = os.path.join(src, rsp)
        open(p, 'w', newline='').write(' &\r\n'.join('+' + n for n in names) + '\r\n')
        files.append((p, rsp))
        lines.append('TLIB %s %s @%s' % (sw, lib, rsp))
        if imports and rsp == 'MODULES.RSP':
            files.append((os.path.join(OUT, 'IMPORTS.LIB'), 'IMPORTS.LIB'))
            lines.append('TLIB %s %s -+IMPORTS.LIB' % (sw, lib))
    tlib = os.path.join(lm.TC, 'BIN', 'TLIB.EXE') if lm.NEW else os.path.join(lm.TC, 'BIN')
    lm.padlib.dosrun(w, files, lines, [lib], stage=[tlib], timeout=100)
    d = lm.padlib.read(os.path.join(w, lib))
    if d is not None: open(os.path.join(OUT, lib), 'wb').write(d)
    for x in (w, src): shutil.rmtree(x, ignore_errors=True)
    return d


def dll_imports():
    """the import modules that IMPLIB makes for BC30RTL.DLL, the run-time library as a DLL: {name: bytes}"""
    w = os.path.join(OUT, 'implib_work')
    dll = os.path.join(lm.TC, 'IDE', 'BC30RTL.DLL')
    lm.padlib.dosrun(w, [(dll, 'BC30RTL.DLL')], ['IMPLIB IMPORTS.LIB BC30RTL.DLL'], ['IMPORTS.LIB'], stage=[os.path.join(lm.TC, 'BIN', 'IMPLIB.EXE')], timeout=60)
    made = os.path.join(w, 'IMPORTS.LIB')
    d = dict(lm.rtl.lib_modules(made)) if os.path.exists(made) else {}
    if d: shutil.copy(made, os.path.join(OUT, 'IMPORTS.LIB'))
    shutil.rmtree(w, ignore_errors=True)
    return d


def startup_lines(bat):
    """the assembler commands of Borland's batch file for C0*.OBJ, and the objects they make"""
    lines, outs = [], []
    for l in bat.splitlines():
        m = re.match(r'%TASM% (.*?) (c0[dw]?), %objdir%.(\w+)$', l.strip()) or re.match(r'TASM +(.*?) (C0),(\w+)$', l.strip())
        if m:
            # the objects on 1.01's disks show /M /Q and a small c0, which its batch file does not have
            old = ' /M /Q' if lm.OLD else ''
            lines.append('TASM %s%s %s, %s' % (' '.join(m[1].split()), old, m[2].lower(), m[3]))
            outs.append(m[3].upper() + '.OBJ')
    return lines, outs


def startup():
    """assemble the start-up objects; how many differ"""
    d = os.path.join(lm.TC, 'STARTUP')
    lines, outs = startup_lines(open(os.path.join(d, 'BUILD-C0.BAT'), encoding='latin1').read())
    wild = os.path.join(lm.R, 'lib', 'startup', 'WILDARGS.ASM')
    lines.append('TASM /MX %s%s %s,WILDARGS.OBJ' % (lm.Source(wild).opts, ' /D' + lm.OLD if lm.OLD else '',
                 'wildargs.asm' if lm.NEW else 'WILDARGS.ASM'))        # the object has the name as it was typed
    outs.append('WILDARGS.OBJ')
    w = os.path.join(OUT, 'startup_work')
    lm.padlib.dosrun(w, [(os.path.join(d, f), f) for f in ('C0.ASM', 'C0D.ASM', 'C0W.ASM', 'RULES.ASI') if os.path.exists(os.path.join(d, f))] + [(wild, 'WILDARGS.ASM')],
                     lines, outs, stage=[os.path.join(lm.ROOT, 'toolchains', 'BC20', 'BIN')], timeout=100)      # 1.01 came without TASM
    bad = 0
    for o in outs:
        x, orig = lm.padlib.read(os.path.join(w, o)), lm.padlib.read(os.path.join(lm.TC, 'LIB', o))
        if x is not None: open(os.path.join(OUT, o), 'wb').write(x)
        same = x is not None and x == orig
        bad += not same
        print('%s: %s' % (o, 'byte-identical to the original (SHA-256 %s)' % hashlib.sha256(x).hexdigest() if same else
                          'did not assemble' if x is None else 'differs from the original'))
    shutil.rmtree(w, ignore_errors=True)
    return bad


def main():
    global OUT, LIBRARIES
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('libraries', nargs='*', default=LIBRARIES + [STARTUP])
    ap.add_argument('-j', '--jobs', type=int, default=6)
    a = ap.parse_args()
    names = [n.upper() for n in a.libraries]
    if 'TC101' in names:
        lm.old_version()
        OUT = os.path.join(lm.R, 'build', 'libs101')
        LIBRARIES = [n for n in LIBRARIES if not n.startswith('CWIN')]
        names = [n for n in names if n != 'TC101'] or LIBRARIES + [STARTUP]
    if 'BC30' in names:
        lm.new_version()
        OUT = os.path.join(lm.R, 'build', 'libs30')
        LIBRARIES = [n for n in LIBRARIES if not n.startswith(('CWIN', 'OLDSTRM'))] + WINDOWS_30 + [DLL_30]
        names = [n for n in names if n != 'BC30'] or LIBRARIES + [STARTUP] + CLASSES_30
    if set(names) - set(LIBRARIES + [STARTUP] + (CLASSES_30 if lm.NEW else [])): ap.error('choose from ' + ' '.join(LIBRARIES + [STARTUP]))
    if not os.path.isdir(os.path.join(lm.TC, 'LIB')):
        sys.exit('no toolchains/%s: run scripts/setup-toolchains.py (docs/SETUP.md)' % os.path.basename(lm.TC))
    os.makedirs(OUT, exist_ok=True)
    bad = startup() if STARTUP in names else 0
    names = [n for n in names if n != STARTUP]
    classes = [n for n in names if n in CLASSES_30]
    if classes: bad += classlib.check(classes, a.jobs)
    names = [n for n in names if n not in classes]
    if not names: return 1 if bad else 0
    sources = lm.sources_of(lm.all_sources(), None, False if lm.NEW else None)
    if set(names) & set(WINDOWS_30): sources += lm.sources_of(lm.all_sources(True), None, True)
    if DLL_30 in names:
        # a WEP was compiled for it and then replaced by the DLL's: what is left of it is still in the file
        wep = [p for p in lm.all_sources(True) if os.path.basename(p) == 'WEP.C']
        sources += lm.sources_of(lm.all_sources('dll') + wep, None, 'dll')
    sources = [s for s in sources
               if any(s.library(m) in names for m in s.models) or 'FP87' in names and s.module in FROM_EMU]
    work = os.path.join(lm.WORK, 'b%d' % os.getpid())
    result, built, logs = lm.match(sources, 'scmlh', a.jobs, work)
    shutil.rmtree(work, ignore_errors=True)
    ours = {(s.library(m), s.module): d for (s, m), d in built.items()}
    old_wep = ours.get((DLL_30, 'WEP'))
    if DLL_30 in names:
        ours.update(((DLL_30, n), d) for n, d in dll_imports().items())
        for s in sources:
            if (s.library('l'), s.module) == (DLL_30, 'WEP'): result[s] = {}
    for n in FROM_EMU: ours['FP87', n] = ours.get(('EMU', n))
    wrong = {(s.library(m), s.module): w for s in sources for m, w in result[s].items() if w}
    alike = {(l, n) for l, n in wrong if ours.get((l, n)) and n in lm.library(l) and lm.same_link(ours[l, n], lm.library(l)[n])}

    commented = {(s.library(m), s.module) for s in sources if s.comments for m in s.models}

    def one(name):
        order = list(lm.library(name))
        lost = [n for n in order if ours.get((name, n)) is None]
        if lost: return name, 'no module %s' % ', '.join(lost[:8]), None
        return name, '', put_together(name, [(n, old_wep if (name, n) == (DLL_30, 'WEP') else ours[name, n]) for n in order], [n for n in order if (name, n) in commented],
                                      [n for n in order if name == DLL_30 and lm.imports(ours[name, n])])
    with ThreadPoolExecutor(a.jobs) as pool:
        for name, why, d in pool.map(one, names):
            orig = lm.padlib.read(os.path.join(lm.TC, 'LIB', name + '.LIB'))
            same = d == orig
            other = [n for l, n in wrong if l == name]
            links = d is not None and not same and other and all((name, n) in alike for n in other)
            bad += not (same or links)
            if links:
                print('%s.LIB: links the same as the original; %d of %d modules are byte-identical, and in %s only the object files are arranged differently'
                      % (name, len(lm.library(name)) - len(other), len(lm.library(name)), ', '.join(other)))
            elif same:
                print('%s.LIB: byte-identical to the original, %d modules (SHA-256 %s)' % (name, len(lm.library(name)), hashlib.sha256(d).hexdigest()))
            else:
                w = ['%s (%s)' % (n, t) for (l, n), t in wrong.items() if l == name]
                print('%s.LIB: %s' % (name, why or ('TLIB made nothing' if d is None else 'differs from the original: %d bytes, not %d; %s'
                                                    % (len(d), len(orig), '; '.join(w[:5]) or 'every module is right, the file around them is not'))))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
