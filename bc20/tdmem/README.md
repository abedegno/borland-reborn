# bc20/tdmem: Turbo Debugger 2.5's TDMEM.EXE, as source

TDMEM shows the programs in memory, their sizes and the interrupts that they hook, and what expanded and
extended memory there is. It shipped with Borland C++ 2.0 as a 14,256-byte `.EXE`, written in Turbo Pascal.
The file in [src/](src/) rebuilds it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/TDMEM.EXE` of Borland C++ 2.0, 14,256 bytes, SHA-256 `b600157942d3091f094686d41e350c19d3fc177540499de720b35834118bf610` |
| Source | one Pascal file |
| Build | **byte-identical** to the original, with released tools |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)). The setup script does
not install Turbo Pascal 5.5 yet: copy `TPC.EXE` and `TURBO.TPL` from its disks to `toolchains/TP55/`. Then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## The sources

| File | What it has |
|---|---|
| [TDMEM.PAS](src/TDMEM.PAS) | the program |
| [tpbuild.py](tools/tpbuild.py) | the build, also for [../tddev/](../tddev/), [../tdmap/](../tdmap/) and [../tdpack/](../tdpack/) |

## How Borland built it

- **Compiler: Turbo Pascal 5.5.** The run-time library's code in the program is the same in versions 5.0 and
  5.5, and differs in 6.0. The data tells the first two apart: version 5.5 keeps the first two bytes for itself, as here ([../tddev/](../tddev/) was also built with 5.0, and
  has two bytes less data then).
- **Switches.** `{$S-}` and `{$I+}` show in the code. `{$M 16384,0,655360}` is in the header of the `.EXE` file.
- **Names.** The program has no symbols, so all names are descriptive.

## What the code shows

- TDMEM looks for a program in memory with the text `TSR WATCHER` at offset 81h. If it is there, TDMEM shows
  the vectors that WATCH saw each program take ("chained vectors"). Otherwise it shows the vectors that
  point into each program ("hooked vectors").
- The help says 1990, and the title says 1991.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running the original program in
DOS with small files; "read" means found in the code only.

| | Where | |
|---|---|---|
| Extended memory is only shown with DOS 3 and 4, not with DOS 5. | `IsAT` | read |
| A vector that points at the first byte after a program counts as hooked by it. | `WriteHooked` | read |
| The search in the environment tests a variable that has no value yet when the first character is not there. | `Search` | read |
