# bc20/dpmiload: Borland C++ 2.0's DPMILOAD.EXE, as source

The DPMI Loader 1.000 runs Borland C++ 2.0's protected-mode tools (BCCX, TLINKX): under a
DPMI host it loads a program linked by TLINK `/2`, bringing its segments in on demand
through the segment-not-present exception, and hooks INT 21h and INT 2Fh. It shipped as a
10,864-byte `.EXE` written in assembler. [src/DPMILOAD.ASM](src/DPMILOAD.ASM) rebuilds it
byte for byte.

## Status

| | |
|---|---|
| The original | `BIN/DPMILOAD.EXE` of Borland C++ 2.0, 10,864 bytes, SHA-256 `9a84d9da9077f6d9d59b535c5c2dce7f81766703f005ef8421a1e2a4ff30715b` |
| Source | one TASM file, 2,328 lines: every routine commented, the NE header, module block, segment entry, relocation record and DPMI register block as `STRUC`s |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py --bc20`
([../../docs/SETUP.md](../../docs/SETUP.md)), then `make check` (or `../../.venv/bin/python
tools/build.py`).

## How Borland built it

- **Assembler: TASM 2.51**, one pass, `.286` (`pusha`, `enter` and DPMI calls through
  INT 31h). Forward jumps written without `short` keep the `nop` a single pass leaves.
- **Linker: Borland C++ 2.0's TLINK 4.0.** The source refers to `__SEGTABLE__`, a name
  TLINK defines itself: it writes the segment table, `FBOV` and four entries, into the
  program as a segment of its own.
- **The header of a stub.** The relocation table is at 40h, where TLINK puts it when it
  copies an EXE in as the stub of a New Executable; linking any New Executable with
  `STUB 'DPMILOAD.EXE'` gives Borland's header exactly, apart from the file size and the
  NE offset. The build moves the table to 40h after the link
  ([tools/build.py](tools/build.py)).

## What the code shows

- The entry point starts with `int 3`, a breakpoint left in.
- The two far jumps at the ends of the INT 2Fh and INT 21h hooks hold the old vectors,
  written through a data alias of the code segment.
- The code segment holds two messages of its own.
- DPMILOAD.EXE keeps no symbols: every routine and variable has a descriptive name, read
  from what the code does (the NE loader's tables, the DPMI calls, the hooks). Where an
  error message names its routine (`DPMIALLOC:AllocateLDT`, `DPMILDT:SaveSegmentInfo`,
  `EXETABLES:ConvertOrdNumToSelectorOffset`, `PMtoRMCallTHUNK`, ...), the routine has that name.
- Demand loading works through the selectors' base addresses: a segment that is not loaded
  yet has not-present selectors whose base is the far address of its entry in the module's
  segment table (`SaveSegmentInfo`). The segment-not-present handler reads it back
  (`GetSegmentInfo`) to know what to load.
- INT 2Fh with AX=FB42h is an API for the loaded program, functions 1 to 8: loader
  information, allocating and freeing segment memory, free memory, loading and freeing a
  module, and entry points by name or ordinal.
- A table of floating-point OS fixup values (FIARQQ ... FJCRQQ, the emulator's numbers)
  serves relocation type 3, indexed 1 to 9.
- Slips left in: the two messages in the code segment are printed with `ds` not set to
  `cs`; one of the six values reset after freeing a segment is `0FFFh` where the rest are
  `0FFFFh`; DOS memory for a real-mode segment gets the base segment * 4, not * 16; the
  segment-not-present handler opens the file for each load and does not close it; the
  start-up code tests the same carry twice. Three strings (`LOADMODULE:...`), a copy of
  `SECTOR_OFFSET` and a segment-to-data-selector routine are never used.
