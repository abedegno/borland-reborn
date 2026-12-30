# bc20/msgfilters: the IDE's four message filters

GREP2MSG.EXE, IMPL2MSG.EXE, RC2MSG.EXE and TASM2MSG.EXE turn the output of GREP, IMPLIB, the
Windows resource compiler and TASM into lines for the IDE's Message window. Borland shipped their
C sources as examples (EXAMPLES.ZIP), so there was nothing to recover: this directory records how
the shipped programs were built from them.

| Program | Size | Status |
|---|---|---|
| GREP2MSG.EXE | 7,316 | byte-identical |
| IMPL2MSG.EXE | 7,020 | byte-identical |
| RC2MSG.EXE | 7,204 | byte-identical |
| TASM2MSG.EXE | 8,334 | byte-identical |

`make check` compiles and links them with Borland C++ 2.0: `BCC -ml -O -G -y NAME.C`. The
sources say only "compile in the LARGE memory model". `-O -G` shows in all four. `-y` (line
numbers) shows only in IMPL2MSG: without it the compiler merges the two `IsMessage = TRUE`
statements of the "Warning" and "Error" branches into one, and Borland's program has both.

The sources stay in your own copy of the product (toolchains/BC20/EXAMPLES, put there by
[../../scripts/setup-toolchains.py](../../scripts/setup-toolchains.py)); they are not in this
repository.

## The versions of Turbo C++ 1.01 and 1.00

Turbo C++ has only GREP2MSG.EXE (5,934 bytes) and TASM2MSG.EXE (6,984 bytes), and their sources as examples.
`make tc101` and `make tc100` build them, **byte-identical**:

- **Compiler:** Turbo C++'s own TCC with `-ml` and no other switch. 1.01's and 1.00's give the same program.
- **Startup and library: Turbo C 2.0's** `C0L.OBJ` and `CL.LIB`, not Turbo C++'s.
- **Linker:** the two versions hold the same program and differ only in the header of the `.EXE`. 1.01's was
  linked with the TLINK of Turbo C 2.0 or 2.01, and 1.00's with a later one: the TLINKs of Turbo C++ 1.00 and
  1.01 and of Borland C++ 2.0 all give the same file.

## The versions of Borland C++ 3.0

`make bc30` builds all four, **byte-identical**: GREP2MSG.EXE (7,688 bytes), IMPL2MSG.EXE (7,458), RC2MSG.EXE (7,576)
and TASM2MSG.EXE (8,772). Two of the sources changed a little. The compiler, its switches and the linker are still
2.0's. The start-up module is 3.0's, and the library is 3.0's from shortly before its release: `_read()` and `_write()` do not yet refuse a
file that was opened for the other direction ([../tools/bc30build.py](../tools/bc30build.py)).
