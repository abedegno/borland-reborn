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
| `EGAVGA.BGI` | 5,554 | `7ae39c91fc70ca387209ee3c7b407df4d0a8354ab3e6cbf2db1af0c7fc463c97` | **byte-identical** |
| `IBM8514.BGI` | 6,665 | `f724107746702f6c51f676d1ee242a050bc2edc58f9f5f05afd0000328517f04` | **byte-identical** |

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
| `EGADEV.ASM`, `EGALINE.ASM`, `EGATEXT.ASM`, `EGAFILL.ASM`, `EGA.INC` | the EGAVGA driver |
| `IBM8514.ASM`, `IBMARC.ASM`, `IBMTEXT.ASM`, `SINE.ASM`, `IBM8514.INC` | the IBM8514 driver |
| `STYLES.INC` | writing text, text and line styles, in all drivers but IBM8514 |
| `PATTERNS.ASM`, `FONT.INC`, `FINDCHAR.INC` | the fill patterns, the letters and finding a character, in all six drivers |

CGA, ATT, HERC and PC3270 are one program. Each of them even has the screen modes of the other three. `DRIVER`
chooses the status tables, the way INSTALL and INIT take the mode's number, and these differences:

- ATT looks for `T31` in the ROM and then sets mode 74h in place of 40h.
- HERC has two pages to choose from, and makes characters of 16 pixels and wider 8 pixels higher.
- PC3270 clips characters only at the right and at the bottom, and has no characters from 80h on.

EGAVGA has the same frame, but draws in four planes. For most of it the card does the work: a bit mask chooses the
pixels of a byte, a colour number is written into them, and the flood fill lets the card compare eight pixels at a
time with the border. In monochrome, and at 640 x 350 on an EGA with 64K, there are only four colours: each of them
has two planes, one for the even addresses and one for the odd ones.

IBM8514 does not touch the adapter. It gives lines, rectangles, areas and blocks of pixels to IBM's adapter
interface, a resident program, through interrupt 7Fh. It has no flood fill. It draws pie slices itself, as polygons.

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

## The padded builds

`make padtest` (a bit more than a minute; needs DOSBox-X) builds the drivers with 3, 16 and 21 bytes put in at the start of
each module, and with a byte behind every procedure. [tests/PICTURES.C](tests/PICTURES.C), compiled with Borland C++ 2.0, draws
about 20 pictures with each and with Borland's drivers: lines, bars, fills, arcs, characters, images, palettes, pages. The
screen's memory after each picture, the calls of the video BIOS and what the functions return are the same in all 19 runs.
So no address in the sources is written as a number, as far as the pictures reach the code. With one wrong byte in a fill
pattern, the pictures with that pattern differ, and only those.

| Driver | Modes | |
|---|---|---|
| CGA | all six, with the MCGA's 640 x 480 | on an emulated VGA |
| HERC | its one | on an emulated Hercules card |
| EGAVGA | EGA 0 and 1, EGA64 1, VGA 0 to 2 | on an emulated VGA, all four planes. Not EGAMONO |
| ATT | 0, and 5 (640 x 400) | 5 only as bytes in memory: the emulator has no such card |
| PC3270 | its one | only as bytes in memory, for the same reason |
| IBM8514 | both | the test program plays IBM's adapter interface and writes down its calls. No adapter draws them |

## What the code shows

Seen in the runs of `make padtest`, which prints most of it:

- A user's font for the characters 80h to FFh (interrupt 1Fh) is not found if it lies at offset 0 of its segment. The characters
  stay blank.
- The digit 0 is drawn as the letter O.
- In PC3270, characters are not clipped at the left and upper side of the viewport.
- EGAVGA: the driver has a call that prepares the card for many pixels. After it, one getPixel sets the card back, and the
  next putPixel does not prepare it again: it writes a black pixel. The library in this repository never uses that call.
- IBM8514 asks for 40 x 30 pixels to save an image of 41 x 31. If the adapter interface takes these numbers as counts, the last
  column and row are missing. The other drivers use the same numbers as distances to the last ones.
- IBM8514 draws characters larger than 8 pixels over the right and lower edge.
- INSTALL in IBM8514 does not report that the adapter interface is missing: `graphresult` gives 0. Lines and bars then do nothing,
  but `fillpoly` makes a far call to the address in interrupt 0's vector.

Read in the code, not run:

- CGA, ATT, HERC and EGAVGA have a procedure for whole characters that nothing calls (`drawPacked`).
- EGAVGA can start a mode of 320 x 200 and has pixel procedures for it, but offers no such mode.
- IBM8514 has unused tables for memory of 1 and 2 bits to a pixel, from the CGA family.
- The flood fill of the CGA family takes the whole stack segment below its stack pointer as its list of
  places to look at. The library gives it the graphics buffer for a stack.

## The version of Borland C++ 3.0

`make bc30` builds the six drivers of 3.0, all **byte-identical**. `PC3270.BGI` and `IBM8514.BGI` are the same files as in 2.0. Two things
changed in the source, under `BC30`:

- `CGA`, `ATT`, `HERC` and `EGAVGA` look at the whole address of the user's font at interrupt 1Fh. So a font at offset 0 of its segment is
  found, which is the bug in `FINDCHAR.INC` that 2.0 had.
- `ATT` no longer looks for the text `T31` in the ROM, and so never uses mode 74h.

## Uncertain

The files have no symbols, and the source of Borland's driver toolkit was not at hand. The functions' numbers and
their names come from the graphics library's source in this repository; all other names, the split into files and
the use of `DRIVER` are descriptive or inferred. The names of the adapter interface's functions are from general
knowledge: IBM's definition was not at hand, and the meaning of their arguments is inferred from the driver.
