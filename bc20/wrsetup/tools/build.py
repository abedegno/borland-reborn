"""Build WRSETUP.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py

windows.py says what the tools are, what is changed in them and what is done. SHA-256 of
build/link/out/WRSETUP.EXE is compared with toolchains/BC20/IDE/WRSETUP.EXE. Exit status 0 when they are
identical."""
import sys
import windows

if __name__ == '__main__':
    sys.exit(windows.build(windows.R, 'WRSETUP', 'bc1d64323cf083ba8ab225a16135a2f7376a15962d6d79dc181a6959d18d4a2a',
                           ['WRSETUP.C'], ['WRSETUP.H']))
