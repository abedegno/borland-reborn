"""Assemble OVERLAY.LIB's modules with Turbo Assembler 1.01, the version Borland used, and compare every
record of the object files with Borland's.

    ../../.venv/bin/python tools/overlay101.py

tools/build.py uses Borland C++ 2.0's TASM 2.51, which arranges the object files differently. With 1.01
only two kinds of record may differ: the module's name, and the comments with the names and dates of the
source files (Borland's were ..\\YALTA.ASM, ..\\yominc\\YOM.AI and so on). Needs toolchains/TASM101
(scripts/setup-toolchains.py --tasm101). Exit status 0 when nothing else differs."""
import os, shutil, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import libmatch as lm

THEADR, COMENT = 0x80, 0x88


def main():
    tasm = os.path.join(os.path.dirname(lm.TC), 'TASM101', 'BIN', 'TASM.EXE')
    if not os.path.exists(tasm):
        sys.exit('no toolchains/TASM101: run scripts/setup-toolchains.py with --tasm101 (docs/SETUP.md)')
    want = lm.library('OVERLAY')
    include = os.path.join(lm.R, 'lib', 'include')
    files = [(os.path.join(include, f), 'LIBINC/' + f) for f in os.listdir(include)]
    files.append((os.path.join(lm.TC, 'STARTUP', 'RULES.ASI'), 'RULES.ASI'))
    lines = []
    for m in want:
        s = lm.Source(os.path.join(lm.R, 'lib', 'overlay', m + '.ASM'))
        files.append((s.path, m + '.ASM'))
        lines.append('TASM /D__SMALL__ %s /ILIBINC %s.ASM,%s.OBJ' % (s.opts, m, m))
    w = os.path.join(lm.R, 'build', 'overlay101')
    shutil.rmtree(w, ignore_errors=True)
    lm.padlib.dosrun(w, files, lines, [m + '.OBJ' for m in want], stage=[tasm], timeout=100)
    kept = lambda d: [r for r in lm.records(d) if r[0] not in (THEADR, COMENT)]
    bad = 0
    for m in want:
        d = lm.padlib.read(os.path.join(w, m + '.OBJ'))
        same = d is not None and kept(d) == kept(want[m])
        bad += not same
        print('%s: %s' % (m, 'the same as the original, but for the source files\' names and dates' if same else
                          'did not assemble' if d is None else 'DIFFERS'))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
