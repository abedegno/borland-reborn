# bc20/tdremote: Turbo Debugger 2.51's TDREMOTE.EXE, as source

TDREMOTE runs on the machine with the program that is debugged. Turbo Debugger runs on another one and
tells it over a serial line to load the program, run it, read and write its memory, and work with files.
[TDRF](../tdrf/) uses it too. It shipped with Borland C++ 2.0 as a 20,738-byte `.EXE`, written in C with
inline assembler. The files in [src/](src/) rebuild it byte for byte, with a Turbo C++ 1.00 compiler in which
six bytes are changed. They also make Turbo Profiler's [TFREMOTE](../tfremote/).

## Status

| | |
|---|---|
| The original | `IDE/TDREMOTE.EXE` of Borland C++ 2.0, 20,738 bytes, SHA-256 `9e2767bb256a15dcddddf9db0cb56614eea6b624a712d85c753333eb4a45e09c` |
| Source | three C files and a header, two C files and a header of [TDRF](../tdrf/), and one library module in [rtl/](rtl/) |
| Build | **byte-identical** to the original, with a changed compiler |

## Borland C++ 3.0's version

`make bc30` builds 3.0's `TDREMOTE.EXE` 3.00 (23,852 bytes, SHA-256
`7d89facb0c3d0bea69b1cabb1b68846a80d1eef47dfd4b2ca2b49c0297190fb2`), byte-identical too, from the same files with `BC30` defined and
TDRF's [NETBIOS.C](../tdrf/src/NETBIOS.C). It is built as [TDSTRIP](../tdstrip/) 3.00: 3.0's own BCC (`-mm -O -Z -d`) and TLINK 5.0, with
2.0's `CM.LIB` as released and the older start-up module. CHILD.C and CPU.C are compiled with `-k- -B`, so TASM 2.51 does their inline
assembler.

- New is `-rn<Name>`: the link can be a NetBIOS session over a network. TDREMOTE adds the name to the network and waits for the
  debugger to call it. When the session ends or is broken, it waits for the next call.
- The kind of 8087 is in a variable of the program's own, no longer in the library's `_8087`.
- 3.0's compiler gives the uninitialised variables addresses in the opposite order of their first declarations, so 3.0's have their own
  lists, and the order in TDREMOTE.H matters.

## Building

Install Turbo C++ 1.00, Turbo C++ 1.01 and Borland C++ 2.0 in `toolchains/`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`). The compiler, the start-up module and most of the library come from
[../tdstrip/](../tdstrip/).

## The sources

In the order of the link:

| File | What it has |
|---|---|
| [TDREMOTE.C](src/TDREMOTE.C) | the options, and one function for each request |
| [CHILD.C](src/CHILD.C) | the program that is debugged: its memory, PSP and interrupt vectors, and why it stopped |
| [CPU.C](src/CPU.C) | the change between TDREMOTE and the program, and the kind of processor |
| [HOOKS.C](src/HOOKS.C) | only in TFREMOTE |
| [WRITEOPT.C](../tdrf/src/WRITEOPT.C), [SERIAL.C](../tdrf/src/SERIAL.C) | TDRF's: `-w`, and the link |
| [TDREMOTE.H](src/include/TDREMOTE.H), [REMOTE.H](../tdrf/src/include/REMOTE.H) | what the files share; the packets and the requests |

`TFREMOTE` is defined for the profiler's program. What only one of the two has is between `#ifdef`s.

## How Borland built it

- **Compiler:** TDSTRIP's, with `TCC -mm -O -d`. [Its README](../tdstrip/README.md) says what the change to it
  is, and why.
- **Inline assembler: TASM 2 with `NOSMART`.** The compiler hands files with `asm` statements to TASM. The
  original has `LEA` where TASM 2 makes a `MOV`, far calls to functions of the same file where it makes a
  `PUSH CS` and a near one, and the long form of `AND` with a small constant. With the directive `NOSMART` TASM 2
  leaves all three as they are. TASM 1.01 makes the short `AND`. So the build passes
  `-TjNOSMART` to the compiler and uses Borland C++ 2.0's TASM. An older assembler that was not tried may do the
  same without the directive.
- **Library:** TDSTRIP's, with two more modules of the same age. MEMSET is in [rtl/](rtl/). PUTS has the source
  of Borland C++ 2.0's.
- **Start-up module:** TDSTRIP's. The word in it that `startup.py` calls not used is the variable `_8087`, which
  this program reads. The build also defines `FIDRQQ` there, the constant that the linker adds for an emulated
  `FSAVE`. Some module must have had it, as no library with it was linked. That it was this one is a guess, and
  makes no difference to the bytes.
- **Names.** The program has no symbols, so all names are descriptive. Those of the uninitialised variables also
  give the original's order.
- **Odd shapes** have a `match:` comment: three statements that do nothing in TDREMOTE.C, and
  `seg errno` in place of `DGROUP` in CPU.C.

## Bugs

Each has a `bug:` comment at its place in the source. All were found by reading the code; none was tried.

| | Where |
|---|---|
| The kind of 8087 is put behind the end of the answer that tells the debugger of it, and so is not sent. | `programStopped` in CHILD.C |
| A directory on another drive that is only looked at becomes the current one there. (TDRF has the same function, and there it was seen to happen.) | `localDir` |

WRITEOPT.C and SERIAL.C have the bugs in [TDRF's list](../tdrf/README.md#bugs).
