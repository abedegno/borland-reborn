"""Build IMPDEF.EXE from src/ with the original tools, then compare it with Borland's.

    python3 tools/build.py            Borland C++ 2.0's
    python3 tools/build.py bc30       Borland C++ 3.0's, with BC30 defined: see build30()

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


# the stream modules in 3.0's IMPDEF.EXE that differ from those in 3.0's library
STREAMS30 = ('IOSTSTD', 'FSBCLOSE', 'FSBOFLOW', 'FSBOPEN', 'FSBSBUF', 'FSBSKOFF', 'FSBSYNC', 'FSBUFLOW', 'FSOPEN', 'MNSETFLG',
             'MNSETW', 'OSTINT', 'OSTISCHR', 'OSTOPFX', 'OSTOSFX', 'OSTOUTST', 'STBDSGTN', 'STBDSPTN', 'STBSPUTN', 'STBSYNC')


def build30(sha):
    """Borland C++ 3.0's IMPDEF.EXE: 3.0's own BCC, TLINK and start-up module, and its library with the printf() of
    3.0's IMPLIB and with stream classes whose inline functions were not expanded. The demangler is TLIB's file."""
    sys.path.insert(0, os.path.join(R, '..', 'tools'))
    import bc30build
    bc30 = lambda *n: os.path.join(bc30build.TC, 'BC30', *n)
    files = [FILES[0], os.path.join(R, '..', 'tlib', 'src', 'DEMANGLE.C'), FILES[2]]
    streams = []
    for n in STREAMS30:
        own = os.path.join(R, 'lib', 'bc30', n + '.CPP')
        streams.append(own if os.path.exists(own) else os.path.join(bc30build.LIB, 'iostream', n + '.CPP'))
    opts = [bc30build.switches(files[0]), '-mc -O', '-mc -O -k-']
    lines = ['BCC -c -DBC30 %s -IINCLUDE %s' % (o, os.path.basename(f)) for o, f in zip(opts, files)]
    lines.append('TLINK /c /m LIB\\C0C IMPDEF DEMANGLE ERRORS WILDARGS,IMPDEF,IMPDEF,LIB\\CC')
    made = bc30build.run(R, 'c', files, lines, ['IMPDEF.EXE', 'IMPDEF.MAP'], headers=HEADERS + [bc30('LIB', 'WILDARGS.OBJ')],
                         compiler='BC30', source=('VPRINTER',), version='LATE30', streams=streams)
    return 0 if bc30build.compare('IMPDEF.EXE', made['IMPDEF.EXE'], bc30('BIN', 'IMPDEF.EXE'), sha) else 1


if __name__ == '__main__':
    if sys.argv[1:] == ['bc30']:
        sys.exit(build30('619e2b7d7a2a3648ea68ec6dba90a34ecf0544c6c4d2e8dc25ecd7cbac57bb02'))
    sys.exit(ide1991.build(R, 'IMPDEF', SHA, FILES, HEADERS, TC101, REBUILT,
                           [os.path.join(IMPLIB, 'lib', 'IOERROR.C')], streams=True))
