# bc20/tdh386: Turbo Debugger 2.51's TDH386.SYS, as source

TDH386.SYS is a DOS device driver for the 80386. It has two jobs. It is the device `TDHDEBUG`, through which
Turbo Debugger sets breakpoints in the processor's debug registers. And it holds the code and the buffers of
TD386.EXE and TF386.EXE that must stay in low memory and run in virtual-86 mode ([../td386/](../td386/)).
[src/TDH386.ASM](src/TDH386.ASM) rebuilds it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/TDH386.SYS` of Borland C++ 2.0, 7,983 bytes, SHA-256 `58e8f3504e5c42638e52ac5b98d5987e6017022f4d2d3ad37a713a978b847c4e` |
| Source | one TASM module |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## Using it

    DEVICE = TDH386.SYS [-E:<bytes>] [-R] [-B] [-V:<interrupt>]

`-E` is the room for a copy of the program's environment. `-R` leaves the debug registers alone, and `-B`
keeps the driver from giving breakpoints to TD386. `-V` changes the number of an interrupt that nothing uses.

## How Borland built it

- **Assembler: TASM, 2.0 or later**, `/ml`, with `nosmart` in the source. `align 16` in the code gives
  `XCHG BX,BX`, which only TASM writes. Conditional jumps forward have two `NOP`s behind them where the
  source does not say `short`: that is one pass. And `AND` with a small number has the long form, which TASM
  2.51 gives with `nosmart` only; TASM 1.01 does not know that word. The build uses TASM 2.51, from the same
  package.
- **Linker: TLINK `/t /3`.** `/3` is needed as the `.386` code has 32-bit records. TLINK 3.0, 3.01 and 4.0
  all give this file. The build uses 4.0.
- **Names.** The program has no symbols, so all names are descriptive.

## What the code shows

- The debugger talks to the driver with a write (`HARDWARE_REQUEST`) and a read (`HARDWARE_REPLY`).
- A breakpoint that the debug registers cannot do (too long, or too many) goes on to TD386 when that is there.
  It does those with page faults.
- TD386 gets the address of a table, `INTERFACE`, with the offsets of 40 routines and buffers. The driver
  calls TD386 with `INT 0FFh` and a function number in BX.
- The mouse driver has one handler, but the debugger and the program each want one. So the driver keeps two
  and calls the one whose memory is mapped in.

## The version of Borland C++ 3.0

`make bc30` builds that of 3.0 (8,183 bytes), **byte-identical**, with `BC30` defined. What is new:

- It puts a jump in front of the XMS driver (`HOOK_XMS`). While TD386 runs, a call to switch the address line A20 off is answered
  with "done" and does nothing. At the end the XMS driver gets its first five bytes back.
- When TD386 has its memory from the XMS driver, it asks that driver to switch A20 off at the end and does not touch the ports.
- `SET_BREAK` stops with "no more" when it finds no free register, instead of searching on for ever.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running it, under FreeDOS in QEMU
with a small test program that opened the device; "read" means found in the code only.

| | Where | |
|---|---|---|
| Clearing breakpoint number 0, which does not exist, gives "done", and counts every free register as free once more. | `CLEAR_BREAK` | run |
| When the debugger writes a second request before it has read the first answer, the answer goes behind the first one, over the driver's own variables. In the test the next read gave nothing. | `WRITE_REQUEST` | run |
| The hook of the mouse's `INT 33h` loses BX and gives ES:DX back changed, for every function that sets a handler. That is right for function 14h only. | `INT_33` | read |
| Function 19h of the mouse, which asks for a handler, sets one. | `INT_33` | read |
| The conditions "below 0" and "above" the highest value fit everything, not nothing. | `DATA_LIMITS` | read |
| TD386 is not told when a breakpoint in the debug registers is cleared. Its table of 32 fills up. | `CLEAR_BREAK` | read |
