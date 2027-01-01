# bc20/rtl: the run-time libraries of Borland C++ 2.0, Turbo C++ 1.01 and Borland C++ 3.0, as source

Everything in Borland C++ 2.0's LIB directory but the import library, as C, C++ and assembler source
that rebuilds the shipped files with the original tools. The same sources build
[the libraries of Turbo C++ 1.01](#the-libraries-of-turbo-c-101) and
[the libraries of Borland C++ 3.0](#the-libraries-of-borland-c-30), too. Another, older library, the one
Borland linked its own utilities with, is [described below](#the-library-borland-linked-its-own-utilities-with).

## Status

| Files | Modules in each | Status |
|---|---|---|
| `CS`, `CC`, `CM`, `CL`, `CH.LIB` (C, iostreams and C++ support) | 522 | byte-identical |
| `MATHS` to `MATHH.LIB` | 45 (huge: 44) | byte-identical |
| `OLDSTRMS` to `OLDSTRMH.LIB` (the older `stream.h` streams) | 8 | byte-identical |
| `CWINS`, `CWINC`, `CWINM`, `CWINL.LIB` (what is different for Windows) | 226 | byte-identical |
| `EMU.LIB`, `FP87.LIB` | 6, 5 | byte-identical |
| `GRAPHICS.LIB` | 4 | links the same; two modules' object files are arranged differently |
| `OVERLAY.LIB` | 10 | links the same; the object files are arranged differently |
| `C0*.OBJ`, 20 start-up objects for DOS, Windows and DLLs | | byte-identical, from the source Borland shipped |
| `WILDARGS.OBJ` | | byte-identical |

"Links the same" means that code, data, segments, names and relocations are all equal, so TLINK
makes the same program from either; only comment records, the places where data records are cut
or the order of names and relocations differ. Borland assembled OVERLAY.LIB with Turbo Assembler
1.01, as its comment records say, and Borland C++ 2.0 has version 2.51. BGIOVR in GRAPHICS.LIB
seems to have been converted from a finished binary.

`IMPORT.LIB`, the Windows import library, has no code of its own and is not here.

## Building

Install Borland C++ 2.0 and Turbo C++ 1.01 with `scripts/setup-toolchains.py`
([docs/SETUP.md](../../docs/SETUP.md)); then:

    make check      every library and start-up object, compared with Borland's (six DOS sessions at once;
                    with one, build.py -j 1, it takes six minutes)
    make modules    every module on its own
    make tc101      the same as check for Turbo C++ 1.01's libraries; this needs Turbo C 2.01 and
                    Turbo Assembler 1.01, too
    make bc30       the same for Borland C++ 3.0's libraries for DOS and Windows, and BC30RTL.DLL
    make rtldll     only BC30RTL.DLL

    python3 tools/libmatch.py --dis lib/clib/FREAD.C    one module, with the differences in its code
    python3 tools/libmatch.py --dump C FREAD            what Borland's module holds

The libraries are left in build/libs/. A changed source can be of any size: TLIB makes a new
library from it.

## The sources

| Directory | What | How it was built |
|---|---|---|
| [lib/clib](lib/clib) | the C library, 260 modules | `-O -Z`, or `-B -Tm2 -O -Z` where the source has inline assembler |
| [lib/helpers](lib/helpers) | the compiler's helpers, the heaps, `exec` and `spawn`, the far string functions | TASM with Borland's `RULES.ASI`; the far strings in C |
| [lib/cxx](lib/cxx) | `new`, `delete`, vectors of objects, `complex` | `-O -Z` |
| [lib/iostream](lib/iostream) | the `iostream.h` streams, 191 modules | `-O -Z -Vs` |
| [lib/oldstrm](lib/oldstrm) | the older `stream.h` streams | `-O -Z -Vs` |
| [lib/math](lib/math) | the maths functions | Turbo C++ 1.01's compiler |
| [lib/emu](lib/emu) | the 8087 emulator and its start-up | TASM |
| [lib/overlay](lib/overlay) | the overlay manager (VROOMM) | TASM |
| [lib/graphics](lib/graphics) | the BGI library | C and TASM |
| [lib/win](lib/win) | the modules only CWIN?.LIB has | `-WE -O -Z`, with inline assembler `-WE -B -Tm2 -O -Z`; TASM |
| [lib/startup](lib/startup) | WILDARGS | TASM |
| [lib/include](lib/include) | the internal declarations | |

One source makes a module in all five memory models. Each says in its first lines which switches
it needs besides the model; `tools/libmatch.py` explains the fields. A `windows:` line gives the
switches for CWIN?.LIB, for a source that is in that library too.

The names of functions and variables that are visible to the linker are Borland's. The names of
static functions, local variables, and most structure fields are ours, as are all comments. The
compiler lays out static variables by a key made from their names, so a few names were chosen to
fit. `match:` marks a line whose form is there for the bytes, and `bug:` a mistake of Borland's.

## What the code shows

- **The maths library is Turbo C++ 1.01's.** 42 of its 45 modules are byte for byte the older
  product's. Three sources match only with that version's compiler: it stores the two halves
  of a far pointer in the other order.
- About a third of the other C library modules are also unchanged from Turbo C++ 1.01.
- The far string functions (`_fstrcpy` and so on) are the ordinary ones compiled once in the
  large model; the same object is in all five libraries.
- The overlay modules' comment records keep their original names: `YALTA.ASM` is the overlay
  manager, `YALTAMEM.ASM` its swapping to expanded and extended memory, `YOMDETEC.ASM` the
  hardware detection.
- They also say that Borland assembled them with Turbo Assembler 1.01. With that version
  (`tools/overlay101.py`) all ten modules are the same as Borland's in every record but the module's
  name and the source files' names and dates. `tools/build.py` uses Borland C++ 2.0's TASM 2.51.
- **The libraries for Windows** have 42 modules with code of their own. A Windows program is linked
  with CWIN?.LIB before MATH?.LIB and C?.LIB, so these take the place of the modules there.
  - 20 come from a source that the libraries for DOS have too: the maths functions, `int86`,
    `intdos`, `intr`, `exit`. The maths functions call E87TRANS where the ones for DOS use the emulator's
    interrupt 3Eh, and E87TRANS is the emulator's own code for that interrupt
    ([_F87FUNC.INC](lib/include/_F87FUNC.INC) is in both). They were compiled with Borland C++ 2.0,
    not with Turbo C++ 1.01 as for DOS.
  - The other 184 modules, NOTIMPAA to NOTIMPHB, are functions that do not work under Windows. Each
    calls an undefined name, `printf_Not_Windows` for `printf`, so that the linker reports it.
    They come from a list, [NOTIMP.LST](lib/win/NOTIMP.LST).
  - Number to text has a new source, [UCVT.C](lib/win/UCVT.C), and it rounds wrongly: 1.86 with two
    digits gives 2.0 instead of 1.9. Run with Borland's own module.
  - In the compact and large models `ioctl` never reports an error. Run with Borland's own module.

Borland's mistakes are listed in [../FINDINGS.md](../FINDINGS.md).

## The libraries of Turbo C++ 1.01

`make tc101` builds them from the same sources, with `TC101` defined, and compares them with the older
product's files:

| Files | Modules in each | Status |
|---|---|---|
| `CS` to `CH.LIB` | 314 | byte-identical |
| `MATHS` to `MATHH.LIB` | 45 (huge: 44) | byte-identical |
| `OLDSTRMS` to `OLDSTRMH.LIB` | 8 | byte-identical |
| `EMU.LIB`, `FP87.LIB` | 6, 5 | byte-identical |
| `GRAPHICS.LIB` | 4 | links the same; three modules' object files are arranged differently |
| `OVERLAY.LIB` | 10 | links the same; six modules' object files are arranged differently |
| `C0T` to `C0H.OBJ` | | byte-identical, from the source Borland shipped |
| `WILDARGS.OBJ` | | byte-identical |

What is different is under `TC101` in the sources. The directories [lib/iostream/tc101](lib/iostream/tc101)
and [lib/emu/tc101](lib/emu/tc101) have the modules that were cut in another way: 1.01 has 17 stream
modules where 2.0 has 191, so most of these files are only lists of 2.0's.

How they were built:

- The C and C++ modules have Turbo C++ 1.01's own compiler, mostly with the switches of 2.0's.
- `GRAPHC`, the C part of `GRAPHICS.LIB`, is older: only Turbo C 2.01's compiler gives its code. The assembler
  modules of `GRAPHICS.LIB` and `OVERLAY.LIB` need Turbo Assembler 1.01.
- The other assembler modules match with Turbo Assembler 2.51. They do not use the macros of 2.0's
  `RULES.ASI`, and most have no `DGROUP`; [CODERULE.ASI](lib/include/CODERULE.ASI) has the difference.
- The start-up objects need `/M` and `/Q`, which the batch file on the disks does not have.
- One module of the large model, `VNEW`, has two bytes that its source gives in no other model. There is a
  line for it, marked `match:`; what Borland's source had there is not known.

What a program linked with the older library does otherwise. These were seen by running both versions:

- `istream::getline()` stores the delimiter in the text, too.
- `while (in >> n)` never ends if white space follows the last number.
- `ifstream(name, mode)` and `ofstream(name, mode)` take the mode as it is, without `ios::in` or `ios::out`.
- `>>` into a string leaves the text as it was if the stream was in a bad state already.
- A missing decimal number at the end of the input sets `badbit`, not `failbit`.
- `tellg()` in a text file does not count the CRs in the buffer: after the first word of a file of five short
  lines it gives 8, not 3. A `seekg()` relative to the present place goes wrong in the same way.
- `dosexterr()` stores the action and the locus one byte too far.
- `mktime()` carries months past December too late (40 December 1990 becomes 9 March 1991), and a February
  it reaches by carrying never has 29 days. It does not hang on 29 February, as 2.0's does.
- `strftime()`'s `%c` includes the line feed of `asctime()`.
- Deleting an array of objects destroys the first one first; 2.0 begins with the last.
- `printf()` with `%+.5d` and 42 gives +0042, one digit too few; 2.0 gives +00042. With `%+05d` 1.01 is right,
  and 2.0's result is one character too wide.

These were only read in the code:

- `fstat()` reads a far pointer where the small models have a near one. ES is set again, so it does no harm.
- When a text window scrolls by one line, the free row takes the colours that its first cell had. (2.0 does
  not write that row at all.)
- `87=N` in the environment keeps the start-up code away from the coprocessor's ports.
- The overlay manager opens the .EXE file without a share mode.

## The libraries of Borland C++ 3.0

`make bc30` builds them from the same sources, with `BC30` defined:

| Files | Modules in each | Status |
|---|---|---|
| `CS`, `CC`, `CM`, `CL`, `CH.LIB` | 588 | byte-identical |
| `MATHS` to `MATHH.LIB` | 76 | byte-identical |
| `CWS`, `CWC`, `CWM`, `CWL.LIB` (for Windows) | 622 | byte-identical |
| `MATHWS` to `MATHWL.LIB` (for Windows) | 76 | byte-identical |
| `CRTLDLL.LIB` (for programs that use the run-time library as a DLL) | 779 | byte-identical |
| `BC30RTL.DLL` (the run-time library as a DLL for Windows) | 398 | byte-identical, with its debugging information |
| `TCLASSS`, `TCLASDBS.LIB` (containers of objects) | 21 | byte-identical, from the source Borland shipped |
| `BIDSS`, `BIDSDBS.LIB` (containers made of templates) | 18 | byte-identical, from the source Borland shipped |
| `TCLASS.DLL`, `BIDS.DLL` (the same as DLLs) | 20, 17 | byte-identical, from the source Borland shipped |
| `TCLASDLL.LIB`, `BIDSDLL.LIB` (their import libraries) | 215, 254 | link the same; the index of the names is in another order |
| `EMU.LIB`, `FP87.LIB` | 6, 5 | byte-identical |
| `GRAPHICS.LIB` | 4 | links the same; two modules' object files are arranged differently |
| `OVERLAY.LIB` | 10 | links the same; the object files are arranged differently |
| `C0*.OBJ`, 20 start-up objects for DOS, Windows and DLLs | | byte-identical, from the source Borland shipped |
| `WILDARGS.OBJ` | | byte-identical |


A small change is under `BC30` in the shared source. A module that changed much, or is new, is in a directory
`bc30` beside the others, and takes the place of the file with the same name. How they were built:

- The C library has `-O1` where 2.0's has `-O -Z`. The maths library keeps `-O -Z`.
- The small library is compiled for the tiny model (`-mt`), so that it serves both.
- `GRAPHC`, the C part of `GRAPHICS.LIB`, still has Borland C++ 2.0's compiler.
- `DOSDFREE`, `SEARCHP` and `UTIME` are the last three modules of `C?.LIB`, and were put in with their comment
  records. The records of `DOSDFREE` and `UTIME` have the times of the sources, 6 and 7 November 1991. A
  `comments30:` line in the source gives them.

The libraries for Windows are complete ones, where 2.0 has a small library that goes before the one for DOS:

- C has the switches of the library for DOS and `-WE`, and most assembler modules are the very same. The small
  library is compiled for the small model.
- What is only for Windows is in [lib/win/bc30](lib/win/bc30): the heaps, which take global blocks from
  Windows and divide them, `WinMain()`, and EasyWin. 93 functions do not work under Windows
  ([NOTIMP.LST](lib/win/bc30/NOTIMP.LST)).
- [EASYWIN.CPP](lib/win/bc30/EASYWIN.CPP) is the window for programs written for DOS. It is the unit WinCrt of
  Turbo Pascal for Windows, written again in C++. Its comment records are in the library, and give 19 November 1991.
- The names of static functions and variables are in the object files of these libraries, so many of them are
  Borland's own.

`CRTLDLL.LIB` has 207 modules of the same sources, compiled for the large model with `_RTLDLL` and `_BUILDRTLDLL`
defined, the 93 that do not work under Windows, and 479 imports, which `IMPLIB` makes from `BC30RTL.DLL`. The
modules reach the DLL's data for the program through [_RTLDLL.H](lib/include/_RTLDLL.H). A module `WEP` was compiled and
then replaced by the DLL's, and what is left of it is still in Borland's file.

`BC30RTL.DLL` has the same sources once more ([tools/rtldll.py](tools/rtldll.py)). What only it has is in
[lib/dll](lib/dll): a table that gives each program that uses the DLL its own block of data
([INSTDATA.CPP](lib/dll/INSTDATA.CPP)), what is in the block ([RTLDATA.CPP](lib/dll/RTLDATA.CPP)), and the modules in
the order of the link ([MODULES.LST](lib/dll/MODULES.LST)). Borland left the debugging information in the file, 46,693 bytes
of it, and that tells much about the source:

- The names and types of the library's own data are in it, so `_RTLData` in [_RTLDLL.H](lib/include/_RTLDLL.H) is Borland's.
- It has the name and the time of each source ([SOURCES.LST](lib/dll/SOURCES.LST)), 21 August to 1 November 1991. Most C with
  inline assembler had the extension `.cas`.
- Eight files of C, such as `chmod.c`, `signal.c` and `rtlmain.c`, were compiled as C++.
- It has the line numbers of the three files in lib/dll and of `INSTDATA.H`. The statements stand on the same lines here.
- It lists the types in the order of the `#include` lines, and a flag says that the compiler left out a value that is never used.

The class libraries come from Borland's own source, which is on the disks with a makefile
([tools/classlib.py](tools/classlib.py)). The libraries beside it were made from a slightly older source: with
three short changes, which the tool has, they rebuild byte for byte. One of the three is a mistake that Borland put
right in the source and not in the library. `getLeft()` of an empty `Deque` ends the program with `TCLASSS.LIB` from
the disks, and gives `NOOBJECT` with one built from the source. This was seen by running both. The disks have these
libraries for the small model only; `tools/classlib.py --all-models` makes the others, too, and `--as-shipped` builds
from the source without the changes.
- `MATH?.LIB` has no extended dictionary.

## The library Borland linked its own utilities with

Borland's utilities of 1990-91 (TOUCH, TLIB and MAKE of Borland C++ 2.0, so far) were not linked
with a library that Borland released. Their startup code is Borland C++ 2.0's with Turbo
C++ 1.01's banner, and their library modules are a mix: most are identical to Borland C++
2.0's, some to Turbo C++ 1.01's, and a few to neither.

[../../scripts/interim_rtl.py](../../scripts/interim_rtl.py) puts that library back together from
the two products' own files, and this folder holds the modules neither product has, as C:

| Module | Functions | BCC switches | In |
|---|---|---|---|
| [src/FFLUSH.C](src/FFLUSH.C) | `fflush` | `-mc -O -Z` | TLIB |
| [src/FGETS.C](src/FGETS.C) | `fgets` | `-mc -O -Z` | TLIB |
| [src/FREAD.C](src/FREAD.C) | `fread` | `-mc -B -O -Z` | TLIB |
| [src/GETC.C](src/GETC.C) | `_fgetc`, `fgetc`, `fgetchar` | `-mc -B -O -Z -k-` | TLIB |
| [src/FNSPLIT.C](src/FNSPLIT.C) | `fnsplit` | `-mc -O -Z -a` | MAKE |
| [src/SEARCHP.C](src/SEARCHP.C) | `searchpath`, `__searchpath` | `-mc -B -O -Z` | MAKE |

FFLUSH.C is in MAKE.EXE too. The library was not the same for every utility: MAKE.EXE has
Turbo C++ 1.01's VPRINTER and the FNSPLIT and SEARCHP above, where TLIB.EXE has Borland C++
2.0's VPRINTER and FNSPLIT. So TLIB's build takes the shared list in
[../../scripts/interim_rtl.py](../../scripts/interim_rtl.py), and MAKE's adds its own two
([../make/tools/build.py](../make/tools/build.py)).

MAKER.EXE of Borland C++ 3.0 ([../../bc30/make](../../bc30/make/)) was linked with this library, too, and with a `CTIME`
that neither product has. It is [lib/clib/CTIME.C](lib/clib/CTIME.C), compiled with `-DINTERIM`.

### What the code shows

- They are Turbo C++ 1.01's library source, changed a little, compiled with **Borland C++
  2.0's BCC**. Their code follows Turbo C++ 1.01's modules instruction for instruction
  except where a compiler decides (register choice, the order of a far pointer's two
  stores). FFLUSH.C with `fp->level -= count` compiles with Turbo C++ 1.01 to its library's
  FFLUSH exactly; as written here, with BCC, to TLIB.EXE's.
- The source differs from the released one in small ways: `level` is decremented as
  `level = level - 1` (in `getc()` too, so the headers of the time differed), and FREAD and
  GETC went through the assembler (`-B`), which gives sign-extended immediates.
- GETC.C has three statements kept only for their code, each marked `match:`. The compiler
  that built the original left two jumps that BCC optimises away, and one unreachable jump
  that BCC never writes; `(void)0` keeps the first two, and one line of inline assembler
  stands in for the third. The names of the static helpers (`_flushout`, `_ffill`,
  `__fread`) are guesses.
- FNSPLIT.C is an older `fnsplit()` than Borland C++ 2.0's: its helper takes the whole
  buffer size and clears the source itself, and a '.' always ends the extension. SEARCHP.C
  is Borland C++ 2.0's module but for the drive letter, which it stores with one conditional
  expression. Its one `match:` statement is an empty `asm` line: the original reloads a
  pointer at that point, as code after inline assembler does. Their `/* target: */` lines
  are MAKE's, so `bc20/make/tools/gate.sh` matches them against MAKE.EXE.
