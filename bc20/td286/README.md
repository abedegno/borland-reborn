# bc20/td286: Turbo Debugger 286's TD286.EXE

TD286.EXE is Turbo Debugger running in the 286's protected mode. It shipped with Borland C++ 2.0. It is made from the same
source as [TD.EXE](../td/), version 2.51, but Turbo C 2.01 compiled it. **139 sources
are equal to its segments, 299,688 of 315,168 bytes of code, and so is the whole library, 9,042 bytes.** It cannot be built yet.

| | |
|---|---|
| The original | `IDE/TD286.EXE` of Borland C++ 2.0, 509,661 bytes, SHA-256 `592d98a785ce6fc06ea38f8e47b1c531765d4f1e7d6e8b9ec1fee3521f905831` |
| Matched | 124 sources shared with TD.EXE and 15 that only this program has, in `src/`: every byte, address and datum of their segments |
| Left | one segment of the debugger (RUN.C, seg098), the data, the link; and the protected-mode driver and kernel in front of it, relatives of [TKERNEL.EXE](../tkernel/) |

[PLAN.md](PLAN.md) has the format of the file, how the compiler was found, the kinds of difference and the packages.
[map/segments.tsv](map/segments.tsv) has every code segment with its counterpart in TD's sources. `symbols.tsv`, `dgroup.tsv` and
`matched.txt` are the tables of this program. [TD286INS](../td286ins/) is its installer.

## Its own sources

`src/` has what TD.EXE does not have, or has in another form:

| | |
|---|---|
| `AIKERNEL.ASM` | A.I. Architects' stub, through which the debugger calls the kernel |
| `REALPART.C` | the services of the part in real mode: it loads and runs the program under test, and shares a block of memory with the debugger |
| `MALLOC.C` | the near heap's `malloc()` |
| `lib/` | twelve assembler modules: the start, the environment, starting programs, long arithmetic |

`rtl/` has the modules of the C library that are not equal to a library's of Turbo C or to Borland C++ 2.0's sources in `../rtl/lib`;
[tools/library.py](tools/library.py) compiles and compares all 76 of them.

An assembler source in `src/` is checked by [tools/asm286.py](tools/asm286.py), all others by [tools/check286.py](tools/check286.py), which lists what is equal
in `matched.txt`; `--controls` makes mistakes that it must find.
