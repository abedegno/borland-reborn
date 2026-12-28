"""Build WREMOTE.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

RC's switch -T marks the program as one for protected mode only.
Everything but the program's own sources is WRSETUP's: ../wrsetup/tools/windows.py says what is done.
SHA-256 of build/link/out/WREMOTE.EXE is compared with toolchains/BC20/IDE/WREMOTE.EXE. Exit status 0 when they
are identical."""
import os, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'wrsetup', 'tools'))
import windows

if __name__ == '__main__':
    sys.exit(windows.build(R, 'WREMOTE', 'c3c7c46e2d7ff0c5d37566cc7af7dce79d5c447e009ccab13fa426613a0fc8d1',
                           ['WREMOTE.C', 'DEBUG.C', 'SERIAL.C', 'COMMANDS.C', 'KEYBOARD.C'], ['WREMOTE.H'], '-T '))
