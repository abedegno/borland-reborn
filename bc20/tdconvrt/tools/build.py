"""Build TDCONVRT.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

What is done is in ../tdremote/tools/build.py, with the same compiler, start-up module and library, but for
two of the library's modules: FARHEAP is an older one, from rtl/, and FBRK is Turbo C++ 1.00's, taken from its
CM.LIB. rtl/NEARHEAP.ASM is linked as a part of the program.

SHA-256 of build/link/out/TDCONVRT.EXE is compared with toolchains/BC20/IDE/TDCONVRT.EXE. Exit status 0 when
they are identical."""
import importlib.util, os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
spec = importlib.util.spec_from_file_location('tdremote_build', os.path.join(R, '..', 'tdremote', 'tools', 'build.py'))
tdremote = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tdremote)



def fbrk():
    """Turbo C++ 1.00's FBRK.OBJ"""
    lib = tdremote.lib
    obj = os.path.join(R, 'build', 'FBRK.OBJ')
    os.makedirs(os.path.dirname(obj), exist_ok=True)
    path = os.path.join(lib.TC, 'TC100', 'LIB', 'CM.LIB')
    if not os.path.exists(path):
        sys.exit('no TC100/LIB/CM.LIB in toolchains/ (docs/SETUP.md)')
    open(obj, 'wb').write(dict(lib.rtl.lib_modules(path))['FBRK'])
    return obj


if __name__ == '__main__':
    src = lambda *names: [os.path.join(R, 'src', n) for n in names]
    sys.exit(tdremote.build(R, 'TDCONVRT', '0b6a0daa7c75f1ec47b0e71510e224d6caa7c12d094a4525e25d00ee71ce57fa',
                            src('CACHE.C', 'READER.C', 'TDCONVRT.C', 'MEMORY.C', 'NAMES.C', 'LISTS.C', 'READNAME.C',
                                'CONVERT.C', 'FARMEM.C') + [os.path.join(R, 'rtl', 'NEARHEAP.ASM')],
                            src('include/TDCONVRT.H', 'include/CODEVIEW.H', 'include/DEBUGTAB.H'),
                            extra=[os.path.join(R, 'rtl', 'FARHEAP.ASM'), fbrk()]))
