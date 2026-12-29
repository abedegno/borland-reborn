# bc20/td: Turbo Debugger 2.51's TD.EXE

TD.EXE is the debugger that shipped with Borland C++ 2.0: 433,008 bytes, written mostly in C, with 175 code segments of
which 123 are overlays. **`make build` compiles all of it from source and links it, and the result is byte-identical to Borland's file.**
[PLAN.md](PLAN.md) says how the work was done.

## Status

| | |
|---|---|
| The original | `IDE/TD.EXE` of Borland C++ 2.0, 433,008 bytes, SHA-256 `f5d7c7ed5f6985c3523ad9397d33382020ab64ca44b15bb35fab33c7905ba54c` |
| Built | the whole file, byte for byte, from `src/` and the compilers and libraries in `toolchains/`: `make build`, about 7 seconds |
| Sources | 159: 156 with the 174 code segments of the debugger's own (2,500 functions in C and more in assembler) and the run-time library's own modules, and three with nothing but data: `ERRTEXT.C`, `MSGTEXT.C`, `TEXTS.C` |
| Library | `seg001`, 102 modules, of which five are sources here |
| Not known | whose the empty segment 26 is, and which object gave the segments' classes their order. `tools/link.py` has a small stand-in for each |

Besides the build, each source is checked by itself (`make check`): it compiles to the same bytes, and every address, string and overlay
entry in it is the right one. That finds the place of a mistake, which the build does not.

## Changing it

A changed program may have another size and other addresses. Four things have to be kept, and `make build` reports them when they are broken
(`LAYOUT`, `SAME_256` and `room()` in `tools/link.py`):

- The settings in TOOLS.C are one row. TDINST finds them by the mark in front of them, and CONFIG.C reads and writes parts of them as blocks.
- A few tables lie directly behind each other, because the code reads past the end of one into the next.
- The table `slotDepth` of the profiler may not lie across a multiple of 256.
- DGROUP with the stack and the heap (`_stklen`, `_heaplen` in CMDLINE.C) must fit into 64 KB. Turbo Debugger has 2,062 bytes left, Turbo
  Profiler 4,142. Beyond that the program ends at once with "Abnormal program termination".

`tools/link.py --corrected` repairs mistakes of Borland's that matter when addresses change; the file is then not Borland's. In each case the
mistake was seen in a running program, and gone with `--corrected`:

- The keyboard hook of `TD -k` has its stack at a wrong address and overwrites tables of the assembler (KEYHOOK.C).
- Typing `jecxz 0108` in the CPU window ends the debugger with "Invalid Opcode" (ASSEMBLE.C). Borland's file does both of these.
- The profiler counts interrupts under the wrong function when `slotDepth` lies across a multiple of 256 (INTCOUNT.C). Borland's does not.

To find addresses written as numbers, `make pad` builds both programs with padding in front of nearly every function and module and between
the variables, so that nearly everything moves. In QEMU, two such builds of each (seeds 1 and 2, the second with `--corrected`) went through the same script as
Borland's files. For Turbo Debugger that was 61 screens: most windows, breakpoints, watches, the history, macros, the assembler and the options. For Turbo
Profiler it was a whole profile with everything counted, its windows, the printed report and its saved files. The screens were the same but for
segment numbers, free memory, the clock and measured times. Remote debugging, Windows programs, the hardware breakpoints and the mouse were not tried.

## The order of the headers

The compiler writes the public names, the outside names and the uninitialised variables in the order of a key that it makes of
each name. When two names have the same key, the one seen later comes first. So in a few sources the order of the `#include`s
decides about the object file: after a change there, `make check` must be green. A missing prototype is the other trap: the
compiler then calls a `pascal` function as a C function and says nothing, unless `#pragma warn +pro` is on.

`LONGDBL.H` and the files of Turbo C 2.01 that read it have lines that end with CR and LF; that compiler needs them.

## Checking

Install Turbo C 2.01, Turbo C++ 1.00, Turbo C++ 1.01 and Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)).
Then run `make build`. It makes the changed compiler and the older library in `build/` the first time, compiles everything, links it
and compares the whole file with `IDE/TD.EXE`; if anything differs, it says what and where. `tools/link.py` describes the steps.

`make check` compares the sources one by one. It makes a copy of TD.EXE in `build/` the first time, and compiles and
compares every source in `src/`. Both commands must stay green.

`tools/check.py` is not enough where the order of the overlays depends on the source. That order is the one in which the source first
names them, and only the link shows it: a source can be equal by itself and still change TD.EXE. After a change to a source with
`#pragma codeseg`, link too: `tools/link.py`, and `tools/link.py --tprof` when Turbo Profiler has the source.

Turbo Debugger for Windows is built from these sources, too ([../tdw](../tdw/)), and it shows something that TD.EXE hides. A far
function whose address is taken in its own source has a prototype before its definition only if TDW needs it. A superfluous one leaves
TD.EXE as it is, but changes TDW.EXE; `tools/check.py --tdw` finds it.

In the copy of TD.EXE the 1,437 `INT 0FEh` in the overlay stubs are `INT 3Fh`, because Exhume looks for that number. The
comparison is with this copy; nothing else in it is changed.

## The files

| | |
|---|---|
| `src/` | the matched sources, in the directories below; the first lines name the segment or segments and the switches. A name is there only once, for the objects have no directories |
| `src/include/` | 68 headers, one for each subject; the first comment says what for. Each reads the headers that it needs, so a source names only what it uses |
| `targets/`, `symbols.tsv`, `dgroup.tsv`, `matched.txt` | Exhume's tables; `tools/check.py --update` writes them |
| `profile/`, `exhume.toml` | the settings for Exhume |
| [tests/](tests/README.md) | runs TD.EXE and TPROF.EXE without a person and looks at their screens |
| [map/](map/README.md) | the map: every segment, library module and data segment, and the tests of compiler and linker |
| [tools/](tools/) | each has its description at the top |

| Directory of `src/` | |
|---|---|
| `main` | the start, the options, the main loop, the menu line's commands, the configuration, the DOS shell, the end |
| `run` | running the program: breakpoints, single steps, interrupts, the execution history, the recorded keys |
| `program` | loading the program, its memory, its overlays and DLLs, and the link to the other machine |
| `screen` | the video adapter, the two screens, the cursor, the keyboard and the mouse |
| `windows` | windows, panes, lists in panes, menus, the last line of the screen, the help |
| `dialogs` | dialogs, message boxes, and what asks the user for something |
| `views` | the windows that show the program: Module, CPU, Watches, Stack, Inspector and the others |
| `symbols` | the symbol table: reading it, finding names and lines, classes, Turbo Pascal's units |
| `expr` | expressions of C, Pascal and assembler: the parsers, the tree, the values and their text |
| `asm` | the assembler and the disassembler |
| `texts` | messages, titles, hints |
| `memory` | the near and the far heap, expanded memory |
| `tools` | strings, lists, files, time |
| `float` | numbers of 80 bits without a coprocessor, compiled with Turbo C 2.01 |
| `lib` | the overlay manager and what is in the library's segment |
| `include` | the headers |

## How Borland built it

Tested here:

- **Compiler: the changed Turbo C++ 1.00 that also builds [../tdstrip](../tdstrip/README.md)**, medium model, with
  `-mm -O -Y`. It is Turbo C++ 1.00 with three rules changed. It stores the high word of a `long` or far pointer
  first (six bytes). And when it joins equal ends of two branches, two variables count as the same when both are in the same
  register, as in Borland C++ 2.0; `quickSortNumbers()` in `SYMLOAD.C` matches only with that, and no other file is against it.
  The third rule gives a parameter the registers SI and DI as easily as a local variable, one byte, again as in Borland C++ 2.0. Without it the
  sources needed the keyword `register` in 3,973 places; now about 75 lines have it, most of them marked `match: register`. No function speaks against the rule, but
  no compiler we have shows it, so it is inferred from the code.
  The first 16 files, resident and overlaid ones, were tried with every compiler we have: all match with this one. With Turbo C++ 1.00 as it was sold 11 match, with 1.01
  8, with Borland C++ 2.0 5, and with Turbo C 2.01 none. No released compiler builds these files.
  That Borland used a pre-release compiler is an inference.
- **Switches** ([map/compiler.tsv](map/compiler.tsv)). `-O` and `-Y` are needed, `-Y` in resident files too: it makes the
  `inc bp` in near functions. `-G`, `-K`, `-N`, `-a`, `-1`, `-r-` and `-ml` can be ruled out. `-d` and `-v` make no
  difference in the first 16 files. We use `-d` as TDSTRIP does. `VIDEO.C` matches only with `-Z`, `WINOPEN.C`
  only without it, and all other files with both. So either Borland did not use it for every file, or one of these two sources
  is not yet as it was.
- **Linker: TLINK 3.0, the one of Turbo C++ 1.00**, with `/m /s /c /o#fe /oOVRCODE`. TLINK 3.01 and 4.0 lay out the file in another way.
  `/o#fe` puts `INT 0FEh` in the overlay stubs. The reason must be that the debugged program may use 3Fh itself. The name of the
  overlays' class is not in the file, so `OVRCODE` is ours; any name but `CODE` gives the same.
- **The date.** TLINK writes 23 April 1991 where the overlay manager's `__EXEDATE__` is. 3.0 takes that place from the symbol
  without looking whether there is one: a program without the symbol gets the date somewhere else. The build sets the clock of the
  emulated DOS to that day.
- **The order of the relocations shows how a file was compiled.** The compiler's own object files have them backwards, and TASM's
  forwards, except that references to names defined further down stand in blocks of their own. So `KEYLOG.C` and `DLLS.C` went through TASM though nothing in
  them needs it; `XCVT.C` is a module of its own beside `REALCVT.C`; the variables in the code of `HANDLERS.C` were declared without a
  value (`?`); and two variables that both files use are defined in `SWITCH.C`, behind the functions that use them.
- **Library** ([map/library.tsv](map/library.tsv)). Segment `seg001` is the start-up module and the library of TDSTRIP
  and TDCONVRT, which is older than any released one. `NEARHEAP` is the changed one of
  [../tdconvrt/rtl](../tdconvrt/rtl/). It matches with Borland C++ 2.0's TASM and `NOSMART`, and not without that switch.
- **Five parts of the library have no equal module anywhere**: `SETARGV`, `XCVT`, `REALCVT` and `EXEC` in other versions, and the
  error messages of the overlay manager. They are `src/lib/SETARGV.ASM`, `XCVT.C`, `REALCVT.C`, `EXEC.ASM` and `OVRHALT.ASM` now. `XCVT`'s name rests on its place and its arguments, the other three
  names rest on the parts that are the same.

Inferred:

- The overlay manager (`seg002`, now `OVRMAN`, `OVRSWAP`, `OVRDATA`, `OVRDAT` and `OVRDETEC` in `src/`, the modules of the released one) is VROOMM in a version older than any released `OVERLAY.LIB`; it was
  assembled by TASM 2.51 with `NOSMART`, or one that does the same: TASM 1.01 makes it 7 bytes shorter. No released module of it
  was found in the file. Some of its functions resemble those in `../bcc`.
- `seg048` to `seg056`, the software `long double` library, were compiled by **Turbo C 2.01**, not by the changed compiler:
  it matches all nine, Turbo C++ 1.00 and 1.01 five of them, the changed compiler two and Borland C++ 2.0 none. That
  Borland kept it as a library compiled earlier is an inference. Comparing, rounding and most conversions are the same
  code as in BCC.EXE (`../bcc/src/float`), the arithmetic is another version of it, and `seg051`, `seg053` and `seg056`
  have no counterpart there. These files have CR LF line ends, which Turbo C 2.01 needs.
- Inline assembler goes through TASM with `NOSMART` in the smaller programs, and the profile is set up that way here. The
  sources in assembler here are matched with it, too.

## Names

No name of Borland's was found: not in TD.EXE, nor in the TD.EXE of TASM 1.0, TDREMOTE, TDINST or TDW.EXE that we
looked at. All names here are descriptive. The compiler lists the functions of a file by a sum over the
letters of the name, and TLINK gives out the overlay stubs in that order. So the names of overlaid functions must also
give the right order, and some are odd for that reason (`changeName`, `cutPairs`). They are not evidence of the original
names. The sum is made of the name as the source spells it, which
Exhume does not know for `pascal` functions; `profile/bssorder.py` looks the spelling up.

`match:` marks an odd shape that is there only for the bytes.

## Bugs

The sources mark 192 places with `bug (seen by running):` or `bug (read, not run):`. 10 of them were seen in Borland's files; the tests in
[tests/](tests/README.md) show them again. The others were found by reading only. [../FINDINGS.md](../FINDINGS.md) has those that a user
meets. The table has the first ones only, none of them tried.

| | Where | |
|---|---|---|
| A wait that goes over midnight never ends: the count of ticks begins again at 0 and does not reach the end. | `waitTicks` | read |
| When the text that was typed holds no bytes, its memory is not given back. | `askBytes` | read |
| When a name is replaced by a longer one, the rest of the line is copied upwards over itself and is damaged. | `changeName` | read |
