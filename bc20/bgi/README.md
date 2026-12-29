# bc20/bgi: Borland C++ 2.0's graphics drivers, as source

The six `.BGI` files are the device drivers of Borland's graphics library. `initgraph` loads one of them, and the
driver manager in `GRAPHICS.LIB` ([../rtl/lib/graphics](../rtl/lib/graphics)) calls it for every line, bar,
character and pixel. The assembler source in [src](src) rebuilds them byte for byte.

## Status

| Driver | Bytes | SHA-256 | Build |
|---|---|---|---|
| `CGA.BGI` | 6,332 | `39f62d350c5d08402f719716a39fc2b9a5b883d8f5b5d426583c3f4708d50d31` | **byte-identical** |
| `ATT.BGI` | 6,348 | `7c1cc00032c38406c0e5d116d8485d436b2e6ecba8147a7b88fc47941809b6cb` | **byte-identical** |
| `HERC.BGI` | 6,204 | `6c603cfd4a86906b478172232266a814b8bb363002fb12ef6f0445ba1469686e` | **byte-identical** |
| `PC3270.BGI` | 6,012 | `18138fd677dfbd57561abedbbabc2de5959b0958c2b6ea69f9ae01c8f25cd03c` | **byte-identical** |
| `EGAVGA.BGI` | 5,554 | `7ae39c91fc70ca387209ee3c7b407df4d0a8354ab3e6cbf2db1af0c7fc463c97` | not yet |
| `IBM8514.BGI` | 6,665 | `f724107746702f6c51f676d1ee242a050bc2edc58f9f5f05afd0000328517f04` | not yet |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py --bc20` ([../../docs/SETUP.md](../../docs/SETUP.md)),
then run `make check`. `tools/build.py CGA` builds one driver. The originals are looked for in
`toolchains/BC20/BGI/`, then in `build/orig/`.

## The source

| File | |
|---|---|
| `BGI.INC` | the drivers' numbers, the status table, the first bytes of every driver |
| `HEADER.ASM` | the 160 bytes of the file before the image |
| `BANK.INC`, `BANKDEV.ASM`, `BANKLINE.ASM`, `BANKTEXT.ASM`, `BANKFILL.ASM` | the CGA, ATT, HERC and PC3270 drivers |
| `STYLES.INC` | writing text, text and line styles, in all drivers but IBM8514 |
| `PATTERNS.ASM`, `FONT.INC`, `FINDCHAR.INC` | the fill patterns, the letters and finding a character, in all six drivers |

CGA, ATT, HERC and PC3270 are one program. Each of them even has the screen modes of the other three. `DRIVER`
chooses the status tables, the way INSTALL and INIT take the mode's number, and these differences:

- ATT looks for `T31` in the ROM and then sets mode 74h in place of 40h.
- HERC has two pages to choose from, and makes characters of 16 pixels and wider 8 pixels higher.
- PC3270 clips characters only at the right and at the bottom, and has no characters from 80h on.

## The fonts

The `.CHR` files beside the drivers (`GOTH`, `LITT`, `SANS`, `TRIP`) are data, not programs: a header, and for each
character a table of strokes. There is no source to recover for them.

## How Borland built it

- **Several modules.** `PATTERNS` and other pieces start on a paragraph in every driver, after zeros, which is
  what the linker leaves between modules with paragraph-aligned segments. The other module borders follow from
  the same rule. Measured in all six files.
- **The assembler is not known.** TASM 2.51 gives every byte of the drivers above. The text in the files has the
  date "Mar 21 1988", before the first Turbo Assembler.
- **That date is not the last change.** Turbo Pascal 5.0 and 5.5 have drivers with the same text and version
  2.00 that are 79 bytes shorter (EGAVGA: 191). Turbo C++ 1.00 and 1.01 and Turbo Pascal 6.0 have the same six
  files as Borland C++ 2.0. Turbo C 1.5 has version 1.00 of "31 September 1987".

## What the code shows

Read in the code, not run:

- A user's font for the characters 80h to FFh (interrupt 1Fh) is not found if it lies at offset 0 of its segment.
- In PC3270, characters are not clipped at the left and upper side of the viewport.
- The digit 0 is drawn as the letter O.
- CGA, ATT and HERC have a procedure for whole characters that nothing calls
  (`drawPacked`).
- The flood fill takes the whole stack segment below its stack pointer as its list of places to look at. The
  library gives it the graphics buffer for a stack.

## Uncertain

The files have no symbols, and the source of Borland's driver toolkit was not at hand. The functions' numbers and
their names come from the graphics library's source in this repository; all other names, the split into files and
the use of `DRIVER` are descriptive or inferred.
