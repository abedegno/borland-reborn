"""Build BC30RTL.DLL of Borland C++ 3.0, the run-time library as a Windows DLL, and compare it with Borland's.

    ../../.venv/bin/python tools/rtldll.py [-j N]

1. Every module of lib/dll/MODULES.LST is compiled or assembled for the DLL (tools/libmatch.py says with what), under the
   name and with the time that Borland's source had (lib/dll/SOURCES.LST).
2. TLINK 5.0 links them in that order, with Borland's start-up object C0DL.OBJ and the libraries CRTLDLL, CWL, MATHWL and
   IMPORT. All but IMPORT.LIB are what tools/build.py bc30 makes, byte for byte.
3. The DLL, build/rtldll/BC30RTL.DLL, is compared with toolchains/BC30/IDE's. Exit status 0 when it is identical. The last
   quarter of it is debugging information, which Borland left in: when only that differs, the report says so, and the exit
   status is 1, too."""
import argparse, hashlib, os, re, shutil, struct, sys, time
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import libmatch as lm

NAME = 'BC30RTL'
OUT = os.path.join(lm.R, 'build', 'rtldll')
DLL_SOURCES = os.path.join(lm.R, 'lib', 'dll')
HEADER = '..\\RTLINC\\INSTDATA.H'        # the only header with code that is not expanded in line: its lines are in the DLL, too
DEFINES = '-D_RTLDLL -D_BUILDRTLDLL'
SWITCHES = '/c /C /v /Twd /s'
DEFINITIONS = """LIBRARY %s
DESCRIPTION 'Runtime Library for BC++'
EXETYPE WINDOWS
CODE LOADONCALL MOVEABLE DISCARDABLE
DATA LOADONCALL MOVEABLE SINGLE
HEAPSIZE 4096
""" % NAME
DEBUG_INFORMATION = b'NB02'             # TLINK puts this before it, at a paragraph's beginning


def module_names():
    return [n for l in open(os.path.join(DLL_SOURCES, 'MODULES.LST')) if l[0] != ';' for n in l.split()]


def sources(names):
    """the source of each module"""
    found = {s.module: s for s in (lm.Source(p, None, 'rtldll') for p in lm.all_sources(True) if not p.upper().endswith('.LST'))}
    for f in os.listdir(DLL_SOURCES):
        if f.upper().endswith(('.C', '.CPP')):
            s = lm.Source(os.path.join(DLL_SOURCES, f), None, 'rtldll')
            found[s.module] = s
    lost = [n for n in names if n not in found]
    if lost: sys.exit('no source for ' + ', '.join(lost))
    return [found[n] for n in names]


def borlands_names():
    """{module: (the source's name on the command line, its time or '')}, and the time of INSTDATA.H"""
    rows = [l.split(None, 2) for l in open(os.path.join(DLL_SOURCES, 'SOURCES.LST')) if l[0] != ';']
    called = {r[0]: (r[1], r[2].strip() if len(r) > 2 else '') for r in rows}
    return called, ' '.join(called.pop(HEADER))


def dos_copy(path, to, when=''):
    """a copy with DOS's line ends, which 3.0's BCC needs, and the file's time"""
    os.makedirs(os.path.dirname(to), exist_ok=True)
    open(to, 'wb').write(open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n'))
    if when:
        t = time.mktime(time.strptime(when, '%Y-%m-%d %H:%M:%S'))
        os.utime(to, (t, t))
    return to


def compile_some(job):
    """compiles [(source, its name for BCC)] in one DOS session, in a directory beside RTLINC and INCLUDE, as Borland
    did: the names and the times are in the object files. {module: bytes or None}, and what the compiler says"""
    number, batch, called, header_time = job
    work, made = os.path.join(OUT, 'compile%d' % number), os.path.join(OUT, 'in%d' % number)
    for d in (work, made): shutil.rmtree(d, ignore_errors=True)
    files = [(os.path.join(lm.TC, 'INCLUDE'), 'INCLUDE')]
    headers = os.path.join(lm.R, 'lib', 'include')
    for f in sorted(os.listdir(headers)):
        if not f.startswith('.'):
            to = os.path.join(made, 'RTLINC', f.upper())
            files.append((dos_copy(os.path.join(headers, f), to, header_time if f == 'INSTDATA.H' else ''), 'RTLINC/' + f.upper()))
    settings = os.path.join(made, 'TURBOC.CFG')         # what all have; a command line of DOS has room for 127 characters
    open(settings, 'w', newline='').write('\r\n'.join(('-c -ml -zC_TEXT -DBC30 ' + DEFINES, '-I..\\RTLINC', '-I..\\INCLUDE', '')))
    files.append((settings, 'RTL/TURBOC.CFG'))
    lines = ['PATH C:\\', 'CD RTL']
    for s in batch:
        name, when = called[s.module]
        files.append((dos_copy(s.path, os.path.join(made, name.upper()), when), 'RTL/' + name.upper()))
        for f in re.findall(r'^\s*#include\s+"([\w.]+)"', open(s.path, encoding='latin1').read(), re.M):       # 2.0's source, changed
            here = os.path.dirname(s.path)
            p = next((q for q in (os.path.join(here, f), os.path.join(here, '..', f)) if os.path.exists(q)), None)
            if p: files.append((dos_copy(p, os.path.join(made, 'WITH', f.upper())), 'RTL/' + f.upper()))
        lines.append('BCC %s -o%s.OBJ %s >> ..\\BCC.TXT' % (s.opts.replace(DEFINES, '').strip(), s.module, name))
    stage = [os.path.join(lm.TC, 'BIN', f) for f in ['BCC.EXE', 'TASM.EXE'] + lm.EXTENDER]
    lm.padlib.dosrun(work, files, lines, ['RTL/%s.OBJ' % s.module for s in batch] + ['BCC.TXT'], stage=stage, timeout=60 + 3 * len(lines), retries=1)
    found = {f.upper(): os.path.join(d, f) for d, _, fs in os.walk(work) for f in fs}
    read = lambda f: lm.padlib.read(found[f]) if f in found else None
    result = {s.module: read(s.module + '.OBJ') for s in batch}, (read('BCC.TXT') or b'').decode('latin1')
    for d in (work, made): shutil.rmtree(d, ignore_errors=True)
    return result


def compile_all(todo, jobs):
    """{module: object file} of the sources"""
    called, header_time = borlands_names()
    batches = []                # a name is once in a batch: FSTRTOK's source was called strtok.c, too
    for s in todo:
        if s.ext == '.ASM': continue
        b = next((b for b in batches if len(b) < 12 and all(called[x.module][0] != called[s.module][0] for x in b)), None)
        if b is None: batches.append(b := [])
        b.append(s)
    built, said = {}, []
    with ThreadPoolExecutor(jobs) as pool:
        for objects, log in pool.map(compile_some, [(i, b, called, header_time) for i, b in enumerate(batches)]):
            built.update(objects); said.append(log)
    work = os.path.join(lm.WORK, 'dll%d' % os.getpid())
    _, others, logs = lm.match([s for s in todo if s.ext == '.ASM'], 'l', jobs, work)
    shutil.rmtree(work, ignore_errors=True)
    built.update((s.module, d) for (s, _), d in others.items())
    lost = [s.module for s in todo if built.get(s.module) is None]
    if lost:
        print('\n'.join(l for g in said + logs for l in g.splitlines() if l.startswith(('Error ', 'Fatal', '**')) and 'messages:' not in l)[:3000])
        sys.exit('did not compile: ' + ', '.join(lost))
    return built


def link(objects):
    """the DLL made from [(module name, bytes)], or None, and what TLINK says"""
    made, work = os.path.join(OUT, 'in'), os.path.join(OUT, 'link')
    for d in (made, work): shutil.rmtree(d, ignore_errors=True)
    os.makedirs(made)
    files = []
    def add(name, data):
        p = os.path.join(made, name.replace('\\', '_'))
        open(p, 'wb').write(data)
        files.append((p, name.replace('\\', '/')))
    for n, d in objects: add('O\\%s.OBJ' % n, d)
    text = lambda s: s.replace('\n', '\r\n').encode()
    add(NAME + '.DEF', text(DEFINITIONS))
    add('LINK.RSP', text('C0DL+\n' + '+\n'.join('O\\' + n for n, _ in objects) + '\n%s\n%s\nCRTLDLL CWL MATHWL IMPORT\n%s.DEF\n' % (NAME, NAME, NAME)))
    files += [(os.path.join(lm.TC, 'LIB', f), f) for f in ('C0DL.OBJ', 'CRTLDLL.LIB', 'CWL.LIB', 'MATHWL.LIB', 'IMPORT.LIB')]
    lm.padlib.dosrun(work, files, ['TLINK %s @LINK.RSP > TLINK.TXT' % SWITCHES], [NAME + '.DLL', NAME + '.MAP', 'TLINK.TXT'],
                     stage=[os.path.join(lm.TC, 'BIN', f) for f in ['TLINK.EXE'] + lm.EXTENDER], timeout=100, retries=1)
    return lm.padlib.read(os.path.join(work, NAME + '.DLL')), (lm.padlib.read(os.path.join(work, 'TLINK.TXT')) or b'').decode('latin1')


def loaded(dll):
    """how much of the file Windows uses: what comes before the debugging information"""
    header = struct.unpack_from('<H', dll, 0x3C)[0]
    table, shift = (struct.unpack_from('<H', dll, header + o)[0] for o in (0x22, 0x32))
    end = 0
    for i in range(struct.unpack_from('<H', dll, header + 0x1C)[0]):
        at, size, flags, _ = struct.unpack_from('<4H', dll, header + table + 8 * i)
        end = max(end, (at << shift) + size + (2 + 8 * struct.unpack_from('<H', dll, (at << shift) + size)[0] if flags & 0x100 else 0))
    return end


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('-j', '--jobs', type=int, default=6)
    a = ap.parse_args()
    lm.new_version()
    todo = sources(module_names())
    os.makedirs(OUT, exist_ok=True)
    built = compile_all(todo, a.jobs)
    dll, said = link([(s.module, built[s.module]) for s in todo])
    if dll is None: sys.exit('TLINK made nothing:\n' + said)
    path = os.path.join(OUT, NAME + '.DLL')
    open(path, 'wb').write(dll)
    orig = open(os.path.join(lm.TC, 'IDE', NAME + '.DLL'), 'rb').read()
    if dll == orig:
        print('%s.DLL: byte-identical to the original, %d bytes (SHA-256 %s)' % (NAME, len(dll), hashlib.sha256(dll).hexdigest()))
        return 0
    ours, theirs = loaded(dll), loaded(orig)
    if dll[:ours] == orig[:theirs]:
        print('%s.DLL: all %d bytes that Windows loads are identical to the original; the debugging information behind them is not' % (NAME, theirs))
        return 1
    at = next(i for i, (x, y) in enumerate(zip(dll, orig)) if x != y)
    print('%s.DLL: differs from the original, first at %Xh (%d bytes are loaded, not %d)' % (NAME, at, ours, theirs))
    return 1


if __name__ == '__main__':
    sys.exit(main())
