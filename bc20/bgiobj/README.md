# bc20/bgiobj: Borland C++ 2.0's BGIOBJ.EXE, as source

BGIOBJ 2.0 wraps a graphics driver (`.BGI`) or a stroked font (`.CHR`) in an object file, so that it can be linked into a
program. It shipped as an 11,400-byte `.EXE` in `BGI.ZIP`. [src/BGIOBJ.C](src/BGIOBJ.C) rebuilds it byte for byte.

## Status

| | |
|---|---|
| The original | `BGIOBJ.EXE` of Borland C++ 2.0, 11,400 bytes, SHA-256 `6dd2ca0cba512e9d22be1841db5a54d161a5839ef3e6808a8b6857e6e512ebd8` |
| Source | one C file: 1,674 bytes of code; the rest is the library |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 and Turbo C 2.01 with `scripts/setup-toolchains.py` (`--bc20` and `--tc201`;
[../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check`. The original is looked for in
`toolchains/BC20/IDE/`, then in `build/orig/`.

## How Borland built it

- **Compiler: Turbo C 2.01's TCC**, small model, `-O -Z`. The checksum loop is inline assembler, so TCC starts TASM.
- **Library and linker: Turbo C 2.01's own**, `C0S.OBJ`, `CS.LIB` and TLINK 2.0.
- The parameter `argv` is declared `register`. Without it the compiler gives SI and DI the other way round.

## What the code shows

Seen by running the original in emu2:

- A source with an extension is found only when the public name is given too. `BGIOBJ CGA.BGI` ends with "Unknown source
  filename 'CGA.BGI'": the extension is compared with the known file's name, not with its extension.
- The number of bytes is printed as a signed number: a file of 40,000 bytes is reported as -25536. The object file has
  all of them.
- `BGIOBJ /F` alone gives "Unknown source filename '(null)'".

Read in the code, not run:

- With `/F` and no destination, the "F" is added behind a string constant and overwrites the first byte of the next one. That
  one is not used again.
- The public name is copied into 50 bytes and the paths into 80 without a check.

## The version of Turbo C++ 1.01

`make tc101` builds the BGIOBJ.EXE of Turbo C++ 1.01 and 1.00 (one file, 11,400 bytes), **byte-identical**. Only its first line of
output is different: it calls itself version 3.0, of 1990. So the later product, Borland C++ 2.0, has the version with the lower number.

## The version of Borland C++ 3.0

`make bc30` builds that of 3.0 (11,400 bytes), **byte-identical**. Only its first line of output is another. It is as long as that of Turbo C++
1.01, with five spaces at its end, so Borland probably changed the line in the finished program.

## Uncertain

BGIOBJ.EXE keeps no symbols. All names are descriptive; Turbo C orders uninitialised variables by a key made from their names,
so those five were also chosen to give the original order.
