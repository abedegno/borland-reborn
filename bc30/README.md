# bc30: Borland C++ 3.0 (November 1991)

The product after [Borland C++ 2.0](../bc20/). As for [Turbo C++ 1.01](../tc101/), a program that did not change much shares
its source with 2.0's in `../bc20`, with the differences in `#ifdef BC30`. This directory has the survey and the state of the work.

## What is rebuilt

| Program | Bytes | Status | Made with |
|---|---|---|---|
| [`BCC`](bcc/) 3.0 | 631,487 | byte-identical | 3.0's own BCC as it was sold, and TLINK 5.0; a few files by 2.0's BCC and Turbo C 2.01, and one of its library's by Turbo C 1.5. The compiler for C and C++, for protected mode |
| [`BGIOBJ`](../bc20/bgiobj/) | 11,400 | byte-identical | as 2.0's: Turbo C 2.01. Only the line with its name and year is another |
| [`CGA`, `ATT`, `HERC`, `EGAVGA`](../bc20/bgi/), the graphics drivers | 5,554 to 6,332 | byte-identical | as 2.0's: TASM 2.51 and TLINK. `PC3270` and `IBM8514` are the same files as in 2.0 |
| [`CPP`](cpp/) 3.0 | 130,601 | byte-identical | 3.0's own BCC as it was sold, and TLINK 5.0; two files and two of its library's by 2.0's BCC. The front of the compiler, for protected mode |
| [`GREP2MSG`, `IMPL2MSG`, `RC2MSG`, `TASM2MSG`](../bc20/msgfilters/) | 7,458 to 8,772 | byte-identical | 2.0's BCC and TLINK; 3.0's library from before its release |
| [`IMPDEF`](../bc20/impdef/) | 32,534 | byte-identical | as `IMPLIB`, but its main file by a version of 3.0's BCC that was not sold; its stream classes without inline functions |
| [`IMPLIB`](../bc20/implib/) | 39,352 | byte-identical | 3.0's own BCC and TLINK 5.0; 3.0's library with a slightly older `printf()` |
| [`MAKE`](make/) 3.6 | 89,857 | byte-identical | 2.0's BCC for its own files; for its library 3.0's BCC from before the release, which removes jumps that the released one leaves; TLINK 5.0. It is `MAKE` for protected mode |
| [`MAKER`](make/) 3.6 | 59,398 | byte-identical | as 2.0's `MAKE`: 2.0's BCC and TLINK, and a library from between Turbo C++ 1.01 and 2.0. It is `MAKE` for real mode |
| [`OBJXREF`](../bc20/objxref/) | 40,261 | byte-identical | 2.0's BCC, TLINK and library, all as released |
| [`PRJCNVT`](../bc20/prjcnvt/) | 16,688 | byte-identical | as the message filters, but in the small model, which shows two more library modules from before the release |
| [`TASM`](tasm/) 3.0 | 115,471 | byte-identical | TASM 3.0 itself and TLINK 5.0. Its README lists errors of Borland's, such as wrong division of large constants |
| [`TASMX`](tasmx/) 3.0 | 142,186 | byte-identical | TASM 3.0 and TLINK 5.0, with the stub of `TLINK`. It is TASM for protected mode. Some mistakes in a source hang Borland's program |
| [`TD`](td/PLAN.md) 3.0 | 487,136 | byte-identical | a version of 3.0's BCC from before the release, TLINK 5.0, 2.0's library as released. Turbo Debugger 3.0 |
| [`TDW`](td/PLAN.md) 3.0 | 543,744 | byte-identical | as `TD`, with the library of 2.0's `TDW` and Microsoft's RC. Turbo Debugger for Windows 3.0 |
| [`TPROF`](td/PLAN.md) 2.0 | 390,144 | byte-identical | as `TD`. Turbo Profiler 2.0 |
| [`TPROFW`](td/PLAN.md) 2.0 | 411,648 | byte-identical | as `TDW`. Turbo Profiler for Windows, which is new in 3.0 |
| [`TD286`](td286/) 3.0 | 545,919 | byte-identical | as 2.0's: Turbo C 2.01, but with TLINK 5.0. Turbo Debugger 3.0 itself. 102,739 bytes of A.I. Architects' are taken from the original |
| [`TD386`, `TF386`](../bc20/td386/) 3.0 | 24,646 and 24,630 | byte-identical | TASM 2.51 and TLINK 5.0 |
| [`TDH386.SYS`](../bc20/tdh386/) 3.0 | 8,183 | byte-identical | as 2.0's: TASM 2.51 and TLINK |
| [`TDINST`](../bc20/tdinst/) 3.00, `TFINST` 2.0, `TDWINST` | 112,904, 110,316, 109,768 | byte-identical | as `TFREMOTE`; `TDWINST` is new and has the same source |
| [`TDNMI`](../bc20/tdnmi/) 1.50 | 644 | byte-identical | as 2.0's: TASM 2.51 and TLINK. Only the year in its banner is another, 1989 for 1991 |
| [`TDREMOTE`](../bc20/tdremote/) 3.00 | 23,852 | byte-identical | as `TDSTRIP` |
| [`TDRF`](../bc20/tdrf/) 3.00 | 21,580 | byte-identical | as `TDSTRIP` |
| [`TRANCOPY`](../bc20/trancopy/) | 18,102 | byte-identical | as the message filters |
| [`TDSTRIP`](../bc20/tdstrip/) 3.00 | 13,836 | byte-identical | 3.0's own BCC and TLINK 5.0; 2.0's library as released, with an older start-up module |
| [`TDUMP`](../bc20/tdump/) 3.0 | 96,432 | byte-identical | 2.0's BCC, TLINK and libraries, all as released; it has overlays, and the date of the link in it |
| [`TFREMOTE`](../bc20/tfremote/) 2.0 | 27,730 | byte-identical | as `TDSTRIP`, but by a version of 3.0's BCC that was not sold: one byte is changed |
| [`TLIB`](../bc20/tlib/) 3.02 | 37,220 | byte-identical | as 2.0's: Turbo C 2.01's TCC and TLINK, and the same library |
| [`TLINK`](tlink/) 5.0 | 149,033 | byte-identical | TASM 3.0, 2.0's BCC for the C++ names, TLINK 5.0 itself. It runs under Borland's DOS extender, and the stub that starts it is in source too |
| [`TRIGRAPH`](../bc20/trigraph/) | 13,678 | byte-identical | 2.0's BCC and TLINK, and the library of 2.0's `TRIGRAPH` |
| [`WRSETUP`](../bc20/wrsetup/) 3.0 | 11,776 | byte-identical | 3.0's own BCC and TLINK 5.0, with 2.0's `WINDOWS.H` and library |

`make check` builds them all, and the run-time libraries.

## The run-time libraries

The libraries for DOS and Windows [are in source](../bc20/rtl/README.md#the-libraries-of-borland-c-30), together with those of 2.0 and Turbo C++ 1.01.
`CS` to `CH.LIB`, `MATHS` to `MATHH.LIB`, `CWS` to `CWL.LIB`, `MATHWS` to `MATHWL.LIB`, `EMU.LIB`, `FP87.LIB` and the 21 start-up objects rebuild byte for byte; `GRAPHICS.LIB` and
`OVERLAY.LIB` link the same. `make rtl` builds them. The class libraries `TCLASSS`, `TCLASDBS`, `BIDSS` and `BIDSDBS.LIB` rebuild byte for byte from the source on Borland's own disks. So do `TCLASS.DLL` and `BIDS.DLL`, and `CRTLDLL.LIB`. `BC30RTL.DLL`, the run-time library as a DLL, is byte-identical as well, with the debugging information that Borland left in it.

What is wrong in them, and what was put right since 2.0, is in [FINDINGS.md](FINDINGS.md).

Some programs above have modules from before the release. These are in the same sources, under `EARLY30`.

### What `printf()` did

The same calls, run with each library (the version before 3.0 is the one in `TRANCOPY`):

| Format and value | Turbo C++ 1.01 | 2.0 | before 3.0 | in `IMPLIB` | 3.0 |
|---|---|---|---|---|---|
| `%+d`, 7 | `+7` | `+7` | `7` | `+7` | `+7` |
| `%+05d`, 7 | `+0007` | `+00007` | `+0007` | `+0007` | `+0007` |
| `%05d`, -7 | `-00007` | `-00007` | `-0007` | `-00007` | `-0007` |
| `%+.3d`, 7 | `+07` | `+007` | `+07` | `+007` | `+007` |
| `%5.0d`, 0 | five spaces | five spaces | nothing | nothing | nothing |

Of the released libraries only 3.0's fills to the right width in both the second and the third line, but it broke the last one.

## The survey

    ../.venv/bin/python tools/survey.py      compares every program and library with the older ones

It needs Borland C++ 3.0, Borland C++ 2.0 and Turbo C++ 1.01 in `../toolchains` ([../docs/SETUP.md](../docs/SETUP.md)).

## What is on the disks

| Group | Files |
|---|---|
| The same files as in 2.0, so they are done | `GREP`, `TOUCH`, `EMSTEST`, `README.COM`, `TCREF`, `TD286INS`, `TDDEV`, `TDMAP`, `TDMEM`, `WINDEBUG.DLL`, two graphics drivers |
| Near to 2.0: 75 to 100% of the instructions | `BGIOBJ` and four graphics drivers, `TDNMI`, `TDSTRIP`, `TLIB`, `TRIGRAPH`, `TD286`, `IMPLIB`, `TF386`, `TD386`, `TDH386.SYS`, `TRANCOPY`, the message filters, `TFREMOTE`, `TDREMOTE`, `TDINST`, `TFINST`, `TDWINST`, `TDRF`, `WRSETUP`, `PRJCNVT`, `TASM` |
| Changed more: 50 to 75% | `PRJCFG`, `TD`, `TPROF`, `MAKER`, `TASMX`, `IMPDEF`, `TDUMP`, `WREMOTE`, `TDW`, `OBJXREF`, `TPROFW` |
| The IDE, `BC` | Not linked yet. All of its code has a source that compiles to the same bytes: the compiler, the linker, the librarian, the editor, the debugger, the windows, the projects and the run-time library. The data and the link are open. [`bc/PLAN.md`](bc/PLAN.md) has the state |
| Changed very much: below 50% | `BCC`, `CPP`, `MAKE`, `TEMC`, `PRJ2MAK`, `INSTALL`, `IMPLIBW`, `THELP`, `DPMILOAD` |
| New | `TCW` (the IDE for Windows), the resource workshop, `WINSIGHT`, `BWCC.DLL`, `H2ASH`, the DPMI host, the libraries as DLLs, and small Windows programs |
| Not Borland's | `HC`, `RC`, `RCPP`, `WINSTUB` (Microsoft), `UNZIP` (PKWARE); all five are the same files as in 2.0 |

The shares are for equal runs of instructions with the addresses left out. They say which program is near, not how
much work is left.

The run-time libraries grew from 522 to 588 modules in each memory model, and from 45 to 76 for the maths. Between a
fifth and a quarter of the C library's modules are the same as in 2.0, and all of `OVERLAY.LIB`'s.

## What is known about the big programs

- **`BCC` was compared function by function** with `CPP` 3.0 and with 2.0's `BCC` before the work began: 15% of its code is like the first and 38% like the second.
  It [is done](bcc/) now.
- `BCC`, `CPP`, `TLINK`, `MAKE`, `BC` and `TASMX` run in 16-bit protected mode. They are segmented (NE) files with
  a stub of Borland's, and get their memory from the DPMI host `DPMI16BI.OVL`. `MAKER` is the `MAKE` for real mode.
- All but `TLINK` and `TASMX` have code for the 80286 in them (`push` of constants, `leave`), which 2.0's programs do not have.
- `CPP`, which is the front of the compiler, was compared by compiling five of 2.0's source files with the
  compilers of 2.0 and 3.0 and eight sets of switches. The same method finds these sources in 2.0's `CPP.EXE` (71 to
  100% of the instructions), but only 2% of them in 3.0's. In the code looked at so far, 3.0 reaches the tables of the preprocessor
  through far pointers, where 2.0 had a heap of its own with pages that it could swap out.
- 435 of the 704 texts in `BCC.EXE` are also in 2.0's, and 299 of the 508 in `CPP.EXE`.
- The compiler of 3.0 runs under the DOS emulator of the other projects. It needs `DPMI16BI.OVL`,
  `DPMILOAD.EXE` and `DPMIMEM.DLL` beside it.

### `TD286.EXE`, the way to Turbo Debugger 3.0

Its debugger is Turbo Debugger 3.0 itself, and [it is done](td286/). `TD`, `TPROF`, `TDW` and `TPROFW` of 3.0 share its sources. Before the work began it was measured against 2.0's `TD286.EXE`, with addresses and
numbers from 100h left out (`../.venv/bin/python tools/td286.py`, which also lists the functions of a segment):

| Functions of 3.0's `TD286` | Number | Bytes |
|---|---|---|
| the same | 1,720 | 131,369 |
| more than 90% the same | 411 | 114,384 |
| 40 to 90% the same | 256 | 49,881 |
| new, or changed beyond that | 345 | 38,651 |

It has 215 code segments (2.0's has 204), of which 96 have only functions that are the same. The parts of A.I. Architects' in it are new versions.

There is also an update disk for `TCW`, `IMPLIBW`, `WINSIGHT` and `WSIHOOK.DLL`, which has not been looked at.
