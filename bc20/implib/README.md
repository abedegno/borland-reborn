# bc20/implib: Borland C++ 2.0's IMPLIB.EXE, as source

IMPLIB 1.0 makes an import library from Windows DLLs or from module-definition (`.DEF`)
files. The library tells the linker which DLL has each function, and under which number or
name. It shipped with Borland C++ 2.0 (1991) as a 37,990-byte DOS program. The C files in
[src](src) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/IMPLIB.EXE` of Borland C++ 2.0, 37,990 bytes, SHA-256 `5e69545c1443ce0e58f37b6e59f1e25f0af65b68ab8848ecde169f7342797a11` |
| Source | 7 C files and 6 headers, 2,050 lines; one library module in [lib](lib), others in [../rtl](../rtl) |
| Build | **byte-identical** to the original, with **one byte of the compiler changed** (see below) |

## Building

Install Borland C++ 2.0 and Turbo C++ 1.01 with `scripts/setup-toolchains.py` (`--bc20` and
`--tc101`; [../../docs/SETUP.md](../../docs/SETUP.md)), then:

```sh
cd bc20/implib
make check          # or: ../../.venv/bin/python tools/build.py
```

It ends with `IMPLIB.EXE: byte-identical to the original (SHA-256 5e69545c...)`. The new file
is `build/link/out/IMPLIB.EXE`, with TLINK's map beside it.

## The source

| File | What it does |
|---|---|
| [src/READDLL.C](src/READDLL.C) | reads the exported names of a DLL |
| [src/DEFPARSE.C](src/DEFPARSE.C) | the parser for `.DEF` files, the output of a yacc |
| [src/DEFLEX.C](src/DEFLEX.C) | the scanner for `.DEF` files, the output of a lex |
| [src/IMPLIB.C](src/IMPLIB.C) | the options, `main()`, and writing the library's records |
| [src/LIBDICT.C](src/LIBDICT.C) | the table of symbols and the library's dictionary |
| [src/ERRORS.C](src/ERRORS.C) | the messages; IMPDEF has the same file |
| [src/ARGS.C](src/ARGS.C) | the source files on the command line |
| [src/include/NEWEXE.H](src/include/NEWEXE.H) | the parts of the New Executable format that are read |
| [src/include/OMF.H](src/include/OMF.H) | the object-module records that are written |
| [src/include/DEFLEXT.H](src/include/DEFLEXT.H), [DEFTOKEN.H](src/include/DEFTOKEN.H) | the scanner's tables, the token numbers |

The files are in link order, which is the order of their code in IMPLIB.EXE. The program keeps
no symbols, so the names are descriptive, except in the parser and the scanner, where they
follow MKS yacc and lex.

The grammar and the scanner's rules are not in the program. The headers of DEFPARSE.C and
DEFLEX.C give them as worked out from the tables. The tables are the source here; no yacc or
lex runs in the build.

## How Borland built it

The evidence is the bytes of IMPLIB.EXE. [tools/ide1991.py](tools/ide1991.py) repeats each step
for IMPLIB and for [IMPDEF](../impdef).

- **Compiler: a BCC between Turbo C++ 1.01's and Borland C++ 2.0's**, of which no copy is
  known. Borland C++ 2.0's BCC gives SI to the first of two variables with the same score,
  Turbo C++ 1.01's compiler to the last. IMPLIB.EXE has the older rule with the rest of the
  newer compiler's code. The rule is one jump, so the build uses a copy of Borland C++ 2.0's
  `BCC.EXE` with one byte changed (offset 6BF44h, 73h to 77h). The released compilers were tried
  with about 25 sets of switches and none gives the original's code. That the real compiler had
  this rule is a conclusion from the code of the two programs, not a known fact.
- **Switches:** compact model, `-O -Z -k-`. IMPLIB.C and LIBDICT.C have inline assembler and
  went through TASM (`-B`). DEFLEX.C was compiled without `-Z`.
- **Startup code:** Borland C++ 2.0's `C0.ASM` with Turbo C++ 1.01's banner, as for TLIB, and
  with Turbo C++ 1.01's handling of the stack size.
- **Library: the interim library** ([../../scripts/interim_rtl.py](../../scripts/interim_rtl.py)):
  Borland C++ 2.0's `CC.LIB` in its order, with PUTC, OPEN, VPRINTER and SCANNER from Turbo C++
  1.01's, and FFLUSH, FGETS, FREAD and GETC compiled from [../rtl](../rtl). Eleven more modules
  have the older register rule, so the changed compiler compiles them from
  [../rtl/lib/clib](../rtl/lib/clib). IOERROR differs in its source too ([lib](lib)).
- **Linker:** Borland C++ 2.0's TLINK 4.0, with `WILDARGS.OBJ`, which expands `*` and `?` in
  the command line. TLINK 3.01 gives the same file. TLINK 2.0 writes another header.

Odd spellings that the match needs are marked `match:` in the source. There are two, both in
DEFLEX.C: the headers' `getc()` and `putc()` written in another way, and unreachable lines that
make the compiler keep two dead jumps.

## Bugs

Seen by running IMPLIB.EXE in DOS:

- It prints an empty line for every line of a `.DEF` file. The scanner has no rule for the end
  of a line, and lex prints what has no rule. A letter above 7Fh is printed too, and is lost
  from the name: `CAF` with an accented E behind it becomes `CAF`.
- Line numbers in messages are too high: by one for each `;` comment before the line, and from
  the second `.DEF` file on by the lines of the files before it.
- `NAME @5 RESIDENTNAME` gives the ordinal 0.
- Quotes around an exported name become part of the name.
- An exported name of more than 64 characters in a `.DEF` file overwrites variables; one of 90
  was printed with a damaged character run, and the next line gave a syntax error.
- `/v` prints a DLL's function name with one or two bytes of its ordinal behind it.
- At 4,001 symbols the message is `Duplicate symbol 'F4001' -1`. 4,000 are fine.
- A function that is in two DLLs stops IMPLIB with `Error (null) 1: Duplicate symbol`.
- `IMPLIB X.LIB` without a source looks for a DLL in the new library itself, fails and
  deletes it. (`IMPLIB X` reads `X.DEF`.)
- A path such as `.\X` counts as having an extension, so no `.LIB` is added to it.
- A DLL with its nonresident names at the very end of the file is refused, with the text `No such
  file or directory`.

Only read in the source:

- The results of `write()` are not looked at, so a full disk goes unnoticed.
- A DLL's function name of more than 77 characters overwrites the variables behind its buffer.
  (One of 120 characters was run and did no visible harm.)
