# bc20/td286: Turbo Debugger 286's TD286.EXE

TD286.EXE is Turbo Debugger running in the 286's protected mode. It shipped with Borland C++ 2.0. It is made from the same
source as [TD.EXE](../td/), version 2.51, but Turbo C 2.01 compiled it. **The debugger itself is
built from source, byte for byte: 384,144 of the file's 509,661 bytes**, with its code, its library, its data, and the header and
descriptors that A.I. Architects' tool made. **`make build` joins it with the real-mode part, which is from source, too, and the
whole file is byte-identical, 406,586 bytes from source.** The other 103,075 bytes are A.I. Architects' driver and kernel, taken from your own copy.

| | |
|---|---|
| The original | `IDE/TD286.EXE` of Borland C++ 2.0, 509,661 bytes, SHA-256 `592d98a785ce6fc06ea38f8e47b1c531765d4f1e7d6e8b9ec1fee3521f905831` |
| Matched | 141 sources with code, 306,117 bytes: 126 shared with TD.EXE and 15 that only this program has, in `src/`: every byte, address and datum of their segments |
| Not from source | the protected-mode driver and the kernel, two programs of A.I. Architects' between the real-mode part and the debugger |

**Borland C++ 3.0's `TD286.EXE`, Turbo Debugger 3.0, is built from the same sources, too:** `make bc30`, and [../../bc30/td286](../../bc30/td286/).

[PLAN.md](PLAN.md) has the format of the file, how the compiler was found, the kinds of difference and the packages.
[map/segments.tsv](map/segments.tsv) has every code segment with its counterpart in TD's sources. `symbols.tsv`, `dgroup.tsv` and
`matched.txt` are the tables of this program. [TD286INS](../td286ins/) is its installer.

## Building it

    make check      each source by itself against its part of TD286.EXE
    make controls   mistakes that the checks must find
    make build      build/TD286.EXE, compared with Borland's

`make build` needs your own copy of Borland C++ 2.0 in `toolchains/`, as all of this repository does. **It cuts the driver and the kernel from your TD286.EXE each
time it runs; they are not in the repository and go only into `build/`.** [tools/linkreal.py](tools/linkreal.py) makes the real-mode part, and
[tools/link.py](tools/link.py) the debugger: it compiles and assembles all sources, links them with TLINK 3.0 (of Turbo C++ 1.00), makes the protected-mode image of the DOS program and
compares it with the original, from the header `XP` to the end of the file. The linker reports one error, a second `__exitopen`: RESIDENT.C has a
variable with the name of the library's. The original has both variables, so Borland's own link must have met this, too (inferred).

## Its own sources

`src/` has what TD.EXE does not have, or has in another form:

| | |
|---|---|
| `AIKERNEL.ASM` | A.I. Architects' stub, through which the debugger calls the kernel |
| `REALPART.C` | the services of the part in real mode: it loads and runs the program under test, and shares a block of memory with the debugger |
| `MALLOC.C` | the near heap's `malloc()` |
| `lib/` | twelve assembler modules: the start, the environment, starting programs, long arithmetic |

`rtl/` has the modules of the C library that are not equal to a library's of Turbo C or to Borland C++ 2.0's sources in `../rtl/lib`;
[tools/library.py](tools/library.py) compiles and compares all 75 of them that have code, and with `--real` the 54 of TD286L.

An assembler source in `src/` is checked by [tools/asm286.py](tools/asm286.py), all others by [tools/check286.py](tools/check286.py), which lists what is equal
in `matched.txt`; `--controls` makes mistakes that it must find.

## The parts in front of the debugger

The file's first 57AAh bytes are a real-mode program of its own, which calls itself TD286L in its texts. It starts the
kernel, has it load the debugger, and then stays in real memory as the half of the debugger that runs the program.
**All of it is built from source and byte-identical, 22,442 bytes with the header.**
Sizes are measured, and what a part is, is read from its code; [map/real.tsv](map/real.tsv) has the paragraphs.

| Part of TD286L | Bytes | | State |
|---|---|---|---|
| Header | 2,048 | 242 relocations; at 600h the record `AI` with the places of the driver, the kernel and the image. TLINK wrote 600h bytes, and A.I. Architects' tool added the rest | made by [tools/linkreal.py](tools/linkreal.py) |
| Start-up and helpers | 1,458 | the library's `_TEXT`: Turbo C's start-up with three additions of Borland's (a stack option `-m`, a call of TD386 at exit, a table for numbered calls), setargv, setenvp, the stubs for floating point, two helpers, spawn | equal: [src/real](src/real), [src/lib](src/lib) |
| Borland's own code | 6,622 | three modules: `main`, the request handler, loading and freeing the program, vectors, mouse, EMS (4,535 bytes); the switch to the program and the handlers of its interrupts (1,443); the keyboard hook with the recording of keys (643). It is TD.EXE's code of TOOLS.C, VECTORS.C, LOADPROG.C, SWITCH.C, HANDLERS.C, KEYHOOK.C and KEYLOG.C, changed. Turbo C 2.01 `-mm -O -Z` through the assembler (`-B`, several passes) | equal: [TD286L.C](src/real/TD286L.C), [SWITREAL.C](src/real/SWITREAL.C), [KEYSREAL.C](src/real/KEYSREAL.C) with TD's KEYHOOK.C |
| Kernel stubs | 3,398 | A.I. Architects' module that finds or loads the kernel and passes requests to it: the same module as the debugger's seg110, with its two pieces in the other order | equal: [src/AIKERNEL.ASM](src/AIKERNEL.ASM) |
| Library | 7,354 | Turbo C 2.0's, compiled without `-O`, a segment for each module; 27 of the debugger's 75 library segments are in it with the same bytes | **all of it is equal**, 54 modules: `tools/library.py --real` |
| Data | 1,562 | DGROUP; the block that the two halves share is at DS:07C3 | equal |

The debugger asks TD286L with INT 3 and a number in AX. Its handler has a table of 18 requests, which
[src/REALPART.C](src/REALPART.C) lists with what each does there (read in TD286L's code).

Behind TD286L come A.I. Architects' protected-mode driver (56,080 bytes) and kernel (46,995 bytes), each a DOS program of
its own, relatives of [TKERNEL.EXE](../tkernel/). They are not Borland's and are not rebuilt from source: a build of
TD286.EXE takes these two as the original's bytes.

`tools/real286.py` checks the sources of TD286L against the file: every byte, every fixup, and the places of the relocations in
the code. Its names are in `real.tsv`.
