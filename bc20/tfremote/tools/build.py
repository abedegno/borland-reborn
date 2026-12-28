"""Build TFREMOTE.EXE with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

The sources are ../tdremote/src with TFREMOTE defined, and WRITEOPT.C and SERIAL.C of ../tdrf/src. What is done
is in ../tdremote/tools/build.py, with the same compiler, start-up module and library. Here every file is
compiled with -k-. SERIAL.C is compiled with Turbo C++ 1.01's DOS.H, whose inportb and outportb are
instructions and not functions.

SHA-256 of build/link/out/TFREMOTE.EXE is compared with toolchains/BC20/IDE/TFREMOTE.EXE. Exit status 0 when
they are identical."""
import importlib.util, os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TDREMOTE, TDRF = (os.path.join(R, '..', d) for d in ('tdremote', 'tdrf'))
spec = importlib.util.spec_from_file_location('tdremote_build', os.path.join(TDREMOTE, 'tools', 'build.py'))
tdremote = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tdremote)


def serial():
    """a copy of SERIAL.C that includes that DOS.H"""
    text = open(os.path.join(TDRF, 'src', 'SERIAL.C'), newline='').read()
    copy = os.path.join(R, 'build', 'SERIAL.C')
    os.makedirs(os.path.dirname(copy), exist_ok=True)
    open(copy, 'w', newline='').write(text.replace('#include <dos.h>', '#include "DOS101.H"'))
    return copy


if __name__ == '__main__':
    src = [os.path.join(TDREMOTE, 'src', n) for n in ('TDREMOTE.C', 'CHILD.C', 'CPU.C', 'HOOKS.C')]
    dos_h = os.path.join(R, 'build', 'DOS101.H')
    os.makedirs(os.path.dirname(dos_h), exist_ok=True)
    open(dos_h, 'wb').write(open(os.path.join(tdremote.lib.TC, 'TC101', 'INCLUDE', 'DOS.H'), 'rb').read())
    sys.exit(tdremote.build(R, 'TFREMOTE', 'd5caf5db5581405a1407c5d2f770fdd159925049e4f900db7b8bbe9427e08f86', src + [os.path.join(TDRF, 'src', 'WRITEOPT.C'), serial()],
                            [os.path.join(TDREMOTE, 'src', 'include', 'TDREMOTE.H'),
                             os.path.join(TDRF, 'src', 'include', 'REMOTE.H'), dos_h], '-k- -DTFREMOTE'))
