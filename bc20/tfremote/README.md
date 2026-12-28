# bc20/tfremote: Turbo Profiler's TFREMOTE.EXE, as source

TFREMOTE does for Turbo Profiler what [TDREMOTE](../tdremote/) does for Turbo Debugger: it runs the program on
the other end of a serial line. It also counts time with the timer's interrupt, and measures the time that
interrupts take. It shipped with Borland C++ 2.0 as a 24,170-byte `.EXE`. Its source is TDREMOTE's, in
[../tdremote/src/](../tdremote/src/), with `TFREMOTE` defined. That rebuilds it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/TFREMOTE.EXE` of Borland C++ 2.0, 24,170 bytes, SHA-256 `d5caf5db5581405a1407c5d2f770fdd159925049e4f900db7b8bbe9427e08f86` |
| Source | TDREMOTE's, with HOOKS.C, which only this program has |
| Build | **byte-identical** to the original, with a changed compiler |

## Building

As [../tdremote/](../tdremote/), with the same tools: `make check` (or `../../.venv/bin/python tools/build.py`).

## How it differs from TDREMOTE's build

- Every file is compiled with `-k-`, and HOOKS.C with `-r-` too.
- SERIAL.C includes Turbo C++ 1.01's DOS.H and not 1.00's. With it `inportb` and `outportb` become
  instructions, as in the original, and not calls.
- HOOKS.C has a `goto` and an `asm jmp short` in place of an `else`, with a `match:` comment.

## Bugs

Each has a `bug:` comment at its place in the source. All were found by reading the code; none was tried.

| | Where |
|---|---|
| The 32-bit registers, FS and GS are kept and put back on a 386, but not on a 486. | `stop`, `resume` in CPU.C |
| At 19 to 36 timer interrupts a second the length of one is a negative number. | `setRate` in CPU.C |
| More interrupts than there are places for can be hooked. They are written past the end of the table. | `hookInterrupt` in HOOKS.C |
| Unhooking int 21h is not recognised, because a place in the table is compared with 21h. | `unhookInterrupt` in HOOKS.C |

The bug in TDREMOTE's `localDir`, and those of WRITEOPT.C and SERIAL.C in [TDRF's list](../tdrf/README.md#bugs),
are here too.
