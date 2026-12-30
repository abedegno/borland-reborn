# bc20/prjcnvt: Borland C++ 2.0's PRJCNVT.EXE, as source

The same directory builds PRJCNVT 1.0 of Turbo C++ 1.01; see [below](#the-version-of-turbo-c-101).

PRJCNVT 2.0 makes a Borland C++ 2.0 project file (`.PRJ`) from a project of Turbo C 1.0,
1.5 or 2.0: a text file of file names, or a configuration file (`.TC`) that names one. It
shipped as a 16,186-byte `.EXE` written in C. The files in [src/](src/) rebuild it byte
for byte.

## Status

| | |
|---|---|
| The original | `IDE/PRJCNVT.EXE` of Borland C++ 2.0, 16,186 bytes, SHA-256 `487a2078cad527332e43cad050652ce9d32b9835fa5e58464130e759f6a39c02` |
| Source | eight C files and two headers: [PRJCNVT.C](src/PRJCNVT.C) (the command line), [CONFIG.C](src/CONFIG.C) (the `.TC` file), [PRJREAD.C](src/PRJREAD.C) (the list of files), [CONVERT.C](src/CONVERT.C), [STAMP.C](src/STAMP.C), [PRJWRITE.C](src/PRJWRITE.C) (the new file), [UTIL.C](src/UTIL.C) and [MESSAGES.C](src/MESSAGES.C) (messages, memory, names), [PRJFILE.H](src/include/PRJFILE.H) (the file formats), [PRJCNVT.H](src/include/PRJCNVT.H) |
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

## The version of Turbo C++ 1.01

    python3 tools/build.py tc101

builds PRJCNVT 1.0 (20,458 bytes, SHA-256
`3e67c10afa580590f65d29457e69654145231de6eb5b38d85837bd3ed6326d3f`), **byte-identical**, from the same files
with the differences under `TC101`. It needs Turbo C++ 1.01 in `../../toolchains`
(`scripts/setup-toolchains.py --tc101`).

It was built with Turbo C++ 1.01's own compiler, library and TLINK, in the large model. That model
gives each source file a code segment of its own, so the far calls show where its files began.

1.0 does not test whether its input is a project file of the IDE already, and has no message for a
failed rename. It copies the project's name into a smaller buffer without a check (read in the code,
not run).

## The version of Borland C++ 3.0

`make bc30` builds that of 3.0, **byte-identical**, from the same files with `BC30` defined. It still calls itself version 2.0. What is new:

- After an error it does not delete the output file when that has the name of the input file. 2.0 deletes the user's own file then (read, not run).
- The records of the options have the places of 3.0's IDE. The warnings are in another order, and `-wasc` is gone.

The compiler and the linker are 2.0's. The library is 3.0's from before its release ([../../bc30/](../../bc30/)): `SETUPIO` and `PUTC` were compiled
with `-O1` but without `-Z`.

## Uncertain

- PRJCNVT.EXE keeps no symbols. All names are descriptive. BCC orders uninitialised variables
  by a key made from their names, so those names were also chosen to give the original order.
- The split into source files is the one of version 1.0, where the large model proves it. That 2.0 kept
  it is likely, not proven.
- The meaning of `cfg_item_320` (option 321 of a project file) is not known.
