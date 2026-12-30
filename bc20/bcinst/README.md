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
| Turbo C++ 1.01 | its `TCINST.EXE`, 106,432 bytes, from the same sources: **byte-identical**, SHA-256 `4d76b89aa6a09839c63c270bfe39a0c98d6bfd3ace04d555ed83326995481e42` |
| Turbo C++ 1.00 | its `TCINST.EXE`, 106,656 bytes, from the same sources: **byte-identical**, SHA-256 `c69afa3f1f364e96d1e516f36e1f5908ebfaba4a392180e6d1ab6574dbace609` |

## Building

Install Borland C++ 2.0 and Turbo Pascal 5.5 with `scripts/setup-toolchains.py` (`--bc20` and `--tp55`;
[../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or
`../../.venv/bin/python tools/build.py`).

`make tc101` and `make tc100` build the two `TCINST.EXE` files. They need `--tc101` and `--tc100` of the same
script, and Borland C++ 2.0 for its assembler.

`tools/check.py [tc101 | tc100] [UNIT ...]` compares single units without the main program. It shows the
instructions that differ, and the addresses that do not agree.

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
- **Odd shape.** A `match:` comment marks each statement that is there only to give the original's bytes.

## The version of Turbo C++ 1.01

In Turbo C++ 1.01 and 1.00 the program is called `TCINST.EXE`, and it changes `TC.EXE`. It is an earlier state of
the same sources. `{$IFDEF TC101}` marks what is different in both, and `{$IFDEF TC100}` what is different only in
1.00; the build for 1.00 defines both names. The compiler, its switches and the library are the same as for
BCINST. The units and their order are also the same. FASTWR, VIDEO, CONSOLE and INPUT needed no change at all.

What a user of 1.01 would notice, compared with BCINST:

- It has no options for Windows programs, precompiled headers, far data or the undo of the editor, and none for
  what the desktop file keeps. It has separate On/Off options for overlays, EMS memory and extended memory.
- There is no version for protected mode, so it only looks into `.EXE` files.
- The editor has the command Restore Line (Ctrl-Q L), and no Undo and Redo.
- It does not report a conflict between the first keys of one command and the second keys of another.
- A command's keys can be set to "Ignore case", but the IDE's table does not get this setting (read in the code
  only).
- The table of keys may have up to 10 parts, not 100.
- "Select" is misspelled as "Selecte" in the help line of the C++ options.

What is different in 1.00, compared with 1.01:

- "No stack warning" in the linker's menu changes the wrong option, the compiler's "Test stack overflow" (read in
  the code only).
- "Unsigned characters" and two of the three answers about snow on the screen have the opposite values. The list
  that TCINST reads from the IDE has the meaning of these values, and the IDE of 1.00 was not at hand, so it is not
  known which of the two versions was right.
- The default table of the editor's keys has another form for a new line and for the commands that switch a mode,
  such as Insert. The rest of the program does not know this form and gives up on the table, so "restore
  factory defaults" should leave the keys as they were (read in the code only).
- The default table is too long: its last 202 bytes are zeros and the start of a list that `TCC.EXE` of 1.00 also
  has. Nothing uses them.
- Two colors in the pictures of the color menus are different.

Two things are not certain. The build uses TASM 2.51 of Borland C++ 2.0, which is later than these programs; which
version Borland used does not show. And the names of what only 1.01 has are descriptive, like all others.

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
