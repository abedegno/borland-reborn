"""Build BCINST.EXE from src/ with Turbo Pascal 5.5, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

../tdmem/tools/tpbuild.py does the work. Exit status 0 when the files are identical."""
import os, sys

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(R, '..', 'tdmem', 'tools'))
import tpbuild

sys.exit(tpbuild.build(R, 'BCINST', 'TP55',
                       '6a43bdc8483956c282545699a9a1064adef1466d139248b03702d9b65fd2ce03'))
