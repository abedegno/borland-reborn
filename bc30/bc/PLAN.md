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

The largest parts without a source are segments 65, 66, 67, 69, 70 and 74 (47 KB, called from everywhere in the IDE), 8 (5 KB), 1 (7.5 KB, partly the
run-time library), and functions in the linker and in the evaluator (179 to 182). What segments 65 to 74 do has not been found out.

## How Borland built it

| Part | Compiler and switches | How sure |
|---|---|---|
| The compiler | 3.0's BCC, `-ml -2 -Y -O -Z -G -p`, without the optimisations that are new in 3.0. `BCC.EXE` has the same source with `-O2` | 136 of 206 functions in 13 files have the same instructions; with `-O2` 69 |
| The IDE | 2.0's BCC, `-ml -p -Y -O` and perhaps `-Z -d`, for the 8086, without `-2` | 237 of 406 functions in 12 files, with 2.0's source as it is; with 3.0's BCC 147 |
| The evaluator, 177 to 183 | has code for the 286 | seen in segment 182; not tested |
| The linker | TASM | as in `TLINK.EXE` |

So the IDE was still compiled by the compiler before, as [`MAKE`](../make/) was.

## State

**The code of the compiler part is done.** `cd ../cpp; ../../.venv/bin/python tools/match.py --ide --all` compares it: all 1,514 functions in 106
files are equal, C and assembler, and together they are the whole 465,708 bytes of segments 72, 73 and 124 to 176. Nearly all are the sources that build
`BCC.EXE` and `CPP.EXE`; only three small files are the IDE's own, in `src`. `symbols.tsv` has the names found so far. Nothing of `BC.EXE` has been linked
yet, and data is only checked for a file as a whole.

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

## Steps

1. The compiler part: done. `BCC.EXE` and `CPP.EXE` stay identical.
2. The IDE's own files, from 2.0's sources, with what is new in 3.0. They are to stay one source for both products if the changes are small.
3. The linker and the librarian inside it.
4. The segments without a source, the data, the menus and dialogs, and the library.
5. The link, a first run, and a pass over names and comments.
