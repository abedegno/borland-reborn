"""Link TD286L, the real-mode program in front of TD286.EXE, from src/ and rtl/, and compare it with Borland's.

    ../../.venv/bin/python tools/linkreal.py [--bc30] [--objects] [-v]

The sources with a line `td286l:' are compiled or assembled as tools/real286.py does it, the library as tools/library.py --real. TLINK 3.0
of Turbo C++ 1.00 links them. A tool of A.I. Architects' then made the header 200h bytes longer: at 600h it has the letters AI and the
places of the kernel, the driver and the debugger in the file. finish() does that. The result, in build/real/TD286L.EXE, is compared with the
first 57AAh bytes of TD286.EXE. Exit status 0 when all are equal. --objects links the objects of the last run again; -v shows the map's
segments. --bc30: the part of Borland C++ 3.0's TD286.EXE, 51ECh bytes, which that version's TLINK linked; the record is at 400h there."""
import os, re, shutil, struct, subprocess, sys

arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
BC30 = '--bc30' in arguments
if BC30: arguments.remove('--bc30')
import link
if BC30: sys.argv.append('--bc30')
import real286
import library
from asm286 import directive

R, B = real286.R, os.path.join(real286.asm286.HOME, 'build', 'real')
link.OBJ, link.OUT = os.path.join(B, 'obj'), os.path.join(B, 'out')
RECORD, HEADER = (0x400, 0x600) if BC30 else (0x600, 0x800)
if BC30: link.LINKER = 'BC30'
REAL = [n for n, _ in library.REAL if not BC30 or n not in library.REAL30_WITHOUT]


def sources():
    f = [f for f in real286.image.sources_in(os.path.join(R, 'src')) if directive(f, real286.WORD)]
    return sorted(f, key=lambda f: (int(directive(f, real286.WORD), 16), int(directive(f, real286.WORD + ' part').split('-')[0], 16)))


stem = lambda f: os.path.splitext(os.path.basename(f))[0].upper()


def compile_all(files):
    shutil.rmtree(B, ignore_errors=True); os.makedirs(link.OBJ)
    for f in files:
        o, said = real286.compile(f, os.path.join(B, 'c', stem(f)))
        if not o or re.search(r'\*\*?(Error|Fatal)', said): sys.exit(stem(f) + ' does not compile\n' + said)
        shutil.copy(o, os.path.join(link.OBJ, stem(f) + '.OBJ'))
    names = REAL + link.HEAPLEN + link.LIBRARY_DATA; out = os.path.join(B, 'rtl'); library.compile(names, out, option=' -DTD286L')
    for n in names: shutil.copy(os.path.join(out, 'box', n + '.OBJ'), os.path.join(link.OBJ, 'L_' + n + '.OBJ'))


# The helpers of the start-up segment came from the library. TLINK keeps a program's relocations in the order of its modules, so they show
# where in the list each stood: in front of which module. LLSH and SCOPY have none, and stand here with SPAWN
HELPERS = {'SETARGS': 'MALLOC', 'SETENVP': 'MALLOC', 'NOFLOAT': 'FFLUSH', 'LLSH': 'STPCPY', 'SCOPY': 'STPCPY', 'SPAWN': 'STPCPY'}


def order(files):
    """all modules as TLINK gets them"""
    names = [stem(f) for f in files]; own = [n for n in names if n not in HELPERS]; lib = []
    for n in REAL:
        lib += [h for h in names if HELPERS.get(h) == n]
        if n == 'ATEXIT': lib += ['L_' + x for x in link.HEAPLEN]
        lib.append('L_' + n)
        if n == 'ATEXIT': lib += ['L_' + x for x in link.LIBRARY_DATA]
    return own + lib


def finish(exe, places):
    """TLINK's program with the longer header and its record; PLACES: of the kernel, the driver and the debugger"""
    size = struct.unpack_from('<H', exe, 8)[0] * 16
    head = bytearray(exe[:size].ljust(HEADER, b'\0')); body = exe[size:]
    struct.pack_into('<2s2x3I', head, RECORD, b'AI', *places); total = len(head) + len(body)
    struct.pack_into('<2H', head, 2, total % 512, (total + 511) // 512); struct.pack_into('<H', head, 8, HEADER // 16)
    return bytes(head) + body


def main():
    a = list(arguments); files = sources()
    if '--objects' not in a: compile_all(files)
    exe, text = link.tlink(order(files))
    if '-v' in a:
        for s in link.segments(text): print('%06X %05X %s %s' % s)
    real = real286.Real(); d = open(real286.image.PROGRAMS[real286.PROGRAM].exe, 'rb').read()[:real.size]
    made = finish(exe, struct.unpack_from('<3I', d, RECORD + 4))
    open(os.path.join(B, 'TD286L.EXE'), 'wb').write(made)
    differ = lambda x: [i for i in range(max(len(x), len(d))) if x[i:i + 1] != d[i:i + 1]]
    l = differ(made); at = lambda i: 'header %03X' % i if i < HEADER else next('%04X:%04X' % (s.para, i - HEADER - s.para * 16) for s in reversed(real.segs) if s.para * 16 <= i - HEADER)
    runs = []
    for i in l:
        if runs and i - runs[-1][1] < 4: runs[-1][1] = i
        else: runs.append([i, i])
    for f, e in runs[:40]: print('%s  %s, and %s here' % (at(f), d[f:e + 1][:16].hex(' '), made[f:e + 1][:16].hex(' ')))
    byte = bytearray(made); byte[next(i for i in range(0x3000, len(d)) if i not in set(l))] ^= 1
    right = len(differ(bytes(byte))) == len(l) + 1
    print('control: %s' % ('right' if right else 'WRONG, a changed byte was not found'))
    print('%s: TD286L, %d bytes%s' % ('DIFFERENT' if l else 'EQUAL', len(made), ', %d differ' % len(l) if l else ''))
    return bool(l) or not right


if __name__ == '__main__':
    sys.exit(main())
