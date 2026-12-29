# bc20/bcinst: Borland C++ 2.0's BCINST.EXE, as source

BCINST changes the settings of the IDE: the options of the compiler, the linker and the editor, the editor's
keys, the video mode and the colors. It writes them into the IDE itself (`BC.EXE`, or `BCX.OVY` for protected
mode) or into a configuration or project file. It shipped with Borland C++ 2.0 as a 110,608-byte `.EXE`, written
in Turbo Pascal with a little assembler. The files in [src/](src/) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/BCINST.EXE` of Borland C++ 2.0, 110,608 bytes, SHA-256 `6a43bdc8483956c282545699a9a1064adef1466d139248b03702d9b65fd2ce03` |
| Source | 14 Pascal files and two assembler files |
| Build | **byte-identical** to the original, with released tools |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)), and put `TPC.EXE` and
`TURBO.TPL` of Turbo Pascal 5.5 in `toolchains/TP55/`. Then run `make check` (or
`../../.venv/bin/python tools/build.py`).

`tools/check.py [UNIT ...]` compares single units without the main program. It shows the instructions that
differ, and the addresses that do not agree.

## The sources

| File | What it has |
|---|---|
| [BCINST.PAS](src/BCINST.PAS) | the program: the start, saving, and the tree of all menus |
| [SCREENS.PAS](src/SCREENS.PAS) | pictures of the IDE for the color menus, in the PC's character set (code page 437, not UTF-8) |
| [COLORMNU.PAS](src/COLORMNU.PAS), [MODEMENU.PAS](src/MODEMENU.PAS) | the menus of the colors and of the video mode |
| [EDITCMDS.PAS](src/EDITCMDS.PAS), [DEFTABLE.ASM](src/DEFTABLE.ASM) | the editor's keys: changing them, and the default ones |
| [KEYTABLE.PAS](src/KEYTABLE.PAS) | taking the IDE's table of keys apart, and making a new one |
| [CONFIG.PAS](src/CONFIG.PAS) | finding, reading and writing the options |
| [MENUS.PAS](src/MENUS.PAS), [MENUWIN.PAS](src/MENUWIN.PAS) | the menus as objects, and their windows |
| [INPUT.PAS](src/INPUT.PAS), [CONSOLE.PAS](src/CONSOLE.PAS), [VIDEO.PAS](src/VIDEO.PAS) | input, keyboard and screen |
| [FASTWR.PAS](src/FASTWR.PAS), [FASTWR.ASM](src/FASTWR.ASM) | fast writing to the screen |
| [GLOBALS.PAS](src/GLOBALS.PAS) | the texts of the menus, the program's colors, and shared variables |
| [../tdmem/tools/tpbuild.py](../tdmem/tools/tpbuild.py) | the build |

## How Borland built it

- **Compiler: Turbo Pascal 5.5**, for its objects and its run-time library. The menus are objects.
- **Assembler.** The build uses Borland C++ 2.0's TASM 2.51. Which version Borland used does not show.
- **Units.** The division into units shows in the segments. GLOBALS and SCREENS have no code of their own, so
  that they are units, and which constants belong to them, is a conclusion.
- **Names.** The program has no symbols, so the names are descriptive. Those of FASTWR are like the ones in the
  public FASTWRIT routines, from memory and not compared. The editor's commands have the names of
  [TEMC](../temc/).
- **An older program.** TCINST.EXE of Turbo C++ 1.00 and 1.01 seems to be the same program: many of its units
  have the same bytes. These sources were not tried on it.
- **Odd shape.** A `match:` comment marks each statement that is there only to give the original's bytes.

## Facts about the IDE's options

- The IDE has a list of its options after the text `Turbo C Configuration File`. For each one it holds a
  number, a size and an address. BCINST accepts the list if the high byte of its version is 9.
- In `BCX.OVY` it finds the segments through the descriptor table of the `YO` header
  ([../xloader/](../xloader/)).
- The options 8 and 50 are lists of their own. What is in them is not known; BCINST only copies them.

## Bugs

Each has a comment at its place in the source. All were found by reading the code; none was seen by running
the original.

| | Where |
|---|---|
| After No to "Save changes to ...?" the message about `.TC` and `.PRJ` files comes all the same. | BCINST, `SaveInProgram` |
| Black and White and LCD or Composite store the same value, so after LCD the menu opens with the bar on Black and White. | BCINST, `VideoModes` |
| For an editor command of three keys, the third key's modifier is a variable that was never set. | KEYTABLE, `ReadKeys` |
| Only the first conflict between two editor commands is found at a time. | EDITCMDS |
| The new length of a text is written into the byte before the option. | MENUS, `TextItem.Init` |
| `Item.Done` calls the next item without a test for the last one. Nothing in the program calls it. | MENUS |
| The message about a seek error always has the number 0. | CONFIG, `SeekTo` |
