"""Build IMPLIB.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py          Borland C++ 2.0's
    python3 tools/build.py bc30     Borland C++ 3.0's, into build/bc30 (../../tools/bc30build.py)

The steps for 2.0's, which tools/ide1991.py does for IMPLIB and IMPDEF:
1. The compiler: build/link/IDE/BCC.EXE, Borland C++ 2.0's BCC with one byte changed. ide1991.py
   says why.
2. The library, CCI.LIB, put together with TLIB from Borland C++ 2.0's and Turbo C++ 1.01's modules
   and from modules compiled here.
3. The startup module: Borland C++ 2.0's C0.ASM with two parts as Turbo C++ 1.01 has them.
4. IMPLIB's own files, each with the switches of its /* opts: */ line.
5. Borland C++ 2.0's TLINK, with WILDARGS.OBJ.
6. SHA-256 of build/link/out/IMPLIB.EXE against toolchains/BC20/IDE/IMPLIB.EXE. Exit status 0
   when they are identical."""
import os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, 'tools'))
sys.path.insert(0, os.path.join(R, '..', 'tools'))
import bc30build, ide1991

SHA = '5e69545c1443ce0e58f37b6e59f1e25f0af65b68ab8848ecde169f7342797a11'
SHA30 = 'b7ce6c594c0eb82de2d1d99510a769f31436f4e34dcbdbfead8620968192213a'
# IMPLIB's own files in link order, which is the order of their code in IMPLIB.EXE
FILES = ['READDLL', 'DEFPARSE', 'DEFLEX', 'IMPLIB', 'LIBDICT', 'ERRORS', 'ARGS']
HEADERS = ['IMPLIB.H', 'PSTRING.H', 'NEWEXE.H', 'OMF.H', 'DEFTOKEN.H', 'DEFLEXT.H']
# the modules that IMPLIB.EXE has in another version than Borland C++ 2.0's: Turbo C++ 1.01's,
# and those compiled by the changed BCC
TC101 = ('PUTC', 'OPEN', 'VPRINTER', 'SCANNER')
REBUILT = {'clib': ('ACCESS', 'ATEXIT', 'BRK', 'CALLOC', 'EXIT', 'FNSPLIT', 'LTOA', 'MEMSET', 'MOVMEM',
                    'TELL', 'TMPNAM')}

if __name__ == '__main__':
    if sys.argv[1:] == ['bc30']:
        sys.exit(bc30build.build(R, 'IMPLIB', FILES, SHA30, 'c', objects=['WILDARGS'], compiler='BC30',
                                 source=('VPRINTER',), version='LATE30'))
    sys.exit(ide1991.build(R, 'IMPLIB', SHA, [os.path.join(R, 'src', f + '.C') for f in FILES],
                           [os.path.join(R, 'src', 'include', h) for h in HEADERS], TC101, REBUILT,
                           [os.path.join(R, 'lib', 'IOERROR.C')]))
