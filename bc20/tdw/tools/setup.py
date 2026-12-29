"""Make in build/toolchain/ what compiles Turbo Debugger for Windows.

    ../../.venv/bin/python tools/setup.py

BCC.EXE     Borland C++ 2.0's with the three changes that ../../wrsetup/tools/windows.py makes and explains, and four more (OR_RULE, ADDRESS_RULE, INTERRUPT_RULE and ASSEMBLER_RULE below): WRSETUP, WREMOTE and
            TDW were compiled by the same build of it
TASM.EXE    Borland C++ 2.0's
the headers of Borland C++ 2.0, but for those whose names the debugger's own headers have (../../td/src/include)"""
import os, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(R, '..', 'wrsetup', 'tools'))
import windows

OUT = os.path.join(R, 'build', 'toolchain')


# A fourth change, only for TDW.EXE: |=, &= and ^= on a byte are done in al and stored back, not directly in memory
# (mov al, [x] / or al, 2 / mov [x], al), unless the right side is itself a byte in memory (a variable, a parameter, an element, a field); words and bit fields stay direct, too.
# Turbo C++ 1.00 does the same with a constant; Turbo C 2.01 (TD286.EXE) shows that the source has |= at these places. That Borland's
# compiler had this rule is inferred from the code of TDW.EXE; how it was written there is not known.
# The rule numbers of the three operators for a byte become 34h, which is none: GENERATE_OPERATOR (bc20/bcc/src/codegen/CGOPER.C)
# comes to its default case, and from there to a test in place of code for the 8086 that -2 never reaches: rule 25 as before for a
# right side in memory, else rule 33 (in a register): a constant or something computed.
OR_RULE = [
    (0x759C, '75', 'eb'),                                               # never swap the factors as for the 8086 (-2 does not)
    (0x705B, 'b80100', 'e94005'),                                       # default: jmp to the test
    (0x759E, '8e06868126807c06007e128b46f88946f28b46f48946f88b46f28946f4',
     '8e068681' '268b5c0c' '268a07'                                     # mov es, ..; mov bx, right operand; mov al, its operator
     '3c31' '7404' '24fa' '7503'                                        # * (also what [] and . have become): in memory; 1 = a global or static variable, 5 = an auto or a parameter: too
     'e90d02' 'e97004' '90909090'),                                     # jmp to rule 25; jmp to rule 33
    (0x12ACB, '1919', '3434'), (0x12AE0, '1919', '3434'), (0x12AF5, '1919', '3434')]


# A fifth change, only for TDW.EXE: the address of a far function of the same source has the segment from the linker if a prototype stood before
# the definition, and cs only if none did. BC 2.0's MAP_SEGMENTS_MARK_OPERANDS (bc20/bcc/src/codegen/CODEPASS.C) takes cs for both. It still
# asks for the flag that a far prototype gives (VAR_FLAGS & 1), but only for data; Turbo C++ 1.00 and 1.01 ask first, for functions and
# data, and this puts the test back there. TD.EXE cannot show it: with -Y every address has its segment from the linker.
ADDRESS_RULE = [
    (0x6B20F, '268b4509' '3b066486' '7512' '803e091700' '7546' '8e069886' '26c7040e00' 'eb33' '8e066e86' '268a450e' 'b400' 'a90100' '752c',
     '26f6450e01' '7550'                                                # test byte ptr es:[di+0Eh], 1; jne to the next operand
     '268b4509' '3b066486' '7512' '803e091700' '753f' '8e069886' '26c7040e00' 'eb2c'        # as before
     'eb06' '909090909090')]                                            # where the test was


# A sixth change, only for TDW.EXE: an interrupt function ends with pop bp / dec bp, though nothing has done inc bp. BC 2.0 writes neither.
# This is a guess that rests on one function, breakHandler of TOOLS.C (the only one of TDW that is known); Turbo C++ 1.00 and 1.01 have no
# -W and cannot confirm it. It looks like a mistake that Borland repaired before the release: EMIT_EPILOGUE (bc20/bcc/src/codegen/FRAME.C)
# asks "for Windows, and not an interrupt function" before it does what belongs to inc bp. The eight calls that write the pops become one
# call in a loop, which makes room for the ninth. The segments of the calls (0805) stay where they are, for the loader changes them.
def pop(register):
    return 'b87f0050b0' + register + '50' '9a2f000805'


INTERRUPT_RULE = [
    (0x6EED6, ''.join(pop(r) for r in ('09', '08', '0d', '0c', '02', '06', '04', '00')),       # di, si, ds, es, dx, cx, bx, ax
     '803e761700' '7411' 'eb03' '90' '0805'                             # not for Windows: past the next call
     'b85b0050b00a50' '9a2f000805'                                      # dec bp
     'beb20a' 'eb07' '9090909090' '0805'                                # mov si, the list below
     '6a7f' '2eac' '98' '50' '90' '9a2f000805'                          # push 7Fh (pop); lods byte ptr cs:[si]; cbw; push ax; call
     '2e803cff' '75ee' 'eb28' '9090' '0805'                             # until 0FFh
     '09080d0c02060400ff' '90' '0805' + ('90' * 10 + '0805') * 2)]


# A seventh change, only for TDW.EXE: with -W, BC 2.0 gives TASM the switch /o, as it does with -Y (ASSEMBLER_OPTIONS of bc20/bcc/src/driver/DRVLINK.C). TASM then
# leaves the address of a far function to the loader. In the sources that went through TASM (-B) the linker has filled these addresses in:
# TDW.EXE has no relocation for them, but it has one in every source that the compiler wrote itself. So nothing gave TASM the switch.
ASSEMBLER_RULE = [(0x1154B, '2f6f', '0000')]


def more_rules(path):
    d = bytearray(open(path, 'rb').read())
    for at, old, new in OR_RULE + ADDRESS_RULE + INTERRUPT_RULE + ASSEMBLER_RULE:
        old, new = bytes.fromhex(old), bytes.fromhex(new)
        assert d[at:at + len(old)] == old
        d[at:at + len(new)] = new
    open(path, 'wb').write(d)


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
    windows.compiler(OUT)
    more_rules(os.path.join(OUT, 'BCC.EXE'))
    shutil.copy(windows.tool('TASM.EXE'), OUT)
    ours = {f.upper() for f in os.listdir(os.path.join(R, '..', 'td', 'src', 'include'))}
    include = windows.tool('', 'INCLUDE')
    for f in sorted(os.listdir(include)):
        if f.upper() not in ours:
            path = os.path.join(include, f)
            (shutil.copytree if os.path.isdir(path) else shutil.copy)(path, os.path.join(OUT, f.upper()))


if __name__ == '__main__':
    main()
