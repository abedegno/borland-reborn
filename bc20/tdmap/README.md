# bc20/tdmap: Turbo Debugger 2.5's TDMAP.EXE, as source

TDMAP reads the map file of a linker (LINK, TLINK or PLINK) and makes Turbo Debugger's symbols from it. It
puts them at the end of the `.EXE` file or in a `.TDS` file. It shipped with Borland C++ 2.0 as a 17,920-byte
`.EXE`, written in Turbo Pascal with a little assembler. The files in [src/](src/) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/TDMAP.EXE` of Borland C++ 2.0, 17,920 bytes, SHA-256 `e15bc85a8af286a552fef9d99ee048d833ff80d5de8d3e4e3e2d8151d560ca8b` |
| Source | three Pascal files and one assembler file |
| Build | **byte-identical** to the original, with released tools |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)). The setup script does
not install Turbo Pascal 6.0 yet: copy `TPC.EXE` and `TURBO.TPL` from its disks to `toolchains/TP60/`. Then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## The sources

| File | What it has |
|---|---|
| [TDMAP.PAS](src/TDMAP.PAS) | the program |
| [HUGEPTR.PAS](src/HUGEPTR.PAS) | pointers to blocks of more than 64 KB; [../tdpack/](../tdpack/) uses it too |
| [STRS.PAS](src/STRS.PAS), [STRASM.ASM](src/STRASM.ASM) | strings and file names |
| [../tdmem/tools/tpbuild.py](../tdmem/tools/tpbuild.py) | the build |

## How Borland built it

- **Compiler: Turbo Pascal 6.0** (10-23-1990). The run-time library's code in the program is that of 6.0, and
  differs from that of 5.0 and 5.5.
- **Assembler.** The code of STRASM has the instruction codes that TASM writes, not those of Pascal's `asm`.
  The build uses Borland C++ 2.0's TASM 2.51. Which version Borland used does not show.
- **Units.** The division into units shows in the segments. That TDPACK and TDMAP share HUGEPTR is a
  conclusion: one source gives the code of both.
- **Names.** The program has no symbols, so all names are descriptive.
- **Odd shape.** One statement with a `match:` comment assigns a constant to itself. Without a use, the
  compiler leaves the constant out.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running the original program in
DOS with small files; "read" means found in the code only.

| | Where | |
|---|---|---|
| **A map of TLINK 4.0 gives symbols named `idle`.** In a map made with `/s` or `/l`, TLINK writes that word before every public that nothing uses, and TDMAP takes it for the name. In a small C program, 44 symbols lost their names. | `GetKind` | run |
| With `-W` and a `.TDS` file, the symbols get the header `NB02` but not the trailer. TDPACK then says that the file has no symbols. | `WriteOutput` | run |
| The heap is taken as 64 KB longer than it is, so a very large map can write past the end of memory. | HUGEPTR, `EndOfHeap` | the wrong size run, with a test program that uses the unit; the rest read |
