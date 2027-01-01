# bc30/bcc: Borland C++ 3.0's BCC.EXE, as source

The compiler for C and C++, 631,487 bytes: 476 KB of code in 1,687 functions and 42 KB of data, in 69 segments. The sources in [src/](src/) and
those of [`CPP.EXE`](../cpp), which is made from the same files, rebuild it byte for byte. It runs in protected mode under Borland's DOS extender.

## Status

| | |
|---|---|
| The original | `BIN/BCC.EXE` of Borland C++ 3.0, SHA-256 `e56c6d228191e33665802e3affd9f44803af7c19c0c5a591c28ad10ffcdada6f` |
| Build | **byte-identical** to the original: the stub, the header, all 69 segments, the 787 entries, the relocations and their order |
| Language | C, except what was assembler in the original: the scanner, the built-in assembler, the start, the interrupt handlers, the small heap, long doubles |
| Names and comments | Every file says what it is for, and every function and variable of its own has a name. The names are ours or 2.0's, as Borland's are lost |
| Changes of size | **Possible.** Copies with bytes added in every C file and in 20 places of the assembler files write the same objects as Borland's |
| It compiles itself | The built compiler makes the same objects from its own sources as Borland's |

## Building

Install the toolchains with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md); Borland C++ 3.0 and 2.0, Turbo C++ 1.01,
Turbo C 2.01 and Turbo C 1.5), then run `make bcc` in `bc30` (or `python3 tools/build.py`). It takes about half a minute.

    make bcc-padtest                                                build copies of other sizes and compare what they do
    python3 tools/build.py CROSSJMP                                 compile one file again, and link
    cd ../cpp; ../../.venv/bin/python tools/match.py --bcc --all    compile every source and compare it with the program
    ../../.venv/bin/python tools/match.py --bcc CROSSJMP --dis all  show the differences in one file
    ../../.venv/bin/python tools/lift.py SEGMENT:OFFSET             print a function of the original in a short readable form

`bcc-padtest` takes about five minutes. Each copy compiles 107 of its own sources, the 26 files of Borland's class library with two sets of switches
each, and some tests for messages, precompiled headers and assembler output: 222 outputs, which are the same as Borland's. All data has
to fit into 64 KB, so large additions should be code.

A line `in BCC: SEGMENT at OFFSET` says where a file is in the program. Files in `../cpp/src` are in both programs, with the differences under `#ifdef BCC`.
[symbols.tsv](symbols.tsv) has the address of every name.

## The files

These are in `src/`, and the folders of [../cpp/src](../cpp/README.md#the-files) go with them.

| Folder | What is in it |
|---|---|
| `codegen/` | from the trees of a function to machine code: blocks (`FLOWBLK.C`), operations (`CODEOP.C`, `CG*.C`), switches, registers (`REGALLOC.C`, `REGVARS.C`), jumps (`JUMPOPT.C`, `CROSSJMP.C`, `BLKLAYOT.C`), the bytes (`EMITINSN.C`); and the optimizations of `-O2`: `FLOWLOOP.C`, `LOOPVARS.C`, `SUBEXPR.C`, `LIVEVARS.C`, `PEEPHOLE.C`. `CGDRIVER.C` has their order |
| `inlasm/` | the built-in assembler, in assembler, with its tables built by macros; `ASMOPND.C` is its connection to the compiler |
| `output/` | segments, debug information, the object file (`OMFWRITE.C`) and the assembler text (`ASMTEXT.C`) |
| `cpp/` | C++: classes (`CLASSDEF.C`), expressions (`CPPEXPR.C`, `CPPCALL.C`), the choice of a function (`OVERLOAD.C`), templates (`TEMPLATE.C`), what the compiler makes by itself (`SPECMEMB.C`, `CTORBODY.C`, `CPPINIT.C`), the names for the linker (`MANGLE.C`) |
| `parser/`, `expr/`, `types/` | statements, declarations and functions; the nodes of C++ and conditions; types, symbols and how classes are related |
| `preproc/` | precompiled headers; the head of `PCH.C` has the layout of the file |
| `lexer/`, `driver/`, `diag/` | tokens that are kept and read again (`TOKSTRM.C`), pragmas; the top level, the configuration; names of types in messages |
| `rtl/` | the parts of the library that `CPP.EXE` does not have |
| `include/` | the headers. `CODE.H` has the records of the back end, `OPTIMIZE.H` those of the optimizer, `CLASSES.H` and `COMPILER.H` those of C++ |
| `BCC.DEF`, `driver/ORDER.ASM` | the attributes and the order of the segments, and the order of the entries |

## How Borland built it

As `CPP.EXE` ([there](../cpp/README.md#how-borland-built-it)), with `-ml -2 -Y -O2 -p`. What `BCC` adds:

- **Segments.** TLINK puts neighbouring code segments with the same attributes into one, up to about 8 KB. Three larger ones (2, 3 and 19) are groups or
  have one name for all their files. Within such a segment a far call becomes `push cs` and a near call only if both files have the same segment name.
- **Borders of the original files.** 3.0's `BCC` ends a record of the object file after 1 KB, and TLINK writes the relocations of a record from its end to its
  beginning. So the order of the relocations tells where a file began, even inside a segment. That showed that `CPPTYPE.C` is a part of `BASES.C`
  here, and that `BUILTINS.C` and `SWITCHES.C` are files of their own.
- **Two code segments in one file.** `TOKSTRM.C` includes `PEEK.C` and has a `#pragma codeseg` behind it: the calls between the two parts are far, but
  an address in the other part has no relocation to the table of entries.
- **The library** is older than the compiler: most of it was made with Turbo C 2.01, and `searchpath()` with Turbo C 1.5.
- **Odd places.** A comment with `match:` marks source that is only known to give Borland's bytes, such as an assignment that nobody needs in `MANGLE.C`.

## Where the code came from

Before the work began the program was compared with its relatives ([tools/survey.py](tools/survey.py)):

| Code | Bytes | Share |
|---|---|---|
| like a function of `CPP.EXE` 3.0 | 72,400 | 15% |
| like a function of 2.0's `BCC`, 60% of the instructions or more | 106,400 | 22% |
| like one of 2.0's, 45 to 60% | 74,700 | 16% |
| like neither | 211,200 | 44% |
| small functions, not compared | 11,100 | 2% |

2.0 kept its records in a heap with a swap file, and 3.0 reaches them with far pointers. The back end's functions have the place of a record in a near pointer (`struct Variable near *variable`).

The IDE of 3.0 has the compiler in it, as 2.0's had, so most of this should serve it too.
