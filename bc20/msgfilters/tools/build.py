"""Build the IDE's four message filters from the source Borland shipped with the product, with the
original tools, and compare them with Borland's.

    python3 tools/build.py          Borland C++ 2.0's
    python3 tools/build.py bc30     Borland C++ 3.0's
    python3 tools/build.py tc101    GREP2MSG and TASM2MSG of Turbo C++ 1.01
    python3 tools/build.py tc100    those of Turbo C++ 1.00

Borland C++ 2.0's:

1. BCC 2.0 compiles and links toolchains/BC20/EXAMPLES/<filter>.C with `-ml -O -G -y`
   (-y, line numbers, stops the compiler merging equal statements across branches, which only
   IMPL2MSG shows; TLINK leaves the numbers out).
2. SHA-256 against toolchains/BC20/IDE. Exit status 0 when all are identical.

Borland C++ 3.0's: the same compiler and switches, 3.0's own examples, and the library of ../tools/bc30build.py.

Turbo C++'s: its own TCC, large model without other switches, compiles its EXAMPLES; the startup module
and the library are Turbo C 2.0's. 1.01's were linked with Turbo C 2.0's TLINK, 1.00's with 1.00's own."""
import hashlib, os, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import padlib

BC20 = os.path.join(padlib.ROOT, 'toolchains', 'BC20')
B = os.path.join(R, 'build', 'link')
FILTERS = ['GREP2MSG', 'IMPL2MSG', 'RC2MSG', 'TASM2MSG']



def build_old(which):
    """the two filters of Turbo C++ 1.01 (tc101) or 1.00 (tc100)"""
    tools = os.path.join(padlib.ROOT, 'toolchains')
    tc, tc20 = os.path.join(tools, which.upper()), os.path.join(tools, 'TC20')
    names = ['GREP2MSG', 'TASM2MSG']
    put = [(os.path.join(tc, 'BIN', 'TCC.EXE'), 'TCC.EXE'), (os.path.join(tc, 'INCLUDE'), 'INCLUDE'),
           (os.path.join(tc20 if which == 'tc101' else tc, 'BIN', 'TLINK.EXE'), 'TLINK.EXE'),
           (os.path.join(tc20, 'LIB', 'C0L.OBJ'), 'C0L.OBJ'), (os.path.join(tc20, 'LIB', 'CL.LIB'), 'CL.LIB')]
    put += [(os.path.join(tc, 'EXAMPLES', f), f) for f in [n + '.C' for n in names] + ['FILTER.H']]
    for path, _ in put:
        if not os.path.exists(path):
            sys.exit('no %s: run scripts/setup-toolchains.py with --%s and --tc20 (docs/SETUP.md)' % (path, which))
    out = os.path.join(R, 'build', which, 'out')
    shutil.rmtree(out, ignore_errors=True)
    lines = [line % {'f': n} for n in names for line in ('TCC -c -ml -IINCLUDE %(f)s.C', 'TLINK C0L %(f)s,%(f)s,,CL')]
    rc, log = padlib.dosrun(out, put, lines, [n + '.EXE' for n in names])
    ok = True
    for n in names:
        ours = padlib.read(os.path.join(out, n + '.EXE'))
        if ours is None:
            print(log); sys.exit('bc20/msgfilters: building %s failed' % n)
        same = ours == padlib.read(os.path.join(tc, 'BIN', n + '.EXE'))
        ok &= same
        print('%s.EXE of %s: %s' % (n, which.upper(), 'byte-identical to the original (SHA-256 %s)' %
                                    hashlib.sha256(ours).hexdigest() if same else 'differs from the original'))
    return 0 if ok else 1


BC30_SHA = {'GREP2MSG': 'f855ba7dc24a6b4e61177ae4f14133baa39977feefb48ebe354876890d0c877b',
            'IMPL2MSG': 'fedeca436fade60e60054cdbf95bea0d6584f9fd6b08151b97cdb90daf0d2443',
            'RC2MSG': '83e119c9980470e965d25428d236a1645191eb1f7413ba0179ebc7ba3224b43e',
            'TASM2MSG': 'e1a824f531f7006af7e47d2ed2b8945b7fb3363dc15535d7f34dddb135273268'}


def build_bc30():
    """the four filters of Borland C++ 3.0"""
    import bc30build
    bc30 = os.path.join(padlib.ROOT, 'toolchains', 'BC30')
    source = lambda n: os.path.join(bc30, 'EXAMPLES', n)
    made = bc30build.run(R, 'l', [source(f + '.C') for f in FILTERS],
                         ['BCC -ml -O -G -y -IINCLUDE -LLIB %s.C' % f for f in FILTERS],
                         [f + '.EXE' for f in FILTERS], headers=[source('FILTER.H')])
    same = [bc30build.compare(f + '.EXE', made[f + '.EXE'], os.path.join(bc30, 'IDE', f + '.EXE'), BC30_SHA[f]) for f in FILTERS]
    return 0 if all(same) else 1


def main():
    if sys.argv[1:] == ['bc30']:
        return build_bc30()
    if sys.argv[1:] in (['tc101'], ['tc100']):
        return build_old(sys.argv[1])
    if not os.path.exists(os.path.join(BC20, 'IDE', 'GREP2MSG.EXE')):
        sys.exit('no toolchains/BC20/IDE: run scripts/setup-toolchains.py with --bc20 (docs/SETUP.md)')
    shutil.rmtree(B, ignore_errors=True)
    rc, log = padlib.dosrun(
        os.path.join(B, 'out'), [(os.path.join(BC20, 'EXAMPLES', f + '.C'), f + '.C') for f in FILTERS] +
        [(os.path.join(BC20, 'EXAMPLES', 'FILTER.H'), 'FILTER.H'), (os.path.join(BC20, 'INCLUDE'), 'INCLUDE'),
         (os.path.join(BC20, 'LIB'), 'LIB')],
        ['BCC -ml -O -G -y -IINCLUDE -LLIB %s.C' % f for f in FILTERS], [f + '.EXE' for f in FILTERS],
        stage=[os.path.join(BC20, 'BIN')])
    ok = True
    for f in FILTERS:
        ours = padlib.read(os.path.join(B, 'out', f + '.EXE'))
        if ours is None:
            print(log); sys.exit('bc20/msgfilters: building %s failed' % f)
        same = ours == padlib.read(os.path.join(BC20, 'IDE', f + '.EXE'))
        ok &= same
        print('%s.EXE: %s' % (f, 'byte-identical to the original (SHA-256 %s)' % hashlib.sha256(ours).hexdigest()
                              if same else 'differs from the original'))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
