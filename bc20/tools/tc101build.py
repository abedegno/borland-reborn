"""Builds a program of Turbo C++ 1.01 whose source it shares with Borland C++ 2.0's, and compares it
with Borland's file. Used by the tools/build.py of the small programs."""
import hashlib, os, re, shutil, sys
import padlib

TC = os.path.join(padlib.ROOT, 'toolchains')


def switches(path):
    """the switches of a file: its opts101: line, or its opts: line"""
    text = open(path, encoding='latin1').read()
    m = re.search(r'/\* opts101: (.*?) \*/', text) or re.search(r'/\* opts: (.*?) \*/', text)
    return m[1] if m else ''


def build(where, name, files, sha, compiler='TC101', startup=('TC101', 'C0L.OBJ'), library=('TC101', 'CL.LIB'),
          tlink='TC101', header=None):
    """compiles src/FILE.C of the directory where, in the order of the link, and links them as name"""
    out = os.path.join(where, 'build', 'tc101')
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    src = os.path.join(where, 'src')

    def source(f):
        """a file of 1.01's own stands in src/tc101"""
        own = os.path.join(src, 'tc101', f + '.C')
        return own if os.path.exists(own) else os.path.join(src, f + '.C')
    original = os.path.join(TC, 'TC101', 'BIN', name + '.EXE')
    if not os.path.exists(original):
        sys.exit('no toolchains/TC101: run scripts/setup-toolchains.py with --tc101 (docs/SETUP.md)')
    include = os.path.join(TC, compiler, 'INCLUDE')
    put = [(os.path.join(TC, compiler, 'BIN', 'TCC.EXE'), 'TCC.EXE'), (include, 'INCLUDE'),
           (os.path.join(TC, tlink, 'BIN', 'TLINK.EXE'), 'TLINK.EXE'),
           (os.path.join(TC, startup[0], 'LIB', startup[1]), startup[1]),
           (os.path.join(TC, library[0], 'LIB', library[1]), library[1])]
    inc = os.path.join(src, 'include')
    sources = [(os.path.join(inc, h), h) for h in sorted(os.listdir(inc)) if h.endswith('.H')]
    sources += [(source(f), f + '.C') for f in files]
    os.makedirs(os.path.join(out, 'src'))
    for path, n in sources:         # Turbo C 2.0 needs CR LF
        with open(os.path.join(out, 'src', n), 'wb') as f:
            f.write(open(path, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n'))
        put.append((os.path.join(out, 'src', n), n))
    with open(os.path.join(out, 'LINK.RSP'), 'w', newline='\r\n') as f:
        f.write(' +\n'.join([startup[1]] + [n + '.OBJ' for n in files]) + '\n%s.EXE\n%s.MAP\n%s\n' % (name, name, library[1]))
    put.append((os.path.join(out, 'LINK.RSP'), 'LINK.RSP'))
    lines = ['TCC -c %s -DTC101 -IINCLUDE %s.C' % (switches(source(f)), f) for f in files]
    lines.append('TLINK /c /m /s @LINK.RSP')
    rc, log = padlib.dosrun(os.path.join(out, 'out'), put, lines, [name + '.EXE', name + '.MAP'] + [f + '.OBJ' for f in files])
    ours = padlib.read(os.path.join(out, 'out', name + '.EXE'))
    if ours is None:
        print(log)
        sys.exit('%s.EXE of Turbo C++ 1.01: the build failed' % name)
    if header:
        ours = header(ours)
        open(os.path.join(out, 'out', name + '.EXE'), 'wb').write(ours)
    theirs = padlib.read(original)
    digest = lambda d: hashlib.sha256(d).hexdigest()
    if digest(theirs) != sha:
        print('note: %s is not the expected file (SHA-256 %s)' % (original, digest(theirs)))
    if ours == theirs:
        print('%s.EXE of Turbo C++ 1.01: byte-identical to the original (SHA-256 %s)' % (name, digest(ours)))
        return 0
    print('%s.EXE of Turbo C++ 1.01: differs from the original (%d bytes, the original has %d)' % (name, len(ours), len(theirs)))
    return 1
