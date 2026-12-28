"""Build TDPACK.EXE from src/ with Turbo Pascal 6.0, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

../tdmem/tools/tpbuild.py does the work. Exit status 0 when the files are identical."""
import os, sys

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(R, '..', 'tdmem', 'tools'))
import tpbuild

sys.exit(tpbuild.build(R, 'TDPACK', 'TP60',
                       'e30873a836b09a01ba950daf19f222ecacacc7ae909cb8cd806e25793889d965',
                       ('tdmap/src/HUGEPTR.PAS',)))
