# bc20/prjcfg: Borland C++ 2.0's PRJCFG.EXE, as source

PRJCFG 2.0 converts between the project files (`.PRJ`) of the Borland C++ 2.0 environment and the
configuration files (`.CFG`) of its command-line compiler. `PRJCFG X.PRJ` writes the project's
compiler options to `X.CFG`, and `PRJCFG X.CFG` puts the options of the configuration file into
`X.PRJ`, a new file or one that exists. It shipped as a 31,190-byte `.EXE` written in C. The files
in [src/](src/) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/PRJCFG.EXE` of Borland C++ 2.0, 31,190 bytes, SHA-256 `429bc1a26f670a5ba6fabe6e600d2cd10eb8aafb2bc455f177139323d246d2e4` |
| Source | twelve C files and two headers, below |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py --bc20`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`). The build uses [../trancopy/src/PUTC.C](../trancopy/src/PUTC.C).

## The sources

In the order of the link:

| File | What it has |
|---|---|
| [PRJCFG.C](src/PRJCFG.C) | `main`: the file names, which way to convert, opening the files, and the clean-up at exit |
| [PRJTOCFG.C](src/PRJTOCFG.C) | writes the configuration file from the project's sections |
| [CFGTOPRJ.C](src/CFGTOPRJ.C) | reads the configuration file into the settings |
| [PRJWRITE.C](src/PRJWRITE.C) | writes the settings to the project file |
| [MESSAGES.C](src/MESSAGES.C) | the messages |
| [LINKOPTS.C](src/LINKOPTS.C) | the linker's settings |
| [UTIL.C](src/UTIL.C) | errors, memory, file names, and options that are on or off |
| [CHKPRJ.C](src/CHKPRJ.C) | is it a project file? |
| [OPTVARS.C](src/OPTVARS.C) | the settings that are compiler options |
| [OPTIONS.C](src/OPTIONS.C) | a function for each option that is not just on or off |
| [OPTTABLE.C](src/OPTTABLE.C) | the table of the options |
| [PRJDATA.C](src/PRJDATA.C) | the signature, the table of the project file's sections, and the other settings |
| [PRJFILE.H](src/include/PRJFILE.H) | the file formats and the section ids |
| [PRJCFG.H](src/include/PRJCFG.H) | what the modules share |

## How Borland built it

- **Compiler: Borland C++ 2.0's BCC**, large model, without optimisation: `BCC -ml -d`. The
  functions still have the jumps to the next instruction that `-O` removes, and the short stack
  clean-up that `-G` replaces. `-d` (one copy of equal strings) shows in the data. `-y`, `-v` and `-Z`
  make no difference to the `.EXE`, so they cannot be ruled out; `-O`, `-G`, `-N` and `-a` can.
- **Library: Borland C++ 2.0's `CL.LIB`**, with the PUTC module of TRANCOPY.EXE
  ([../trancopy/](../trancopy/)) in place of the released one.
- **Linker: TLINK 4.0.**
- **The modules** that have code show in the code segments. Those that have only data are
  partly a guess. The order of the relocations shows that OPTVARS.C, and OPTTABLE.C and PRJDATA.C,
  were compiled apart from their neighbours. Whether MESSAGES.C and LINKOPTS.C were two files, or
  part of PRJWRITE.C or UTIL.C, does not show.
- **Names.** PRJCFG.EXE has no symbols, so all names are descriptive. The names of the
  uninitialised variables in PRJCFG.C and UTIL.C also give the original's order, as BCC places
  those by a hash of the name.

## What the code shows

- A project file is a header and then sections, each an id, a size and data (PRJFILE.H). The first
  section holds the settings as sections of their own. PRJCFG knows 151 of them, writes
  them all, and has options for 107.
- **Updating a project resets it.** The old settings in the project are not read. Every setting that
  the configuration file does not have goes back to its value for a new project, the environment's
  and the linker's too.
- The functions for the linker options `/v`, `/x`, `/o`, `/P` and `/A` are in OPTIONS.C, but nothing
  calls them. PRJ2MAK.EXE has the same table of options with these in it.
- Three other functions are never called: `letterValue`, `cvtBang` and `warning`.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running Borland's program in
DOS with small files; "read" means found in the code only.

| | Where | |
|---|---|---|
| **Updating a project cuts off the rest of it.** The end marker is written over the header of the section after the settings, so the files and transfer items that follow are lost to a reader. | `putTable` | run |
| **An error deletes the user's files.** `PRJCFG X.CFG` with no `X.CFG` deletes a good `X.PRJ`. | `cleanup` | run |
| `-a-`, `-N-`, `-K-` and the like turn an option on, not off: the setting gets the byte 39h, which is the low byte of the interrupt 0 vector, as a value is returned where a pointer was meant. | `flagArg` | run |
| `-j` clears the number of `-g`, and `-g` that of `-i`: an int is stored in one byte. | `setOption` | run |
| `-V`, `-Vs`, `-V0` and `-V1` have no effect: the table names the wrong setting, and the function looks at the wrong letter. | `options`, `cvtVTables` | run |
| `-W` is read as no option; `-W0` as `-W`. | `cvtOverlay` | run |
| `-2-` is read as `-2`. | `cvtCpu` | run |
| `-P.CXX` sets an empty extension (`-PCXX` is right). | `cvtCppExt` | run |
| `-P` alone takes its extension from whatever is in memory after it. | `readConfig` | run |
| The directory of the second file is ignored: `PRJCFG X.PRJ SUB\Y.CFG` writes `Y.CFG` in the current directory. | `main` | run |
| A project without a section 119h (`-Fs`) gives an empty configuration file. | `writeConfig` | run |
| Local virtual tables (`-Vs`) in a project give no option, though BCC's default is `-V`. | `cvtVTables` | run |
| `PRJCFG .\X.PRJ` with precompiled headers on writes `-H=.SYM`. | `cvtPrecomp` | run |
| Long options overrun their buffers. A project with a 120-character `-I`, and a configuration file with an unknown option of 50 letters, hang the program. A `-I` of 78 characters or more in a configuration file is stored wrong. | `writeConfig`, `findByName`, `nextOption`, `optionName` | run |
| A project's path that is too long for 16 bytes overruns the name for `-H=`. | `cvtPrecomp` | read |
| Four functions return their own local array. It works unless an interrupt overwrites its end first. | `optionText`, `nextOption`, `cvtPrecomp`, `cvtLinkAlign` | read |
| A mark that does not fit on the disk is not noticed (`!fwrite(...) == EOF`). | `putHeader` | read |
| `-Ff` is copied to an array of 3 bytes; the overrun does no harm. | `cvtThresh` | read |
