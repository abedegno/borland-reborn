"""Make what the matching tools need, in build/: the compiler, and the copy of TD.EXE that exhume reads.

    ../../.venv/bin/python tools/setup.py

build/toolchain/  TCC.EXE, Turbo C++ 1.00's with the six bytes changed that ../tdstrip/tools/library.py explains;
                  TASM.EXE of Borland C++ 2.0; the headers of Turbo C++ 1.01 (with 1.00's,
                  inportb and outportb are calls and not instructions)
build/TD.EXE      TD.EXE with INT 3Fh in the overlay stubs. The original has INT 0FEh there, as Turbo Debugger
                  must leave 3Fh to the program it debugs; exhume only knows 3Fh. Nothing else is changed.
build/lib/        CM.LIB and C0M.OBJ, the older run-time library of TDSTRIP, TDREMOTE and TDCONVRT, built with
                  their tools, and NEARHEAP.OBJ of TDCONVRT: for tools/libmods.py and tools/survey.py. Not made
                  again when it is there."""
import hashlib, importlib.util, os, shutil, struct, sys
sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tdstrip', 'tools')]
import image
import library as lib

SHA = 'f5d7c7ed5f6985c3523ad9397d33382020ab64ca44b15bb35fab33c7905ba54c'
B = os.path.join(image.R, 'build')


def library():
    b = os.path.join(B, 'lib')
    convrt = os.path.join(image.R, '..', 'tdconvrt', 'rtl')
    if all(os.path.exists(os.path.join(b, *f)) for f in (('lib', 'CM.LIB'), ('lib', 'C0M.OBJ'), ('near', 'NEARHEAP.OBJ'))):
        return
    spec = importlib.util.spec_from_file_location('tdremote_build', os.path.join(image.R, '..', 'tdremote', 'tools', 'build.py'))
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    shutil.rmtree(b, ignore_errors=True)
    m.library(b, [os.path.join(convrt, 'FARHEAP.ASM')])
    m.dos(os.path.join(b, 'near'), ['-f', os.path.join(convrt, 'NEARHEAP.ASM'), '-f', lib.tool('BC20', 'TASM.EXE')], ['TASM /jNOSMART /MX /T NEARHEAP.ASM'], ['NEARHEAP.OBJ'])
    print('build/lib made')


def main():
    d = bytearray(open(image.TD, 'rb').read())
    if hashlib.sha256(d).hexdigest() != SHA:
        sys.exit(image.TD + ' is not the expected file')
    im = image.Image(image.TD); n = 0
    for s in im.segs:
        if s.flags & 2:
            at = im.hdr + s.para * 16
            for p in [at] + [at + e for e in s.stubs]:
                assert d[p:p + 2] == b'\xcd\xfe'
                d[p + 1] = 0x3F; n += 1
    os.makedirs(B, exist_ok=True)
    open(os.path.join(B, 'TD.EXE'), 'wb').write(d)
    t = os.path.join(B, 'toolchain')
    shutil.rmtree(t, ignore_errors=True)
    shutil.copytree(os.path.join(lib.TC, 'TC101', 'INCLUDE'), t)
    lib.compiler(t)
    shutil.copy(lib.tool('BC20', 'TASM.EXE'), t)
    library()
    print('build/toolchain and build/TD.EXE made (%d stub interrupts)' % n)


if __name__ == '__main__':
    main()
