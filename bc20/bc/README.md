# bc20/bc: Borland C++ 2.0's IDE, BC.EXE

`BC.EXE` is the IDE of Borland C++ 2.0: editor, menus, project manager, debugger, linker and compiler in one
program. The compiler in it is the command-line compiler `BCC.EXE`, whose complete source is in
[../bcc/src/](../bcc/src/). This directory shows which of those sources give `BC.EXE`'s code too. The aim is
one source for both programs, with `#ifdef IDE` only where the IDE really has different code.

**`make trial` links the program from the sources, and 14 of its 1,018,928 bytes differ from the original**: some relocations in the header stand in another order, and six
capital letters in the overlay manager's data are small ones. 31 bytes of data are still taken from the original. The link tool corrects some of the objects before the link
(names of segments, the order of public names, [link/kinds.tsv](link/kinds.tsv) counts them), so this proves less than a plain link would. `make trial-bcx` links the protected-mode IDE, [`BCX.OVY`](../bcx/), in the
same way: that file comes out identical. The IDE's own code (menus, editor, debugger, project manager) is in [src/](src/), and all 214 files that
[ide-matched.txt](ide-matched.txt) names are equal to their segments. The linker is [../tlink/src/core](../tlink/src/core/). [PLAN.md](PLAN.md) has the plan
and what is known, and `../../.venv/bin/python tools/idetest.py` checks these files in a clean copy.

The tables below are about the compiler, the part that was done first.

## The directories of src

| | |
|---|---|
| [main](src/main/) | the start and the main loop, the commands, the options, the memory, errors |
| [make](src/make/) | making the project: the compiler, the linker, their messages |
| [project](src/project/) | the project and its files, its window |
| [transfer](src/transfer/) | the programs of the system menu (Options, Transfer) |
| [debugger](src/debugger/) | breakpoints, running the program, the Watch, Inspector and Register windows |
| [symbols](src/symbols/) | the symbol table of the debugged program, its stack and its classes |
| [eval](src/eval/) | expressions of the debugger, and values as text |
| [editor](src/editor/) | the editor's engine in assembler, and the C around it: windows, files, blocks |
| [help](src/help/) | the help window and its file |
| [dialogs](src/dialogs/) | the dialogs, their controls, and the functions behind them |
| [windows](src/windows/) | the windows, the menus, the status line |
| [pages](src/pages/) | the screen library in assembler: windows that cover one another |
| [screen](src/screen/) | the video adapter, the user's screen, the colours |
| [keys](src/keys/) | the keyboard and the mouse |
| [texts](src/texts/) | texts and hints |
| [tools](src/tools/) | small functions for texts, files and numbers |
| [float](src/float/) | long double, to text and back |
| [overlay](src/overlay/) | the overlay manager's part of the IDE |
| [data](src/data/) | variables for the trial link that no C source defines |
| [include](src/include/) | the headers |

## Status

| | |
|---|---|
| The original | `IDE/BC.EXE` of Borland C++ 2.0, 1,018,928 bytes, SHA-256 `9b3de33862fc8e1796fe810a04d7dec1f8d51e9738174d513779cf4ee55a3493` |
| Its code | 343 segments, 881,245 bytes; 265 of the segments are overlays |
| Sources of BCC that give the same code | 259 of 294, 450,406 bytes |
| Functions that are the same | 1,972 of 1,981, 450,421 bytes |

"The same" means every byte of the code outside the linker's fixups, every entry of the jump tables, and the
strings and other data that a source gives a value itself. The fixups of the exact sources are
checked against each other as well: each of their 2,740 names has one address, in
[symbols.tsv](symbols.tsv). The compiler's tables in `DGROUP.ASM` and the variables without a value are not compared.

Jump tables and data have been compared since 29 December. Before that, four sources with wrong jump table entries (`CPPCAST`,
`EXPRDISP`, `EXPRPARS`, `OPPREC`) and two with a wrong string (`INITPOOL`, `SYMSCANC`) counted as the same.

Two sources of BCC were several files until 29 December: `codegen/CGOPER.C` (two) and `codegen/EMITFUNC.C` (seven). They were one module at Borland: joined,
they give the code of `BC.EXE` and of `BCC.EXE` with the usual switches, including the near calls between the parts. That is why fewer sources and functions are
counted than before for the same bytes. Two other cases stay as they are. `EXPRCHK.C` and `COMMAEXP.C` look like one module in the IDE by the order of their
relocations, but in `BCC.EXE` the second needs the switch `-G` and 13 functions of the first differ with it. `CGDRIVER.C` may have been two modules; only the order of the stub's
entries says so, and that order depends on names that are ours.

The built-in assembler went the other way: `INLINASM.ASM` was one file and is four now, with `ASMENCOD.ASM`, `ASMOPTAB.ASM` and `ASMKEYTB.ASM`. In the overlay's stub (`ovr190`) seven of its
names stand behind those of `ASMOPND.C`, and they are exactly the seven that the parser uses from the rest.

The 293 sources:

| | Sources | Bytes | |
|---|---|---|---|
| exact | 259 | 450,406 | 142 of them fill a whole segment of `BC.EXE`. 9 tiny ones are counted only because of their place in the link order: their code is too short to prove anything |
| different | 7 | 450 | four assembler files of the run-time library, two heap files and one message function |
| not found | 27 | 8,917 | see [below](#the-sources-that-were-not-found) |

By directory, exact sources and equal functions:

| | Sources | Functions |
|---|---|---|
| codegen | 27 of 27 | 295 of 295 |
| cpp | 20 of 20 | 297 of 297 |
| diag | 3 of 7 | 32 of 33 |
| driver | 6 of 11 | 62 of 62 |
| expr | 17 of 17 | 267 of 267 |
| float | 17 of 17 | 21 of 21 |
| heap | 73 of 78 | 137 of 138 |
| inlasm | 8 of 8 | 206 of 206 |
| lexer | 6 of 6 | 75 of 75 |
| output | 11 of 11 | 132 of 132 |
| overlay | 4 of 4 | 31 of 31 |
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

The segments without a BCC source are the linker (47,065 bytes, one segment) and the IDE's own code: the menus and dialog boxes, the
editor, the debugger, the project manager, the help window. [ide-segments.tsv](ide-segments.tsv) says what is in each of them.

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
| `make trial` | link the whole program and compare it, [see below](#the-trial-link) |
| `make padded` | link it with padding between everything, [see below](#the-padded-link) |
| `../../.venv/bin/python tools/trial/checknames.py RENAMES.tsv` | do new names of functions fit the order of the stubs in both programs? Run `tools/trial/nameorder.py` first |

After a change to [../bcc/src/](../bcc/src/), BCC's own check must still give an identical `BCC.EXE`:
`cd ../bcc && ../../.venv/bin/python ../../exhume/tools/gate.py check --all`. So must `make check` in
[../xloader/](../xloader/) for its five programs, which use the same sources.

## The trial link

`make trial` links `BC.EXE` with Borland's TLINK 4.0 (3.0 and 3.01 gave the same file when all of it was fillers) and compares it with the original, region by
region. What has no source yet comes from a filler: an object made from your own copy of `BC.EXE`, in `build/bclink/`. No such object belongs in the repository.
A part with a source always uses the source, also when the result is wrong.

- [link/targets.tsv](link/targets.tsv) has the best result: bytes from sources, bytes that differ. A better one is written there, a worse one is an error.
- [link/kinds.tsv](link/kinds.tsv) counts what the tool still corrects in the objects before the link. More of a kind is an error, except for names and classes of segments, where each new overlay adds one. `make trial-accept` takes the
  present numbers, for instance after a new source brought its own corrections.
- [link/link.tsv](link/link.tsv) lists the modules and their places; it is made from the other tables. `link/more.tsv` takes a new source with one line,
  `link/except.tsv` leaves one out or gives it another place, `link/units.tsv` names sources that were one module, `link/split.tsv` a source that was several.
- A change that is not ready can be tried first: a file in `patched/` is taken instead of the one of the same name in `src/`, `../bcc/src/` or `../tlink/src/`.
- The compiler's data comes from [../bcc/src/data/DGROUP.ASM](../bcc/src/data/DGROUP.ASM): both programs hold the same modules, and `tools/trial/cdata.py` cuts the
  file where the distance between them changes.

The bytes that still differ are a few relocations of the header and six letters. [link/relorder.tsv](link/relorder.tsv) lists the original's
order for one group of five relocations that the sources do not give. The tool applies the list to a copy, `build/bclink/out/LISTED.EXE`, to show that nothing else is wrong there. The file that TLINK
writes and the target do not use it.

Two things about Borland's sources that the order of the relocations shows:

- **The heap from `HPRCLNOD.C` to `RT2F09.C` (0E0D to 2F7D in segment 46) fits one C file, compiled with `-B` and `-a`.** Compiled together, its 35 sources give the original's code and, except for one call of
  `F_LXURSH@`, the original's order of all 49 relocations. None of the 19 other beginnings tried does. What does not fit yet: two calls (of `SHRINK_HEAP_TO` and `FREE_TAG_NODES`) are far in the original, where the compiler makes
  near ones in one file, so `link/units.tsv` gives these functions a second name in one of the files.
- **The compiler's data was in C, and two of its module borders can be read.** [link/datamodules.tsv](link/datamodules.tsv) has them with the reasons.

What the link does not prove:

- **The order of the modules** was derived from `BC.EXE` (its segments, stubs and relocations). TLINK confirms that it fits, not that it is the only one.
- **Values read in `BC.EXE`.** These come from the original, so their agreement says nothing: start values in `link/idevalue.tsv`, near functions in
  `link/near.tsv`, pointers to the IDE's settings in the compiler's data (`build/bclink/cdata.py.log` lists them), and what the files of
  [src/data/](src/data/) say they took from there.
- **Names and classes of segments, and names of functions.** The program does not show them. The class of data overlays is the exception: with the class of the other overlays
  TLINK cannot link the pointers in them, with `@OVYDATA` it can.
- **Everything that `kinds.tsv` counts,** above all the order of public names in about 95 compiler modules, which gives the order of the stubs' entries.

The six letters by which the end of the overlay manager's data differs are the names `BC.EXE` and `G:\`: they are in capitals in the original. TLINK makes its whole
command line small, also in a response file. The linker inside the IDE has no command line and keeps the names as they are, so Borland probably linked `BC.EXE`
in an IDE. That is inferred from TLINK's source; a trial of both ways in an emulator agrees with it.

## The padded link

`make padded` (`tools/pad.py [--plain] [SEED]`) links `BC.EXE` with padding between everything, about 54,000 bytes and 3,700 pieces, so that hardly anything has its old address: an object of a few bytes in
front of the objects of the trial link, and functions, initialised and uninitialised variables in the C sources. TLINK places everything; no table of places is used. The tool then requires
that each padded object is the unpadded one plus padding, that each part of the program is its object, and that each of the 38,488 addresses in DGROUP that TLINK wrote stands for the same byte as in Borland's file.

What it still corrects in the objects depends on no address: names and classes of the code segments of sources that share a segment; outside names that have another name where they are defined;
names that a source keeps to itself and another one uses; the four segments of the overlay manager by their names. The tables of the compiler's options and pragmas have near addresses of functions
in overlays, where TLINK would write the address of the stub's entry (the lines with `@code`). They are numbers for that reason, so the program is linked twice, the second time with the numbers of the first link's map.

What must keep its place, all of it Borland's design:

- `C0.ASM` comes first, and the first 32 bytes of DGROUP keep their offsets: the start-up code and the overlay manager know them by number. The manager's own data (`OVRDATA.ASM`, `OVRDAT.ASM`) is addressed by number too, and one of the numbers depends on how many segments the program has.
- `MESSAGES.C` must begin its overlay, and `TLDATA.ASM` is the linker's data segment as an image.
- An overlay of class `@OVYDATA` must be one object. There are 25: most of the files of `dialogs/`, the menus, the texts and the key table. Give a new dialog a source file, and so an overlay, of its own, or add it to an
  existing file; never put a second object into one of these overlays. TLINK makes a stub only for the first object of such an overlay (`MAKE_STUB_SEGMENTS` in [../tlink/src/core/LINK.ASM](../tlink/src/core/LINK.ASM)).
  The relocations of the second then go into the header, where TLINK has not counted them, and the table lies over the beginning of the program: 4,799 entries with room for 2,032 when nearly all of these
  overlays had two objects. **TLINK gives no message.** The table lay over 618 bytes of the start-up code (`C0.ASM`); nobody has tried to run that program. The number of relocations as such is no limit: TLINK makes the header as large as it has counted. Overlays of code may have any number of objects.
  `tools/pad.py` checks the size of the table; for a program linked in another way compare the words at 06h (entries) and 08h (size of the header in paragraphs): entries * 4 + 3Eh must fit.
- `BCINST` finds the options in `BC.EXE` by the mark `$*$*$*` and by distances from it, so the block of `main/SETTINGS.C` from `fileMark` to `sectionTable` stays together.
- Three files hold variables that other code takes as one block, so nothing may come between them (their headings say it too): the colours in `screen/SCRCOLRS.C` from `menuBarColours` to `dialogColours`, all of
  `make/LINKOPTS.C`, which the linker copies as a whole, and two pairs of texts in `texts/IDETEXT.C`. `TOGETHER` in `tools/pad.py` lists them.
- `projectChanged` must be the first thing in its overlay (`project/PROJDATE.C`): the project file takes as many bytes as the whole overlay has, counted from there.
- DGROUP has 1,936 bytes left with nothing added. That is the limit a change meets first: put large data into an overlay or a far segment.

No check of the bytes shows an address that a source has as a number, because the number is right in Borland's program. The first run of a padded program found eight: near calls from one assembler module
of the run-time library to another, written as a distance (`call near ptr $-0CFh`). They have names now. So after a change like that, run the padded program as well.

Two files that the IDE writes are not the same byte for byte in a padded program, and that is no fault of the padding. `noteDependency()` in `project/PROJITEM.C` makes a new list by copying a whole `struct dependencies` from a variable of
one byte, so what is on the stack after it goes into the `.PRJ` file, addresses too. The `.DSK` file has a few such bytes in the records of the windows; there two runs of Borland's own `BC.EXE` differ as well.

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
- TLINK's demangler, [../tlink/src/UNMANGLE.C](../tlink/src/UNMANGLE.C), is in the IDE a second time (segment 1333), compiled with `-mm! -p -Y -d`.
- The assembler takes the output file's extension from its name, not from a flag.

## What the order of the stubs tells about the names

- The entries of an overlay's stub are in the order of a key of the functions' names, so Borland's names left a trace. Our names do not fit it:
  for 834 functions in 97 modules the longest runs in the right order are no longer than those of shuffled names.
- Pairs of functions that stand in the same place of two tables of pointers (object file and assembler text; C and C++) are in the same order in
  their two modules: 51 of 54, in ten pairs of modules. For the two largest pairs none of 20,000 shuffles did as well. So the two had nearly the same
  name, with another mark for the side. Our names follow that: `OBJ_` and `ASM_`, `C_` and `CPP_` before the same words.
- In `EMITINSN` the order of the nine functions fits one word followed by a letter for each operand (inferred: memory, register, immediate).
- The words themselves cannot be got back. A list of words given to the wrong functions fits as well (16 to 18 of 19 in order) as given to the
  right ones (17 to 19), and one list puts random orders right to 18.8 of 23 names on average. The link has its own list for the stubs.

## What is left

- Every source of the compiler itself that is in `BC.EXE` gives the same code. Six small ones around it are different:
  `heap/OOMHAND.C`, `diag/WARNREPT.C` and four assembler files of the run-time library.
- A few statements do nothing and are there only because the IDE's code shows an extra jump. Each has a comment that begins with `match:`.
- `diag/DIAGFMT.C` is not compared. The build of `BCC.EXE` compiles it together with another file, which the tools here do not do.
- What `make trial` still takes from the original or corrects ([link/targets.tsv](link/targets.tsv), [link/kinds.tsv](link/kinds.tsv)).

## The sources that were not found

27 of BCC's sources, 8,917 bytes together, are not in `BC.EXE` in BCC's form. The reasons, from reading the code:

- **Newer library modules**: `RCOPY` and `RLMUL`, and also `RDIV`, `RLSHL`, `RSHAR` and `RLSHR` of the different ones. `BC.EXE` has the
  modules of the released library instead.
- **Another version in the IDE**: `ERRREPT`, `FATAL`, `MSGGET`, `MEMINIT`, `BANKINIT`, `SETTOP`, `EXECMEM`, `REXEC`, `RDRV388`, `RFFIND`,
  `RCLOSE`, `RINIT`, `REXIT09F`, `RPUTS`, `RMAIN13C`, part of `DRVLINK`, and `USAGE`.
- **Not in the IDE**: `CONFIG` (it reads no `turboc.cfg`), `DPRINTF`, `DVPRINTF`, `RARGV0F0`, `RVECGET`, `RVECSET`, `POOLMARK` and `INITMARK`.
