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
| Source | the driver [src/driver/M0..M4.ASM](src/driver/) and the kernel [src/kernel/KERNEL.ASM](src/kernel/KERNEL.ASM), begun as a generated draft and now named and commented throughout: every routine has a name and a comment, jump targets inside a routine are `@@n` locals, and every absolute data reference is named (the communication area by `COMM_*` equates, the same in every module). The code the draft had left as bytes is decoded where TASM 2.51 encodes it identically: the kernel's INT 21h extension handlers and the other routines reached only through dispatch tables (INT21_E4 and its table, the packet-passing DOS functions, BUG_PRINT/BUGINF/BUGCHECK/BUGHALT), the driver's request handlers (REQUEST_13 to REQUEST_47, the mouse functions of REQUEST_21 and MOUSE_EVENT_HANDLER), its DOS device driver (DRIVER_HEADER is an `EMMXXXX0` character device: DEVICE_STRATEGY, DEVICE_INTERRUPT and DEVICE_COMMANDS, whose read command gives the banner), INT67_HOOK, INT2F_HOOK, SVC_ENTRY (the far service entry), the trace file routines, and FIRST_CALL in M1; forward `jmp short`+`nop` pairs are written as TASM writes a forward `jmp`. Still bytes, each with the instruction as a comment: the instructions TASM 2.51 encodes another way (word immediates it would shorten, the 386 instructions under `.286p`), far jumps and calls to absolute selectors, self-patched far calls, and a few unreached jumps. The kernel's data (KDATA) and the driver's tables are laid out as labelled fields, M1's \CONFIG.286 option names and table (CONFIG_KEYWORDS, CONFIG_OPTIONS) and M4's machine database (MACHINE_DB: 377 records keyed by a BIOS ROM checksum, written with the `MDB` macro) included. The records are STRUCs or equates: `REG_FRAME` (FR_*), `PACKET` (PK_*), `DESCRIPTOR`, `IDT_GATE`, `TASK_BLOCK`, `MEMBLK`, `YO_HEADER` (its start-up registers YO_DS to YO_EIP), the BIOS and video interrupt frames (`BIOS_FRAME`, `VIDEO_FRAME`, IRET_*), the far services' arguments (SVC_ARG*), the TRACE_MESSAGE idiom (TM_*), the kernel's `SEG_INFO` (SG_*: the task's second descriptor table, its own record of each LDT segment: in-use, alias and DOS-memory bits, the allocated size, the data/code pair link), `NAME_ENTRY` (NE_*, the table of named values), `TASK_FRAME` (TF_*, the register frame SWITCH_TO_TASK builds on a task's stack), the driver's `MODULE_SLOT` (SL_*, the 32 module slots at 1920h, MODULE_SLOTS), `INT_REGS` (RB_*, REQUEST_43's and SVC_DOS_CALL's register block), `DRIVER_ANSWER` (DA_*, the 'IABH' record of the IOCTL input and INT 2Fh FBA1h), `DEVICE_REQ` (RH_*, the DOS request header), `DEVICE_HEADER` (DH_*), `MACHINE_RECORD` (MR_*, a MACHINE_DB record), `CONFIG_OPTION` (CO_*) and the parameter block's offsets (PB_*), and per-routine equates for the arguments and locals of every routine with a BP frame of its own (no raw `[bp+N]` is left); 55 `[si/di/bx+N]` references remain numbers, where the data is an array of doublewords (MEM_REGION_TABLE's halves, far pointers' segment words), a string or code bytes, or a record whose layout is not clear (the stub state LOAD_KERNEL fills, the VDISK header DRIVER_INIT reads). Routines whose first names misled are renamed from what they do (the old name is kept in their comment): LARGEST_FREE_BLOCK and its family (were GDT_ENTRY_*), SPLIT_MEMORY_BLOCK, JOIN_NEXT_FREE_BLOCK, MOVE_MEMORY_BLOCK, REBASE_DESCRIPTORS, MAKE_DATA_CODE_PAIR (was CALL_REAL_MODE), MAKE_SUB_ALIAS and MAKE_SUB_ALIAS_PAIR (were SET_DESCRIPTOR and GET_DESCRIPTOR), HIGHEST_ALIAS_END (was COUNT_FREE_SELECTORS); a later review renamed REFLECT_IRQ and REFLECT_IRQ_IRET (were NOTIFY_SELECTOR and SET_TASK_STACK_1: request 0Bh calls an interrupt's real-mode vector), ADD_MEMORY_REGION (FIND_MEMORY_BLOCK), JOIN_FREE_BLOCKS (MEMORY_TABLE_INIT), MEMORY_TABLE_ERROR (RESIZE_LINEAR_1), ADD_DOS_BLOCK_REGION (FREE_DOS_BUFFER), SET_REGION_ORDER (MEMORY_TOTALS), INT21_49_FREE_SEGMENT and INT21_92_FREE_SEGMENT_DX (SEGMENT_TO_DESCRIPTOR and _DX), FREE_DOS_BLOCK (FREE_SELECTOR_NOTIFY), SET_TASK_REAL_PSP and BUILD_TASK_PSP (UPDATE_CURSOR and UPDATE_SCREEN), CREATE_REAL_PSP, FREE_REAL_PSP and FREE_TASK_REAL_PSP (NOTIFY_TASK, FREE_VIDEO_NOTIFY, FREE_TASK_VIDEO), ALLOC_SELECTOR_POOL (ALLOC_VIDEO_SELECTOR), SELECTOR_SEGMENT (SELECTOR_BASE), SET_WINDOW_BASE and ADVANCE_WINDOW (SET_GDT_BASE, GDT_ALIAS_ADDRESS), CLEAR_LINEAR (MAP_GDT_REGION), SET_DRIVER_JUMP (SET_REAL_VECTOR), SWITCH_TO_DRIVER (CALL_REAL_INTERRUPT), CLEAR_VECTOR_THUNKS and REFLECT_FAULT_TO_THUNK (CLEAR_HANDLE_TABLE and _1), INT21_4B_RUN_CHILD (IS_CODE_SELECTOR_1), and in the driver SVC_READ_MAPPED and SVC_WRITE_MAPPED (SVC_GET_FIELD, SVC_PUT_FIELD) and UNHOOK_INT67 (HOOK_INT67); the driver's REQUEST_TABLE entries from 2Bh on are request 4's functions, called by REQUEST_04; PK_SPARE is PK_BP. Segments have descriptive names (KHEAD, KIDT, KDATA, KSTUBS, KCODE, KBSS; DRV_CODE, DRV_DATA, COMM_SEG, DRV_START, MACHINE_DB_SEG and so on). Each line still carries its image address (`;@nnnnn`). |

## Findings

Bugs in the original, found while naming it (each is commented at its address; addresses are image addresses, `;@nnnnn`):

- 09D6E (FCB_RANDOM_BLOCK_WRITE, chunked path): `pop cx` takes the ES pushed just before, so each chunk copies 28h bytes (the selector's value) from the DTA instead of the chunk's byte count (RBW_CHUNK_BYTES is set but never read).
- 09B6F, 09CF5 (FCB random block read and write, the paths over 4K): SI is reloaded from FR_DX without skipping an extended FCB's 7-byte header, so the record size is read from the wrong field (and `idiv` faults if it is 0).
- 03CF4 (ALLOC_MEMORY) and 03D70 (ALLOC_DOS_MEMORY): the LDT index is pushed again as MAKE_SELECTOR's MS_BIG, so a segment at an odd index gets the 386 default size bit.
- 03F86 (INT21_E7) and 0411B (MAKE_SUB_ALIAS_PAIR): RETURN_ZERO_AX clears carry, so the `jae` always jumps and error 1Ch is never returned.
- 06C02 (INT 21h large reads and writes through a DOS block): the byte count is passed to DOS function 48h as a paragraph count, so the block asked for is 16 times too big (FFFFh fails, then the largest block is taken), and the paragraph count is then used as each piece's byte count.
- 0546B (INT21_E4): `ja` instead of `jae` lets AL 4 through, which jumps through the routine's own first word (5E8Bh).
- 03BF5 (RESIZE_SEGMENT, DOS memory path): ES is still the communication area, so the new size is stored into it and DESCRIPTOR_CHAIN then reads the pair link from it.
- 0A19A (SELECTOR_KINDS) and 0584A (IS_INSTRUCTION_PREFIX): 34h and 35h (xor opcodes) are skipped as prefixes; 64h and 65h, the FS and GS prefixes, were probably meant.
- M2 02244 (SVC_DOS_CALL): `pop di` restores the block's offset over the DI the DOS call returned, so the block's RB_DI gets the block's own offset.
- M2 01C81, 01F9A (FIND_SLOT_BY_NAME, ALLOC_SLOT): the loops run while the count is not above 20h, 33 slots, the last at 1C40h over LOAD_SLOT_FILE's EXE header buffer. CLOSE_OWNER_SLOTS (01CF8) has the same `jg` test.
- M2 01CF0 (CLOSE_OWNER_SLOTS): the slot counter AX is not cleared. Its only caller (REQUEST_20 function 2) leaves PK_FUNCTION, 2, in it, so the loop looks at slots 0 to 30 and CLOSE_SLOT closes slot n+2 for a match at slot n. A match at slot 30 closes "slot 32", which lies on LOAD_SLOT_FILE's buffer, and slot 31 is never looked at.
- 034F5 (INT21_49_FREE_SEGMENT), loop at 03518: the search of the task's reserved-selector list never advances BX, so freeing a reserved selector that is not in the list's first word loops for ever.
- 0B5FA (TAKE_ANSWER): on an empty answer queue a `popf` with no `pushf` pops one word more than was pushed, so the routine returns through the caller's pushed DI.
- 0BBC3 (TRACE_CHAR): the wrap limit KD_TRACE_SCREEN_END is read after DS has been loaded with the screen's selector, so it comes from screen memory.

Checked and not bugs: CREATE_TASK (077CA) fills the new TSS by loading TR with it and jumping to it, so the jump saves the registers into it and goes on as the new task; BASE_REQUEST_1C (0835B) writes 5C4h for T_SP0, which every task has (ALLOC_TSS through SET_TASK_STACK, its only caller); SELECTOR_KINDS (0A242) changes CS only from the other selector and the data registers only from this one, which is all the exchange of two descriptors with the same base and size needs.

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
