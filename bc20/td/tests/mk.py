"""Compile a test program of programs/ with Borland C++ 2.0, symbols for the debugger included (-v), small model.

    python3 mk.py [-o OUT] NAME...      NAME.EXE goes to OUT, ../build/tests/programs without -o

TWO is made of TWO.C and MORE.C, each other one of one file."""
import os, sys
import rundos
HERE = rundos.HERE
OUT = os.path.join(HERE, '..', 'build', 'tests', 'programs')
SOURCES = {'TWO': ('TWO.C', 'MORE.C')}
LIBRARY = ('C0S.OBJ', 'CS.LIB', 'EMU.LIB', 'MATHS.LIB')


def sources(name):
    return [os.path.join(HERE, 'programs', f) for f in SOURCES.get(name, (name + '.C',))]


def build(names, out=OUT):
    tools = os.path.join(rundos.qemudos.ROOT, 'toolchains', 'BC20')
    files = [(os.path.join(tools, d), d) for d in ('BIN', 'INCLUDE')] + [(os.path.join(tools, 'LIB', f), 'LIB/' + f) for f in LIBRARY]
    files += [(p, os.path.basename(p)) for n in names for p in sources(n)]
    os.makedirs(out, exist_ok=True)
    with rundos.Dos(os.path.join(out, 'work'), files) as d:
        for n in names:
            d.type('CLS\nBCC -v -ms -IINCLUDE -LLIB %s\n' % ' '.join(os.path.basename(p) for p in sources(n)))
            d.wait(r'Available memory \d+\s+C:\\>', 90)
        d.exit()
        for n in names:
            exe = d.get(n + '.EXE')
            if not exe: sys.exit('mk: %s was not made' % n)
            with open(os.path.join(out, n + '.EXE'), 'wb') as f: f.write(exe)


if __name__ == '__main__':
    a = sys.argv[1:]
    out = a[1] if a[:1] == ['-o'] else OUT
    names = a[2:] if a[:1] == ['-o'] else a
    if not names: sys.exit(__doc__)
    build(names, out)
