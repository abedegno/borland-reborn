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
| Source | the driver [src/driver/M0..M4.ASM](src/driver/) and the kernel [src/kernel/KERNEL.ASM](src/kernel/KERNEL.ASM), begun as a generated draft and now named and commented throughout: every routine has a name and a comment, jump targets inside a routine are `@@n` locals, and every absolute data reference is named (the communication area by `COMM_*` equates, the same in every module). The code the draft had left as bytes is decoded where TASM 2.51 encodes it identically: the kernel's INT 21h extension handlers and the other routines reached only through dispatch tables (INT21_E4 and its table, the packet-passing DOS functions, BUG_PRINT/BUGINF/BUGCHECK/BUGHALT), the driver's request handlers (REQUEST_13 to REQUEST_47, the mouse functions of REQUEST_21 and MOUSE_EVENT_HANDLER), its DOS device driver (DRIVER_HEADER is an `EMMXXXX0` character device: DEVICE_STRATEGY, DEVICE_INTERRUPT and DEVICE_COMMANDS, whose read command gives the banner), INT67_HOOK, INT2F_HOOK, SVC_ENTRY (the far service entry), the trace file routines, and FIRST_CALL in M1; forward `jmp short`+`nop` pairs are written as TASM writes a forward `jmp`. Still bytes, each with the instruction as a comment: the instructions TASM 2.51 encodes another way (word immediates it would shorten, the 386 instructions under `.286p`), far jumps and calls to absolute selectors, self-patched far calls, and a few unreached jumps. The kernel's data (KDATA) and the driver's tables are laid out as labelled fields, M1's \CONFIG.286 option names and table (CONFIG_KEYWORDS, CONFIG_OPTIONS) and M4's machine database (MACHINE_DB: 377 records keyed by a BIOS ROM checksum, written with the `MDB` macro) included. The records are STRUCs or equates: `REG_FRAME` (FR_*), `PACKET` (PK_*), `DESCRIPTOR`, `IDT_GATE`, `TASK_BLOCK`, `MEMBLK`, `YO_HEADER` (its start-up registers YO_DS to YO_EIP), the BIOS and video interrupt frames (`BIOS_FRAME`, `VIDEO_FRAME`, IRET_*), the far services' arguments (SVC_ARG*), the TRACE_MESSAGE idiom (TM_*), the kernel's `SEG_INFO` (SG_*: the task's second descriptor table, its own record of each LDT segment: in-use, alias and DOS-memory bits, the allocated size, the data/code pair link), `NAME_ENTRY` (NE_*, the table of named values), `TASK_FRAME` (TF_*, the register frame CALL_TASK_HANDLER builds on a task's stack), the driver's `MODULE_SLOT` (SL_*, the 32 module slots at 1920h, MODULE_SLOTS), `INT_REGS` (RB_*, REQUEST_43's and SVC_CALL_PM_CALLBACK's register block), `DRIVER_ANSWER` (DA_*, the 'IABH' record of the IOCTL output (write) and INT 2Fh FBA1h), `DEVICE_REQ` (RH_*, the DOS request header), `DEVICE_HEADER` (DH_*), `MACHINE_RECORD` (MR_*, a MACHINE_DB record), `CONFIG_OPTION` (CO_*) and the parameter block's offsets (PB_*), and per-routine equates for the arguments and locals of every routine with a BP frame of its own (no raw `[bp+N]` is left); the `[si/di/bx+N]` references are named too (the parameter block's kernel fields PB_KERNEL_* that LOAD_KERNEL fills, MEM_REGION_TABLE's halves RG_*, VECTOR_THUNKS' fields VT_*, far pointers and doublewords FAR_PTR and DD_HI, the 'MICROSOFT' memory table DRIVER_INIT reads MSR_*, the AIA_OS header's DH_AIA_SIGNATURE, TRACE_MESSAGE's TMSG_TEXT_OFS, the far jump RESET_PATCHED_BIOS writes FJ_*), but for 9 that are characters of a string (FIND_NUL_DEVICE's "NUL", INT21_60_TRUENAME's drive colon, the digits PRINT_HEX builds on the stack), a record of the unreached UNUSED_SET_DOS_PSP, or unreached code bytes. Routines whose first names misled are renamed from what they do (the old name is kept in their comment): LARGEST_FREE_BLOCK and its family (were GDT_ENTRY_*), SPLIT_MEMORY_BLOCK, JOIN_NEXT_FREE_BLOCK, MOVE_MEMORY_BLOCK, REBASE_DESCRIPTORS, MAKE_DATA_CODE_PAIR (was CALL_REAL_MODE), MAKE_SUB_ALIAS and MAKE_SUB_ALIAS_PAIR (were SET_DESCRIPTOR and GET_DESCRIPTOR), HIGHEST_ALIAS_END (was COUNT_FREE_SELECTORS); a later review renamed REFLECT_IRQ and REFLECT_IRQ_IRET (were NOTIFY_SELECTOR and SET_TASK_STACK_1: request 0Bh calls an interrupt's real-mode vector), ADD_MEMORY_REGION (FIND_MEMORY_BLOCK), JOIN_FREE_BLOCKS (MEMORY_TABLE_INIT), MEMORY_TABLE_ERROR (RESIZE_LINEAR_1), ADD_DOS_BLOCK_REGION (FREE_DOS_BUFFER), SET_REGION_ORDER (MEMORY_TOTALS), INT21_49_FREE_SEGMENT and INT21_92_FREE_SEGMENT_DX (SEGMENT_TO_DESCRIPTOR and _DX), FREE_DOS_BLOCK (FREE_SELECTOR_NOTIFY), SET_TASK_REAL_PSP and BUILD_TASK_PSP (UPDATE_CURSOR and UPDATE_SCREEN), CREATE_REAL_PSP, FREE_REAL_PSP and FREE_TASK_REAL_PSP (NOTIFY_TASK, FREE_VIDEO_NOTIFY, FREE_TASK_VIDEO), ALLOC_SELECTOR_POOL (ALLOC_VIDEO_SELECTOR), SELECTOR_SEGMENT (SELECTOR_BASE), SET_WINDOW_BASE and ADVANCE_WINDOW (SET_GDT_BASE, GDT_ALIAS_ADDRESS), CLEAR_LINEAR (MAP_GDT_REGION), SET_DRIVER_JUMP (SET_REAL_VECTOR), SWITCH_TO_DRIVER (CALL_REAL_INTERRUPT), CLEAR_VECTOR_THUNKS and REFLECT_FAULT_TO_THUNK (CLEAR_HANDLE_TABLE and _1), INT21_4B_RUN_CHILD (IS_CODE_SELECTOR_1), and in the driver SVC_READ_MAPPED and SVC_WRITE_MAPPED (SVC_GET_FIELD, SVC_PUT_FIELD) and UNHOOK_INT67 (HOOK_INT67); the driver's REQUEST_TABLE entries from 2Bh on are request 4's functions, called by REQUEST_04; PK_SPARE is PK_BP. A review of every remaining routine then renamed, in the kernel: SET_TASK_DTA (CHECK_TASK_SEGMENT), INT21_58_63_IGNORE (INT21_58_63_PASS_AX), INT21_UNSUPPORTED (DOS_INT21_1), SEND_FAIL_ON_CRITICAL (MARK_CRITICAL), INT21_F2_CASE_MAP (INT21_F2), PORT_IO_INT_HANDLER (INTERRUPT_PACKET_0F_HANDLER), REMOVE_TASK_MOUSE_HANDLER (FLUSH_PENDING_REQUEST), CONTINUE_IN_KERNEL_TASK (CALLBACK_ENTRY), BASE_REQ_1D_PROGRAM_COUNT (REQUEST_0B_PROGRAM_COUNT), BASE_REQ_22_CALL_HANDLER (REQUEST_10_SWITCH_TASK), INSTALL_INT68_GATES (SAVE_REGISTER_BLOCK), INT21_E5 (SUBFUNCTION_DISPATCH), SET_COMPACT_ALLOWED and COMPACT_ALLOWED (SET_CURRENT_TASK, CURRENT_TASK_WORD), COMPACT_IF_ALLOWED and COMPACT_MEMORY (FREE_PENDING_IF_ANY, FREE_PENDING_BLOCKS), JOIN_LOCK and JOIN_LOCK_COUNT (PAGING_LOCK, PAGING_LOCK_COUNT), NAME_TABLE_PACKET_SERVICE (NAMED_SLOT_PACKET_SERVICE), ALIAS_TASK_LDT and ALIAS_TASK_TABLES (ALIAS_CODE_TO_DATA, ALIAS_DATA_TO_CODE), SYNC_PAIR_DESCRIPTOR (DESCRIPTOR_CHAIN), RESIZE_SEGMENT_PARAS (MAP_PHYSICAL), ALLOC_DOS_SEGMENT and ALLOC_DOS_BLOCK (ALLOC_SEGMENT, ALLOC_MEMORY), SELECTOR_FOR_LINEAR (ALLOC_DOS_MEMORY), ALLOC_LINEAR_SEGMENT (ALLOC_SEGMENT_2), ALLOC_LINEAR_ROUNDED (ALLOC_PAGES), INT0C_IRQ4_OR_FAULT (INT0C_STACK_FAULT_HANDLER), SET_DESCRIPTOR_LIMIT and _BODY (ROUND_SIZE, ROUND_SIZE_BODY), RETURN_ERROR_8 (ERROR_BAD_SELECTOR), LOAD_PROGRAM (START_REQUEST), IDENTIFY_PROGRAM (LOAD_YO_PROGRAM), LOAD_PX_IMAGE, LOAD_XX_IMAGE, LOAD_YO_IMAGE and LOAD_MEMORY_IMAGE (EXEC_PROGRAM to _4), LOAD_PX_TASK, LOAD_YO_TASK, LOAD_MEMORY_TASK and LOAD_XX_TASK (SVC_CALL_THEN_STATUS to _4), READ_LINEAR_BLOCK and WRITE_LINEAR_BLOCK (READ_BLOCK_SMALL, WRITE_BLOCK_SMALL), UNHOOK_DRIVER_VECTORS and HOOK_DRIVER_VECTORS (SET_BREAK_ON, SET_BREAK_OFF: request 1Fh has nothing to do with Ctrl-Break), SAME_BASE_AND_SIZE (CHECK_TWO_SELECTORS), ADD_EXT_MEMORY_REGION (GDT_INIT), COPY_LINEAR_TO_REAL and COPY_REAL_TO_LINEAR (EXCEPTION_FRAME, _2), READ_PROGRAM_HEADER (EXEC_OVERLAY), OPEN_PROGRAM_FILE (UPPERCASE_NAME), SET_DOS_PSP and UNUSED_SET_DOS_PSP (NOTIFY_PSP, UNUSED_NOTIFY_PSP), FIX_SELECTOR_FAULT and FIX_SELECTOR_FAULT_ON (SELECTOR_KINDS, SELECTOR_KINDS_ON), CALL_TASK_HANDLER (SWITCH_TO_TASK), TASK_RESERVED_SELS (TASK_DOS_BLOCKS), PSP_COMMAND_TAIL (COMM_COMMAND_TAIL: the communication area holds a word count at 7Fh; 80h is the PSP's length byte); in the driver: LINK_DRIVER_DEVICE, UNLINK_DRIVER_DEVICE and REMOVE_RESIDENT_KERNEL (SAVE_DEVICE_LINK, FIND_DRIVER_IN_CHAIN, KERNEL_DEVICE_IOCTL), SYNC_FRAME_PAGE_TABLE (SWITCH_STACK), DEVICE_IOCTL_OUTPUT (DEVICE_IOCTL_IN: DOS 4403h is device command 0Ch, IOCTL output), PREPARE_REMOVE (FILL_KERNEL_INFO), LOAD_EXE_AT, LOAD_EXE_IMAGE, READ_BIND_RECORD and LOAD_KERNEL_IMAGE (SEEK_READ_HEADER, EXE_IMAGE_SIZE, READ_EXE_HEADER, SEEK_KERNEL_IMAGE), KERNEL_CALL_nn_STUB for the twelve KERNEL_FUNC_nn_STUB and KERNEL_REQUEST_nn_STUB, CALL_PM_CALLBACK and SVC_CALL_PM_CALLBACK (SEND_DOS_REQUEST, SVC_DOS_CALL: request 22h goes to the kernel, not to DOS), RESUME_TASK, STEP_TASK and END_TASK (BASE_REQUEST, BASE_REQUEST_REPEAT, BASE_REQUEST_2), SVC_RUN_TASK (SVC_TERMINATE), SVC_STEP_TASK (SVC_FREE_HANDLE), SVC_READ_DESCRIPTOR (SVC_READ_BLOCK), SVC_SET_INT16_HOOK (SVC_SET_TARGET), SVC_GET_VALUE_2, SVC_SET_VALUE_2, SVC_GET_VALUE and SVC_SET_VALUE (SVC_READ_BYTES, _2, SVC_WRITE_BYTES, _2), SVC_GET_GDT_ALIAS (SVC_GET_STATUS), SVC_GET_CLIENT_TSS (SVC_GET_FUNCTION), SVC_CHECK_HANDLE (SVC_HANDLE_INFO), SVC_SELECTOR_TO_LINEAR (SVC_SEND_PACKET), SVC_NAME_ADD, SVC_NAME_SET_VALUE, SVC_NAME_GET_VALUE and SVC_NAME_ADD_2 (SVC_FILE_OP_0 to _3), START_NAME_REQUEST (START_FILE_REQUEST), WAIT_FOR_KERNEL (WAIT_FOR_BASE: in this program the base is the driver), REQUEST_43_INT (CALL_INT7F), UNEXPECTED_PACKET_HOOK (PACKET_TABLE_END), TRACE_HEX_WORD and TRACE_HEX_DIGIT (PRINT_HEX_WORD_SPACE, PRINT_HEX_DIGIT), STARTUP_CHECKS (CHECK_VCACHE), READ_DESCRIPTOR (MAP_LINEAR), SELECTOR_TO_LINEAR (LINEAR_TO_BUFFER), READ_TASK_MEMORY and WRITE_TASK_MEMORY (READ_LINEAR, WRITE_LINEAR), SEND_TASK_REQUEST (SEND_SIMPLE_REQUEST), VCPI_REENTER_KERNEL (PROTECTED_ENTRY), KBC_WRITE_OUTPUT_PORT (KBC_COMMAND), SET_COMM_ADDRESSES (BUILD_DESCRIPTORS), LOAD_REAL_IDT (LOAD_GDT), VCPI_LEAVE_PROTECTED (SHUTDOWN_RESET), RESET_PC98 (SHUTDOWN_RETURN), RESET_SHUTDOWN_0A, RESET_SHUTDOWN_09 and RESET_SHUTDOWN_09_ALT (SHUTDOWN_RESET_2 to _4), RESET_PATCHED_BIOS (CMOS_SHUTDOWN), VCPI_START_KERNEL (VCPI_PM_ENTRY) and VCPI_COPY_KERNEL (VCPI_PAGE_TABLES). Segments have descriptive names (KHEAD, KIDT, KDATA, KSTUBS, KCODE, KBSS; DRV_CODE, DRV_DATA, COMM_SEG, DRV_START, MACHINE_DB_SEG and so on). Each line still carries its image address (`;@nnnnn`). |

## Findings

Bugs in the original, found while naming it (each is commented at its address; addresses are image addresses, `;@nnnnn`):

- 09D6E (FCB_RANDOM_BLOCK_WRITE, chunked path): `pop cx` takes the ES pushed just before, so each chunk copies 28h bytes (the selector's value) from the DTA instead of the chunk's byte count (RBW_CHUNK_BYTES is set but never read).
- 09B6F, 09CF5 (FCB random block read and write, the paths over 4K): SI is reloaded from FR_DX without skipping an extended FCB's 7-byte header, so the record size is read from the wrong field (and `idiv` faults if it is 0).
- 03CF4 (ALLOC_DOS_BLOCK) and 03D70 (SELECTOR_FOR_LINEAR): the LDT index is pushed again as MAKE_SELECTOR's MS_BIG, so a segment at an odd index gets the 386 default size bit.
- 03F86 (INT21_E7) and 0411B (MAKE_SUB_ALIAS_PAIR): RETURN_ZERO_AX clears carry, so the `jae` always jumps and error 1Ch is never returned.
- 06C02 (INT 21h large reads and writes through a DOS block): the byte count is passed to DOS function 48h as a paragraph count, so the block asked for is 16 times too big (FFFFh fails, then the largest block is taken), and the paragraph count is then used as each piece's byte count.
- 0546B (INT21_E4): `ja` instead of `jae` lets AL 4 through, which jumps through the routine's own first word (5E8Bh).
- 03BF5 (RESIZE_SEGMENT, DOS memory path): ES is still the communication area, so the new size is stored into it and SYNC_PAIR_DESCRIPTOR then reads the pair link from it.
- 0A19A (FIX_SELECTOR_FAULT) and 0584A (IS_INSTRUCTION_PREFIX): 34h and 35h (xor opcodes) are skipped as prefixes; 64h and 65h, the FS and GS prefixes, were probably meant.
- M2 02244 (SVC_CALL_PM_CALLBACK): `pop di` restores the block's offset over the DI the callback returned, so the block's RB_DI gets the block's own offset.
- M2 01C81, 01F9A (FIND_SLOT_BY_NAME, ALLOC_SLOT): the loops run while the count is not above 20h, 33 slots, the last at 1C40h over LOAD_SLOT_FILE's EXE header buffer. CLOSE_OWNER_SLOTS (01CF8) has the same `jg` test.
- M2 01CF0 (CLOSE_OWNER_SLOTS): the slot counter AX is not cleared. Its only caller (REQUEST_20 function 2) leaves PK_FUNCTION, 2, in it, so the loop looks at slots 0 to 30 and CLOSE_SLOT closes slot n+2 for a match at slot n. A match at slot 30 closes "slot 32", which lies on LOAD_SLOT_FILE's buffer, and slot 31 is never looked at.
- 034F5 (INT21_49_FREE_SEGMENT), loop at 03518: the search of the task's reserved-selector list never advances BX, so freeing a reserved selector that is not in the list's first word loops for ever.
- 0B5FA (TAKE_ANSWER): on an empty answer queue a `popf` with no `pushf` pops one word more than was pushed, so the routine returns through the caller's pushed DI.
- 0BBC3 (TRACE_CHAR): the wrap limit KD_TRACE_SCREEN_END is read after DS has been loaded with the screen's selector, so it comes from screen memory.
- M1 0A2F1 (LINK_DRIVER_DEVICE, the DEVICE option): NUL's link is pointed at DRV_CODE:0000, the EMMXXXX0 pseudo-header (strategy and interrupt 0, its link SAVED_INT67), not at the AIA_OS header at DRV_CODE:50h, so the rest of DOS's device chain, AIA_OS included, is cut off.
- M1 0A292 (FIND_RESIDENT_KERNEL): after AIA_OS was opened, a reply without the signature returns carry with the handle left open.
- M2 0012A (DEVICE_IOCTL_OUTPUT): an unknown subfunction gives status 010Ch without the error bit, so DOS reports success. M2 0026A (DEVICE_READ): the count is not clipped to BANNER's end, so a read across it copies the driver's code. M2 0040A (BIND_KERNEL): it always returns with carry clear, so M1's failure path at 0A196 never runs. M2 00959 (OPEN_OWN_FILE): a pop es without a push returns past call @@1 (harmless).
- M2 00E9F (SVC_ENTRY): `ja` instead of `jae` lets function 26h through, which jumps through SVC_ENTRY's own code bytes (as INT21_E4 at 0546B).
- M2 02A60 (SVC_SELECTOR_TO_LINEAR): `jne` tests ZF where SELECTOR_TO_LINEAR reports with carry; ZF is left by its `adc`, so every linear address below 10000h is returned as 0.
- M2 02584 (SVC_RUN_TASK): with EXIT_CLEANUP_FLAG set, a single step (mode 3), a bad handle or a mode 0 stop below 100h also gives back the VCPI, XMS and INT 15h hooks while the program is still loaded.
- M2 02B4D (SVC_NAME_ADD_2): the fourth name service sends function 0 (add) like the first, so the kernel's delete (function 3) is never asked for.
- M2 044AC (SELECT_PACKET) and 0B6AB (GET_PACKET): the wrap test `cmp bl, cl` compares with the falling time-out count in CX, not the limit, so the search runs past the busy table and can take a byte and a PACKET_ADDRESSES entry beyond it.
- M2 02BC3 (COPY_ENVIRONMENT): the copy ignores CX, so SVC_EXEC's 1000h-byte truncation does nothing and a large environment runs past the shared buffer (whose size is measured from DOS's current PSP's environment, not the one copied).
- M2 037F9 (WAIT_FOR_KERNEL, the client callback): DX, never set there, is pushed as a far pointer's offset; the BX computed at 037E9 was probably meant.
- M3 0B76C (VCPI_START_KERNEL): `shl ebx, 4` without `xor ebx, ebx` first (the three other copies have it), so EBX's high word from the VCPI server goes into the GDTR address (latent). M3 04967 (TRACE_MESSAGE): a '$' inside a %s argument is replaced by 0 for good.
- 0634E (INT05_BOUND_OR_PRTSC, BOUND path): AX is pushed twice before SAVE_TASK_STATE, which takes one word, so the saved IP, CS and flags are each one word off.
- 05E24 (INT10_BAD_FUNCTION): INT 10h AH 14h to 19h drops two return words, so VIDEO_INT_EXIT pops every register one place off (ES gets the caller's AX). 05E25 (VIDEO_CALL_UNSUPPORTED): DS is left as SEL_KERNEL_DATA on every failed video call.
- 066E9, 06719 (INT21_26_CREATE_PSP, INT21_50_SET_PSP): they jump to INT21_UNSUPPORTED with DS, ES and BX (or DS) still pushed, so when it returns (carry mode, the default) its `ret` goes through the pushed word. FR_KIND is always 1, so every call takes this path.
- 027F7 (FIND_NAME_ENTRY): a match is taken from CX 0 after `repe cmpsb`, which is also so when only the last byte differs, so a name matches any entry it is a prefix of.
- 0313E (MOVE_MEMORY_BLOCK): both the moved header and the free header after it keep the used block's signature (031F8); when it was its region's last ('S'), the walkers stop at the moved block and the free block after it is lost.
- 03D4D (SELECTOR_FOR_LINEAR): with no free LDT entry `add sp, 8` drops four words where two were pushed.
- 03355 (ALIAS_TASK_LDT) and 033C8 (ALIAS_TASK_TABLES): ALLOC_ONE_SELECTOR's carry is not tested; with the LDT full, GDT entry 28h (the communication area) or the SEG_INFO alias is rewritten.
- 034E5 (ALLOC_SELECTOR_PAIR): an odd pair can be returned (free 3, 4, used 5, free 6 to 8 gives 7).
- 03617 (FREE_SELECTOR): freeing a pair through its code half does not free its aliases (AX stays the code index while the aliases name the data half).
- 0453E (SET_SELECTOR_ATTRIBUTES): `jle` lets index 1000h pass, and the SEG_INFO read at 04558 faults past the table (INT21_ED uses `jb`).
- 044C1 (SET_ALIAS_BASE): the fit test takes AX:BX as an offset in the parent, the move as a linear base; and @@36 shifts SI right by 3 (0443D) for a descriptor with aliases without shifting it back, so the wrong descriptor is patched.
- 041EF (INT21_EA): the `div` overflows when the segment would take 10000h or more pieces of the step.
- 056AD (ALLOC_TASK_SELECTOR): when all 20h ring selectors are present the search loops for ever.
- 0753E (INT21_FUNC_5E_HANDLER, AL 3): the setup string is copied to DS:DI, not ES:DI (FR_ES is never loaded); for AL 1 and 4 and up PK_FUNCTION is never set.
- 073E7 (INT21_60_TRUENAME): a root current directory gives "C:\\NAME" (07431), and "X:name" uses the default drive's current directory (DL 0 at 07420).
- 07795 (CREATE_TASK): when ALLOC_TASK_LDT fails, the task block and GDT entries ALLOC_TSS took are not given back.
- 07D81 (FREE_RESERVED_SELECTORS): FREE_SEGMENT_PAGES does not keep BX or SI, so after the first nonzero entry the loop goes on from a wrong place.
- 0A923 (CLEAR_EXCEPTION_OWNER): the owner is compared through ES (the communication area) while the table is in DS, and DESTROY_TASK calls it with AX 0, so a dying task's handlers are not removed.
- 0AFDC (MOUSE_CALL_WITH_BUFFER): the byte count replaces PK_CX, which the driver loads as CX for INT 33h, so function 9 always gets hot spot 40h and function 12h loses CX. 0B065 (MOUSE_SET_EVENT_HANDLER): the old handler offset is lost, so function 14h returns the old selector with the real-mode handler's offset.
- 0B21C (INT13_DISK_HANDLER): `ja` instead of `jae` lets AH 18h call through the handler's own first word. 0B316, 0B3B5 (INT13_READ_SECTORS): `div cx` keeps the caller's DX as its high word, and SI is not reset for each chunk. 0B3DF (DISK_WRITE_SECTORS): the whole AX (AH 3) is compared with 8, so every write traces 2Fh and aborts.

Checked and not bugs: CREATE_TASK (077CA) fills the new TSS by loading TR with it and jumping to it, so the jump saves the registers into it and goes on as the new task; BASE_REQUEST_1C (0835B) writes at 5C4h, the T_SP0 ALLOC_TSS gives every task (right unless 1Ch arrives while TASK_ENTRY_SAVE has lowered T_SP0 for a call into the task, which is not settled); FIX_SELECTOR_FAULT (0A242) changes CS only from the other selector and the data registers only from this one, which is all the exchange of two descriptors with the same base and size needs.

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

[tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). The source has started to move on from the generated draft (inline strings the generator read as code, forward jumps), so `../tools/genloop.py tools/gen/driver.py --check` (kernel.py: src/kernel/) no longer matches it; the specs are kept for the record. The names in tools/gen/driver_names.tsv and kernel_names.tsv were updated to the reviewed source's on 2026-12-11 (each address takes the label the source has at that `;@` address; the comments beside them are the draft's, with the names replaced), so a regenerated draft has today's names; it still does not equal the source.

## Changing the source

The source can be changed by any size and still link into a working layout, with the
exceptions below. Every code and data address in the driver and the kernel is written as a label,
or as a label plus an offset inside one record. The far pointers, far jumps and far calls the
original writes as bytes (`db 0EAh` or `db 9Ah`) are followed by `dw offset LABEL, selector`. The
strings written inline in the code have `equ $` labels. The return frames pushed as numbers are
`push offset LABEL`. M4's DRV_DATA labels each field and makes it public, and the other modules
use those labels through `extrn` (their own names for a field are equates to the labels). A field
of the parameter block is PARAM_BLOCK plus its offset in the kernel's KD_PARAMS, which is the
kernel's interface. The banner, DRV_STRINGS, MACHINE_DB and the communication area's size
(COMM_SEG_SIZE) are labelled in the same way.

Three jumps cannot be written in TASM 2.51 without changing their bytes, because TASM refuses a
near or short jump to a label in another segment. They stay as numbers, each with a comment:

- M3 `jmp near ptr $+65Ah` in ENTER_PROTECTED goes to PROTECTED_START in DRV_PM_CODE. It breaks
  when DRV_CODE grows or DRV_PM_CODE moves.
- M4 `jmp short $+0Bh` and `jmp short $+2` in FIND_MACHINE go to STACK_RETURN, the first byte of
  DRV_STACK. They break when MACHINE_DB_CODE changes size.

Five resume addresses in M3 (RESET_PC98, RESET_SHUTDOWN_0A, RESET_SHUTDOWN_09,
RESET_SHUTDOWN_09_ALT and RESET_PATCHED_BIOS) are written as the routine's label plus an
equate, such as `RESET_SHUTDOWN_09+RESET_09_RESUME_OFS`. Written with the label of the target,
they would be forward references, and TASM's fixups for those change the order of TLINK's
relocation table, so the file would differ even though the image does not. An `.errnz` at each
target stops the build when the code before the target changes size; the equate must then be
corrected. Any new label used before it is defined can cause the same change, so check the build
after each change.

Some places are fixed by an interface, not by layout: KCODE:0 is the kernel's entry (the driver
jumps to selector 20h offset 0), KDATA:0 holds KD_PARAMS, the AIA_OS device header must stay at
DRV_CODE:50h (DOS addresses it as (DRV_CODE+5):0), and the selectors, the GDT and IDT slots and
the communication area's layout are shared by the driver and the kernel. The kernel clears the
communication area with its own count (1764h words), which must be kept in step with
COMM_SEG_SIZE by hand.

How it was checked: the build stays byte-identical. Then, on a copy, pads of 1 to 13 bytes, of
16 bytes and of 301 bytes were put at 27 places (20 in the driver: DRV_CODE in each module's piece,
DRV_PM_CODE, DRV_DATA, DRV_STRINGS, DRV_BANNER, TMSG_TEXT_SEG, MACHINE_DB_SEG and DRV_START in
M1, M2 and M3; 7 in the kernel: KCODE, KSTUBS and KDATA). Each padded build links. Every byte in
which it differs from the unpadded build was accounted for as an address moved by the pads: a
segment value at a relocation, an offset into a segment, or a jump or call displacement (and
one forward `jmp` that TASM made a near jump). The relocation table has the same entries in the
same order. The only stale address it showed was the `$+65Ah` jump above. Built with the same pads, the
source before these changes differs from the changed source at 163 places in the driver and 13 in
the kernel: those are the addresses the old source left pointing at the old places. That
comparison cannot see an address written as a plain number, which is the same in both builds;
three were found later and are now labels: the kernel's re-entry offset in KERNEL_SELECTORS
(`dw 34C6h`, now KERNEL_REENTRY, found by running a padded build: a pad in KCODE before it hangs
the install), the driver's real mode interrupt reflectors (`add dx, 2C40h` and `sub bx, 2C44h`,
now REFLECTORS) and the `AIA=` name STARTUP_CHECKS looks for (`mov si, 510h`, now AIA_ENV_NAME
in M1).

`make padtest` ([tools/padtest.py](tools/padtest.py)) runs TKERNEL.EXE in DOSBox-X and in QEMU: Borland's,
ours, and three builds with 18 pads each (odd sizes, 16 bytes, about 300 bytes) at the end of
each module's piece of a segment and between routines, in DRV_CODE, DRV_PM_CODE, DRV_DATA,
DRV_STRINGS, TMSG_TEXT_SEG, DRV_BANNER, DRV_START, MACHINE_DB_SEG, KDATA, KSTUBS and KCODE.
DRV_CODE before the `$+65Ah` jump gets only multiples of 16 bytes (DRV_PM_CODE starts on a
paragraph, so the jump and its target move together), MACHINE_DB_CODE none. Each build installs
the kernel, is started again, removes it and is asked to remove it again, with DOSBox-X's EMS
on and off, and must print what Borland's prints. A fourth build with a pad between the `$+65Ah`
jump and its target must hang, and does (with the jump's number corrected, it runs). 

Then each build but the last runs real work in QEMU ([../tools/pmjobs.py](../tools/pmjobs.py)): BCCX
compiles seven C and C++ sources (debug information, optimization, three memory models, one file
with errors) and TLINKX links six programs (TASM's modules, a Windows program, a .COM file and
others), so the kernel creates and ends 13 tasks and serves their DOS, memory and disk requests.
All 34 objects, programs, maps and logs must be what Borland's TKERNEL gives. With Borland's,
BCCX's objects and TLINKX's programs must also be the real-mode BCC's and TLINK's (TASM's link
aside: TLINK reports fixup overflows there and TLINKX does not). DOSBox-X cannot run this: the
kernel switches tasks by a far jump to a 286 TSS (CREATE_TASK, JUMP_TO_TASK), at which it stops
("E_Exit: JMP Illegal descriptor type 1").

This found one more address written as a number: the PSP terminate address the driver gives an
ending program (03938, `3970h`, now PROCESS_ENDED). With a pad before it in DRV_CODE, the first
program under the kernel ran and every later one was refused ("TKERNEL.EXE is already in use").
Installing and removing the kernel never reaches it.

It needs DOSBox-X (or EXHUME_DOSBOX_X), QEMU, mtools and the FreeDOS boot floppy
([../../docs/SETUP.md](../../docs/SETUP.md)) besides what the build needs; `--no-workload` leaves
the QEMU part out. Work files go to build/padtest/. It takes about a minute.
