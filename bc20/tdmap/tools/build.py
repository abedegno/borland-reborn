"""Build TDMAP.EXE from src/ with Turbo Pascal 6.0, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

../tdmem/tools/tpbuild.py does the work. Exit status 0 when the files are identical."""
import os, sys

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(R, '..', 'tdmem', 'tools'))
import tpbuild

sys.exit(tpbuild.build(R, 'TDMAP', 'TP60',
                       'e15bc85a8af286a552fef9d99ee048d833ff80d5de8d3e4e3e2d8151d560ca8b'))
