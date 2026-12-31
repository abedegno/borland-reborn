# bc30/tasmx: Borland C++ 3.0's TASMX.EXE, as source

The protected-mode Turbo Assembler 3.0, 142,186 bytes. It is the same assembler as [TASM.EXE 3.0](../tasm/), but it runs under
Borland's DOS extender and has more memory for itself. The 27 modules in [src/](src/), with the DOS stub of
[TLINK 5.0](../tlink/), rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `BIN/TASMX.EXE` of Borland C++ 3.0, SHA-256 `ac710334231e1a777e77037e58b26c6c976de01402639c8318359a4499371962` |
| Build | **byte-identical** to the original: the stub, the header, the four segments, the relocations and their order |
| Where the source comes from | Nearly all of the code lines up with [TASM 3.0](../tasm/) or with [TASMX 2.51](../../bc20/tasmx/), and has their names and comments. About 580 instructions are in neither |
| Changes of size | **Possible.** Copies with bytes added in 42 places still work like Borland's (see [Changing the source](#changing-the-source)) |

Borland's own names are lost, so all names are ours. The names are the same as in TASM 3.0 where the routine is the same.

## Building

Install Borland C++ 3.0 and Turbo C++ 1.01 with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run
`make tasmx` in `bc30` (or `../../.venv/bin/python tools/build.py`). It takes about five seconds.

## Changing the source

`make tasmx-padtest` in `bc30` builds copies of TASMX with bytes added at the start of each module's code, in the data, in the
variables and in the stub, and compares what they write with what Borland's TASMX writes, for eight command lines on the tests of
TASM 3.0. It takes about half a minute. Copies with 1 to 11, 16 and about 300 bytes in all 42 places at once gave the same 26 files.
The tests do not reach every routine, so an address in a rarely used one could still be a number.

The first code segment has only 642 bytes left of its 64 KB. Larger additions belong in one of the other two.

## How it differs from TASM 3.0

- **Memory.** A segment number cannot be used as a name for a block in protected mode, so blocks have handles. `HANDLE_ADDRESS`
  makes a handle a far pointer. A record that TASM addresses as `ES:0` is at `ES:BP` here.
- **The heap** (`MEMORY.ASM`) takes 64 KB segments from DOS when it needs them: up to 15 for large blocks and 8 for small ones. TASMX
  2.51 had 4 for small blocks. Small blocks are now counted in units of 8 bytes.
- **Start and end** (`DOSCALLS.ASM`). The program takes over interrupt 23h (Ctrl-C) and the extender's handler for general protection
  faults, and puts both back at the end.

## Errors in Borland's program

The source keeps these, because Borland's `TASMX.EXE` has them. All were confirmed by running it.

- **Some mistakes in the source hang the assembler.** Its handler for protection faults, `GP_FAULT_HANDLER`, turns the
  interrupts off and loops forever, so any fault stops the computer without a message. This source is enough:

  ```
          .model  medium, c
          .386
          .code
          call    bx method nothing:m1
          end
  ```

  `nothing` is not an object. `PARSE_METHOD_CALL` reports that, but leaves the name in `METHOD_OBJECT`, and `CALL_METHOD` goes on with it.
  `JMP ... METHOD` does the same. `TASM.EXE` has the same mistake, but in real mode it does no harm there.
- **The errors of TASM 3.0** in [its README](../tasm/README.md#errors-in-borlands-program) are here too. These were tried: the division of
  constants over 65,535, `FNSTSW AX`, `FASTIMUL AX,AX,3` and the warning for `ALIGN 16`.

## How Borland built it

- **Assembler: TASM 3.0**, with `JUMPS` on. A few conditional jumps are written the long way because their target is a little too far.
- **Linker: TLINK 5.0** with the undocumented option `/Tb`, as for TLINK itself. The program's name in the header is `Tasm`.
- **The stub** is the same as TLINK's, linked by Turbo C++ 1.01's TLINK, with other options ([STUBOPT.ASM](src/stub/STUBOPT.ASM)). One of them
  names `tasm.exe`, the program to run when there is no protected mode.
- **The order of the relocations** depends on where a name is declared. TASM puts a far reference ahead of its neighbours when the
  name is declared or defined further down in the file. That is why `NAMES.ASM`, `ENCODE.ASM` and `OPERTEXT.ASM` declare some names at
  their end, and why `LOCATION.ASM` begins with its part of the second segment. Do not move those declarations.
- **Even addresses.** Seven parts of modules begin on an even address (`segment word`). These are probably the starts of Borland's own modules,
  which were larger than our files.
