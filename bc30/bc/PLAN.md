# The IDE of Borland C++ 3.0: survey and plan

`BC.EXE`, 1,359,792 bytes, is the integrated environment for DOS. It is a program for protected mode with 188 segments: 884,980 bytes
of code in 4,078 functions, and 240,357 bytes of data. This is what `tools/survey.py` found, by comparing
each function with the sources that this repository has.

## How much is known

| Part | Segments | Source | Same or nearly the same instructions | Alike |
|---|---|---|---|---|
| The compiler | 72, 73, 124 to 176 | [`../bcc`](../bcc/) and [`../cpp`](../cpp/) | 441,675 | 8,014 |
| The IDE itself | 1 to 62, 177 to 183 | [`../../bc20/bc`](../../bc20/bc/), the IDE of 2.0 | 249,511 | 21,181 |
| The linker | 64, 184, 186 | [`../tlink`](../tlink/) | 36,592 | 14,675 |
| The librarian | 68, perhaps 69 | [`../../bc20/tlib`](../../bc20/tlib/) | 1,577 | 279 |
| Together | | | **729,355 (82%)** | 44,149 (5%) |
| No known source, or too small to tell | | | 111,476 (13%) | |

"Nearly the same" is a share of at least 0.75 equal instructions in order, without addresses and constants; "alike" is 0.60. This does not say that a
source is right: constants, addresses and data are not compared. Exactly the same instructions come from the
compiler's source as it is for 156,447 bytes, and from 2.0's IDE as it is for 82,037.

This was the state before the work. The survey compared C sources only. Segments 65, 66, 67, 70 and 74, which it lists without a source, are 2.0's assembler: the editor's engine, the
screen library and the memory handles. Of 37,275 bytes in them, 28,910 are in functions that are at least 0.75 like 2.0's. Still without a source are
segments 8 (5 KB, next to 2.0's `RUNDEBUG`), 69 (9.7 KB), 48 (2.8 KB) and parts of 1 and 34.

## How Borland built it

| Part | Compiler and switches | How sure |
|---|---|---|
| The compiler | 3.0's BCC, `-ml -2 -Y -O -Z -G -p`, without the optimisations that are new in 3.0. `BCC.EXE` has the same source with `-O2` | 136 of 206 functions in 13 files have the same instructions; with `-O2` 69 |
| The IDE | 2.0's BCC, `-ml -p -Y -O -Z -d`, for the 8086 | every file was tried with both compilers and several sets of switches; nearly all have the most equal functions with these. `-Z` changes nothing in the seven files tried without it |
| The debugger's evaluator, the call stack and the messages (177 to 183, 185) | 3.0's BCC with the compiler's switches, `-ml -2 -Y -O -Z -G -p` | `SHOWCHAR` is equal as a whole; `MESSAGE` has 12 equal functions instead of 2 |
| The IDE's assembler files | TASM 2.51, `/ml /m3` as in 2.0 | 33 files are equal |
| The linker (186) | TASM 3.0, `/ml /m5` and `IDE` defined, its modules byte-aligned | all 13 modules are equal |
| The linker's demangler (184) | 3.0's BCC, `-ml -2 -p -Y -O -Z -G -K -b-`. In `TLINK.EXE` it is from 2.0's | equal, with its data |
| The arithmetic for `long double` (64) | TASM for most of it; the C files Turbo C 2.01, `-mm -p` | equal |

So the IDE was still compiled by the compiler before, as [`MAKE`](../make/) was.

## State

**The code of the compiler part is done.** `cd ../cpp; ../../.venv/bin/python tools/match.py --ide --all` compares it: all 1,544 functions in 112
files are equal, C and assembler, and together they are the whole 465,708 bytes of segments 72, 73 and 124 to 176. Nearly all are the sources that build
`BCC.EXE` and `CPP.EXE`; only three small files are the IDE's own, in `src`. `symbols.tsv` has the names found so far. Nothing of `BC.EXE` has been linked
yet.

What the comparison showed:

- The places of the files are those of `BCC.EXE`, in the same order, and each has a line `in the IDE: segment at offset`.
- The code generator (segments 126 to 146) was compiled with `-K -b-`, unsigned characters and small enums. The front end was not. A source says so with
  `opts in the IDE:`. A variable that is a byte in the IDE and a word in `BCC.EXE` is an enum.
- The compiler in the IDE cannot give member functions their object in registers (`-Oo`), and has no LDS operation for it. All operations after it have
  numbers that are lower by 2.
- It can also read one expression for the debugger (`COMPILER_USE` is 3). Then names come from the debugger's tables, `function.variable` is allowed, and
  strings, `new` and `delete` are not.
- It lets the user stop it, goes back to the IDE with `longjmp` when memory is out, keeps the column of a message, and tells the project manager about
  include files.
- Segment 164 is where the IDE and the compiler meet: `OPTIONS.C` and `COMPEND.C` of `BCC.EXE`, and between them `src/main/DEFAULTS.C` and
  `src/eval/EVALBEG.C`. The options block is the one of the dialogs: its texts point into the buffers of the dialog boxes. Options that only the command
  line has are left out. When a file has inline assembler, the compiler returns 4 with the names and arguments for TASM, and the IDE runs it.
- `OPTIONS.C` and `COMPEND.C` in `BCC.EXE` are from 2.0's compiler; in the IDE they are from 3.0's like the rest.
- The messages (segment 185) are not the compiler's `DIAG.C`: the three functions that report an error stand in the module of the message window, as in
  2.0's `make/MESSAGE.C`. They belong to the next step.
- Without the optimisations the code shows more of the source: an empty `case X: break;` leaves a dead jump where it stands, variables have their places in the
  order of their declaration, and counters that nobody reads are still there. None of this can be seen in `BCC.EXE`, so its sources are now nearer to
  Borland's.

## The IDE's own files

They are the sources of 2.0 in [`../../bc20/bc/src`](../../bc20/bc/src/), which also build `TC.EXE` of Turbo C++ 1.01. What is different in 3.0 stands under
`#ifdef BC30`. `cd ../bcc; ../../.venv/bin/python ../cpp/tools/match.py --own --all` compares them with `BC.EXE` 3.0; `--own --dis FUNCTION FILE` shows a
difference. A source has its place in a line `in 3.0: segment at offset`, and `cc in 3.0: BC30` or `opts in 3.0:` where they are not the usual ones.

**All 2,281 functions are equal, and so are all 202 files with code**, with the heap library's client, the arithmetic and the demangler below. In
`PICKCOLR` and `VIDEO` the order of the variables gave the names `tempColours` and `vectors`: 2.0's compiler sorts by a hash of the name.

With the compiler part, the linker and the run-time library, **all of the code of `BC.EXE` has a source**: 884,903 of 884,980 bytes, and the other 77 are
zeros between files. `tools/coverage.py` counts this from the output of `match.py`. Each file was compared by itself; nothing is linked yet.

What is different in 3.0 and was found so far:

- The program is large model. A pointer that was near only because of the medium model is far now; those that 2.0 has as `near` stayed near, and so did those to
  the help pages and into the debugger's tables.
- The place of a window has words, not bytes, and a window's record has a far pointer to its kind.
- What `setjmp` keeps has 20 bytes, not 14.
- A breakpoint has up to 42 addresses, because one line can be in several functions made from a template.
- The record of an editor window is 2 bytes longer. Where is inferred.

- The debugger's half that runs in real mode is 2.0's loader `BCX.EXE` (`bc20/xloader/src/loader`), now in segments 8 and 63. It asks the IDE through an
  address that DPMI function 303h gives (`RUNDEBUG.ASM`).
- The evaluator knows variables in registers of optimized code, nested types and members of virtual bases.
- The librarian (`TLIB`) is inside the IDE: [`src/library`](src/library/). `LIBCMD.C` still reads a command line, which the project manager writes for
  it. Its memory manager (`LIBMEM.C`) is new.
- There is no overlay manager any more. `OVRHEAP.ASM` has its functions, and they ask the DOS extender's heap.

`bc20/bc` has to stay equal: `tools/idetest.py` there (2 minutes), and `make trial-tc101` for Turbo C++ 1.01.

## The linker

It is `TLINK.EXE` 5.0's, from the same sources in [`../tlink/src`](../tlink/src/). What is different stands under `ifdef IDE`:

- `src/core` is segment 186, with the messages in 105 and the built-in names in 188. `.venv/bin/python bc30/bc/tools/linkercheck.py`, from the top of the
  repository, assembles it and compares every byte; the names of the rest of the IDE that it uses have to be at their places in `symbols.tsv`.
- `core/IDEHOST.ASM` is only in the IDE: it starts the linker with the parameters of the dialogs and the project, and reports to the message window.
- The linker shares the memory with the IDE, so its tables are blocks of the heap library that can be swapped out, and a block is brought back before it is used.
- `UNMANGLE.C` is segment 184. What it returns is an enum there, one byte.
- Segment 64 has `YOMCLNT.ASM`, the client of the heap library, as in `TLINK`, `CPP` and `BCC`. Behind it stands `BOSSDATA.ASM`, which only the IDE has: it
  gives a segment that the DOS extender holds to the heap library.
- The rest of 64 is the arithmetic for `long double`: the files of `CPP.EXE` and, for decimal digits, the debugger's `LDTOTEXT.C`.

## The run-time library

Segment 1 begins with the start-up code (`src/main/C0.ASM`) and DOS's file functions (`DOSFILE.ASM`). Behind them, from 0863 to 1D56, stand 48 modules of
3.0's C library, from the sources in [`../../bc20/rtl/lib`](../../bc20/rtl/lib/). Borland compiled them again with pascal functions; only those with `...`
and a few others are cdecl. `.venv/bin/python bc30/bc/tools/librarycheck.py`, from the top of the repository, does the same with changed copies of the
headers, and compares every byte of code and data. All modules are equal. `SEARCHP.C` is a version before the one in the library: in the root directory it
makes a path with two backslashes (`ifdef IDE`).

## The data

`tools/datacheck.py` compiles each file that has nothing but data and compares it with its segment: every byte, every pointer and where it leads, and
the address of every name. `-u` adds the new names to `symbols.tsv`. 54 files are equal, 145,405 bytes. The files with code have their
variables compared by `match.py`.

- Dialogs, menus and texts have a far segment each (79 to 100, 107, 116). Those that 2.0 has, too, are one source with `#ifdef BC30`; the others are
  in `src/dialogs`, `src/windows` and `src/texts`.
- `SETTINGS.C` has what 2.0 keeps in `SETTINGS.C`, `LINKOPTS.C` and `OPTVALUE.C`. `PROJOPTS.C` is the list of the options in the project file.
- There are two tables of editor keys, `CUAKEYS.ASM` and `ALTKEYS.ASM`, and three help files.
- The compiler's tables and global variables are the files of `BCC.EXE`. Only `GLOBALS.C` has another order in the IDE, and `TOKENS.C` one byte more.
- Not used by any code: options 321, 428 and 429, the status line text `searchStatus`, and the messages in `LOADTEXT.C`. The names of
  such things are ours.

- The messages of the compiler are `BCC.EXE`'s list (`MESSAGES.INC`). In the IDE eleven numbers that `BCC` does not use have messages,
  ten of them for the debugger's expressions, and four of `BCC`'s are not there. The librarian's are in `LIBMSGS.ASM`.
- Two segments of zeros, 120 and 187, have no reference from anywhere. `ZEROS.ASM` has them; whose they were is not known.
- Some zeros between files of `DGROUP` are only there because the next one begins at a paragraph.

The linker's texts and tables are compared by `tools/linkercheck.py`. What is not compared yet is where the variables of the stack and of the
unused end of `_BSS` lie: the link will show it.

## Steps

1. The compiler part: done. `BCC.EXE` and `CPP.EXE` stay identical.
2. The IDE's own files: done.
3. The linker, the librarian and the run-time library inside it: done.
4. The data, the menus and dialogs, and the order of the variables: done.
5. The link, a first run, and a pass over names and comments.
