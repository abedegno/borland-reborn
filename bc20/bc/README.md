# bc20/bc: the compiler inside Borland C++ 2.0's IDE

`BC.EXE` is the IDE of Borland C++ 2.0: editor, menus, project manager, debugger, linker and compiler in one
program. The compiler in it is the command-line compiler `BCC.EXE`, whose complete source is in
[../bcc/src/](../bcc/src/). This directory shows which of those sources give `BC.EXE`'s code too. The aim is
one source for both programs, with `#ifdef IDE` only where the IDE really has different code.

**This is not a complete source of `BC.EXE`,** and nothing here builds the program. The compiler is matched except for a few small
files. Work on the IDE's own code (menus, editor, debugger, project manager) has begun in [src/](src/): [PLAN.md](PLAN.md) has the plan
and what is known, and `../../.venv/bin/python tools/idetest.py` is its test.

## Status

| | |
|---|---|
| The original | `IDE/BC.EXE` of Borland C++ 2.0, 1,018,928 bytes, SHA-256 `9b3de33862fc8e1796fe810a04d7dec1f8d51e9738174d513779cf4ee55a3493` |
| Its code | 343 segments, 881,245 bytes; 265 of the segments are overlays |
| Sources of BCC that give the same code | 264 of 297, 450,538 bytes |
| Functions that are the same | 1,980 of 1,989, 450,538 bytes |

"The same" means every byte of the code outside the linker's fixups, every entry of the jump tables, and the
strings and other data that a source gives a value itself. The fixups of the exact sources are
checked against each other as well: each of their 2,749 names has one address, in
[symbols.tsv](symbols.tsv). The compiler's tables in `DGROUP.ASM` and the variables without a value are not compared.

Jump tables and data have been compared since 29 December. Before that, four sources with wrong jump table entries (`CPPCAST`,
`EXPRDISP`, `EXPRPARS`, `OPPREC`) and two with a wrong string (`INITPOOL`, `SYMSCANC`) counted as the same.

The 297 sources:

| | Sources | Bytes | |
|---|---|---|---|
| exact | 264 | 450,538 | 140 of them fill a whole segment of `BC.EXE`. 10 tiny ones are counted only because of their place in the link order: their code is too short to prove anything |
| different | 6 | 435 | four assembler files of the run-time library, one heap and one message function |
| not found | 27 | 8,917 | see [below](#the-sources-that-were-not-found) |

By directory, exact sources and equal functions:

| | Sources | Functions |
|---|---|---|
| codegen | 34 of 34 | 301 of 301 |
| cpp | 20 of 20 | 297 of 297 |
| diag | 3 of 7 | 32 of 33 |
| driver | 6 of 11 | 62 of 62 |
| expr | 17 of 17 | 267 of 267 |
| float | 17 of 17 | 21 of 21 |
| heap | 73 of 78 | 137 of 138 |
| inlasm | 5 of 5 | 206 of 206 |
| lexer | 6 of 6 | 75 of 75 |
| output | 11 of 11 | 132 of 132 |
| overlay | 3 of 3 | 31 of 31 |
| parser | 17 of 17 | 186 of 186 |
| preproc | 7 of 7 | 99 of 99 |
| rtl | 38 of 57 | 65 of 72 |
| types | 7 of 7 | 63 of 63 |

[segments.tsv](segments.tsv) has every code segment of `BC.EXE` with its BCC source, or a guess of what it is:

| | Segments | Bytes |
|---|---|---|
| exact: one or more BCC sources and nothing else | 158 | 437,681 |
| partial: has a BCC source, not all of it the same | 3 | 22,124 |
| none: no BCC source | 133 | 421,440 |
| empty: an overlay's header only | 49 | 0 |

The segments without a BCC source seem to be the linker (47,065 bytes, one segment), the menus and dialog boxes, the
editor, the debugger, the project manager, the help window, the memory manager and the run-time library. These are
guesses from the text the segments use and from what they call.

## Comparing

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)). Then, in this directory:

| | |
|---|---|
| `../../.venv/bin/python tools/compare.py` | every source: a table, and the counts in its last line |
| `../../.venv/bin/python tools/compare.py STMTC` | the functions of one source that differ |
| `../../.venv/bin/python tools/compare.py --dis STMTC` | the instructions that differ, with their source lines |
| `../../.venv/bin/python tools/compare.py --symbols` | check the fixups and write `symbols.tsv` |
| `../../.venv/bin/python tools/gather.py` | compare the segments made of single functions |
| `../../.venv/bin/python tools/segments.py` | write `segments.tsv` from the last full comparison |
| `../../.venv/bin/python tools/switches.py` | try each source with other switches |

After a change to [../bcc/src/](../bcc/src/), BCC's own check must still give an identical `BCC.EXE`:
`cd ../bcc && ../../.venv/bin/python ../../exhume/tools/gate.py check --all`. So must `make check` in
[../xloader/](../xloader/) for its five programs, which use the same sources.

## The switches

- **`-mm -p -Y`, and nothing that optimises.** `BCC.EXE` was compiled with `-O` and `-Z`, and its code generator with `-G`
  as well. The IDE's copy has none of them, and was not compiled through the assembler (`-B`).
- The heap ([../bcc/src/heap/](../bcc/src/heap/)) and the run-time library keep BCC's own switches. Both programs hold the same
  modules. `heap/POOLS.C` and `rtl/RFILEIO.C` are the exceptions.
- `-y` (line numbers) is in many of BCC's own files. It leaves no line numbers in the program, but changes the code: the
  compiler then joins equal ends of branches less often. Many odd shapes in the recovered C, such as `_AX=_AX;`, only stood in for a
  missing `-y` or a wrong `-G`, and are gone.
- `-d` (equal strings are stored once), which `BCC.EXE` does not have. Two sources show it, `driver/INITPOOL.C` and
  `parser/SYMSCANC.C`, the only exact ones with the same string twice. The other sources come out the same with it.
- `-rd` (only variables declared `register` are kept in registers) was on in the last part of `expr/EXPRPARS.C`.
- `-G` was on in one more place, the first functions of `lexer/LEXER.C`. The comparison leaves out the `#pragma option` lines,
  which are for `BCC.EXE`, except in an `#ifdef IDE` part.
- `IDE` as the name of the `#ifdef` is ours.

## What the IDE does differently

[IDE.H](../bcc/src/include/IDE.H) has the declarations. The ones found so far:

- A byte at DS:8C04 says what the compiler is running for. 3 seems to be a single expression for the debugger. Function calls,
  overloaded functions, `new` and `delete`, and temporary variables are then refused with messages 286 to 289, which `BCC.EXE` lacks.
- Names that the compiler does not know are then looked up in the debugged program's symbol table.
- The record of a code segment has one more word, the last line of the source.
- Ctrl-Break calls a function with an argument, which `BCC.EXE`'s lacks.
- A source may be the text of an editor window. Handles above 900 are such texts, and the IDE has its own functions to open, read,
  seek and close them.
- The search for equal types, the member cache, the name pool and the search for equal strings are in C, where `BCC.EXE` has
  assembly. The C version of the first compares one more field: the assembly compares `TYPE_TARGET` twice, and never `TYPE_PTR_BASE`.
  This is a bug of `BCC.EXE`, seen by running both programs: in C++, two global pointers that differ only in their base (`int near * "sa" a;` and
  `int near * "sb" b;`) get the first one's base. The comment in `cpp/CPPSCOPE.C` has the example.
- Functions that are called often, and those that the debugger's expressions need, lie in segments of their own: 1322, 13E8, 140F, 1569 and the
  start of 1423, not beside the rest of their source. [gather.tsv](gather.tsv) lists them, and `tools/gather.py` puts these segments together from the
  same sources and compares every byte. A few functions in them are only in the IDE; in the sources they are under `#ifdef IDE_GATHERED`.
- The overlay manager has six more routines, for overlays that hold data (`overlay/OVRLOAD.ASM`).
- TLINK's demangler, [../tlink/src/UNMANGLE.C](../tlink/src/UNMANGLE.C), is in the IDE a second time (segment 1333), compiled with `-mm! -p -Y`.
- The assembler takes the output file's extension from its name, not from a flag.

## What is left

- Every source of the compiler itself that is in `BC.EXE` gives the same code. Six small ones around it are different:
  `heap/OOMHAND.C`, `diag/WARNREPT.C` and four assembler files of the run-time library.
- A few statements do nothing and are there only because the IDE's code shows an extra jump. Each has a comment that begins with `match:`.
- `diag/DIAGFMT.C` is not compared. The build of `BCC.EXE` compiles it together with another file, which the tools here do not do.
- The other 421,440 bytes of the IDE.

## The sources that were not found

27 of BCC's sources, 8,917 bytes together, are not in `BC.EXE` in BCC's form. The reasons, from reading the code:

- **Newer library modules**: `RCOPY` and `RLMUL`, and also `RDIV`, `RLSHL`, `RSHAR` and `RLSHR` of the different ones. `BC.EXE` has the
  modules of the released library instead.
- **Another version in the IDE**: `ERRREPT`, `FATAL`, `MSGGET`, `MEMINIT`, `BANKINIT`, `SETTOP`, `EXECMEM`, `REXEC`, `RDRV388`, `RFFIND`,
  `RCLOSE`, `RINIT`, `REXIT09F`, `RPUTS`, `RMAIN13C`, part of `DRVLINK`, and `USAGE`.
- **Not in the IDE**: `CONFIG` (it reads no `turboc.cfg`), `DPRINTF`, `DVPRINTF`, `RARGV0F0`, `RVECGET`, `RVECSET`, `POOLMARK` and `INITMARK`.
