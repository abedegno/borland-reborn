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
| Source | the driver [src/driver/M0..M4.ASM](src/driver/) and the kernel [src/kernel/KERNEL.ASM](src/kernel/KERNEL.ASM), begun as a generated draft and now named and commented throughout: every routine has a name and a comment, jump targets inside a routine are `@@n` locals, and every absolute data reference is named (the communication area by `COMM_*` equates, the same in every module). The code the draft had left as bytes is decoded where TASM 2.51 encodes it identically: the kernel's INT 21h extension handlers and the other routines reached only through dispatch tables (INT21_E4 and its table, the packet-passing DOS functions, BUG_PRINT/BUGINF/BUGCHECK/BUGHALT), the driver's request handlers (REQUEST_13 to REQUEST_47, the mouse functions of REQUEST_21 and MOUSE_EVENT_HANDLER), its DOS device driver (DRIVER_HEADER is an `EMMXXXX0` character device: DEVICE_STRATEGY, DEVICE_INTERRUPT and DEVICE_COMMANDS, whose read command gives the banner), INT67_HOOK, INT2F_HOOK, SVC_ENTRY (the far service entry), the trace file routines, and FIRST_CALL in M1; forward `jmp short`+`nop` pairs are written as TASM writes a forward `jmp`. Still bytes, each with the instruction as a comment: the instructions TASM 2.51 encodes another way (word immediates it would shorten, the 386 instructions under `.286p`), far jumps and calls to absolute selectors, self-patched far calls, and a few unreached jumps. The kernel's data (KDATA) and the driver's tables are laid out as labelled fields, M1's \CONFIG.286 option names and table (CONFIG_KEYWORDS, CONFIG_OPTIONS) and M4's machine database (MACHINE_DB: 377 records keyed by a BIOS ROM checksum, written with the `MDB` macro) included. The records are STRUCs or equates: `REG_FRAME` (FR_*), `PACKET` (PK_*), `DESCRIPTOR`, `IDT_GATE`, `TASK_BLOCK`, `MEMBLK`, `YO_HEADER` (its start-up registers YO_DS to YO_EIP), the BIOS and video interrupt frames (`BIOS_FRAME`, `VIDEO_FRAME`, IRET_*), the far services' arguments (SVC_ARG*), the TRACE_MESSAGE idiom (TM_*), and per-routine equates for the arguments and locals of every routine with a BP frame of its own (no raw `[bp+N]` is left but 17 plain stack slots); about 400 `[si/di/bx+N]` references remain numbers, most of them into records with no STRUC yet (the task's second descriptor table, the driver's module slot table, the register frame built on a task's stack, the name table). Segments have descriptive names (KHEAD, KIDT, KDATA, KSTUBS, KCODE, KBSS; DRV_CODE, DRV_DATA, COMM_SEG, DRV_START, MACHINE_DB_SEG and so on). Each line still carries its image address (`;@nnnnn`). |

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
  DRV_CODE and DRV_START are byte-aligned, so the modules' pieces follow each other without gaps; a
  table of far pointers in DRV_CODE writes its segment words as `seg` of an earlier label, so
  that TASM does not treat them as forward references.
- **TASM traps met.** `.386p` for the whole file makes TASM reserve four bytes for every
  forward conditional jump, so the files are `.286p` and the few 386 instructions (with a
  66h prefix: `lidt fword ptr`) are bytes, as are the other instructions TASM encodes
  differently from the original.
- **The kernel: one module**, with all its segments declared at the top so that the segment
  words of its start-up table are not forward references; its last segment is empty, which
  gives the header's minimum allocation of one paragraph.

[tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). The source has started to move on from the generated draft (inline strings the generator read as code, forward jumps), so `../tools/genloop.py tools/gen/driver.py --check` (kernel.py: src/kernel/) no longer matches it; the specs are kept for the record.
