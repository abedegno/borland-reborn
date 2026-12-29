# bc20/bcx: the protected-mode IDE, BCX.OVY

BCX.OVY is the IDE of Borland C++ 2.0 as its loader BCX.EXE runs it in protected mode (1,020,724 bytes, SHA-256
`68c403b6707921f3e1391d173f93c8aaf9f730a2ba1d03b62cf98b6424169dc9`). It was compiled from the sources of `BC.EXE`, so it has none here: they are in
[../bc/src](../bc/src) (the IDE), [../bcc/src](../bcc/src) (the compiler) and [../xloader/pm](../xloader/pm) (the heap). Where BCX.OVY differs a source has
`#ifdef BCX`. BCX.EXE itself is in [../xloader](../xloader).

**A trial link gives the identical file**, but not yet from sources alone: 99.4% of the bytes of its segments come from sources, the rest is cut from the
original at each run, and the link tool corrects names, segment classes and orders in the objects first ([plan](PLAN.md), package 9). It still lies in
`build/LINK`, with copies of sources that are not all merged. This directory has the checks that compare the sources with it, their tables, and the [plan](PLAN.md).

| | |
|---|---|
| Code | 882,986 bytes in 295 segments, 217 of them overlays |
| Covered by equal sources | 662,429 bytes |
| The IDE's own sources | 161 of 187 files, 251,070 bytes (with package 2 of the plan 165 and 256,865): code, addresses, `_DATA`, order of the stubs |
| The compiler and the heap | 227 of 280 sources, 411,674 bytes: code and addresses, not the data. Needs the values for BCX in ../bcc/src (PLAN.md, package 1); without them 220 |

## Checking

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)). Then, in this directory:

| | |
|---|---|
| `../../.venv/bin/python tools/ovycheck.py [FILE ...]` | the IDE's sources, all or some. `-d all` shows the differences, `-u` writes the tables, `--src DIR` takes a copy of the sources |
| `../../.venv/bin/python tools/compilercheck.py` | the compiler's and the heap's (the heap as last compiled in ../xloader/pm) |
| `../../.venv/bin/python tools/coverage.py` | the bytes covered, after the two above |
| `../../.venv/bin/python tools/controls.py` | makes deliberate mistakes in C and assembler sources and in a jump table: do the checks find them? |
| `../../.venv/bin/python tools/dosform.py test` | BCX.OVY to the DOS program that TLINK wrote and back: must give the same file |
| `../../.venv/bin/python tools/linkdiff.py FILE` | a linked BCX.OVY against the original: what differs, by cause |
| `../../.venv/bin/python tools/ovysurvey.py` | which functions of BC.EXE are in BCX.OVY, without any source |

A source that calls the wrong function, or uses the wrong variable, is found by the names: each has one address in all sources. When one file is checked, a
name that no table has yet is accepted; the run over all files compares the names with each other. It lists addresses with two names; the editor engine
has some on purpose.

The file has no list of relocations for the resident code. There the check compares the selectors themselves, not where they stand.

## Files

| | |
|---|---|
| segments.tsv | the segments of BC.EXE and where they are in BCX.OVY. The sources and the messages of `ovycheck.py` use BC.EXE's numbers |
| dgroup-map.tsv | how far the variables have moved |
| functions.tsv | each function of BC.EXE: the same, of the same shape, or not found |
| symbols.tsv, dgroup.tsv, matched.txt | the IDE's names, places in the data segment and equal files; written by `ovycheck.py -u` |
| compiler.tsv, compiler-symbols.tsv | the same for the compiler and the heap; written by `compilercheck.py` |

The linker is TLINK's, [../tlink/src/core](../tlink/src/core), assembled with `/dIDE /dBCX`. Its names are in a segment that BC.EXE does not
have; a source writes such a one as `new386`, with BCX.OVY's own number.

segments.tsv and dgroup-map.tsv come from the survey and are kept by hand.
