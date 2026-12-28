# bc20/tddev: Turbo Debugger 2.5's TDDEV.EXE, as source

TDDEV shows the device drivers in memory, their sizes and the interrupts that they hook. It shipped with
Borland C++ 2.0 as an 8,544-byte `.EXE`, written in Turbo Pascal. The file in [src/](src/) rebuilds it byte
for byte.

## Status

| | |
|---|---|
| The original | `IDE/TDDEV.EXE` of Borland C++ 2.0, 8,544 bytes, SHA-256 `3303365054a2f1422d3b09a2a9f2be9cfc79cbf67a09fd9b265504b08ef8bf67` |
| Source | one Pascal file |
| Build | **byte-identical** to the original, with released tools |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)). The setup script does
not install Turbo Pascal 5.5 yet: copy `TPC.EXE` and `TURBO.TPL` from its disks to `toolchains/TP55/`. Then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## The sources

| File | What it has |
|---|---|
| [TDDEV.PAS](src/TDDEV.PAS) | the program |
| [../tdmem/tools/tpbuild.py](../tdmem/tools/tpbuild.py) | the build |

## How Borland built it

- **Compiler: Turbo Pascal 5.5.** The run-time library's code in the program is the same in versions 5.0 and
  5.5, and differs in 6.0. The data tells the first two apart: version 5.0 gives 2,986 bytes of data, and version 5.5
  gives the 2,988 of the original.
- **Switches.** `{$S-}` and `{$I+}` show in the code. `{$M 16384,0,655360}` is in the header of the `.EXE` file.
- **Names.** The program has no symbols, so all names are descriptive.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running the original program in
DOS with small files; "read" means found in the code only.

| | Where | |
|---|---|---|
| **With `/R`, the two entry points of every driver have the segment 0000**, not the driver's own. | `WriteRaw` | run |
| **NUL's line starts at address 0.** Its size has the interrupt table and the BIOS data in it, and every unused vector (0000:0000) counts as hooked by NUL. | `WriteSorted` | run |
| The test that leaves out vectors that point at an `IRET` reads the wrong byte for a driver above the first 64 KB. | `WriteDevice` | read |
