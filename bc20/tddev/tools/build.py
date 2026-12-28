"""Build TDDEV.EXE from src/ with Turbo Pascal 5.5, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

../tdmem/tools/tpbuild.py does the work. Exit status 0 when the files are identical."""
import os, sys

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(R, '..', 'tdmem', 'tools'))
import tpbuild

sys.exit(tpbuild.build(R, 'TDDEV', 'TP55',
                       '3303365054a2f1422d3b09a2a9f2be9cfc79cbf67a09fd9b265504b08ef8bf67'))
