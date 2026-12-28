# bc20/readme: Borland C++ 2.0's README.COM, as source

README shows a text file a page at a time, with scrolling, searching and printing. Without a file name it
shows the file README of the current directory. It is version 2.03 of the viewer that Borland put on its
disks. [src/README.ASM](src/README.ASM) rebuilds it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/README.COM` of Borland C++ 2.0, 4,217 bytes, SHA-256 `0424eab73745ebe628da2cfae80936c3585042d1170f761234c7f6e9bf1d4bfe` |
| Source | one TASM module |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## How Borland built it

- **Assembler: TASM**, one pass. TASM 1.01 and 2.51 give the same file. The original has a NOP wherever an
  instruction uses a name that is defined further down, because a one-pass assembler leaves room for the
  longest form. So the tables, the texts and some constants are at the end of the source, as they must have
  been. Where the original has no NOP, the source gives the size (`byte ptr`).
- **Linker: TLINK `/t`.** TLINK 2.0, 3.0, 3.01 and 4.0 all give this file. The build uses the assembler and
  the linker of Borland C++ 2.0.
- **Names.** The program has no symbols: the names are descriptive.

## Bugs in the original

All three were found by reading the code. Each has a `bug:` comment in the source.

| Bug | Known from |
|---|---|
| The search tests its text's length with `OR` into a register that is not 0, so an empty text counts as found. | read |
| The search field takes 36 characters and its buffer has 32, so a long text runs into the line buffer. | read |
| File dates from 2000 on show a wrong year: the year is written as two digits and is then 100 or more. | read |
