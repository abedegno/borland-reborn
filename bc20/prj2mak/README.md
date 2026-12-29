# bc20/prj2mak: Borland C++ 2.0's PRJ2MAK.EXE, as source

PRJ2MAK 2.0 makes a makefile from a project file (`.PRJ`) of the Borland C++ 2.0 IDE. The
makefile also has a rule that writes the compiler's configuration file (`.CFG`) with the
project's options. It shipped as a 33,076-byte `.EXE` written in C. The files in
[src/](src/) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/PRJ2MAK.EXE` of Borland C++ 2.0, 33,076 bytes, SHA-256 `3bb9c85337a1b1fe848326738547d998920f2fbbca61098e02468774b8f400f6` |
| Source | nine C files and three headers in [src/](src/), below |
| Build | **byte-identical** to the original |

| File | |
|---|---|
| [PRJ2MAK.C](src/PRJ2MAK.C) | the command line and the order of the work |
| [CONFIG.C](src/CONFIG.C) | reads the options and writes the configuration file's rule |
| [PROJECT.C](src/PROJECT.C) | reads the files and the Transfer menu, replaces the Transfer macros, builds the targets |
| [MAKEFILE.C](src/MAKEFILE.C) | writes the rest of the makefile |
| [UTIL.C](src/UTIL.C) | messages, memory and file names |
| [OPTTABLE.C](src/OPTTABLE.C), [SETTINGS.C](src/SETTINGS.C) | the table of options, and their default values |
| [SWITCHES.C](src/SWITCHES.C), [SWTABLE.C](src/SWTABLE.C) | the functions and the table that turn options into switches |
| [PRJFILE.H](src/include/PRJFILE.H) | the project file's format |
| [PRJ2MAK.H](src/include/PRJ2MAK.H), [OPTIONS.H](src/include/OPTIONS.H) | shared declarations |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py --bc20`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`).

## How Borland built it

- **Compiler: Borland C++ 2.0's BCC, as C**, small model (`-ms`), without `-O` and with
  `-d`, which merges equal strings.
- **The library: Borland C++ 2.0's own** (`C0S.OBJ` and `CS.LIB`) but for the module PUTC,
  which differs in one instruction. It is the one TRANCOPY.EXE has too, and is compiled from
  [../trancopy/src/PUTC.C](../trancopy/src/PUTC.C).
- **Linker: TLINK 4.0.**

## What the code shows

The functions of SWITCHES.C work both ways, from an option to its switch and back. PRJ2MAK
only does the first.

Bugs. These were seen by running the program in DOSBox-X on small project files made for the
purpose:

- After an error it deletes the `.CFG` file that has the project's name, though it did not
  make it.
- With a makefile name but no configuration name, the `.CFG` file gets the project's name. The
  usage text says the makefile's.
- A C file with command line options of its own gets a rule without `-c` and without the
  file's name: `$(CC) -DDEBUG`.
- With an output directory, a project library without a path is looked for in that directory:
  `out\my.lib`.
- Any project library whose name begins with `cs`, `cm`, `cc`, `cl` or `ch` is taken for the
  run-time library, and the makefile then links no other. `CLIB2.LIB` was enough.
- The name of the program is copied into 14 bytes with the output directory in front. With a
  long directory the makefile's target was cut to `c:\abcdefgh\ab`.
- With "assume SS equals DS: always", `-Fs` is not written and `C0F?.OBJ` is not linked. The
  code for both is there, but its results are thrown away or come too late.
- When a file has a translator and no Transfer menu was found, its command is the file's name
  alone.

These were only read:

- Six functions return the address of a local array. Each caller copies it at once.
- The text of `-Ff=n` is made in 3 bytes and runs on into the next two buffers. A run with
  12345 gave the right switch all the same.
- `build_targets()` looks for the title `~Import Library`. The IDE's is `~Import Librarian`.
- When a nested section 32h has no option that differs from its default, `read_options()`
  follows a null pointer, and later options can be lost.

## Uncertain

- PRJ2MAK.EXE keeps no symbols. All names are descriptive. BCC orders uninitialised variables
  by a key made from their names, so those names were also chosen to give the original order.
- The split into source files follows the word alignment of the data and is not proven. The data
  files in particular may have been one file or more.
- The names `opt` and `opt_text` with a number, and `unused...`, are of values whose meaning is not known:
  [BCINST](../bcinst/) does not have them in its menus either.
- The sizes of a few buffers (`outname`, `tasmname`, `unused_64`) are the distance to the next
  variable, and may be two variables.
