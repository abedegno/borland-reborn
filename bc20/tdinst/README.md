# bc20/tdinst: Borland C++ 2.0's TDINST.EXE and TFINST.EXE, and 3.0's with TDWINST.EXE, as source

TDINST changes the settings of Turbo Debugger: colours, screen, directories, input and options. It writes them into
`TD.EXE` itself (with `-w` into `TDW.EXE`) or into a configuration file. TFINST does the same for Turbo Profiler. Both are built from one
source, TFINST with `PROFILER` defined. Its tables are in [../tfinst](../tfinst/).

## Status

| | TDINST.EXE | TFINST.EXE |
|---|---|---|
| Size | 108,038 bytes | 105,822 bytes |
| SHA-256 | `2efa19d3986d66db0e8fbca83f8b9cd342bfdb1eed3b1565101bfbc23d32bebf` | `c239276a943620716dbf8d06f6eafcf2d587caa50c81f7a48c85a1a4be062b42` |
| Build | **byte-identical** | **byte-identical** |
| Shared sources | 36 files of [../td/src](../td/src/) | the same |
| Own sources | 7 files in [src/](src/) | the same |

## Building

Install the toolchains as [../../docs/SETUP.md](../../docs/SETUP.md) says, then run `make check`. It compares each source with its segment
(`tools/checkinst.py`), and links both programs and compares the whole files (`tools/linkinst.py`). `make control` shows that both tools
find a wrong byte. A changed name in `../td/src` can move variables here as well, so run `make check` after such a change, too.

`make bc30` builds the three installers of [Borland C++ 3.0](../../bc30/) from the same sources (`tools/build30.py`).

## The sources

| File | What it has |
|---|---|
| [INSTMAIN.C](src/INSTMAIN.C) | the start, the options, the handler of the keyboard for "Set Key", and empty functions in place of those of the debugger |
| [INSTMENU.C](src/INSTMENU.C) | the menus and dialogs, and what they do; writes the configuration file |
| [COLOURS.C](src/COLOURS.C) | "Customize" of the colours |
| [INSTEXE.C](src/INSTEXE.C) | finds, reads and writes the settings in the `.EXE` |
| [INSTCONF.C](src/INSTCONF.C) | reads the configuration file |
| [INSTTEXT.C](src/INSTTEXT.C), [INSTMSG.C](src/INSTMSG.C) | texts, hints and messages |

The windows, dialogs, menus, keys and screen are the debugger's own files, compiled with `INSTALLER` defined. [map/sources.tsv](map/sources.tsv)
lists them all with their places.

## How Borland built it

- **Compiler**: the unreleased Turbo C++ of Turbo Debugger ([../td](../td/)), medium model, `-O -d -y`, most files with `-Z`. There are no overlays,
  and no `-Y`. That it was `-y`, line numbers, is inferred: without it equal statements of two branches are joined.
- **Inline assembler**: VIDEO.C has none here, but the order of its relocations is the one that TASM makes, so it is compiled with `-B`.
- **Library**: that of TDSTRIP and TDREMOTE, with FBRK, FNSPLIT, CREAT and SEARCHP of Turbo C++ 1.00, TDCONVRT's NEARHEAP and Turbo Debugger's EXEC.
- **Linker**: TLINK 3.0. The two programs have their files in a different order.
- **Names**: the programs have none, so all are ours. The compiler orders uninitialised variables by a sum over the name; that is why some
  names, `alsoUnused` for one, are not the first that come to mind.

## What the code shows

- The settings are found in the `.EXE` by a mark of ten bytes. Both installers have the mark of `TDW.EXE` too, but only TDINST uses it.
- Nine messages (5 and 7 to 14) have no use in the installers' own files: they ask for values that the dialogs ask for now. That an older installer asked so is inferred.
- TFINST has those messages too, though Turbo Profiler has no log list and no watch window.

## Borland C++ 3.0's versions

| | TDINST.EXE 3.00 | TFINST.EXE 2.0 | TDWINST.EXE |
|---|---|---|---|
| For | Turbo Debugger 3.0, `-w`: for Windows | Turbo Profiler 2.0, `-w`: for Windows | Turbo Debugger for Windows |
| Size | 112,904 bytes | 110,316 bytes | 109,768 bytes |
| Build | **byte-identical** | **byte-identical** | **byte-identical** |

`BC30` is defined for all three, and `TDWINST` for the last. They were made like 3.0's [TDSTRIP](../tdstrip/): with 3.0's BCC and TLINK 5.0, 2.0's `CM.LIB`
as released and the older start-up module. As for [TFREMOTE](../tfremote/), BCC was a version that was not sold; the order of the relocations
shows it. `ASKTEXT.C` was compiled without `-Z` for TFINST only.

3.0's BCC gives uninitialised variables their addresses in the reverse of the order in which a file first declares them, the headers' `extern`
lines included. So the order of those lines matters here. 2.0's sorts by name, and does not mind.

What is new, as read in the code:

- **Options**: "International support" writes dates and times as DOS's country says. The link to the other computer is None, Serial or Network, with a
  name for each end of the network. TDINST has "OWL window messages".
- **TFINST** knows `-w`, which changes `tprofw.exe` and `tfconfig.tfw`.
- **TDWINST** does what `TDINST -w` does. Its dialogs leave out what the debugger for Windows does not have, where TDINST only switches it off. "Miscellaneous"
  is gone: "Full trace history" moved to the input dialog, and international support to the display dialog, as "International sort".
- **Hot keys** come from one table. The menus show their names, made from the key.
- **Lists**: dragging the mouse selects several lines, and the list scrolls when the pointer leaves it. In TDINST's lists that are not in a dialog, Ins does it with the keys.
- **Dialogs**: the letter of an item in a menu works as a capital and as a small one. "Permit 43/50 lines" switches the 43/50 button.

Four mistakes of 2.0 are gone: "Full history" is kept, 256 is a length, a file that cannot be made gives a message in TDINST, and "Active item background" of TFINST has a
letter that is in the text. Three are new: the two texts of the network names are never freed, the menu divides by 0 when not even one item fits
into the width, and with `TFINST -w` no button of "Display swapping" is on, so that "Ok" stores a number from another group.

## Bugs

Each has a `bug:` comment at its place. All were only read in the code, not run.

| | Where |
|---|---|
| "Full history" is lost when the configuration file is written after it was read: the history is not among the records that are read. | `readConfiguration` in INSTCONF.C |
| Only half of the table of the keyboard macros is read from the `.EXE`, and it is not written back. | INSTEXE.C |
| "Set Key" is not enabled at the start when "Other" is chosen: the test is for the wrong button. | INSTMENU.C |
| `usualLength` accepts numbers to 4096 but is a byte: 256 becomes 0. | INSTMENU.C |
| An empty line for the source directories passes a null pointer on. | INSTMENU.C |
| With the display mode "LCD" the palette is read behind the end of the table; it gets the black and white one by chance. | `paletteOfMode` in INSTMAIN.C |
| The letter for "Active item background" in TFINST is S, which is not in the text. | COLOURS.C |
| Two blocks for the lines of the colour box are a byte too small. | COLOURS.C |
