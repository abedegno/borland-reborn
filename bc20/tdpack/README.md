# bc20/tdpack: Turbo Debugger 2.5's TDPACK.EXE, as source

TDPACK makes Turbo Debugger's symbols in an `.EXE` or `.TDS` file smaller. It keeps names, types and members
once that are there more than once. It shipped with Borland C++ 2.0 as a 25,600-byte `.EXE`, written in Turbo
Pascal with a little assembler. The files in [src/](src/) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/TDPACK.EXE` of Borland C++ 2.0, 25,600 bytes, SHA-256 `e30873a836b09a01ba950daf19f222ecacacc7ae909cb8cd806e25793889d965` |
| Source | six Pascal files, one of them from [../tdmap/](../tdmap/), and one assembler file |
| Build | **byte-identical** to the original, with released tools |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)). The setup script does
not install Turbo Pascal 6.0 yet: copy `TPC.EXE` and `TURBO.TPL` from its disks to `toolchains/TP60/`. Then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## The sources

| File | What it has |
|---|---|
| [TDPACK.PAS](src/TDPACK.PAS) | the program |
| [TDINFO.PAS](src/TDINFO.PAS) | the records of the symbols |
| [PACKMSG.PAS](src/PACKMSG.PAS) | the messages and the help |
| [QSORT.PAS](src/QSORT.PAS) | quicksort, with the caller's routines to compare and swap |
| [STRS.PAS](src/STRS.PAS), [STRASM.ASM](src/STRASM.ASM) | strings, file names, and comparing memory |
| [../tdmap/src/HUGEPTR.PAS](../tdmap/src/HUGEPTR.PAS) | blocks of more than 64 KB |
| [../tdmem/tools/tpbuild.py](../tdmem/tools/tpbuild.py) | the build |

## How Borland built it

- **Compiler: Turbo Pascal 6.0** (10-23-1990). The run-time library's code in the program is that of 6.0, and
  differs from that of 5.0 and 5.5.
- **Assembler.** The code of STRASM has the instruction codes that TASM writes. The build uses Borland C++
  2.0's TASM 2.51. Which version Borland used does not show.
- **Switches.** `{$S+}` shows in three units and `{$I+}` in one of them. `{$M 8192,16384,655000}` is in the
  header of the `.EXE` file.
- **Units.** The division into units shows in the segments, but for TDINFO, which has no code. It is there
  because two of the program's tables come after the constants of STRS.
- **Small routines** that test a flag or look up a number are `inline`. The code of each is repeated at
  every use, with its arguments pushed and popped again.
- **Names.** The program has no symbols, so all names are descriptive. TDUMP has names for the kinds of type
  and for the C++ parts of the symbols. Which of these parts is which is partly a guess, as TDPACK only
  copies them.
- `WriteDebugInfo` declares two variables that nothing uses, and `WriteReport` one. They show only as room on
  the stack.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running the original program in
DOS with small files; "read" means found in the code only.

| | Where | |
|---|---|---|
| **A type that is the only one of its kind keeps the old numbers of the types and members in it.** In a small C program, an array of `struct Pt` had elements of type 30 after packing, and there were 27 types left. | `MapTypeRefs` | run |
| **All references of the same size become the same type.** In a small C++ program, `long &` and `char &` became `int &`. The same goes for pointers to members. | `SameType` | run; the pointers read |
| **A C++ `struct` makes it write over its own tables.** The members of a struct from Borland C++ 2.0 end with a record that TDPACK does not see as the end, so it goes on through memory. In a program with 14 members it stopped at number 300. That program and a smaller one had duplicates, but TDPACK said "No packing required". | `LoadTypes` | run; the numbers with a copy that writes them out |
| When names change too, the size of such a struct is changed as if it were a name. | `MapClassMembers` | read |
| A read-only file is "not found". | `FileExists` | run |
| The heap is taken as 64 KB longer than it is, so "Insufficient memory" can come too late. | HUGEPTR, `EndOfHeap` | the wrong size run, with a test program that uses the unit; the rest read |
| More than 32,767 types or members get too little memory for their tables. | `LoadTypes` | read |
| More than 32,767 names or types are not sorted. | QSORT, `Sort` | read |
