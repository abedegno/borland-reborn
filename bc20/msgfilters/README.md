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
