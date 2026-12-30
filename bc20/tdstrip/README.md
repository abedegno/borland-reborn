# bc20/tdstrip: Turbo Debugger 2.51's TDSTRIP.EXE, as source

TDSTRIP takes Turbo Debugger's symbols out of an `.EXE` or `.OBJ` file. With `-s` it puts those of an
`.EXE` in a `.TDS` file of their own, and with `-c` it makes a `.COM` file. It shipped with Borland C++ 2.0
as a 13,788-byte `.EXE`, written in C with one assembler module. The files in [src/](src/) rebuild it
byte for byte, with a Turbo C++ 1.00 compiler in which six bytes are changed (below). The build changes a second rule too,
which only Turbo Debugger itself shows; this program is the same with it and without it. A third one, which makes most `register`
keywords unnecessary, is explained in `library.py`.

## Status

| | |
|---|---|
| The original | `IDE/TDSTRIP.EXE` of Borland C++ 2.0, 13,788 bytes, SHA-256 `9708a2c4b1757c9c147dd324e35c6472df9f3aaea9a3472aba06eb907d0f45a0` |
| Source | one C file, one assembler file and a header, and the library modules in [rtl/](rtl/) |
| Build | **byte-identical** to the original, with a changed compiler |

## Building

Install Turbo C++ 1.00, Turbo C++ 1.01 and Borland C++ 2.0 in `toolchains/`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`). The build makes the changed compiler itself, in `build/`. It uses
[../rtl/lib/](../rtl/lib/) for three library modules and the library's headers.
[../tdrf/](../tdrf/) is built with the same tools.

## The sources

| File | What it has |
|---|---|
| [TDSTRIP.C](src/TDSTRIP.C) | the program |
| [FULLPATH.ASM](src/FULLPATH.ASM) | `fullPath`: a file name with its drive and directories |
| [DEBUGEXE.H](src/include/DEBUGEXE.H) | the parts of an `.EXE` file with symbols |
| [rtl/](rtl/) | ten library modules that differ from every released library's |
| [startup.py](tools/startup.py) | the start-up module, as changes to Turbo C++ 1.01's `C0.ASM` |
| [library.py](tools/library.py) | the change to the compiler, and how the library is put together |

## How Borland built it

- **Compiler: a build of Turbo C++ 1.0 that was not sold**, medium model: `TCC -mm -O -d`. Turbo C++
  1.00's compiler makes the same instructions but for one thing. The original stores the high word of
  every `long` and far pointer first, and Turbo C++ 1.00 and 1.01 store the low word first. None of the
  31 switches or 17 ways to write the C that were tried changes that. That the compiler was a
  pre-release build is a conclusion from this, not something the files say. Turbo C 2.01 and Borland C++ 2.0
  do store the high word first, but differ in other ways. So the build swaps the operands of the two
  `MOV`s in the compiler's rule for this store: six bytes, in `library.py`. No released compiler rebuilds
  the program as it stands.
- **Switches.** `-O` shows in the code and `-d` in the data. `-N` and `-a` can be ruled out. `-Z`, `-y`
  and `-k-` make no difference.
- **Library: older than Turbo C++ 1.0's.** The start-up module's banner is "Turbo C - Copyright 1989
  Borland Intl.". The modules that were linked are Turbo C++ 1.01's, except thirteen that are compiled
  from source here (eleven are in this program, and two only in TDRF). Ten have older source than any
  released library. Three have the source of Borland C++ 2.0's, and only the compiler shows. All are
  compiled with Turbo C++ 1.00 unchanged.
  With Turbo C++ 1.00's own library and start-up module neither program comes out the same.
- **Linker: TLINK 3.0**, from Turbo C++ 1.00.
- **Names.** The program has no symbols, so all names are descriptive. The names of the uninitialised
  variables also give the original's order, as the compiler places those by a sum over the name.
- **Odd shapes** have a `match:` comment: a statement `(void)0;` in two places of TDSTRIP.C, an unused
  value in FSEEK.C, and three places in PUTC.C.

## The version of Borland C++ 3.0

`make bc30` builds `TDSTRIP.EXE` 3.00 (13,836 bytes), **byte-identical**, from the same source with `BC30` defined. Nothing changed in
the program but the version number. How it was built changed almost completely:

- **Compiler:** Borland C++ 3.0's own BCC as released, `-mm -O -Z -d`.
- **Library:** Borland C++ 2.0's `CM.LIB` as released. None of the thirteen older modules is in it.
- **Start-up module:** still the old one of 1989, and FULLPATH.ASM is unchanged.
- **Linker:** Borland C++ 3.0's TLINK 5.0, which turns a far call inside a segment into `NOP`, `PUSH CS` and a near call.

The compiler of 3.0 places uninitialised variables in the reverse order of their declaration, so the order of the four in
TDSTRIP.C is the original one.

## What the code shows

- TLINK `/v` writes the uninitialised data into the `.EXE` as zeros and asks for no memory after the
  image. TDSTRIP cuts the zeros off and puts their size in the header instead.
- A program with overlays keeps its zeros, and one for Windows keeps the 16 bytes before the symbols.
- The start-up module has parts that no released one has: a `-mN` switch for the size of the near heap, a
  call of interrupt 0FFh at the end, and a handler for an interrupt with a function number behind it,
  with an empty table. TDRF.EXE and TDCONVRT.EXE have the same module.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running the program in DOS with
small files; "read" means found in the code only.

| | Where | |
|---|---|---|
| **`TDSTRIP -s X.EXE X.EXE` writes the symbols to a file named `.TDS`.** Equal names make the second one NULL, which is used as a name all the same. | `main`, `saveTable` | run |
| `-c` accepts a program that starts at 0 and not at 100h, and makes a `.COM` file that does not work. | `comSize` | run |
| `-c` takes the header for 512 bytes long. A small program with a 32-byte header "can't be converted"; a larger one would lose its first 480 bytes. | `comSize`, `stripExe` | run; the larger one read |
| Only a file that is written over itself keeps its date. | `stripExe` | read |
| When an object file is stripped, a failed `malloc` or a record that is cut short is not noticed. | `copyObj` | read |
| The symbols of a Windows program are looked for 16 bytes too late when there is no block `NB` before them. | `findTable` | read |
| `fullPath` takes 4 of its 8 bytes of arguments off the stack. It does no harm. | `FULLPATH` | read |

In the library:

| | Where | |
|---|---|---|
| `printf` writes its buffer after every character of a number or of padding. When 79 characters are waiting it does not, and padding runs past the end of the buffer. | `__vprinter` | read |
| `%.f` and the like use the default precision, not 0. | `__vprinter` | read |
| `realloc` gives a wrong address, not NULL, when there is no room. | `moveBlock` | read |
| `ftell` and `fseek` count the line feeds before the pointer, also in a stream that is being read. | `waiting` | read |
| `read` goes back to a Ctrl-Z from the end of the file, which is right only in the last part of it. | `read` | read |
| `mktemp` takes the name of a read-only file as free. | `mktemp` | read |
| After any error of `findfirst` and `findnext`, `errno` is EINVAL. | `findfirst` | read |
| After an `exit()` inside `main()` the exit routines run in the wrong order. | `startup.py` | read |
