# bc20/prjcnvt: Borland C++ 2.0's PRJCNVT.EXE, as source

PRJCNVT 2.0 makes a Borland C++ 2.0 project file (`.PRJ`) from a project of Turbo C 1.0,
1.5 or 2.0: a text file of file names, or a configuration file (`.TC`) that names one. It
shipped as a 16,186-byte `.EXE` written in C. The files in [src/](src/) rebuild it byte
for byte.

## Status

| | |
|---|---|
| The original | `IDE/PRJCNVT.EXE` of Borland C++ 2.0, 16,186 bytes, SHA-256 `487a2078cad527332e43cad050652ce9d32b9835fa5e58464130e759f6a39c02` |
| Source | four C files and two headers: [PRJCNVT.C](src/PRJCNVT.C) (the command line), [PRJREAD.C](src/PRJREAD.C) (the old files), [PRJWRITE.C](src/PRJWRITE.C) (the new one), [UTIL.C](src/UTIL.C) (messages, memory, names), [PRJFILE.H](src/include/PRJFILE.H) (the file formats), [PRJCNVT.H](src/include/PRJCNVT.H) |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py --bc20`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`).

## How Borland built it

- **Compiler: Borland C++ 2.0's BCC, as C**, small model (`-ms`), without `-O`.
- **Another `STDIO.H`.** The released `getc()` and `putc()` macros load the buffer pointer
  and then move it. PRJCNVT's code moves it first and then reads one byte back.
  [PRJCNVT.H](src/include/PRJCNVT.H) defines the two macros that way.
- **The library: Borland C++ 2.0's own** (`C0S.OBJ` and `CS.LIB`) but for the module PUTC,
  which differs in one instruction. It is the one TRANCOPY.EXE has too, and is compiled from
  [../trancopy/src/PUTC.C](../trancopy/src/PUTC.C).
- **Linker: TLINK 4.0.**

One statement has an odd form because nothing plainer gave the original's code: the `!= 0` in
`get_char()`, marked `match:`.

## What the code shows

Bugs. Each was seen by running the program in DOSBox-X, except where it says so.

- When the project file that a `.TC` file names does not exist, the message has garbage in
  place of the name: the `sprintf()` has a `%s` and no argument.
- An option that the `.TC` file does not have is written as 0 or as an empty string, not as
  the IDE's default. A `.TC` file with only the memory model gave a project with no
  floating point, no warnings and empty segment names.
- The files in parentheses after a name (what it depends on) are read and then dropped. The
  usage text says that they are kept.
- A `)` without a `(` ends the project there without a message, and the files after it are
  lost.
- The size of an option in the `.TC` file is trusted. One with 6 bytes in place of 1 also
  changed the next options.
- A file name is read into 80 bytes with no check. A name of 200 characters ended in "Invalid
  project file".
- The message for a failed rename is followed by status 1, but the exit function is not told
  of an error (only read).

`warning()`, `free_list()`, `mapfile` and `msg_missing` are never used.

## Uncertain

- PRJCNVT.EXE keeps no symbols. All names are descriptive. BCC orders uninitialised variables
  by a key made from their names, so those names were also chosen to give the original order.
- The split into source files follows the word alignment of the data and is not proven.
- `other317`, `setting_13`, `cfg_item21`, `cfg_item_320` and `item_14` are options whose meaning
  is not known.
