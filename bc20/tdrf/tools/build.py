"""Build TDRF.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

Everything but the program's own sources is TDSTRIP's: ../tdstrip/tools/build.py says what is done, with the
same changed compiler, start-up module and library. SHA-256 of build/link/out/TDRF.EXE is compared with
toolchains/BC20/IDE/TDRF.EXE. Exit status 0 when they are identical."""
import importlib.util, os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
spec = importlib.util.spec_from_file_location('tdstrip_build', os.path.join(R, '..', 'tdstrip', 'tools', 'build.py'))
tdstrip = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tdstrip)

if __name__ == '__main__':
    sys.exit(tdstrip.build(R, 'TDRF', 'e0e177843383416af3f0084271e4ab39bc48533d7dd555e47a34acd719f9055c', ['TDRF.C', 'WRITEOPT.C', 'SERIAL.C'], ['REMOTE.H']))
