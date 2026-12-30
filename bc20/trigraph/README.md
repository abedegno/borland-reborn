# bc20/trigraph: Borland C++ 2.0's TRIGRAPH.EXE, as source

TRIGRAPH 1.0 converts C source files between ANSI trigraphs and plain characters. By
default it replaces each trigraph (`??=`, `??(`, `??/` and the rest) with the character it
stands for and joins lines spliced by a backslash. With `-u` it does the opposite. It
shipped as a 12,150-byte `.EXE` written in C++. The files in [src/](src/) rebuild it byte for
byte.

## Status

| | |
|---|---|
| The original | `BIN/TRIGRAPH.EXE` of Borland C++ 2.0, 12,150 bytes, SHA-256 `b9810f093f6a279845547fcb4d03ef538ad7a18f2160fb1fe5d8e650cb741e1b` |
| Source | two C++ files and a header: [FILEIO.CPP](src/FILEIO.CPP) (buffers and files), [TRIGRAPH.CPP](src/TRIGRAPH.CPP) (command line and filters), [TRIGRAPH.H](src/include/TRIGRAPH.H); and the library module [FREAD.C](src/FREAD.C) |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 and Turbo C++ 1.01 with `scripts/setup-toolchains.py --bc20 ... --tc101 ...`
([../../docs/SETUP.md](../../docs/SETUP.md)), then `make check` (or `../../.venv/bin/python
tools/build.py`). `make gate` also matches each file against its part of the original with
Exhume.

## How Borland built it

- **Compiler: Borland C++ 2.0's BCC, as C++**, small model, `-O`. The names are mangled,
  and `*p++` increments before it loads, which BCC 2.0 does only in C++ mode.
- **Two files.** FILEIO's string literals come before TRIGRAPH's initialised data in the
  data segment, so the code was split in two where the file functions end.
- **Library: an in-between one**, as in the other Borland C++ 2.0 utilities: Borland C++
  2.0's CS.LIB with FFLUSH, PUTC, GETC and OPEN from Turbo C++ 1.01, and an `fread` that
  neither library has. [src/FREAD.C](src/FREAD.C) is Turbo C++ 1.01's `fread` compiled by
  BCC 2.0 with `-B -O -Z`; it is older than the `fread` TLIB.EXE has, and reads nothing for a
  request of 64K or more.
- **Startup: Borland C++ 2.0's C0.ASM with Turbo C++ 1.01's banner**, small model. Its exit
  code checks for null pointer writes by summing the banner's bytes, so the checksum constant
  changes with the banner (0CA5h); `../../scripts/interim_rtl.py` makes both changes.
- **Linker: Borland C++ 2.0's TLINK 4.0**, with WILDARGS.OBJ, so the file names on the
  command line may hold wildcards.

## The version of Turbo C++ 1.01

`tools/build.py tc101` builds the `TRIGRAPH.EXE` of Turbo C++ 1.01 from the same source, with `TC101` defined. Only the copyright year differs.

- **Startup code and library: Turbo C++ 1.00's** `C0S.OBJ`, `WILDARGS.OBJ` and `CS.LIB`, unchanged.
- **Compiler: one that Borland did not sell**, for TRIGRAPH.CPP. No released compiler gives these three forms, and no switch does:
  - the table of a `switch` stands in front of the function, not after it;
  - a table that is searched is compared with `ax`, not `si`;
  - a `char` argument is pushed straight from its place on the stack (`push word ptr [bp-1]`).

  The build lets Turbo C++ 1.01 write TRIGRAPH.CPP as assembly, applies the three rules to it, and assembles it. FILEIO.CPP has none of the three forms,
  and Turbo C++ 1.01 compiles it to the original's bytes.

The `TRIGRAPH.EXE` of Turbo C++ 1.00 holds the same code of the program itself, but was linked with a startup module that no product has (its banner is "Turbo C - Copyright
1990"). It is not rebuilt.

## What the code shows

- With `-n` or `-x` the output is written to a temporary file that nothing renames to the
  output name, so those options leave the result in the temporary file. On an error the
  program removes the output name rather than the temporary file.
- The input buffer marks its end with the character 0xFF, so a 0xFF byte in the input ends
  the conversion there.
- A 10-byte block, `$*$*$*` and four bytes, sits in the data unused.
- `tmpname` is 14 or 15 bytes (the BSS shows which only up to the word alignment); `L_tmpnam`
  is 13.
- TRIGRAPH.EXE keeps no symbols; all names are descriptive.

## The version of Borland C++ 3.0

`make bc30` builds it, **byte-identical** (13,678 bytes, SHA-256 `269ac613...`), from the same source with `BC30` defined,
and with the compiler and library of 2.0's. It still calls itself 1.0. What changed:

- `-n` and `-x` work. The temporary file gets the output file's name at the end, where 2.0 gave it the input file's.
- The temporary file is in the directory of the output file, since DOS cannot rename a file to another drive. Its name is put
  together in a buffer of 14 bytes, so a longer path runs into the variables after it.
- The two messages for files that cannot be opened name the file.
- After an error the output file is not deleted any more.
