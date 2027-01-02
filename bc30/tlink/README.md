# bc30/tlink: Borland C++ 3.0's TLINK.EXE, as source

Turbo Link 5.0, 149,033 bytes. The sources in [src/](src/), with eight files that did not change since
[TLINK 4.0](../../bc20/tlink/), rebuild it byte for byte. It is the first of the programs here that run under Borland's DOS
extender: a small DOS program at the front loads it into protected mode.

## Status

| | |
|---|---|
| The original | `BIN/TLINK.EXE` of Borland C++ 3.0, SHA-256 `ac0ac8b0084e06e9916ee12602aa4fcba998f7b702fc2adf4a213564288147c7` |
| Build | **byte-identical** to the original: the stub, the header, all 13 segments, the relocations and their order |
| Names and comments | Every routine and every variable has a name, and nearly every routine a comment. No name is made from an address |
| Changes of size | **Possible.** Copies with bytes added in 26 places still work like Borland's (see [Changing the source](#changing-the-source)) |

The same sources, with `IDE` defined, are the linker inside the IDE `BC.EXE` ([../bc/PLAN.md](../bc/PLAN.md)); only that one has `core/IDEHOST.ASM`
and `asm/BOSSDATA.ASM`.

Borland's own names are lost, so all names are ours, except those of the heap library's entries, which are in `DPMIMEM.DLL`.

## Building

Install the toolchains with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make tlink` in
`bc30` (or `../../.venv/bin/python tools/build.py`). It takes about five seconds.

## Changing the source

`make tlink-padtest` in `bc30` builds copies of TLINK with bytes added in the code, the data and the stub, links eight programs with
them (among them a Windows program, C++ with debug information, also with `/Vt`, and TLINK itself), and compares the programs, maps and messages with
those of Borland's TLINK. Copies with 1 to 7, 16 and about 300 bytes in all 26 places at once, and with larger tables, gave the same
24 files. The test takes about half a minute. It does not reach every routine, so an address in a rarely used one could still be a number.

The linker's variables are named by their offset (`src/core/TABLES.INC`), as in 4.0. A new variable goes at the end, and `TLBSS_SIZE` grows.

## The files

| Files | What they are | Made with |
|---|---|---|
| `src/core/` | the linker itself, 14 modules, and its messages and tables | TASM 3.0 |
| `src/stub/` | the "BOSS stub" 3.2, the DOS program at the front. `BCC`, `CPP` and `MAKE` have exactly the same one; `TASMX` has it with other options | TASM 3.0, Turbo C++ 1.01's TLINK |
| `src/UNMANGLE.C` | turns C++ names back into C++, now with templates, nested classes and pointers to members | Borland C++ **2.0**'s BCC |
| `src/asm/YOMCLNT.ASM` | the program's side of "YOM", the heap library in `DPMIMEM.DLL` | TASM 3.0, in one pass |
| `src/asm/`, `src/rtl/` | Ctrl-Break, `setjmp()`, an exit routine that nothing calls, `strncmp()` | TASM 3.0, Turbo C 2.01 |
| `src/ORDER.ASM`, `src/TLINK.DEF` | the order of the segments and their attributes | |
| `../../bc20/tlink/src/` | the other string routines, `CHARCASE.C` and the table of character classes, as in 4.0 | Turbo C 2.01, TASM 3.0 |

## How Borland built it

- TLINK 5.0 linked itself, with its undocumented option `/Tb`, which makes a program for the DOS extender. The extender calls itself
  "BOSS". The program's own name in the header is `tlinkd`.
- Two segments have the undocumented attribute `REAL` in the `.DEF` file: the Ctrl-Break handler and the data group, which DOS uses from real mode.
- The stub's header has the version bytes of TLINK 3.0, the one of Turbo C++ 1.0, and its far call was not turned into a near one,
  as TLINK 5.0 does.
- Behind the first segment the file has 1,536 bytes that nothing uses. TLINK reserves room for the relocations it counts in its first
  pass, and it counts the repeats of data in `dup` form as relocations, even where they need none. The two tables of record handlers
  are such data. Written with `dup` they give exactly this room.
