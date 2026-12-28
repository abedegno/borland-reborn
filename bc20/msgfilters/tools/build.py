"""Build the IDE's four message filters from the source Borland shipped with the product, with the
original tools, and compare them with Borland's.

    python3 tools/build.py

1. BCC 2.0 compiles and links toolchains/BC20/EXAMPLES/<filter>.C with `-ml -O -G -y`
   (-y, line numbers, stops the compiler merging equal statements across branches, which only
   IMPL2MSG shows; TLINK leaves the numbers out).
2. SHA-256 against toolchains/BC20/IDE. Exit status 0 when all are identical."""
import hashlib, os, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import padlib

BC20 = os.path.join(padlib.ROOT, 'toolchains', 'BC20')
B = os.path.join(R, 'build', 'link')
FILTERS = ['GREP2MSG', 'IMPL2MSG', 'RC2MSG', 'TASM2MSG']


def main():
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
