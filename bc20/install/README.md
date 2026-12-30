# bc20/install: Borland C++ 2.0's INSTALL.EXE, as source

INSTALL puts Borland C++ 2.0 on a hard disk. In its data it calls itself "INSTALL Interpreter", with the version
numbers 4, 1 and 1. The program knows nothing about the product, and does what a script says. The script is data that is linked in. It
has the texts, the menus, the settings, the disks and what to do with each file on them. The program shipped as a
64,332-byte `.EXE`, written in C and assembler. The files in [src/](src/) rebuild it byte for byte. They also rebuild
[the one of Turbo C++ 1.01](#the-version-of-turbo-c-101).

## Status

| | |
|---|---|
| The original | `IDE/INSTALL.EXE` of Borland C++ 2.0, 64,332 bytes, SHA-256 `10a339e8dae4d98c10f60a4a5197af2dbe97f61ca35d31dac5af91644612b378` |
| Source | fifteen C files and six assembler files, with their headers in [src/include/](src/include/) |
| Build | **byte-identical** to the original, with released tools |

## Building

Install Turbo C++ 1.01 and Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)). Then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## The sources

In the order in which they are linked:

| File | What it has |
|---|---|
| [SCRIPT.C](src/SCRIPT.C) | the script for Borland C++ 2.0. [INSTALL.H](src/include/INSTALL.H) describes its structures |
| [MESSAGES.C](src/MESSAGES.C) | the program's own texts |
| [PATCHCFG.C](src/PATCHCFG.C) | writes the directories into the configuration in `BC.EXE` and `BCX.OVY` |
| [BRAND.C](src/BRAND.C) | writes the user's name and serial number into a program. The script does not use it |
| [INTERP.C](src/INTERP.C) | `main`, the menus and the settings |
| [ASK.C](src/ASK.C) | questions, the keyboard, and the handler for disk errors |
| [EDIT.C](src/EDIT.C) | the field in which a text is edited |
| [RULES.C](src/RULES.C) | the installation: goes through the disks and carries out the script's commands |
| [DOSCALLS.ASM](src/DOSCALLS.ASM), [FILEIO.C](src/FILEIO.C) | DOS's functions for disks and files, and their errors |
| [MAKEPATH.C](src/MAKEPATH.C), [SEARCH.C](src/SEARCH.C), [COPY.C](src/COPY.C) | make a directory, find the source files, copy files through memory |
| [INT21.ASM](src/INT21.ASM) | calls DOS |
| [BREAK.C](src/BREAK.C), [GUARD.C](src/GUARD.C) | turn Ctrl-Break off; the places to go back to after an error |
| [TEXT.C](src/TEXT.C) | makes the script's texts from their parts |
| [CATCHOUT.ASM](src/CATCHOUT.ASM) | gets what another program writes to the screen. The script does not use it |
| [WINCALLS.ASM](src/WINCALLS.ASM), [VIDEO.ASM](src/VIDEO.ASM), [WINMAN.ASM](src/WINMAN.ASM) | windows on the text screen, and which display there is |

## How Borland built it

- **Compiler: Borland C++ 2.0's BCC**, small model. PATCHCFG and BRAND were compiled with `-O -Z -G`, the others with
  `-O -Z -k- -y -d`. The switches are in the `opts:` line of each file. Turbo C++ 1.00 and 1.01 give other code
  for the two modules that were tried, PATCHCFG and COPY.
- **Library: Borland C++ 2.0's `CS.LIB`, but `fflush` and `searchpath` from Turbo C++ 1.01's.** The start-up module is
  Borland C++ 2.0's with the banner "Turbo C++ - Copyright 1990 Borland Intl.". So the library was made between the two
  releases, as for [MAKE](../make/). Here all modules are in one of the two libraries as sold.
- **Assembler: TASM 2.51**, and **linker: TLINK 4.0**, both from Borland C++ 2.0. No other versions were tried.
- **Order of the modules.** The code gives the order of the modules. CATCHOUT has a code segment of its own at the end. The
  order of the relocation table shows that it was linked between BREAK and VIDEO; its place there is a guess.
  Turbo C++ 1.01's version shows that the segment need not start at a multiple of 16 (it starts at 9AC2h there).
  Word alignment is TASM's usual one; byte alignment would give the same files.
- **Names.** The program has no symbols, so all names are descriptive. The names of the uninitialised variables
  also give the original's order in memory, as the compiler places those by a sum over the name.
- **`setdta` and `execv`** are in the program, but nothing calls them. BCC leaves out a call that can never be
  reached, but the linker still gets the function. `main` has two such calls after its last `return`. That the
  original had calls like that is an inference, and their place is a guess.
- **Odd shapes** have a `match:` comment. One is a statement without effect, in EDIT.C. It makes the compiler see a
  text earlier.

## What the code shows

- The script can do more than Borland C++ 2.0 needs: disks that are known by their label, two passes, a program whose
  output goes to the window with the notes, and menus during the installation.
- The type of the source drive selects the table of disks, by the number of clusters. A hard disk counts as a set of
  seven 1.2 MB disks. Each disk is known by a file `DISKn.DSK`.
- A file that is spread over two or three disks (`.CA1`, `.CA2`, `.CA3`) is put together at its place. The first four bytes
  of each part are the number of the part and its position in the file.
- The program tests each directory by making a file `DUMMY.DMY` in it.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running the original program in DOS;
"read" means found in the code only.

| | Where | |
|---|---|---|
| The Left and Right keys are the wrong way round in the menus: Right goes up. Ctrl-S, Ctrl-D, 4 and 6 are the same. | `domenu` in INTERP.C | run, with Right; the others read |
| With ten subdirectories below the source directory, only the first file of the last one is found. The path of the next is made from the name of the first ("Could not read file FILELIST.DOCREADME"). With nine it works. | `finddirs` in SEARCH.C | run, with made files |
| A disk's label is not looked up: an instruction changes the number of the DOS function first. This script does not use labels. | `haslabel` in SEARCH.C | read |
| The search for the mark never ends when the program to be marked does not have it. Nothing calls this. | `findmark` in BRAND.C | read |
| Output by DOS's function 6 is taken for a text at DS:DX, but it is one character in DL. This script does not catch output. | CATCHOUT.ASM | read |

## The version of Turbo C++ 1.01

`make tc101` (or `../../.venv/bin/python tools/build.py tc101`) builds the INSTALL.EXE of Turbo C++ 1.01 (54,716 bytes,
SHA-256 `f6edfb4846409ebe55a248b96e88594af2b5a63940d1b27abd9b9352e53114f8`), **byte-identical**. It has the same
sources, with the differences under `TC101`, and a script of its own, [src/tc101/SCRIPT.C](src/tc101/SCRIPT.C).

It was built with the same tools as 2.0's: Borland C++ 2.0's BCC with the same switches, the same mixed library and
start-up module, TASM 2.51 and TLINK 4.0, and the files are in the same order. So the installer of Turbo C++ 1.01 was
not made with Turbo C++ 1.01, whose compiler gives other code for most of the functions.

What is different:

- The script installs Turbo C++ 1.01: one menu with the directories, and a second one with the memory models. It asks
  whether to install the Tour and whether to unpack the examples. It needs 7,500 KB instead of 15,000 KB. The disks are
  four of 720 KB, two of 1.44 MB, eight of 360 KB or three of 1.2 MB, and a hard disk counts as the last set.
- The directories are written into `TC.EXE`. The code for the overlay file `BCX.OVY` is not there yet.
- A message has the spelling mistake "Problem dectected in $", and the usage text has the year 1990.
- The script has two settings that no menu shows: one memory model to pick, and the floating point (emulation, 8087 or
  none). Nothing uses them.

The bugs in the table above are in code that both versions share. Only 2.0's program was run.

Turbo C++ 1.00's INSTALL.EXE (53,150 bytes) is not built here. It is an older state of the same program, made with
Turbo C 2.01's compiler, library and start-up module. The files are in the same order, the assembler files that were
compared (DOSCALLS and the window manager) are nearly the same, and so are about seventy of the C functions. About 25
differ, most of them only in their variables. Some do something else: 1.00 knows only two sets of disks, four of
720 KB and eight of 360 KB, the check of the settings before the installation works in another way, and the rules have
no command that changes a setting (`CMD_ASSIGN`). It needs a script of its own, too.
