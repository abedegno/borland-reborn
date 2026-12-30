# bc20/td386: TD386.EXE and TF386.EXE of Borland C++ 2.0, as source

TD386 runs Turbo Debugger so that the program under test has its normal place in memory. It switches an 80386
to protected mode, carries on with DOS in virtual-86 mode, and gives the debugger a memory of its own through
the processor's page tables. TF386 is the same for Turbo Profiler. [src/TD386.ASM](src/TD386.ASM) rebuilds
both byte for byte.

## Status

| | |
|---|---|
| The originals | `IDE/TD386.EXE` of Borland C++ 2.0, 24,614 bytes, SHA-256 `60a5d2d5bb307af344d9be83e610eab78ac248f5754c933ca01db555d9e8f10e` |
| | `IDE/TF386.EXE`, 24,614 bytes, SHA-256 `65e4b20b3211e9dc839e4b3be42e72ef3d40c47e6d77ca8e4bcb22c3074540eb` |
| Source | one TASM module for both |
| Build | both **byte-identical** to the originals |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## How Borland built it

- **One source, two programs.** TF386 is built with `/dTPROF`. The names in the messages differ (`TD386` and
  `TF386`, `TD` and `TPROF`), and TF386 leaves out nine instructions: TD386 shows the debugger the interrupt
  vectors from before it started, and TF386 does not do that for the profiler. Our name for the switch is
  made up. Every address moves between the two, so a number that should have been a label shows as a
  difference.
- **Assembler: TASM 2.51**, `/ml`, one pass, with `nosmart` in the source, as for [../tdh386/](../tdh386/).
- **Linker: TLINK 3.0 or later**, `/3`, for the 32-bit records of the `.386` code. The marker in the header
  shows it, and 3.0, 3.01 and 4.0 all give these files. The build uses 4.0.
- **Odd shapes.** Two copies with ESI and EDI are written differently. One is `REP MOVS` with 32-bit operands.
  The other has its prefixes in another order, which TASM does not write by itself, so it is `REP MOVSW` with
  the two prefixes as `db`.
- **Names.** The programs have no symbols, so all names are descriptive.

## What the code shows

- TD386 copies itself to the end of extended memory and ends as a DOS program. Only the driver TDH386.SYS
  stays in low memory. Its code runs in virtual-86 mode and calls TD386 with `INT 0FFh`; so does the debugger.
  There are 53 functions (`MON_FUNCTIONS`).
- The debugger starts in normal memory. Then it calls `MON_SPLIT_MEMORY`: TD386 copies all memory from its old
  place up into extended memory and makes a second page table that shows the copy. `SWITCH_MEMORY` changes
  between the two.
- All 256 interrupts come to `DISPATCH`, which passes each on to the program, to DOS or to the debugger.
- A breakpoint on memory takes away the program's rights to the page. After each page fault the instruction
  runs alone, and `DECODE_INSTRUCTION` works out from tables of all opcodes what it has read and written.
- For the debugger there is a small EMS driver, and for the program a stand-in for the 286's `LOADALL`.
- The options `-q` and `-z` are not in the help text. `-q<n>` lets the debugger's handler have an interrupt
  request while the program runs. With `-z`, interrupts 1 and 3 go to the program once it has set them itself.

## The version of Borland C++ 3.0

`make bc30` builds both programs of 3.0 (24,646 and 24,630 bytes), **byte-identical**, with `BC30` defined. TLINK 5.0 linked them, which
the marker in the header shows. Only the start changed: TD386 asks the XMS driver if the address line A20 is on, and gives the answer to
TDH386.SYS, which should then leave A20 on at the end.

It never does (read, not run): the answer, 1 or 0, comes in AX, but TD386 keeps AH, which is always 0.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running TD386 under FreeDOS in QEMU
with a small test program in place of `TD.EXE`; "read" means found in the code only.

| | Where | |
|---|---|---|
| **With `-b`, a program that switches the interrupts off still gets requests 0 to 7, the timer's among them.** One jump has the wrong condition. In a program after `CLI` the timer's count went on, 7 ticks, as many as with the interrupts on. It did not without `-b`, nor with `-b` and that one byte changed. | `NOT_BREAK_KEY` | run |
| The EMS driver gives the debugger as many pages as it asks for: 2,000 (32 MB) on a machine with 8 MB. | `EMS_ALLOCATE` | run |
| After an EMS block other than the last one is given back, the next block lies over one that is in use. | `EMS_FREE` | run |
| The number of free EMS pages never changes. | `EMS_PAGES` | run |
| A breakpoint on 4 bytes cannot have a condition for the data. On 3 bytes it can. | `MON_ADD_BREAK` | run |
| After loading a program, TD386 notes the stack that the debugger's block had before, not the one from DOS. | `MON_LOAD_PROGRAM` | run |
| The condition "equal" fits the next higher value too. "Below" and "not above" miss the last address. | `FIND_LIMITS` | read |
| `INS` and `OUTS` on a port with a breakpoint move single bytes, also when the instruction is for words or dwords. | `DO_STRING_IO` | read |
| They always count up, whatever the direction flag says, and with `REP` and CX = 0 run 65,536 times. | `DO_STRING_IO` | read |
| With a segment prefix the rest of such an instruction is looked for in the wrong place. | `PROTECTION_FAULT` | read |
| Port FFFFh cannot be the last port of a range. | `MON_ARM_BREAKS` | read |
| What an instruction reads and writes is worked out wrongly in several cases, and a breakpoint may then be missed: ES:DI of string instructions, the prefix `ES:`, opcodes that go on in the next byte (`80h`, `FFh`), 32-bit addresses with an index or with EBP or ESP. | `DECODE_INSTRUCTION` | read |
| A far call counts as 8 bytes on the stack, not 4. | `OPCODES` | read |
| The error screen shows the values of a page fault one place off. | `UNEXPECTED` | read |
| `INT 15h` function 87h checks the length in words as if it were in bytes. | `BLOCK_MOVE` | read |
| With less free XMS memory than `-e` asks for, the size goes below zero. | `SIZE_MEMORY` | read |
| The XMS driver's error is compared with BX, though only BL has it. | `SIZE_MEMORY` | read |
| `-w` does not find the place for the options when it lies across two blocks of the file. | `WRITE_OPTIONS` | read |
| The command for the DOS shell has no carriage return at its end. | `MON_SHELL` | read |
| The test for DOS 4 looks at AX, not AL, and is of no use. It does no harm. | `PREPARE` | read |
| The code for a fault while TD386 writes to the program's stack could not work, but is not reached. | `FAULT_IN_MONITOR` | read |
