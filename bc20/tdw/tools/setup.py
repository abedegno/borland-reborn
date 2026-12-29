"""Make in build/toolchain/ what compiles Turbo Debugger for Windows.

    ../../.venv/bin/python tools/setup.py

BCC.EXE     Borland C++ 2.0's with the three changes that ../../wrsetup/tools/windows.py makes and explains, and a fourth (OR_RULE below): WRSETUP, WREMOTE and
            TDW were compiled by the same build of it
TASM.EXE    Borland C++ 2.0's
the headers of Borland C++ 2.0, but for those whose names the debugger's own headers have (../../td/src/include)"""
import os, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'wrsetup', 'tools'))
import windows

OUT = os.path.join(R, 'build', 'toolchain')


# A fourth change, only for TDW.EXE: |=, &= and ^= on a byte with a constant are done in al and stored back, not directly in memory
# (mov al, [x] / or al, 2 / mov [x], al). With a char variable on the right they stay direct, and so do words and bit fields.
# Turbo C++ 1.00 does the same; Turbo C 2.01 (TD286.EXE) shows that the source has |= at these places. That Borland's compiler had
# this rule is inferred from the code of TDW.EXE; how it was written there is not known.
# The rule numbers of the three operators for a byte become 34h, which is none: GENERATE_OPERATOR (bc20/bcc/src/codegen/CGOPER.C)
# comes to its default case, and from there to a test in place of code for the 8086 that -2 never reaches: rule 33 (in a register)
# for a constant, else rule 25 as before.
OR_RULE = [
    (0x759C, '75', 'eb'),                                               # never swap the factors as for the 8086 (-2 does not)
    (0x705B, 'b80100', 'e94005'),                                       # default: jmp to the test
    (0x759E, '8e06868126807c06007e128b46f88946f28b46f4',
     '8e068681' '268b5c0c' '26833f02' '7403' 'e91202' 'e97504'),        # mov es, ..; mov bx, right operand; cmp its operator, constant
    (0x12ACB, '1919', '3434'), (0x12AE0, '1919', '3434'), (0x12AF5, '1919', '3434')]


def or_rule(path):
    d = bytearray(open(path, 'rb').read())
    for at, old, new in OR_RULE:
        old, new = bytes.fromhex(old), bytes.fromhex(new)
        assert d[at:at + len(old)] == old
        d[at:at + len(new)] = new
    open(path, 'wb').write(d)


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
    windows.compiler(OUT)
    or_rule(os.path.join(OUT, 'BCC.EXE'))
    shutil.copy(windows.tool('TASM.EXE'), OUT)
    ours = {f.upper() for f in os.listdir(os.path.join(R, '..', 'td', 'src', 'include'))}
    include = windows.tool('', 'INCLUDE')
    for f in sorted(os.listdir(include)):
        if f.upper() not in ours:
            path = os.path.join(include, f)
            (shutil.copytree if os.path.isdir(path) else shutil.copy)(path, os.path.join(OUT, f.upper()))


if __name__ == '__main__':
    main()
