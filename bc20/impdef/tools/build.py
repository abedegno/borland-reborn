"""Build IMPDEF.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py

The steps are those of ../../implib/tools/build.py, done by ../../implib/tools/ide1991.py: the
changed compiler, the library, the startup module, IMPDEF's own files, Borland C++ 2.0's TLINK, and
the comparison of build/link/out/IMPDEF.EXE with toolchains/BC20/IDE/IMPDEF.EXE. The library has the
stream classes of ../lib too. Exit status 0 when the two are identical."""
import os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
IMPLIB = os.path.join(R, '..', 'implib')
sys.path.insert(0, os.path.join(IMPLIB, 'tools'))
import ide1991

SHA = '5d5d8442cd0f6a44ac998e59ae5e9fe99cd56ba768f0d14c5dc619289c1bb4ab'
# IMPDEF's own files in link order, which is the order of their code in IMPDEF.EXE. ERRORS.C is
# IMPLIB's.
FILES = [os.path.join(R, 'src', 'IMPDEF.CPP'), os.path.join(R, 'src', 'DEMANGLE.C'),
         os.path.join(IMPLIB, 'src', 'ERRORS.C')]
HEADERS = [os.path.join(R, 'src', 'include', 'IMPDEF.H'), os.path.join(IMPLIB, 'src', 'include', 'NEWEXE.H'),
           os.path.join(IMPLIB, 'src', 'include', 'IMPLIB.H')]
# the modules that IMPDEF.EXE has in another version than Borland C++ 2.0's: Turbo C++ 1.01's,
# and those compiled by the changed BCC
TC101 = ('PUTC', 'OPEN', 'VPRINTER')
REBUILT = {'clib': ('ACCESS', 'ATEXIT', 'BRK', 'CALLOC', 'EXIT', 'FNSPLIT', 'LTOA', 'MEMSET', 'MOVMEM',
                    'TELL', 'TMPNAM', 'TOLOWER'),
           'cxx': ('NEW',)}

if __name__ == '__main__':
    sys.exit(ide1991.build(R, 'IMPDEF', SHA, FILES, HEADERS, TC101, REBUILT,
                           [os.path.join(IMPLIB, 'lib', 'IOERROR.C')], streams=True))
