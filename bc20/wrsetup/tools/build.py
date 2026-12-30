"""Build WRSETUP.EXE from src/ with the original tools, then compare it with Borland's.

    ../../.venv/bin/python tools/build.py          Borland C++ 2.0's
    ../../.venv/bin/python tools/build.py bc30     Borland C++ 3.0's

windows.py says what the tools are, what is changed in them and what is done. SHA-256 of
build/link/out/WRSETUP.EXE (build/bc30/out for 3.0's) is compared with the file in toolchains/BC20/IDE or BC30/IDE. Exit status 0 when they are
identical."""
import sys
import windows

if __name__ == '__main__':
    if sys.argv[1:] == ['bc30']:
        sys.exit(windows.build(windows.R, 'WRSETUP', '883b5fe06ea6b64dc1f6a09d6bd224000196e2b294c76096c72025a8ded7ed57',
                               ['WRSETUP.C'], ['WRSETUP.H'], bc30=True))
    sys.exit(windows.build(windows.R, 'WRSETUP', 'bc1d64323cf083ba8ab225a16135a2f7376a15962d6d79dc181a6959d18d4a2a',
                           ['WRSETUP.C'], ['WRSETUP.H']))
