# Plan: TDINST.EXE and TFINST.EXE

**Done**: all packages are equal and both files are byte-identical. [README.md](README.md) has the result; this is the plan as it was made, with corrections.

| | TDINST.EXE | TFINST.EXE |
|---|---|---|
| File | 108,038 bytes | 105,822 bytes |
| Code segments | 41, 87,322 bytes | 41, 85,932 bytes |
| Library (`seg001`) | 12,615 bytes, 80 modules | 12,647 bytes, 81 modules |
| DGROUP in the file | 12,502 bytes | 11,678 bytes |

## What was found

- **Not overlaid**, no table of segments in the file, no debug information. `tools/plain.py` finds the segments from the
  relocations.
- **Compiler**: the changed Turbo C++ 1.00 of `../td`, medium model. `-y`, **without `-Y`**: the functions have no `inc bp`, and a frame
  only where they need one. `inportb` and `outportb` are calls, so `DOS.H` was the one of 1.00.
- **Library**: the older one of TDSTRIP, with TDCONVRT's `NEARHEAP`. The 862 bytes at 2742h (TDINST) are
  TD.EXE's `EXEC.ASM`, 847 bytes, and the alignment behind it; one gap of 4 bytes is alignment, the other the library's `REALCVT`.
- **Linker**: TLINK 3.0. The header has room for more relocations than there are (8,192 bytes), as the smaller programs have.
- The two programs have the same modules, in another order. Each module of one has its counterpart in the other.

## Packages

Segments are TDINST.EXE / TFINST.EXE; bytes are TDINST's. "like" is the similarity of the instructions with TD.EXE's segment.

| Package | Bytes | What |
|---|---|---|
| S1 | 11,747 | shared, small: RECTS, BEEP, ARRAY, PAIRS2, HINTLINE, BLIT, LIST, MOUSE, MINMAX, DRAG, CLOCK, ADAPTER, CURSOR, IDADAPT |
| S2 | 9,662 | shared, with a few differences: CONFFILE, CURSTATE, MEMORY, SCRNINIT, FARMEM, ASKTEXT, MESSAGE, QUESTION, STRINGS, COVERED, SCREENS, VIDEO |
| S3 | 8,114 | LISTPANE, FILENAME, KEYS (like 65), TOOLS (74), VECTORS (52) |
| S4 | 4,798 | MENUS |
| S5 | 13,262 | DIALOG |
| S6 | 12,309 | WINDOWS (84: 2,900 bytes more than TD.EXE's) |
| O1 | 6,665 | own: seg005 / seg005, the largest own module |
| O2 | 8,150 | own: seg006 / 004, seg007 / 007, seg008 / 006, seg018 / 011, seg020 / 021 |
| L | 12,615 | the library and the link |

`map/sources.tsv` has the segment of every source in both programs.
