"""Build TD286.EXE and compare it with Borland's.

    ../../.venv/bin/python tools/make286.py [--bc30] [--objects]

1. tools/linkreal.py makes TD286L.EXE, the real-mode part, and tools/link.py TD286.XP, the debugger. Both from source.
2. The protected-mode driver and the kernel are programs of A.I. Architects', not Borland's, and there is no source for them here. They are
   cut from your own copy of TD286.EXE while the build runs, and only build/ gets them.
3. The four parts, one behind the other, are build/TD286.EXE. TD286L.EXE has the places of the other three behind its header, at 600h
   (400h in Borland C++ 3.0's).

Exit status 0 when all bytes are equal. --objects links the objects of the last run again.
--bc30: the TD286.EXE of Borland C++ 3.0; build/ is then ../../bc30/td286/build."""
import hashlib, os, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, '..', 'td', 'tools')]
import image

BC30 = '--bc30' in sys.argv
PROGRAM = image.PROGRAMS['td286bc30' if BC30 else 'td286']
BUILD = os.path.join(PROGRAM.home, 'build')
RECORD = 0x400 if BC30 else 0x600                   # where TD286L.EXE's header ends

PARTS = [('linkreal.py', os.path.join('real', 'TD286L.EXE')), ('link.py', os.path.join('program', 'out', 'TD286.XP'))]


def places(d):
    """{part: (first byte, the next part's)}, from the record behind the header"""
    kernel, driver, debugger = struct.unpack_from('<3I', d, RECORD + 4)
    if d[RECORD:RECORD + 4] != b'AI\0\0' or not driver < kernel < debugger < len(d): sys.exit('no record AI at %Xh' % RECORD)
    return {'TD286L': (0, driver), 'driver': (driver, kernel), 'kernel': (kernel, debugger), 'debugger': (debugger, len(d))}


def main():
    program = PROGRAM; d = open(program.exe, 'rb').read(); bad = 0
    if hashlib.sha256(d).hexdigest() != program.sha: sys.exit('%s is not the TD286.EXE of Borland C++ %s' % (program.exe, '3.0' if BC30 else '2.0'))
    runs = [subprocess.Popen([sys.executable, os.path.join(R, 'tools', tool), *sys.argv[1:]], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            for tool, _ in PARTS]                               # at the same time: they use different directories
    for run in runs: print(run.communicate()[0], end=''); bad |= run.returncode
    real, debugger = (open(os.path.join(BUILD, f), 'rb').read() for _, f in PARTS); at = places(d)
    # the record in the file that is made: the parts as long as they are now
    driver, kernel = (d[slice(*at[n])] for n in ('driver', 'kernel')); real = bytearray(real); n = len(real)
    struct.pack_into('<3I', real, RECORD + 4, n + len(driver), n, n + len(driver) + len(kernel))
    made = bytes(real) + driver + kernel + debugger
    open(os.path.join(BUILD, 'TD286.EXE'), 'wb').write(made)
    source = len(real) + len(debugger)
    if made == d and not bad:
        print('TD286.EXE%s: byte-identical to the original (%d bytes, SHA-256 %s); %d bytes from source, %d of the driver and the kernel taken over'
              % (' of Borland C++ 3.0' * BC30, len(made), hashlib.sha256(made).hexdigest(), source, len(driver) + len(kernel)))
        return 0
    for name, (a, b) in at.items():
        l = sum(x != y for x, y in zip(made[a:b], d[a:b])) + abs(len(made[a:b]) - (b - a))
        if l: print('%s: %d bytes differ' % (name, l))
    print('TD286.EXE: DIFFERENT, %d bytes, and %d in the original' % (len(made), len(d)))
    return 1


if __name__ == '__main__':
    sys.exit(main())
