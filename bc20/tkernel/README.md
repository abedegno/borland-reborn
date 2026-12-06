# bc20/tkernel: Borland C++ 2.0's TKERNEL.EXE, as source

TKERNEL.EXE is the protected-mode kernel that BCCX, TLINKX and TASMX run on: the A.I.
Architects protected-mode driver ("version 2.0.34") with its kernel bound to it. It shipped
as a 104,771-byte `.EXE`. The six assembler modules in [src/](src/) rebuild it byte for
byte with TASM 2.51 and TLINK 2.0.

## Status

| | |
|---|---|
| The original | `BIN/TKERNEL.EXE` of Borland C++ 2.0, 104,771 bytes, SHA-256 `ffe579ec98d0c25776a725c57aab6574ca88690c33c0251c66aad44b864d688b` |
| Build | **byte-identical** to the original |
| Source | the driver [src/driver/M0..M4.ASM](src/driver/) and the kernel [src/kernel/KERNEL.ASM](src/kernel/KERNEL.ASM), begun as a generated draft and now named throughout. Every routine and jump target has a name (no address-named labels are left; jump targets inside a routine are `@@n` locals), and so has every absolute data reference: the communication area the driver and the kernel share is named by `COMM_*` equates, the same in every module (the driver's descriptor bases at the start, then the kernel's variables, the packet queues, 15 packets and two buffers); the kernel's data (K081) is laid out as labelled fields (the driver's parameters, gates, the PSP template, messages, the INT 21h dispatch tables as `dw offset` tables); the variables in the code segments are labels; the driver's `KERNEL_STATE` block has the loaders' names (../xloader), and its request table, trace message table (`TMSG`) and GDTs (`DESCRIPTOR` entries) are laid out. The records are STRUCs: `REG_FRAME` (the register frame INT 21h, 13h and 15h build), `PACKET` (a request packet, in the kernel and M2), `DESCRIPTOR`, `TASK_BLOCK` (the 80286 TSS with the loaders' `T_*` names, then the kernel's fields), `MEMBLK` and `YO_HEADER`, used where a dataflow over the code shows what the register points at (about 1,300 references); the other `[reg+N]` references (about 1,900, most of them `[bp+N]` arguments and locals of routines with frames of their own) are still numbers. The segment DS or ES holds at each use was found by the same dataflow, or where it could not tell, from the routine's convention (ES the communication area in the kernel). Data the draft had decoded as code (the base request table, `CURRENT_TASK_WORD`, `SELECTOR_KINDS_ON`, `A20_TEST_LOW`/`HIGH`) is data again. Each line still carries its image address (`;@nnnnn`). Still bytes: the instructions TASM 2.51 writes another way, the routines reached only through the dispatch tables (labelled, not decoded), and the driver's machine database. |

## Building

Install Borland C++ 2.0 and Turbo C 2.01 with `scripts/setup-toolchains.py`
([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make check` (or `../../.venv/bin/python
tools/build.py`).

## How it is put together

- **Two programs.** The file is two complete DOS executables one after the other: the driver
  (DB30h bytes with its header) and the kernel (BE13h bytes), both with TLINK 2.0's header
  (relocation table at 22h, `fb 20`).
- **The bind record.** The driver's header is 512 bytes larger than TLINK makes it. At its old
  end (600h) the binder wrote `AI`, two zero bytes, the kernel's offset in the file as a
  doubleword, and eight FFh bytes; the driver reads it to find its kernel ("hb: panic -
  kernel is not bound to driver" otherwise). The build does the same (tools/build.py,
  `bind`). TKINST.EXE's header has the same 512 extra bytes, all zero.
- **The driver: five modules.** TLINK writes relocations module by module in each object's
  fixup order; M0..M4 reproduce TLINK's order (M0 is only the first nine bytes, the jump
  through the far pointer to the start, so that its fixup comes first). Its code segments
  S000 and S9FA are byte-aligned, so the modules' pieces follow each other without gaps; a
  table of far pointers in S000 writes its segment words as `seg` of an earlier label, so
  that TASM does not treat them as forward references.
- **TASM traps met.** `.386p` for the whole file makes TASM reserve four bytes for every
  forward conditional jump, so the files are `.286p` and the few 386 instructions (with a
  66h prefix: `lidt fword ptr`) are bytes, as are the other instructions TASM encodes
  differently from the original.
- **The kernel: one module**, with all its segments declared at the top so that the segment
  words of its start-up table are not forward references; its last segment is empty, which
  gives the header's minimum allocation of one paragraph.

[tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). The source has started to move on from the generated draft (inline strings the generator read as code, forward jumps), so `../tools/genloop.py tools/gen/driver.py --check` (kernel.py: src/kernel/) no longer matches it; the specs are kept for the record.
