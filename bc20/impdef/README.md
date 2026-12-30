# bc20/impdef: Borland C++ 2.0's IMPDEF.EXE, as source

IMPDEF 1.0 writes a module-definition (`.DEF`) file with the functions that a Windows DLL
exports. [IMPLIB](../implib) can read the file, after changes by hand if they are wanted. It
shipped with Borland C++ 2.0 (1991) as a 41,366-byte DOS program. The files in [src](src) rebuild
it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/IMPDEF.EXE` of Borland C++ 2.0, 41,366 bytes, SHA-256 `5d5d8442cd0f6a44ac998e59ae5e9fe99cd56ba768f0d14c5dc619289c1bb4ab` |
| Source | a C++ file, a C file and a header, 756 lines, and IMPLIB's ERRORS.C, IMPLIB.H and NEWEXE.H; eight library modules in [lib](lib) |
| Build | **byte-identical** to the original, with **one byte of the compiler changed** (see below) |

## Building

Install Borland C++ 2.0 and Turbo C++ 1.01 with `scripts/setup-toolchains.py` (`--bc20` and
`--tc101`; [../../docs/SETUP.md](../../docs/SETUP.md)), then:

```sh
cd bc20/impdef
make check          # or: ../../.venv/bin/python tools/build.py
```

It ends with `IMPDEF.EXE: byte-identical to the original (SHA-256 5d5d8442...)`. The new file
is `build/link/out/IMPDEF.EXE`, with TLINK's map beside it.

## The source

| File | What it does |
|---|---|
| [src/IMPDEF.CPP](src/IMPDEF.CPP) | the command line, reading the DLL's names, writing the `.DEF` file |
| [src/DEMANGLE.C](src/DEMANGLE.C) | C++ names for the comments in the `.DEF` file; TLIB has it too |
| [../implib/src/ERRORS.C](../implib/src/ERRORS.C) | the messages, IMPLIB's file |
| [src/include/IMPDEF.H](src/include/IMPDEF.H) | what the files share |

The files are in link order, which is the order of their code in IMPDEF.EXE. The program keeps
no symbols, so the names are descriptive.

## How Borland built it

As IMPLIB: with a compiler between Turbo C++ 1.01's and Borland C++ 2.0's, of which no copy is
known. [../implib/README.md](../implib/README.md) says what the evidence is, and which byte of
Borland C++ 2.0's `BCC.EXE` the build changes to get its code. The switches are `-mc -O -Z -k-`,
without `-k-` for DEMANGLE.C. The startup code, the linker and most of the library are IMPLIB's
too.

IMPDEF also has the library's stream classes. They are neither Turbo C++ 1.01's nor Borland C++
2.0's. The code is mostly Borland C++ 2.0's, but it is in the larger modules of Turbo C++ 1.01,
where Borland C++ 2.0 has a module for nearly every function. So [lib](lib) has:

- **Eight modules** (FSTREAM, IOSTREAM, IOS, ISTREAMN, MANIP, OSTREAMN, OSTREAMI, STRMBFN), made
  of the files in [../rtl/lib/iostream](../rtl/lib/iostream), and compiled with Turbo C++ 1.01's
  `IOSTREAM.H`.
- **Seven functions with older code** than Borland C++ 2.0's: FSBSKOFF, IFSCTR2, OFSCTR2,
  ISTDIPFX, ISTEATWH, ISTECHP and ISTGLINE.

Two things there are workarounds, marked `match:`:

- **MANIP.CPP.** The original's functions copy the object they return onto itself, as Turbo C++
  1.01's compiler does it. Borland C++ 2.0's compiler leaves that copy out, and the changed byte
  does not bring it back. So the source has the copy written out in a constructor, and not the
  plain `return` of `IOMANIP.H`.
- **FSTREAM.CPP and IOS.CPP** use `-z` switches to put static members in the near data segment.
  How Borland did that is not known.

## The version of Borland C++ 3.0

`tools/build.py bc30` (or `make bc30`) builds `BIN/IMPDEF.EXE` of Borland C++ 3.0 (32,534 bytes) from the same source, with
`BC30` defined. It still says version 1.0. The demangler is the one of 3.0's `TLIB` (`../tlib/src/DEMANGLE.C`).

**What changed**, seen by running both versions on `TCLASS.DLL`:

- There is a space before the `@`. In 2.0's version a name of 30 characters or more runs into its number:
  `@ArrayIterator@0$bctr$qmx13AbstractArray@9`.
- When the `.DEF` file can't be created, 3.0's version **says nothing** and makes no file. 2.0's prints
  `Error: NODIR\X.DEF - No such file or directory`. The test is still in the program, but the compiler lost the
  instruction that says where the state of the stream is.

**How it was built.** With 3.0's TLINK 5.0, start-up module and library, but IMPDEF.CPP was compiled by a version of 3.0's
compiler that was not sold. That version

- uses an argument of an inline function where it is, and does not copy it to a variable first;
- forgets to load ES in `out.good()`, which is the bug above;
- returns a class of four bytes both in memory and in registers.

The compiler that was sold does none of these. So the source has them written out, marked `match:`, in IMPDEF.CPP and in
two small library modules in [lib/bc30](lib/bc30).

Twenty of the stream modules in the program differ from those in 3.0's library. Their sources are the same, but
they were compiled with `-vi-`, so that their inline functions are called and not expanded. `printf()` is the one of
3.0's `IMPLIB`.

## Bugs

Seen by running IMPDEF.EXE in DOS:

- The name and the text of one message are the wrong way round: `Error: Not a valid DLL file -
  X.DLL`.
- After an error an empty `.DEF` file stays behind.
- A path such as `.\X` counts as having an extension, so neither `.DEF` nor `.DLL` is added to
  it.
- An apostrophe in the DLL's description ends the quoted text early. IMPLIB stops at that line
  with a syntax error.
- An exported name of more than 77 characters overwrites the stack: with one of 120, IMPDEF
  stopped with `No such file or directory`. One of 77 is fine.

Only read in the source:

- `room < 0` in `unmangle()` is never true, because `room` is unsigned.
