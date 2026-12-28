"""Build TDMEM.EXE from src/ with Turbo Pascal 5.5, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

tpbuild.py does the work. Exit status 0 when the files are identical."""
import os, sys

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
import tpbuild

sys.exit(tpbuild.build(R, 'TDMEM', 'TP55',
                       'b600157942d3091f094686d41e350c19d3fc177540499de720b35834118bf610'))
