"""Which compiler and which switches? Compile every source with others and count the segments that still match.

    ../../.venv/bin/python tools/evidence.py > map/compiler.tsv

One row for each compiler and set of switches: how many of the sources give a segment that is equal, and which do not.
Works in build/evidence."""
import glob, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tdstrip', 'tools')]
import image
import library as lib

R = image.R
E = os.path.join(R, 'build', 'evidence')
USED = '-mm -O -d -Y'
CASES = [('changed TC++ 1.00', 'TCC.EXE', None, USED)] + \
        [('changed TC++ 1.00', 'TCC.EXE', None, o) for o in ('-mm -O -d', '-mm -d -Y', '-mm -O -Y', '-mm -O -d -Y -r-', '-mm -O -d -Y -G', '-mm -O -d -Y -Z', '-mm -O -d -Y -a', '-mm -O -d -Y -N', '-mm -O -d -Y -v', '-mm -O -d -Y -1', '-ml -O -d -Y', '-mm -O -d -Y -K')] + \
        [('TC++ 1.00', 'TCC.EXE', 'TC100', USED), ('TC++ 1.01', 'TCC.EXE', 'TC101', USED), ('BC++ 2.0', 'BCC.EXE', 'BC20', USED),
         ('BC++ 2.0', 'BCC.EXE', 'BC20', '-mm -O -d'), ('TC 2.01', 'TCC.EXE', 'TC201', '-mm -O -d')]


def case(n):
    name, exe, box, opts = CASES[n]
    d = os.path.join(E, '%02d' % n)
    shutil.rmtree(d, ignore_errors=True)
    shutil.copytree(os.path.join(R, 'build', 'toolchain'), os.path.join(d, 'toolchain'))
    if box:
        os.remove(os.path.join(d, 'toolchain', 'TCC.EXE'))
        for f in glob.glob(os.path.join(os.path.dirname(lib.tool(box, exe)), '*')):
            if os.path.basename(f).upper() in (exe, 'TKERNEL.EXE'):
                shutil.copy(f, os.path.join(d, 'toolchain', os.path.basename(f).upper()))
    # its own profile, for the name of the compiler
    shutil.copytree(os.path.join(R, 'profile'), os.path.join(d, 'profile'))
    p = os.path.join(d, 'profile', 'profile.toml')
    t = open(p).read().replace('command = "TCC ', 'command = "%s ' % exe[:-4])
    if box == 'TC201':
        t = t.replace('-TjNOSMART ', '')        # it does not know the switch
    open(p, 'w').write(t)
    t = open(os.path.join(R, 'exhume.toml')).read()
    here = os.path.relpath(d, R)
    for a, b in (('root = "."', 'root = "../../.."'), ('src = "src"', 'src = "%s/src"' % here), ('build = "build/obj"', 'build = "%s/obj"' % here),
                 ('"build/toolchain"', '"%s/toolchain"' % here), ('bc20/td/profile', 'bc20/td/%s/profile' % here)):
        assert a in t, a
        t = t.replace(a, b)
    open(os.path.join(d, 'exhume.toml'), 'w').write(t)
    shutil.copytree(os.path.join(R, 'src'), os.path.join(d, 'src'))
    if box == 'TC201':                          # it wants CR and LF, and has its own headers
        shutil.copytree(os.path.join(lib.TC, box, 'INCLUDE'), os.path.join(d, 'toolchain'), dirs_exist_ok=True)
        for f in glob.glob(os.path.join(d, 'src', '**', '*.[CH]'), recursive=True):
            x = open(f, 'rb').read().replace(b'\r', b'').replace(b'\n', b'\r\n')
            open(f, 'wb').write(x)
    bad = []
    files = sorted(glob.glob(os.path.join(d, 'src', '**', '*.C'), recursive=True))
    for f in files:
        t = open(f, newline='').read()
        open(f, 'w', newline='').write(re.sub(r'/\* opts:.*?\*/', '/* opts: %s */' % opts, t))
        r = subprocess.run([sys.executable, os.path.join(R, '..', '..', 'exhume', 'tools', 'match.py'), f, '--config', os.path.join(d, 'exhume.toml')], capture_output=True, text=True)
        if 'WHOLE SEGMENT MATCHES' not in r.stdout:
            m = re.search(r'(\d+)/(\d+) bytes', r.stdout)
            bad.append(os.path.basename(f)[:-2] + ('' if m else ' (did not compile)'))
    return '%s\t%s\t%d of %d\t%s' % (name, opts, len(files) - len(bad), len(files), ', '.join(bad))


if __name__ == '__main__':
    if sys.argv[1:]:
        sys.exit(__doc__)
    print('# compiler\tswitches\tequal segments\tdifferent')
    with ThreadPoolExecutor(3) as pool:
        for row in pool.map(case, range(len(CASES))):
            print(row, flush=True)
