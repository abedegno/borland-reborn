# bc20/tdconvrt: Turbo Debugger 2.51's TDCONVRT.EXE, as source

TDCONVRT turns the CodeView symbols that Microsoft's compilers and LINK put in a program into Turbo
Debugger's. It writes a new `.EXE`, or with `-c` a `.TDS` file with only the symbols. It shipped with Borland
C++ 2.0 as a 35,366-byte `.EXE` written in C. The files in [src/](src/) rebuild it byte for byte, with a Turbo
C++ 1.00 compiler in which six bytes are changed.

## Status

| | |
|---|---|
| The original | `IDE/TDCONVRT.EXE` of Borland C++ 2.0, 35,366 bytes, SHA-256 `0b6a0daa7c75f1ec47b0e71510e224d6caa7c12d094a4525e25d00ee71ce57fa` |
| Source | nine C files, three headers, and two heap modules in assembler in [rtl/](rtl/) |
| Build | **byte-identical** to the original, with a changed compiler |

## Building

Install Turbo C++ 1.00, Turbo C++ 1.01 and Borland C++ 2.0 in `toolchains/`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`). The build uses the tools of [../tdremote/](../tdremote/) and [../tdstrip/](../tdstrip/).

## The sources

In the order of the link:

| File | What it has |
|---|---|
| [CACHE.C](src/CACHE.C) | the cache that the input and the output go through |
| [READER.C](src/READER.C) | the first reading of the symbols, which counts everything |
| [TDCONVRT.C](src/TDCONVRT.C) | the options, the names of the files, and the messages |
| [MEMORY.C](src/MEMORY.C) | memory, with an error when there is none left |
| [NAMES.C](src/NAMES.C) | the table of names |
| [LISTS.C](src/LISTS.C) | how many symbols a module has in each segment |
| [READNAME.C](src/READNAME.C) | reads a name |
| [CONVERT.C](src/CONVERT.C) | the second reading, which writes Turbo Debugger's tables |
| [FARMEM.C](src/FARMEM.C) | strings, memory and files through far pointers |
| [NEARHEAP.ASM](rtl/NEARHEAP.ASM) | `malloc` and `free` |
| [CODEVIEW.H](src/include/CODEVIEW.H), [DEBUGTAB.H](src/include/DEBUGTAB.H) | CodeView's records, and Turbo Debugger's |

## How Borland built it

- **Compiler:** TDSTRIP's, with `TCC -mm -O -d`. [Its README](../tdstrip/README.md) says what the change to it
  is, and why. CONVERT.C needs `-y` as well, which keeps the compiler from joining equal code of different
  statements. READER.C does not come out right with `-y`.
- **Inline assembler: TASM 2 with `NOSMART`**, for CACHE.C and FARMEM.C, as in [TDREMOTE](../tdremote/README.md).
- **The near heap is a changed copy of the library's**, and was linked before the library. Its `malloc` takes
  the free block that fits best, where the library's takes the first that is large enough. It also has a
  function for the free memory, which nothing calls. It is assembled with `NOSMART` too.
- **Library:** TDSTRIP's, with MEMSET of [TDREMOTE](../tdremote/), FBRK of Turbo C++ 1.00's library, and an older
  far heap, FARHEAP in [rtl/](rtl/). That one is made from the source of Borland C++ 2.0's in
  [../rtl/lib/](../rtl/lib/). The libraries of Turbo C++ 1.00 and 1.01 and Borland C++ 2.0 have other
  versions. That this one is older is a conclusion from its code.
- **Names.** The program has no symbols, so all names are descriptive. Those of the uninitialised variables also
  give the original's order.
- **Unused data.** READER.C has 4 and 20 bytes of variables that nothing uses. Only the gaps they leave show
  that they were there. How many they were, and of what types, is not known.

## What the code shows

- It reads the symbols of CodeView 2 and 3 (`NB00`) and those of LINK before CVPACK (`NB02`). It refuses
  version 1, packed symbols, based types and the `alloc_text` pragma.
- The symbols it writes are Turbo Debugger's version 2.09.
- A module without line numbers gets no local symbols, as its segment is found through the lines.
- `bySegment`, which would choose another way to sort the symbols, is never set.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running Borland's program in DOS
with small files made for it; "read" means found in the code only.

| | Where | |
|---|---|---|
| **`TDCONVRT X X` deletes X.EXE.** The output is opened first and empties the input. Then the input has no symbols, and the program deletes its output before it ends. | `main` | run |
| **The second entry of every module but the first is skipped.** When those are its line numbers, the module loses its lines, its scopes and its symbols, and other tables are damaged. In the test the first module's record was too, and a file that should have 1,536 bytes had 263,168. Mostly the second entry has the public symbols, and then it does no harm. | `readModules` | run |
| A label inside a function gets its symbol's place in the input file as its address. | `convertLocals` | run |
| A function's type is looked for in the wrong place. So whether its parameters must be turned round, as a C function's must, is decided by other bytes. | `convertLocals` | read |
| When the start of a bit field is written, half of its offset has no value. | `convertMembers` | read |
| A full disk is not noticed when the cache writes a block. | `writeBlock` | read |
| `endCache`, which is never called, uses a block after it is freed. | `endCache` | read |

In the heap modules, in functions that this program does not call:

| | Where | |
|---|---|---|
| `farrealloc` copies a block of more than 64K wrong, and some sizes make it go on for ever. | `moveBlock` in FARHEAP | read |
| `realloc` gives a wrong address, not NULL, when there is no room. | `moveBlock` in NEARHEAP | read |
| `realloc` and `farrealloc` do not notice a size that is too large, and do not give NULL when they free a block. | `_realloc`, `_farrealloc` | read |
