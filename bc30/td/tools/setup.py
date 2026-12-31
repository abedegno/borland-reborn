"""Make in build/toolchain/ what compiles TD, TPROF, TDW and TPROFW of Borland C++ 3.0.

    ../../.venv/bin/python tools/setup.py

BCC.EXE     Borland C++ 3.0's, with the limit of the size of a record that it had before the release: earlier30() in
            ../../bc20/tdstrip/tools/build.py; and the DPMI host that it needs
TASM.EXE    Borland C++ 2.0's
the headers of Borland C++ 3.0, but for those whose names the debugger's own headers have"""
import importlib.util, os, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TOP = os.path.abspath(os.path.join(R, '..', '..'))
OUT = os.path.join(R, 'build', 'toolchain')
TC = os.path.join(TOP, 'toolchains')


def main():
    if not os.path.exists(os.path.join(TC, 'BC30', 'IDE', 'TD.EXE')):
        sys.exit('no toolchains/BC30: run scripts/setup-toolchains.py with --bc30 (docs/SETUP.md)')
    sys.path.insert(0, os.path.join(TOP, 'bc20', 'tdstrip', 'tools'))
    spec = importlib.util.spec_from_file_location('tdstrip_build', os.path.join(TOP, 'bc20', 'tdstrip', 'tools', 'build.py'))
    tdstrip = importlib.util.module_from_spec(spec); spec.loader.exec_module(tdstrip)
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
    tdstrip.earlier30(OUT)
    for f in ('DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL'):
        shutil.copy(os.path.join(TC, 'BC30', 'BIN', f), OUT)
    shutil.copy(os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE'), OUT)
    ours = {f.upper() for d in ('bc20/td', 'bc20/tprof', 'bc20/tdw', 'bc30/td', 'bc20/tdrf') for p in [os.path.join(TOP, d, 'src', 'include')]
            if os.path.isdir(p) for f in os.listdir(p)}
    include = os.path.join(TC, 'BC30', 'INCLUDE')
    for f in sorted(os.listdir(include)):
        if f.upper() not in ours:
            path = os.path.join(include, f)
            (shutil.copytree if os.path.isdir(path) else shutil.copy)(path, os.path.join(OUT, f.upper()))


if __name__ == '__main__':
    main()
