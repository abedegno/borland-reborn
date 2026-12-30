# bc20/tlib: Borland C++ 2.0's TLIB.EXE, as source

TLIB 3.01 is Borland's librarian: it adds, removes, replaces and extracts the object modules
of a `.LIB` file, writes its dictionary, and with `/E` the extended dictionary that TLINK
`/E` reads. It shipped with Borland C++ 2.0 (1991) as a 34,864-byte `.EXE`. The C files in
[src](src) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `BIN/TLIB.EXE` of Borland C++ 2.0, 34,864 bytes, SHA-256 `b06333a799afde9f2070d199c94108e25a0e671dca462927d23c570c7ffc7ce4` |
| Source | 11 C files and a header, 2,750 lines; four library modules in [../rtl](../rtl) |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0, Turbo C 2.01 and Turbo C++ 1.01 with `scripts/setup-toolchains.py`
(`--bc20`, `--tc201` and `--tc101`; [../../docs/SETUP.md](../../docs/SETUP.md)), then:

```sh
cd bc20/tlib
make check          # or: ../../.venv/bin/python tools/build.py
```

It ends with `TLIB.EXE: byte-identical to the original (SHA-256 b06333a7...)`. The new file
is `build/link/out/TLIB.EXE`, with TLINK's map beside it. `tools/gate.sh` also matches
every source file against its part of the original with Exhume (`tools/match.py`).

## The source

| File | What it does |
|---|---|
| [src/STUBS.C](src/STUBS.C) | three empty functions linked after the startup code |
| [src/CMDLINE.C](src/CMDLINE.C) | the command line, response files, `main()` |
| [src/OMF.C](src/OMF.C) | reading modules and libraries, writing the new library, its dictionary, the extended dictionary and the listing |
| [src/HASH.C](src/HASH.C), [src/SYMTAB.C](src/SYMTAB.C), [src/WALK.C](src/WALK.C) | the public-symbol table |
| [src/ERROR.C](src/ERROR.C) | the console mode and every message |
| [src/FNAME.C](src/FNAME.C) | file-name extensions |
| [src/GLOBALS.C](src/GLOBALS.C) | the program-wide variables |
| [src/DEMANGLE.C](src/DEMANGLE.C) | C++ names for the listing |
| [src/include/TLIB.H](src/include/TLIB.H) | what the files share |

The files are in link order, which is the order of their code in TLIB.EXE. TLIB.EXE keeps
no symbols, so every name is descriptive.

## How Borland built it

The evidence is the bytes of TLIB.EXE. [tools/build.py](tools/build.py) repeats each step.

- **Compiler: Turbo C 2.01**, compact model, each file with its own switches (its
  `/* opts: */` line). Turbo C 2.01 has no `#pragma`, so switches change only between files,
  and that is why the symbol table is three files: `lookup()` was compiled with register
  variables and `hash()` and `walk()` without (`-r-`).
- **Through the assembler, for two files.** CMDLINE.C and OMF.C were compiled with `-B`:
  Turbo C wrote assembly and TASM assembled it in one pass. TASM gives the original's
  sign-extended immediates (`83 /1`, which Turbo C never writes in its own objects) and its
  short jumps padded with a NOP. ERROR.C has inline assembler, which has the same effect.
  The demangler was compiled straight to an object: it keeps redundant `ss:` prefixes that
  every TASM drops. Turbo C++ 1.00 and Turbo C 1.5 were tried too; neither fits.
- **Startup code: the interim C0C**, Borland C++ 2.0's `C0.ASM` with Turbo C++ 1.01's
  banner, as for TOUCH ([../../scripts/interim_rtl.py](../../scripts/interim_rtl.py)).
- **Library: the interim library**, searched by the linker. Its modules are Borland C++
  2.0's `CC.LIB`, in that library's order, with GETW, PUTC and OPEN from Turbo C++ 1.01's
  and four modules that neither library has: FFLUSH, FGETS, FREAD and GETC, rebuilt from C
  with Borland C++ 2.0's BCC ([../rtl](../rtl)). The build puts the library
  together with TLIB itself. Searching it reproduces the order of the library code in
  TLIB.EXE: one pass through the library, then a second for what the first pass pulled in.
- **Linker: Turbo C 2.01's TLINK 2.0**, `/c /m`. TLINK 3.01 and 4.0 link the same code and
  data but write another EXE header.

## The versions of Turbo C++ 1.01 and 1.00

`tools/build.py tc101` and `tools/build.py tc100` build the two older `TLIB.EXE`s from the same source, with `TC101` defined, and `TC100` too for the
older one. The two differ from each other in two bytes: the version in the copyright line, and in the ID block.

- **Compiler and linker:** as above.
- **Startup code and library: Turbo C 2.01's own** `C0C.OBJ` and `CC.LIB`, unchanged.
- **The source:** the demangler is the older one ([OBJXREF](../objxref/README.md) tells what changed), and the check for a library that is too large for its page size is missing.

## The version of Borland C++ 3.0

`make bc30` builds `TLIB.EXE` 3.02 (37,220 bytes), **byte-identical**, from the same source with `BC30` defined. The
compiler, the library and the linker are the same as for 3.01. What changed:

- **C++ names.** The listing now understands templates (`List<int,5>::add(int)`), classes in classes (`Out::In::h()`), pointers
  to members (`pm(int S::*,void(S::*)(int))`) and the thunks for calls of virtual functions (`__vc1$thunk__[...]`). 3.01
  prints `Out::In@h()` and `pm(...` for two of these. DEMANGLE.C describes how they are coded.
- **Messages** go to standard output, not to standard error, and those about bad records name the module. That name comes
  from the command that is being carried out, and there is none for a module that is only copied: the code then reads through a
  null pointer.
- **The dictionary** counts a block as full when a name fits it exactly.
- **Names** in the records of a module are cut at 63 characters, not at 61, and a module's name is no longer made upper case.
- The help shows `/P`, which 3.01 has as well but does not mention.

## What the code shows

- **Where each file's variables are.** Turbo C 2.01 puts a file's function-local statics
  first in its `_BSS`, in source order, and then its file-scope variables in ascending order
  of a hash of the name, (first char + 4 &times; last char + 32 &times; length) &amp; 1023.
  So the file-scope names were chosen to fall in the original's order (TLIB.H says so too),
  and the variables are split between the files whose part of `_BSS` they are in: the
  parser's own in CMDLINE.C, the reader's and writer's in OMF.C, the symbol table's current
  table in SYMTAB.C, and the program's options, files and command list in GLOBALS.C, a file
  of data only that links between FNAME.C and DEMANGLE.C (`pagesize` and `pageshift` are its
  initialised data, just before the demangler's).
- **`word` locals.** With register variables on, Turbo C 2.01 puts `int` and `unsigned`
  locals in SI and DI of its own accord, but never `unsigned short` ones. OMF.C's locals
  that stay on the stack in the original are `word`, an `unsigned short`.
- **Spellings kept for their code** are marked `match:` in the source. None changes what
  TLIB does. One test is kept as the original has it although it can never be true
  (`room < 0` on an unsigned in `unmangle()`), and `listlnames()` in OMF.C is never called.
- **The library header.** TLIB writes its header record first with the page size and
  rewrites it at the end with the dictionary's position; a library needing more pages than
  16-bit page numbers can reach stops with "library too large, please restart with /P".
- **Not known:** the name of STUBS.C's first function, which nothing calls. The other two are `_setargv` and `_setenvp`: the startup code of the version of Turbo C++ 1.01 calls them. Also not known: what reads CMDLINE.C's unreferenced
  `"$*$*$*...TLIB"` bytes.
