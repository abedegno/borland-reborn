# bc20/temc: Borland C++ 2.0's TEMC.EXE, as source

TEMC 2.0 is the Turbo Editor Macro Compiler. It compiles a script (`.TEM`) with keys and macros for
the editor of the Borland C++ 2.0 environment, and puts the result into the environment's
configuration file: `TEMC [-c] SCRIPT TCCONFIG.TC`. It shipped as a 47,968-byte `.EXE` written in C.
The files in [src/](src/) rebuild it byte for byte.

The same source builds the TEMC of Turbo C++ 1.01 and of 1.00; see
[below](#the-versions-of-turbo-c-101-and-100).

## Status

| | |
|---|---|
| The original | `IDE/TEMC.EXE` of Borland C++ 2.0, 47,968 bytes, SHA-256 `228da27315263c51f67ede5a018172d9a403e781f41ee63e60d590c707ed2005` |
| Source | six C files and two headers, below: 74 functions |
| Build | **byte-identical** to the original |
| Turbo C++ 1.01's | `BIN/TEMC.EXE`, 34,032 bytes, SHA-256 `0389a0361dd7f294f69ffcee31383cda5211a0b477c75e1cc2a45315f0b54322`: **byte-identical** |
| Turbo C++ 1.00's | `BIN/TEMC.EXE`, 33,984 bytes, SHA-256 `27f8a88315a6980c47957591389124943c34b904825f6c737c5d612366e84a4c`: **byte-identical** |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py --bc20`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`). The build uses [../trancopy/src/PUTC.C](../trancopy/src/PUTC.C).

## The sources

In the order of the link:

| File | What it has |
|---|---|
| [PARSER.C](src/PARSER.C) | the grammar and its tables, the parser with its repair of errors, and the messages |
| [ACTIONS.C](src/ACTIONS.C) | what each rule does: symbols, macros and keys, and the command table made of them |
| [MAIN.C](src/MAIN.C) | `main`: the arguments, reading the script, and the summary at the end |
| [SCANNER.C](src/SCANNER.C) | splits the script into tokens |
| [KEYS.C](src/KEYS.C) | the keys that the editor and the environment use themselves (data only) |
| [CONFIG.C](src/CONFIG.C) | reads and writes sections of the configuration file |
| [CONFIG.H](src/include/CONFIG.H) | the format of the configuration file and of the command table |
| [TEMC.H](src/include/TEMC.H) | what the modules share |
| [GRAM101.H](src/include/GRAM101.H) | the grammar's tables of Turbo C++ 1.0x |
| [NAMES101.H](src/include/NAMES101.H) | the predefined names of Turbo C++ 1.0x |

## How Borland built it

- **Compiler: Borland C++ 2.0's BCC**, compact model: `BCC -mc -N -d -K -O -Z -G -y`. Without any one
  of these the program differs. `-y` (line numbers) shows only in ACTIONS.C, where it keeps `-O` from
  joining some code; `-v` in its place gives the same. The build gives all files the same switches,
  though not every file proves each one. `-a` and `-r-` can be ruled out, and `-C` cannot.
- **Library: Borland C++ 2.0's `CC.LIB`**, with the PUTC module of TRANCOPY.EXE
  ([../trancopy/](../trancopy/)) in place of the released one, as in the environment's other programs.
- **Linker: TLINK 4.0**, with `/i`, which writes the uninitialised data and the stack into the file.
- **The parser** is the work of an LALR(1) parser generator, but not of yacc. The names of the
  grammar's symbols are in the program, and all 63 rules follow from the tables. They are at the top of
  PARSER.C.
- **The modules** follow from the order of the code and the data. That KEYS.C was a file of its own
  is a guess.
- **Names.** Except for the grammar's symbols, all names are descriptive. Those of the uninitialised
  variables also give the original's order, as BCC places those by a hash of the name.

## What the code shows

- A configuration file is a header and then sections, each an id, a size and data. TEMC replaces section
  9, the command table, and copies the rest (CONFIG.H).
- TEMC loads the old table first, so a script adds to it or changes it. With `-c` it starts with an
  empty table.
- The parser repairs an error by trying every token that could stand there, in front of the wrong token or
  in its place, and also leaving the wrong one out. It takes what lets it read on for longest.
- `showReduction`, a trace of the parser, is never called. Two buffers of 4 KB and 1 KB are allocated and
  not used, and KEYS.C has a table of letters that nothing reads.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running Borland's program in
DOS with small files; "read" means found in the code only. What the environment does with a wrong table was
not tried.

| | Where | |
|---|---|---|
| **The exit code is the wrong way round**: 1 after a good run, 0 after errors. | `main` | run |
| **A configuration file without a command table does not get one.** The section goes after the end marker, where TEMC itself does not find it, and each run adds another. | `writeSection` | run |
| **More than eight keys that start a sequence** (`Ctrl-K+...`) give a wrong table, without a message. | `newTable` | run |
| **A missing parameter joins two macros**: `InsertText;` or `MoveToMark;` takes the end of the macro as its parameter, and goes on into the next one. | `codeLength` | run |
| A number takes two bytes, and is read back as one: `MoveToMark(768)` gives an error about "SetReturnCode". A parameter for a command that has none is taken as commands: `SetInsertMode(1)` loses it. | `codeLength` | run |
| Numbers such as `0x10` are accepted, and are 0. `1.5` is 1. | `actNumber`, `scan` | run |
| Lines inside comments are not counted, so line numbers after them are too low. | `scan` | run |
| A string that ends in `\\` is "unterminated". | `scan` | run |
| Giving a key such as Ctrl-Q its own command after `Ctrl-Q+B` loses `Ctrl-Q+B`, without a message. | `findKey` | run |
| A script can give a key twice without the error for it, if the old file has the key. | `findKey` | run |
| `Alt--` and `Alt-=` have codes, but the grammar has no such keys. The keys `'`, `` ` ``, `~`, `#` and `$` are in the grammar, but the scanner does not pass them. | `parse`, `scan` | run |
| After "Commands after a "SetReturnCode" macro", every key that follows gives the same error. | `actAssign`, `actMacro` | run |
| An undefined name with parameters gives "Parameters to a macro call illegal". | `actCommandArgs` | run |
| Buffers without a check. An undefined name of 150 letters ends the program without a message; a string of 170 characters in the wrong place, or one of 9500 as a parameter, hangs it. | `makeMessage`, `report`, `actGoal` | run |
| If section 9 is inside a section 8, the sections after that are lost. Tried with a made-up file; whether the environment writes such files is not known. | `copyUntil` | run |
| The Ctrl-Z after the script can be written one byte past its block. | `main` | read |
| A comment that breaks off right after a `*` at the end of the file is searched for its end in the memory after it. | `scan` | read |
| Errors while copying the sections before the table are ignored. | `writeSection` | read |
| `read` is not checked, a file can stay open, and `_fmode` stays binary. | `readSection` | read |
| A byte is stored before the buffer is made larger. | `actCommand` | read |

## The versions of Turbo C++ 1.01 and 1.00

`make tc101` and `make tc100` build them. The differences are under `TC101`, and what only 1.00 has is
under `TC100`. The build needs Turbo C 2.0, Turbo C 2.01 and Turbo C++ 1.01 in `../../toolchains`, and the
original to compare with.

How they were built:

- **Compiler: Turbo C 2.01**, `TCC -mc -d -K -O -Z -G`. Without any one of these the program differs, and
  also with `-N` or `-a`. `-y` makes no difference.
- **Startup: Turbo C 2.01's `C0C.OBJ`. Library: Turbo C 2.0's `CC.LIB`**; the one of 2.01 does not fit.
- **Linker:** the build uses Turbo C++ 1.01's TLINK 3.01. For 1.01's TEMC, TLINK 3.00 and 4.0 give the same
  file, and the TLINKs of Turbo C 2.0 and 2.01 do not. There is no `/i`, so the file is smaller.
- The files and their order are those of 2.0. Turbo C 2.01 orders uninitialised variables by another
  hash of the name, so the source has a second set of names for that order (`match:` comments).

What a user of 1.0x would notice:

- There is no `-c`. TEMC always adds to the old table, and the configuration file must exist. It must be
  of version 0Axxh; 2.0 wants 0Bxxh.
- Ctrl with a digit or a punctuation mark is an invalid key, and so is `Alt-Bksp`. The names
  `star`, `minus`, `plus`, `space` and `prtsc` are missing, and so are `@` between keys and `^`.
- The editor has fewer commands of its own. PageUp, HomeCursor and others are macros of several commands.
  RestoreLine, MarkLine, MarkWord, OpenLine and BreakLine are names that 2.0 does not have.
- The buffers do not grow. A macro of more than 1024 bytes ends the program with "Script too complex".
- A second "SetReturnCode" in a macro is an error. In 2.0, any command after the first one is.

Bugs that 2.0 does not have. As above, what the environment does with a wrong table was not tried.

| | Version | |
|---|---|---|
| **The table is written after errors, too.** A key with an undefined command gets an empty macro, and the macro of an invalid key goes to the key that was read before it, if need be one of the old file. | both | run |
| **InsertText from the old file can be lost.** TEMC reads on for 255 bytes too many there. If two commands that leave the editor stand in those bytes, the key becomes Exit. | both | run |
| **Ctrl and Alt are exchanged for F1 to F10**: `Ctrl-F1` sets Alt-F1. | 1.00 | run |
| **A 1 inside a macro ends it.** `Exit` has one, and loses a byte of its command. | 1.00 | run |
| **More than 1000 bytes of macros give a wrong table**, without a message. | 1.00 | run |
| `MoveToPrevPos` is a macro that begins with the code of SetPrevPos, so it seems to set the position, not to go there. | both | codes seen in the file, not tried in the editor |
| The check of the size of the name table never finds it too small. | both | read |

Uncertain: 1.0x allocates a second stack of names that nothing uses, and has a few variables without a
use. What they were for is a guess.
