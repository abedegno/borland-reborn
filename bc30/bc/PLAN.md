# The IDE of Borland C++ 3.0: survey and plan

`BC.EXE`, 1,359,792 bytes, is the integrated environment for DOS. It is a program for protected mode with 188 segments: 884,980 bytes
of code in 4,078 functions, and 240,357 bytes of data. Nothing of it is written here yet. This is what `tools/survey.py` found, by comparing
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

## Steps

1. The compiler part. Make `../cpp/tools/match.py` able to compare with the IDE, with these switches, and find what differs: the IDE's own lines in `#ifdef`, and
   files that `-O2` made equal though the source is not quite right. `BCC.EXE` and `CPP.EXE` have to stay identical.
2. The IDE's own files, from 2.0's sources, with what is new in 3.0. They are to stay one source for both products if the changes are small.
3. The linker and the librarian inside it.
4. The segments without a source, the data, the menus and dialogs, and the library.
5. The link, a first run, and a pass over names and comments.
