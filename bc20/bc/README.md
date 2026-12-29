# bc20/bc: the compiler inside Borland C++ 2.0's IDE

`BC.EXE` is the IDE of Borland C++ 2.0: editor, menus, project manager, debugger, linker and compiler in one
program. The compiler in it is the command-line compiler `BCC.EXE`, whose complete source is in
[../bcc/src/](../bcc/src/). This directory shows which of those sources give `BC.EXE`'s code too. The aim is
one source for both programs, with `#ifdef IDE` only where the IDE really has different code.

**This is not a source of `BC.EXE`.** Nothing here builds the program. The compiler is partly matched, and the
rest of the IDE has no source.

## Status

| | |
|---|---|
| The original | `IDE/BC.EXE` of Borland C++ 2.0, 1,018,928 bytes, SHA-256 `9b3de33862fc8e1796fe810a04d7dec1f8d51e9738174d513779cf4ee55a3493` |
| Its code | 334 segments, 873,228 bytes; 265 of the segments are overlays |
| Sources of BCC that give the same code | 221 of 297, 360,039 bytes |
| Functions that are the same | 1,665 of 1,980, 391,060 bytes |

"The same" means every byte of the code outside the linker's fixups. The fixups of the exact sources are
checked against each other as well: each of their 2,235 names has one address, in
[symbols.tsv](symbols.tsv). Tables and variables in the data segment are not compared.

The 297 sources:

| | Sources | Bytes | |
|---|---|---|---|
| exact | 221 | 360,039 | 123 of them fill a whole segment of `BC.EXE` |
| close | 15 | 61,065 | at least half of the functions are the same |
| different | 22 | 32,072 | found in `BC.EXE`, less than half of the functions the same. `diag/MESSAGES.C` (13,406 bytes) is one: the IDE has more messages |
| not found | 39 | 9,526 | mostly the run-time library, the stand-alone driver and very small files |

By directory, exact sources and equal functions:

| | Sources | Functions |
|---|---|---|
| codegen | 29 of 34 | 290 of 304 |
| cpp | 19 of 20 | 286 of 307 |
| diag | 2 of 7 | 31 of 33 |
| driver | 4 of 11 | 44 of 71 |
| expr | 15 of 17 | 246 of 269 |
| float | 16 of 17 | 20 of 21 |
| heap | 60 of 78 | 117 of 130 |
| inlasm | 3 of 5 | 43 of 206 |
| lexer | 5 of 6 | 72 of 72 |
| output | 10 of 11 | 131 of 132 |
| overlay | 1 of 3 | 12 of 28 |
| parser | 16 of 17 | 185 of 186 |
| preproc | 6 of 7 | 85 of 99 |
| rtl | 32 of 57 | 46 of 59 |
| types | 3 of 7 | 57 of 63 |

[segments.tsv](segments.tsv) has every code segment of `BC.EXE` with its BCC source, or a guess of what it is:

| | Segments | Bytes |
|---|---|---|
| exact: one or more BCC sources and nothing else | 129 | 339,285 |
| partial: has a BCC source, not all of it the same | 20 | 101,353 |
| none: no BCC source | 136 | 432,590 |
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
- The assembler takes the output file's extension from its name, not from a flag.

## What is left

- 37 sources are found but not exact. Most of the differences read so far come from how the C was written down again and not from
  the IDE: a `goto` for an `else`, which variable is in which register, the order of the variables on the stack.
- `diag/DIAGFMT.C` is not compared. The build of `BCC.EXE` compiles it together with another file, which the tools here do not do.
- `inlasm/INLINASM.ASM` has 9 of 169 procedures the same. It has not been looked at, nor have the two assembler files of the overlay manager.
- The other 432,590 bytes of the IDE.
