# bc30/tasm: Borland C++ 3.0's TASM.EXE, as source

Turbo Assembler 3.0, 115,471 bytes. The 26 modules in [src/](src/) rebuild it byte for byte. It is the successor of
[2.51](../../bc20/tasm/), the assembler of Borland C++ 2.0, and it has its own copy of the source because about 1,700 places changed.

## Status

| | |
|---|---|
| The original | `BIN/TASM.EXE` of Borland C++ 3.0, SHA-256 `c338721a4280f0302a4ba5505a94da2057fa155a83fa512379eecc83738013df` |
| Build | **byte-identical** to the original: header, code, data and the order of the relocations |
| Code that is as in 2.51 | about 29,000 of 35,800 instructions. They have 2.51's names and comments, corrected where 3.0's code does something else |
| Code that is new or changed | about 6,700 instructions. Their routines and variables were named and described by reading the code |
| Changes of size | **Possible.** Copies with bytes added in 35 places still work like Borland's (see [Changing the source](#changing-the-source)) |

## Names

Borland's own names are lost, so all names are ours. The routines of the directives and instructions are named after their keywords:
3.0's keyword list and its table of 550 routines go together one to one. The error numbers are named after their messages. For the
other routines the comment above the label says what the routine does. A few names are guesses: `QDEBUG_F_VALUE_1` to `QDEBUG_F_VALUE_3`,
`SUBST_OVERFLOW` and `OPTION_SWITCH_TEXT_REST`.

## Building

Install Borland C++ 3.0 with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make tasm` in
`bc30` (or `../../.venv/bin/python tools/build.py`). It takes about five seconds.

## Changing the source

`make tasm-padtest` in `bc30` builds copies of TASM with bytes added at the start of each module's code, in the data and in the
variables, and compares what they write with what Borland's TASM writes, for eight command lines on the sources in
[tests/](tests/) and in 2.51's tests. If an address were still written as a number, a padded copy would go wrong. It takes about ten
seconds. All of these gave the same 26 files as the original:

- 1 to 11 bytes, 16 bytes, and about 300 bytes, in many places at once;
- 2 bytes in one place at a time, for each of the 35 places.

As a larger check, two padded copies also assembled the 26 modules of this directory. All the objects and listings were the same as
Borland's, apart from the time of day in the listings. The tests do not reach every routine, so an address in a rarely used one could
still be a number.

## What is new in 3.0

The keywords and messages in the data, and the routines behind them, show what was added:
- objects: `STRUC` with `METHOD`, `VIRTUAL` and `GLOBAL`, `TABLE`, `TBLPTR`, `TBLINST`, `TBLINIT`, `CALL ... METHOD`, `JMP ... METHOD`;
- `ENUM`, `TYPEDEF`, and records changed with `SETFIELD` and `GETFIELD`;
- `TESTFLAG`, `SETFLAG`, `MASKFLAG`, `FLIPFLAG` and `FASTIMUL`, which choose the shortest instruction;
- macros with `WHILE`, `GOTO`, and arguments marked `REQ`, `REST` or `VARARG`;
- `VERSION` and the option `/u`, which emulate MASM 4.00 to 5.20 and TASM 1.00 to 2.50;
- the languages `CPP` and `SYSCALL`, the model `FLAT`, `SMALLSTACK`, `LARGESTACK`, `EXITCODE` and `.EXIT`.

Inside, most routines now report an error in the carry flag, and several codes were renumbered.

## Errors in Borland's program

The source keeps all of these, because Borland's `TASM.EXE` has them.

Confirmed by running Borland's program:

- **Division of constants over 65,535 is wrong.** `DIVIDE_CHECKED` in `NUMBERS.ASM` adds the remainder of the high word to the low word,
  but it belongs in the high half of the next dividend. 2.51 does not have this error in these examples:

  | Expression | TASM 3.0 | Right |
  |---|---|---|
  | `65536/2` | 0 | 32768 |
  | `1000000/1000` | 16 | 1000 |
  | `100000/7` | 4923 | 14285 |
  | `100000 mod 7` | 4 | 5 |

- **`FNSTSW AX` gives the wrong instruction.** With `P287` it is written as `6F E0`. It should be `DF E0`. `FSTSW AX` is right.
- **`FASTIMUL` changes its source operand**, even a variable in memory, and `FASTIMUL AX,AX,3` gives four times `AX`.
- **`ALIGN 16` always warns** "Segment alignment not strict enough" in a `PARA` segment, where it is strict enough. 2.51 does not.

Found by reading the code, not run:

- **Two breakpoints were left in.** The routines of `%OUT` (`DIR_PCT_OUT`) and of `name ENDS` (`ENDS_STATEMENT`) in `DIRECTIV.ASM` have an
  `INT 3` instruction, the breakpoint of a debugger. Without a debugger DOS returns from it at once, so nobody would notice.
- `SUBST_OVERFLOW` is cleared and tested, but never set.
- `MAKE_OUTPUT_NAMES` tests whether the listing goes to `NUL` and then ignores the answer.

## How Borland built it

- **Assembler: TASM 3.0 itself.** The code has the shortened instructions that only `TESTFLAG`, `SETFLAG` and `MASKFLAG` give.
  2.51 does not know them.
- **Linker: TLINK 5.0**, from the version bytes in the header.
- **Modules.** Borland's program had nine or ten. TLINK writes the relocations module by module, and TASM 3.0 a module's
  segments in the order of their declaration, so the order of the table shows them. Most begin on an even address, after a 0 byte
  if one was needed. In the names of our files, which are smaller:

  | Borland's module | Our files |
  |---|---|
  | 1 | `MAIN` |
  | 2 | `MEMORY`, `LISTING`, `SYMTAB` |
  | 3 | `SYMBOLS`, `MACROS`, `LEXER`, `NAMES`, `DOSCALLS`, `SOURCE`, `ERRORS` |
  | 4 | `OBJECT`, `OMF` |
  | 5 | `LOCATION`, `NUMBERS` |
  | 6 | `OPERANDS`, `PROLOG`, `ENCODE`, `EXPRESS`, `OPERTEXT` |
  | 7 | `DATADEFS`, `INSTRUCT`, `DIRECTIV`, with a part of the data in `TABLES` |
  | 8 | `ASSEMBLE` |
  | 9 | `DATA` |

  The borders between 6 and 7 and between 7 and 8 are the least certain.
- **The program starts in the middle.** `start` is in the third module (`DOSCALLS.ASM`), not in `MAIN.ASM`.
- **Segments do not begin on paragraphs.** The second code segment goes on where the first one ends, inside a paragraph.
- **External names declared late.** TASM moves the relocation of a far call when it reads the call before the name's `extrn`. Three
  names, in `NAMES.ASM` and `OPERTEXT.ASM`, are therefore declared at the end of the file, and `LOCATION.ASM` has its part of the
  second segment first. Without this 4 of the 438 relocations are in another place in the table.
- **Calls inside a segment** are `push cs` and a near call, also between modules: TASM does this when the `extrn` is declared inside the
  segment of its target. Do not move those declarations.
