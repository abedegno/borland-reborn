# bc30: Borland C++ 3.0 (November 1991)

The product after [Borland C++ 2.0](../bc20/). Work on it has begun with this survey; there is no source here yet. As for
[Turbo C++ 1.01](../tc101/), a program that did not change much will share its source with 2.0 in `../bc20`, with the
differences in an `ifdef`.

    ../.venv/bin/python tools/survey.py      compares every program and library with the older ones

It needs Borland C++ 3.0, Borland C++ 2.0 and Turbo C++ 1.01 in `../toolchains` ([../docs/SETUP.md](../docs/SETUP.md)).

## What is on the disks

| Group | Files |
|---|---|
| The same files as in 2.0, so they are done | `GREP`, `TOUCH`, `EMSTEST`, `README.COM`, `TCREF`, `TD286INS`, `TDDEV`, `TDMAP`, `TDMEM`, `WINDEBUG.DLL`, two graphics drivers |
| Near to 2.0: 75 to 100% of the instructions | `BGIOBJ` and the other graphics drivers, `TDNMI`, `TDSTRIP`, `TLIB`, `TRIGRAPH`, `TD286`, `IMPLIB`, `TF386`, `TD386`, `TDH386.SYS`, `TRANCOPY`, the message filters, `TFREMOTE`, `TDREMOTE`, `TDINST`, `TFINST`, `TDWINST`, `TDRF`, `WRSETUP`, `PRJCNVT`, `TASM` |
| Changed more: 50 to 75% | `PRJCFG`, `TLINK`, `TD`, `TPROF`, `MAKER`, `TASMX`, `IMPDEF`, `TDUMP`, `WREMOTE`, `TDW`, `OBJXREF`, `TPROFW` |
| Changed very much: below 50% | `BCC`, `CPP`, `BC` (the IDE), `MAKE`, `TEMC`, `PRJ2MAK`, `INSTALL`, `IMPLIBW`, `THELP`, `DPMILOAD` |
| New | `TCW` (the IDE for Windows), the resource workshop, `WINSIGHT`, `BWCC.DLL`, `H2ASH`, the DPMI host, the libraries as DLLs, and small Windows programs |
| Not Borland's | `HC`, `RC`, `RCPP`, `WINSTUB` (Microsoft), `UNZIP` (PKWARE); all five are the same files as in 2.0 |

The shares are for equal runs of instructions with the addresses left out. They say which program is near, not how
much work is left.

The run-time libraries grew from 522 to 588 modules in each memory model, and from 45 to 76 for the maths. Between a
fifth and a quarter of the C library's modules are the same as in 2.0, and all of `OVERLAY.LIB`'s.

## What is known about the big programs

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

There is also an update disk for `TCW`, `IMPLIBW`, `WINSIGHT` and `WSIHOOK.DLL`, which has not been looked at.
