# bc20/tdump: TDUMP.EXE 2.51, as source

TDUMP shows what is in a file: the header and symbols of an `.EXE` for DOS, Windows or OS/2, the records of
an object file or library, a protected-mode overlay, or plain bytes. It shipped with Borland C++ 2.0 as a
79,394-byte `.EXE`, written in C. The files in [src/](src/) rebuild it byte for byte with Turbo C++ 1.00,
as it was sold.

## Status

| | |
|---|---|
| The original | `IDE/TDUMP.EXE` of Borland C++ 2.0, 79,394 bytes, SHA-256 `a475261d4b68acdb452f07ee581d9af81abeec41aaeb94969e36df95096d7624` |
| Source | twelve C files and three headers |
| Build | **byte-identical** to the original |

## Building

Install Turbo C++ 1.00 and Borland C++ 2.0 (for the original) in `toolchains/`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`).

## The sources

In the order of their code in the program:

| File | What it has |
|---|---|
| [TDUMP.C](src/TDUMP.C) | the options, the choice of what to show, and the output routines |
| [OLDEXE.C](src/OLDEXE.C) | the DOS header, relocations, overlays, and finding the symbols |
| [TDINFO.C](src/TDINFO.C) | the symbol table that TLINK `/v` writes |
| [CODEVIEW.C](src/CODEVIEW.C) | Microsoft CodeView's symbol table |
| [PLINK.C](src/PLINK.C) | Phoenix PLINK86's symbol table |
| [ASCII.C](src/ASCII.C) | `-a`, the file as text |
| [OBJDUMP.C](src/OBJDUMP.C) | object files and libraries |
| [HEXDUMP.C](src/HEXDUMP.C) | `-h`, the file in hexadecimal |
| [NEWEXE.C](src/NEWEXE.C) | the header and tables of a Windows or OS/2 program |
| [RECNAMES.C](src/RECNAMES.C) | the names of the object records, for `-oi` and `-ox` |
| [UNMANGLE.C](src/UNMANGLE.C) | C++ names back as they were written; TLINK has the same code |
| [YALTA.C](src/YALTA.C) | `.OVY` and `.YO`, Borland's protected-mode overlays |
| [TDUMP.H](src/include/TDUMP.H), [DEBUGTAB.H](src/include/DEBUGTAB.H), [OBJREC.H](src/include/OBJREC.H) | what the modules share; the records of TLINK's symbol table; the types of the object records |

## How Borland built it

- **Compiler: Turbo C++ 1.00 as it was sold**, large model: `TCC -ml -O -Z -N -d -v`. `-O`, `-Z` and
  `-N` show in the code and `-d` in the data. `-v` keeps the ends of statements apart that `-O` would
  join; `-y` does the same, so which of the two was used is not known.
- **Library, start-up module and linker: Turbo C++ 1.00's own**, `CL.LIB`, `C0L.OBJ` and TLINK 3.0.
- **Names.** The program has no symbols, so all names are descriptive, except where TDUMP's own output
  names a field. The names of the uninitialised variables also give the original's order, as the
  compiler places those by a sum over the name. Some of them are clumsy for that reason.

## What the code shows

- An option that the help does not have: `-=` also shows the raw bytes of fixups and of a Windows
  program's entry table.
- Only the first letters of an option count. The record name after `-oi` or `-ox` may be cut short, and
  the last name in the table that fits is taken.
- The spaces at the start of a line are written as one control character in the format: `"\4"` is four.
- The program has a block in its data that starts with `$*$*$*` and has its name after four bytes
  0, 7, 5, 2. It sets a pointer to it and does not use it. What it was for is not known.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running Borland's program in DOS
with small files; "read" means found in the code only.

| | Where | |
|---|---|---|
| **`-oc` does not check anything.** The switch that turns the check of the CRCs on is never set. | `main` | run |
| `-o` with a letter that is not known is accepted. The error message for it depends on a variable that was not set. | `main` | run |
| **In a protected-mode overlay only the low half of each 32-bit register is shown**: 12345678h as 00005678h. | `dumpYalta` | run |
| EIP is labelled "EDI". | `dumpYalta` | run |
| One segment record too many is shown, with what follows the table. | `dumpYalta` | run |
| The line numbers of a 32-bit object file (LINN32) are garbage. The offset is taken for a pointer, and the records for 8 bytes instead of 6. | `dumpObj` | run |
| The offset of a REDATA record is printed as a string. | `dumpObj` | run |
| Of repeated blocks inside a block, in LIDATA, only the first is shown. | `iterated` | run |
| An object file with more than 50 segments, or 500 names or external symbols, writes past the tables. With 300 segments the names in the later lines were gone. | `dumpObj` | run |
| **The end of a class's member list is taken for a member**, which gives a line such as "_ABORT Bad Type ID". | `dumpFormatted`, `dumpRaw` | run |
| With `-v`, "New Offset" of a member is garbage. | `dumpRaw` | run |
| With `-v`, one line number too many is shown, and `-el` adds a table of line numbers instead of leaving one out. | `dumpRaw` | run |
| The offsets in the headings of a Windows program's entry table and non-resident names are wrong. The table at the start has the right ones. | `dumpNewExe` | run |
| With `-v`, the module classes have the scope classes' place in the file, and the parents' names come from memory that was freed. | `dumpRaw` | read |
| "member", "friend" and "duplicate" of a member function are never shown. | `outType` | read |
| The names buffer of a Windows program is read longer than the names. It does no harm. | `dumpNewExe` | read |
| In a CodeView table, a far or huge pointer to a type that is built in gets its text from after the end of a table. Every register but SI is shown as DI. | `typeName`, `dumpCodeView` | read |
| The place of a function's return address is shown only for the type with number 35. The type's kind was meant, which is 35 for a function. | `outSymbolType` | read |
| A name number one past the last is not refused. | `nameOf` | read |
| Whether TLINK made the file is not set when it did not. | `dumpExe` | read |
| Every third line end in PLINK86's line numbers goes to the screen, not to the list file. | `dumpPlink` | read |
| Spelling: "Mumber of Global Classes", "Miminum code swap area", "hugh pointer", "Overload Decription". | | the first two run |

Turbo C++ 1.00's library brings mistakes of its own, read in the code only: `setjmp` saves a wrong DI, and
`printf` has those that [../tdstrip/README.md](../tdstrip/README.md) lists.
