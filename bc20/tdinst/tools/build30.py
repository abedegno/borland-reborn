"""Build Borland C++ 3.0's TDINST.EXE, TFINST.EXE and TDWINST.EXE from the sources of 2.0's, and compare the whole files with Borland's.

    ../../.venv/bin/python tools/build30.py [tdinst|tfinst|tdwinst] [-v]

1. 3.0's BCC compiles the files of map/sources.tsv with BC30 and INSTALLER defined, TFINST's with PROFILER and TDWINST's with TDWINST too.
   The switches are those of the opts30: line of a file (tfinst30: for one program alone), or of its installer: or opts: line; -Y- -k- -y are added, as for 2.0's.
2. The start-up module is Turbo Debugger's (STARTUP in ../td/tools/link.py), the near heap TDCONVRT's, and the library 2.0's CM.LIB as sold.
3. 3.0's TLINK links them in the order of linkinst.py; TDWINST has TDINST's. -v lists the bytes that differ.

The files here have only a line feed at the end of a line. After a true #if, BCC 3.0 then loses a directive on the next line, so it gets
copies with carriage returns. Exit status 0 when the files are identical."""
import os, re, shutil, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import plain, image, checkinst, linkinst
import link as td_link
sys.path.insert(0, os.path.join(plain.H, '..', 'tools'))
import bc30build, padlib
sys.path.insert(0, os.path.join(plain.H, '..', 'tdstrip', 'tools'))
import library as lib
import importlib.util
_spec = importlib.util.spec_from_file_location('tdstrip_build', os.path.join(plain.H, '..', 'tdstrip', 'tools', 'build.py'))
tdstrip = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(tdstrip)

# program: (macros, order of the link, SHA-256)
PROGRAMS = {
    'tdinst': ('-DINSTALLER', linkinst.ORDER['tdinst'],
               'b004e81270de7b8a3754950549288aa6f204c6d3b69f9e7f84c267fea1c40c8d'),
    'tfinst': ('-DINSTALLER -DPROFILER', linkinst.ORDER['tfinst'],
               'eb2a3da44d947914adb076ec2ff6e2db586093cb8fdb5c5aef18979c4acfe9de'),
    'tdwinst': ('-DINSTALLER -DTDWINST', linkinst.ORDER['tdinst'],
                '6205c411e8dfdec810c21db5b5ba56249906478236209a7ced98903a92250a2d')}
HEAP = os.path.join(plain.H, '..', 'tdconvrt', 'rtl', 'NEARHEAP.ASM')
RULES = ('TC101', 'STARTUP', 'RULES.ASI')


def switches(path, key):
    text = open(path, encoding='latin1').read(2000)
    m = next(m for m in (re.search(r'/\*\s*%s:\s*([^*]+?)\s*\*/' % k, text) for k in (key + '30', 'opts30', 'installer', 'opts')) if m)
    return m[1]


def startup():
    text = lib.startup.source(lib.TC).decode('latin1')
    for old, new, times in td_link.STARTUP:
        n = text.count(old)
        if not n or times and n != times:
            sys.exit('../tdstrip/tools/startup.py has changed: ' + old)
        text = text.replace(old, new)
    return text.encode('latin1')


def headers(key):
    """{name: path}; a later directory wins"""
    td = os.path.join(image.R, 'src', 'include')
    found = {}
    for d in ([checkinst.TPROF_SRC + '/include'] if key == 'tfinst' else []) + [td, os.path.join(plain.H, 'src', 'include')]:
        found.update({h: os.path.join(d, h) for h in os.listdir(d)})
    return found


def run(key, verbose):
    macros, order, sha = PROGRAMS[key]
    tc = lambda *n: os.path.join(lib.TC, *n)
    name = key.upper()
    original = tc('BC30', 'IDE', name + '.EXE')
    if not os.path.exists(original):
        sys.exit('no toolchains/BC30: run scripts/setup-toolchains.py with --bc30 (docs/SETUP.md)')
    b = os.path.join(plain.H, 'build', 'bc30', key)
    shutil.rmtree(b, ignore_errors=True)
    os.makedirs(os.path.join(b, 'src'))
    put = [(tc('BC30', 'INCLUDE'), 'INCLUDE'), (tc(*RULES), 'RULES.ASI'), (tc('BC20', 'LIB', 'CM.LIB'), 'CM.LIB')]

    def text(name, data):
        path = os.path.join(b, 'src', name)
        with open(path, 'wb') as f:
            f.write(data.replace(b'\r\n', b'\n').replace(b'\n', b'\r\n'))
        put.append((path, name))
    read = lambda path: open(path, 'rb').read()
    for h, path in headers(key).items():
        text(h, read(path))
    text('WINOPEN.C', read(image.find_source('WINOPEN.C')))     # WINDOWS.C includes it
    text('C0.ASM', startup())
    text('NEARHEAP.ASM', read(HEAP))
    lines = ['TASM /D__MEDIUM__ /MX /T C0,C0M', 'TASM /jNOSMART %s NEARHEAP' % lib.opts(HEAP)]
    for f in order:
        if f in ('C0M', 'NEARHEAP'):
            continue
        path = next(p for p in (checkinst.place(f + e) for e in ('.C', '.ASM')) if p)
        text(os.path.basename(path), read(path))
        lines.append('TASM /jNOSMART %s %s %s' % (lib.opts(path), macros.replace('-D', '/d'), f) if path.endswith('.ASM') else
                     'BCC -c -TjNOSMART %s -Y- -k- -y -DBC30 %s -IC:\\ -IINCLUDE %s.C' % (switches(path, key), macros, f))
    text('LINK.RSP', ('/m/s/c ' + ' +\n'.join(order) + '\n%s\n%s\nCM\n' % (name, name)).encode())
    lines.append('TLINK @LINK.RSP')
    objects = [f + '.OBJ' for f in order]
    _, _ = padlib.dosrun(os.path.join(b, 'out'), put, lines, [name + '.EXE', name + '.MAP'] + objects,
                         stage=[tc('BC20', 'BIN', 'TASM.EXE')] + [tc('BC30', 'BIN', n) for n in bc30build.NEW if n != 'BCC.EXE'] + [tdstrip.earlier30(b)])
    log = open(os.path.join(b, 'out', 'RUN.LOG'), encoding='latin1').read()
    wrong = [l for l in log.splitlines() if re.search(r'Error|Fatal|^Undefined', l) and not re.search(r'messages:\s+None', l)]
    ours = padlib.read(os.path.join(b, 'out', name + '.EXE'))
    if wrong or ours is None:
        print('\n'.join(wrong[:40]) or log)
        print(name + ' of Borland C++ 3.0: the build failed')
        return 1
    same = bc30build.compare(name + '.EXE', ours, original, sha)
    if verbose and not same:
        theirs = read(original)
        at = [i for i in range(min(len(ours), len(theirs))) if ours[i] != theirs[i]]
        print('%d bytes differ:' % len(at), ' '.join('%X' % i for i in at[:60]))
    return 0 if same else 1


def main(a):
    if set(a) - {*PROGRAMS, '-v'}:
        sys.exit(__doc__)
    return max(run(k, '-v' in a) for k in PROGRAMS if k in a or not set(a) & set(PROGRAMS))


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
