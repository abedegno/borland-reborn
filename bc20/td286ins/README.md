# bc20/td286ins: Borland C++ 2.0's TD286INS.EXE, as source

TD286INS 1.0 fits TD286.EXE, Turbo Debugger for the 286's protected mode, to the machine it runs on.
TD286.EXE has a database of machines, by BIOS checksum, with how each one switches A20 and gets back
from protected mode. TD286INS tests the machine, writes its entry into TD286.EXE, and writes a `.DB` file
to send to Borland. It shipped with Borland C++ 2.0 as a 31,595-byte `.EXE`, written in C and assembler.
The files in [src/](src/) rebuild it byte for byte, with a Turbo C++ 1.00 compiler in which one byte is
changed (below). [TKINST](../tkinst/) is the next version of the same program, for TKERNEL.

## Status

| | |
|---|---|
| The original | `IDE/TD286INS.EXE` of Borland C++ 2.0, 31,595 bytes, SHA-256 `5e7e53bacfcea1edf22adddf18b4f38ddff848ddf6843b18c778137271b86c0e` |
| Source | one C file and one assembler file, and the library modules in [rtl/](rtl/) |
| Build | **byte-identical** to the original, with a changed compiler |

## Building

Install Turbo C++ 1.00 (with its libraries and start-up source) and Borland C++ 2.0 in `toolchains/`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`). The build makes the changed compiler itself, in `build/`. It uses
[../rtl/lib/](../rtl/lib/) and [../tdstrip/rtl/](../tdstrip/rtl/) for most library modules, and the library's headers.

## The sources

| File | What it has |
|---|---|
| [TD286INS.C](src/TD286INS.C) | the program: options, the database, the `.DB` file |
| [ANALYZE.ASM](src/ANALYZE.ASM) | the analysis of the machine. [TKINST's](../tkinst/src/ANALYZE.ASM) has the same code but for a few lines |
| [rtl/](rtl/) | two library modules that differ from every released library's; three more are in [../tdstrip/rtl/](../tdstrip/rtl/) |
| [startup.py](tools/startup.py) | the start-up module, as changes to Turbo C++ 1.00's `C0.ASM` |
| [library.py](tools/library.py) | the change to the compiler, and how the library is put together |

## How Borland built it

- **Compiler: a build of Turbo C++ 1.0 that was not sold**, large model: `TCC -ml`, without `-O`. Turbo C++
  1.00's compiler makes the same instructions but for one thing. When the address of an uninitialised or
  external variable is passed, the original writes the segment as a number that DOS fills in at the
  start (`mov ax, seg x` / `push ax`). All released compilers (Turbo C 1.5 and 2.01, Turbo C++ 1.00 and
  1.01, Borland C++ 2.0) push DS. The variables themselves are read through DS in the original too. That
  rules out `-zG`, the only switch found that gives the segment, because it changes the reads as well.
  Declaring the variables `near`, and compiling as C++ or with `-B`, make no difference. The compiler has one test for the segment of
  initialised data and one for that of uninitialised data. The build makes the second always fail: one
  byte, in `library.py`. That Borland's compiler lacked this test is a conclusion from the program's
  code, not something the files say. No released compiler rebuilds the program as it stands.
- **Library: a little older than Turbo C++ 1.0's.** The start-up module's banner is "Turbo C - Copyright 1990
  Borland Intl.". It is younger than [TDSTRIP's](../tdstrip/) of 1989. The build takes Turbo C++ 1.00's
  `C0.ASM` with the older banner and one more call, and its `CL.LIB` as sold but for twelve modules, which are
  compiled from source here. Five of these have older source than any released library: FARHEAP, FSEEK, PUTC,
  READ and SETUPIO. The other seven have the source of Borland C++ 2.0's: EXIT, FCLOSE, FFLUSH, FOPEN, SETVBUF, TMPNAM and
  WRITE. EXIT, FCLOSE, TMPNAM and WRITE give the same code as Turbo C++ 1.00's own modules, but the order of the
  relocation table shows that Borland compiled them through the assembler (`-B`). The C modules are compiled
  with Turbo C++ 1.00 unchanged. The build fails to match when any of the twelve is left out.
- **Assembler: TASM 2.51** gives the original; no other version was tried.
- **Linker: TLINK 3.0**, from Turbo C++ 1.00. Unlike TKINST, the header has no unused bytes.
- **Names.** The program has no symbols, so all names are descriptive. Most are those of `bc20/tkinst`.
  The names of the uninitialised variables also give the original's order, as the compiler places those
  by a sum over the name.
- **Odd shapes** have a `match:` comment: the order of the variables in TD286INS.C.

## What the code shows

- TKINST came from this program. It has the same options and adds `-k` and `-d`. TD286INS has already the
  routine for the quotes of `-d`, but nothing calls it.
- A test that hangs the machine is skipped when TD286INS is run again, by the checkpoint file
  `__CFGCK.DAT`, as in TKINST.
- `-3` is not in the help. It makes TD286INS stop on a machine without protected mode.
- The `.DB` file has the BIOS's copyright message and version as well, found by words such as
  "Copyright" and "Phoenix" in the ROM. TKINST writes one of them, in place of the machine's name.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running the original program in DOS;
"read" means found in the code only.

| | Where | |
|---|---|---|
| When TD286.EXE cannot be opened for writing it says "Cannot access" and then "Cannot find" as well. | `main` | run |
| The database is not found when there is another `!` before its marker. | `finddb` | run, with a made file |
| It asks for the machine's name also when no `.DB` file is written (`-a -x`): the test jumps to the next instruction. | `getcomment` | read |
| The safety tests of shutdown codes 0Ah and 9P set code 9's "save the 8259 masks" where they mean their own. | `checksafety` | read |
| `-x`, "Don't try to update", does nothing without `-a`. | `main` | read |
| A `.DB` file that cannot be made is not noticed. | `writedb` | read |

In the library, though this program does not call `realloc`:

| | Where | |
|---|---|---|
| `realloc` of a block over 64 KB copies it wrongly, or never ends. | `moveBlock` in FARHEAP | read |
| `realloc(p, 0)` does not return NULL. | `realloc` in FARHEAP | read |

FSEEK and READ have the bugs that [TDSTRIP](../tdstrip/) lists.
