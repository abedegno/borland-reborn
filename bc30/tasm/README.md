# bc30/tasm: Borland C++ 3.0's TASM.EXE, as source

Turbo Assembler 3.0, 115,471 bytes. The 26 modules in [src/](src/) rebuild it byte for byte. It is the successor of
[2.51](../../bc20/tasm/), the assembler of Borland C++ 2.0, and it has its own copy of the source because about 1,700 places changed.

## Status

| | |
|---|---|
| The original | `BIN/TASM.EXE` of Borland C++ 3.0, SHA-256 `c338721a4280f0302a4ba5505a94da2057fa155a83fa512379eecc83738013df` |
| Build | **byte-identical** to the original: header, code, data and the order of the relocations |
| Code that is as in 2.51 | about 29,000 of 35,800 instructions. They have 2.51's names and comments |
| Code that is new or changed | about 6,700 instructions. **Not finished:** many still have provisional names, which give only a place |
| Changes of size | **Possible.** Copies with bytes added in 35 places still work like Borland's (see [Changing the source](#changing-the-source)) |

Provisional names are `sub_SEGMENT_OFFSET` (routines), `L_` and `R_` (places that are jumped to, or are in a table) and `V_OFFSET`
(variables and tables in DGROUP).
The routines of the directives and instructions have the names of their keywords: 3.0's keyword list and its table of 550 routines go
together one to one. The error numbers have the names of their messages. Comments that came from 2.51 have not all been checked against 3.0's code yet.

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

## A breakpoint that was left in

The routine of the directive `%OUT` begins with an `INT 3` instruction (`DIR_PCT_OUT` in `DIRECTIV.ASM`), the breakpoint of a debugger.
Borland's released `TASM.EXE` has it. Without a debugger DOS returns from it at once, so nobody would notice.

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
