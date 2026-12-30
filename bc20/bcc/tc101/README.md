# Turbo C++ 1.01: TCC.EXE

    python3 tools/tcc101.py        (in bc20/bcc; about 10 seconds)

builds `TCC.EXE` (465,680 bytes) from `../src` with `TC101` defined, and compares it with Borland's.
It is byte-identical. The source is the one of Borland C++ 2.0's `BCC.EXE`; an `#ifdef TC101` holds
what 1.01 has in another form. This folder has only what the link needs:

| File | What |
|---|---|
| `modules.tsv` | the objects in link order, with their source and segment |
| `data/` | the initialised and uninitialised data, the overlay manager's data, the overlays that hold no code |
| `names.tsv` | names that two modules spell differently |
| `entries.tsv` | the order of the entries of each overlay |
| `datarecords.tsv` | where Turbo C ended a record of data |
| `relocations.tsv` | the relocations whose order our objects do not give |

## In the source

- `/* opts101: ... */` gives a file's switches for 1.01. Without it they are those of `opts:` and `-a`.
- `/* compiler101: TC201 */`, or a `compiler:` line that names TC201: Turbo C 2.0 compiled the file for 1.01.
  Turbo C++ 1.01's own `TCC` compiled the others.
- `VERSION.H` has `STATIC_20` and `STATIC_101` (static in one version only), and `REGISTER_20` and
  `REGISTER_101` (a register variable in one version only).
- An `#include "OTHER.C"` under `TC101` joins files that were one file in 1.01. The link proves it: Turbo C
  writes a file's relocations from the last to the first, so a run that goes down through several functions is one file.

## Changing the source

`tools/tcc101.py` also links a changed source; the program is then `build/tc101/link/out/TCC.EXE`, and the tool says that
it differs. Code may grow anywhere. Tested with a function added in seven files (the heap, the driver, the options, the
preprocessor, the class parser, two of the code generator) and 40 bytes of data: the result compiled a C and a C++
program to the same objects, assembly and programs as Borland's, and gave the same errors for a wrong one.

- A new function that is not static gets the last entry of its overlay. No table needs a change.
- The tables of options, directives and pragmas in `data/DATA2.ASM` name their functions, which are static in the source.
  The tool finds their offsets by the line numbers in the objects.
- The data can grow anywhere as well: pointers to data are names. Tested with six blocks between the tables of `DATA1`, `DATA2`, `DATA3` and `BSS` (up to 52 bytes each): the same
  objects, assembly and messages as from Borland's program, apart from the available memory. Two places are still numbers in the source, the texts `friend` and `virtual` in
  `parser/EXTDECL.C` (`DS:06B0`), because a name gives other code there; so what stands before them in `DATA0.ASM` must keep its size.
- Some names share their text, as in Borland's program: `ret` is the end of `iret` (`ASM_NAME_IRET+1`).

## What 1.01 does not have

Precompiled headers, huge classes, dynamic dispatch tables (DDVT), the Windows options and `_export`, the DOS extender, comma
expressions as a file of their own, and the cache for class members. It has support for linking OS/2 programs and code for
register arguments, which 2.0 does not have.

## How it was linked

- One TLINK run with `/oFCODE`: only segments of class `FCODE` are overlaid. So one object can have resident
  code and an overlay.
- The table of messages is an overlay of class `@OVYDATA`, a name TLINK knows: a reference to it gets the segment, not an
  entry, and it goes before all other overlays in the file. It is in one object with `MSGGET`, which reads it.
- TLINK 3.01 numbers an overlay's entries from the module's last public to its first. The compiler writes the publics
  in the order of a hash of their names, so the order in `entries.tsv` depends on Borland's own names.

## What is not from the compiler or the linker

`tools/tcc101.py` writes these after the compile or the link. None of them changes an instruction.

1. **The far calls in the overlays.** Each has a segment number times 8; in Borland's file bit 2 is also set, in all
   7,273 of them. TLINK 3.01 has the flag for it and still tests it, but the two ways do the same. The released TLINK 3.00
   leaves the bit clear too. So Borland linked `TCC.EXE` with a TLINK that was not in either product. The overlay manager masks the low three bits and tests only bit 0.
2. **SS:SP in the header** is counted from DGROUP (09D9:9E70). TLINK writes the stack's own paragraph. `CPP.EXE` has the same.
3. **The order of 30 relocations** and of one overlay's fixups. The first are mostly in the heap, which Borland compiled as one file through
   TASM. The second is in `CGDRIVER`, where something unknown ended a record of code before the last function.
4. **The date of the link**, 18 September 1990.
