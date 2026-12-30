# BCINST.EXE: plan

Done: all packages are equal, and `make check` builds a byte-identical BCINST.EXE. [README.md](README.md) has
the result.

BCINST.EXE (110,608 bytes) changes the settings inside BC.EXE, or in a configuration or project file.

## What it is

- Turbo Pascal 5.5 with `{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}`, `{$M 16384,...}`; FASTWR and EDITCMDS have a TASM module.
  Proved by the units that are equal (below). Not packed, no overlays, no debug information.
- No code is shared with BC.EXE, Turbo Debugger or TDINST, which are C. Shared are the format of the
  configuration file and the numbers and texts of the options.
- TCINST.EXE of Turbo C++ 1.01 and 1.00 is the same program, unit for unit. The same sources build both, with
  `TC101` (and `TC100`) defined.
- Turbo Pascal links only procedures that are used, and starts the units in the reverse order of their
  segments. That gives the order in which the units were loaded.

## Units

The names are ours. The file has 19,472 + 42,400 bytes of own code, 7,872 of Turbo Pascal's library, and
34,176 bytes of data.

| Package | Unit | Segment | Bytes |
|---|---|---|---|
| 1 | FASTWR (with FASTWR.ASM) | 0EFF | 448 |
| 1 | GLOBALS (data only) | | 8,800 data |
| 1 | VIDEO | 0ED0 | 752 |
| 1 | CONSOLE | 0DF5 | 3,504 |
| 1 | MENUWIN | 0D4C | 2,704 |
| 1 | INPUT | 0D02 | 1,184 |
| 2 | MENUS | 0B31 | 7,440 |
| 2 | COLORMNU | 04C1 | 2,080 |
| 2 | MODEMENU | 0543 | 1,184 |
| 3 | EDITCMDS | 058D | 9,872 (and 4,180 data) |
| 4 | KEYTABLE | 09BF | 5,920 |
| 5 | CONFIG | 07F6 | 7,312 |
| 6 | BCINST, the main program, and SCREENS (data only) | 0000 | 19,472 (and 20,500 data) |
| | Crt, Dos, System | 0F1B, 0F7D, 0F8F | 1,568, 288, 6,016 |

## Checks

`tools/check.py` compares each unit's code instruction by instruction, with the addresses it refers to.
`tools/build.py` compares the whole file.
