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
| Source | the driver [src/driver/M0..M4.ASM](src/driver/), the kernel [src/kernel/KERNEL.ASM](src/kernel/KERNEL.ASM) and what they share, [src/include/](src/include/). Every routine has a name and a comment, jump targets inside a routine are `@@n` locals, and data is reached by name. Some instructions are written as bytes with the instruction as a comment: those TASM 2.51 encodes another way (word immediates it would shorten, the 386 instructions under `.286p`), far jumps and calls to absolute selectors, self-patched far calls, and a few unreached jumps |

## Findings

Bugs in the original, found while naming it (each is commented in the source; `NAME (*n)` is the instruction marked `; (*n)` in the routine NAME):

- FCB_RANDOM_BLOCK_WRITE (*1), chunked path: `pop cx` takes the ES pushed just before, so each chunk copies 28h bytes (the selector's value) from the DTA instead of the chunk's byte count (RBW_CHUNK_BYTES is set but never read).
- INT21_27_RANDOM_BLOCK_READ (*1), FCB_RANDOM_BLOCK_WRITE (*2) (FCB random block read and write, the paths over 4K): SI is reloaded from FR_DX without skipping an extended FCB's 7-byte header, so the record size is read from the wrong field (and `idiv` faults if it is 0).
- ALLOC_DOS_BLOCK (*1) and SELECTOR_FOR_LINEAR (*2): the LDT index is pushed again as MAKE_SELECTOR's MS_BIG, so a segment at an odd index gets the 386 default size bit.
- INT21_E7 (*1) and MAKE_SUB_ALIAS_PAIR (*2): RETURN_ZERO_AX clears carry, so the `jae` always jumps and error 1Ch is never returned.
- INT21_3F_READ (*1) (INT 21h large reads and writes through a DOS block): the byte count is passed to DOS function 48h as a paragraph count, so the block asked for is 16 times too big (FFFFh fails, then the largest block is taken), and the paragraph count is then used as each piece's byte count.
- INT21_E4 (*2): `ja` instead of `jae` lets AL 4 through, which jumps through the routine's own first word (5E8Bh).
- RESIZE_SEGMENT (*2), DOS memory path: ES is still the communication area, so the new size is stored into it and SYNC_PAIR_DESCRIPTOR then reads the pair link from it.
- FIX_SELECTOR_FAULT (*1) and IS_INSTRUCTION_PREFIX (*1): 34h and 35h (xor opcodes) are skipped as prefixes; 64h and 65h, the FS and GS prefixes, were probably meant.
- SVC_CALL_PM_CALLBACK (*1): `pop di` restores the block's offset over the DI the callback returned, so the block's RB_DI gets the block's own offset.
- SLOT_ADDRESS (*1), ALLOC_SLOT (*1) (FIND_SLOT_BY_NAME, ALLOC_SLOT): the loops run while the count is not above 20h, 33 slots, the last at 1C40h over LOAD_SLOT_FILE's EXE header buffer. CLOSE_OWNER_SLOTS (*1) has the same `jg` test.
- CLOSE_OWNER_SLOTS: the slot counter AX is not cleared. Its only caller (SERVE_REAL_PSP function 2) leaves PK_FUNCTION, 2, in it, so the loop looks at slots 0 to 30 and CLOSE_SLOT closes slot n+2 for a match at slot n. A match at slot 30 closes "slot 32", which lies on LOAD_SLOT_FILE's buffer, and slot 31 is never looked at.
- INT21_49_FREE_SEGMENT, loop at INT21_49_FREE_SEGMENT (*1): the search of the task's reserved-selector list never advances BX, so freeing a reserved selector that is not in the list's first word loops for ever.
- TAKE_ANSWER (*1): on an empty answer queue a `popf` with no `pushf` pops one word more than was pushed, so the routine returns through the caller's pushed DI.
- TRACE_CHAR (*1): the wrap limit KD_TRACE_SCREEN_END is read after DS has been loaded with the screen's selector, so it comes from screen memory.
- LINK_DRIVER_DEVICE (*1), the DEVICE option: NUL's link is pointed at DRV_CODE:0000, the EMMXXXX0 pseudo-header (strategy and interrupt 0, its link SAVED_INT67), not at the AIA_OS header at DRV_CODE:50h, so the rest of DOS's device chain, AIA_OS included, is cut off.
- FIND_RESIDENT_KERNEL (*1): after AIA_OS was opened, a reply without the signature returns carry with the handle left open.
- DEVICE_IOCTL_OUTPUT (*1): an unknown subfunction gives status 010Ch without the error bit, so DOS reports success. DEVICE_READ (*1): the count is not clipped to BANNER's end, so a read across it copies the driver's code. BIND_KERNEL (*1): it always returns with carry clear, so M1's failure path at start (*2) never runs. OPEN_OWN_FILE (*1): a pop es without a push returns past call @@1 (harmless).
- SVC_ENTRY (*1): `ja` instead of `jae` lets function 26h through, which jumps through SVC_ENTRY's own code bytes (as INT21_E4 (*2) does).
- SVC_SELECTOR_TO_LINEAR (*1): `jne` tests ZF where SELECTOR_TO_LINEAR reports with carry; ZF is left by its `adc`, so every linear address below 10000h is returned as 0.
- SVC_RUN_TASK (*2): with EXIT_CLEANUP_FLAG set, a single step (mode 3), a bad handle or a mode 0 stop below 100h also gives back the VCPI, XMS and INT 15h hooks while the program is still loaded.
- SVC_NAME_ADD_2 (*1): the fourth name service sends function 0 (add) like the first, so the kernel's delete (function 3) is never asked for.
- SELECT_PACKET (*1) and GET_PACKET (*1): the wrap test `cmp bl, cl` compares with the falling time-out count in CX, not the limit, so the search runs past the busy table and can take a byte and a PACKET_ADDRESSES entry beyond it.
- COPY_ENVIRONMENT: the copy ignores CX, so SVC_EXEC's 1000h-byte truncation does nothing and a large environment runs past the shared buffer (whose size is measured from DOS's current PSP's environment, not the one copied).
- WAIT_FOR_KERNEL (*1), the client callback: DX, never set there, is pushed as a far pointer's offset; the BX computed at WAIT_FOR_KERNEL (*2) was probably meant.
- VCPI_START_KERNEL (*1): `shl ebx, 4` without `xor ebx, ebx` first (the three other copies have it), so EBX's high word from the VCPI server goes into the GDTR address (latent). TRACE_MESSAGE (*1): a '$' inside a %s argument is replaced by 0 for good.
- INT05_BOUND_OR_PRTSC (*1), BOUND path: AX is pushed twice before SAVE_TASK_STATE, which takes one word, so the saved IP, CS and flags are each one word off.
- INT10_BAD_FUNCTION: INT 10h AH 14h to 19h drops two return words, so VIDEO_INT_EXIT pops every register one place off (ES gets the caller's AX). VIDEO_CALL_UNSUPPORTED: DS is left as SEL_KERNEL_DATA on every failed video call.
- INT21_26_CREATE_PSP (*1), INT21_50_SET_PSP (*1) (INT21_26_CREATE_PSP, INT21_50_SET_PSP): they jump to INT21_UNSUPPORTED with DS, ES and BX (or DS) still pushed, so when it returns (carry mode, the default) its `ret` goes through the pushed word. FR_KIND is always 1, so every call takes this path.
- FIND_NAME_ENTRY (*2): a match is taken from CX 0 after `repe cmpsb`, which is also so when only the last byte differs, so a name matches any entry it is a prefix of.
- MOVE_MEMORY_BLOCK: both the moved header and the free header after it keep the used block's signature (MOVE_MEMORY_BLOCK (*3)); when it was its region's last ('S'), the walkers stop at the moved block and the free block after it is lost.
- SELECTOR_FOR_LINEAR (*1): with no free LDT entry `add sp, 8` drops four words where two were pushed.
- ALIAS_TASK_LDT (*1) and ALIAS_TASK_TABLES (*1): ALLOC_ONE_SELECTOR's carry is not tested; with the LDT full, GDT entry 28h (the communication area) or the SEG_INFO alias is rewritten.
- ALLOC_SELECTOR_PAIR (*1): an odd pair can be returned (free 3, 4, used 5, free 6 to 8 gives 7).
- FREE_SELECTOR (*1): freeing a pair through its code half does not free its aliases (AX stays the code index while the aliases name the data half).
- SET_SELECTOR_ATTRIBUTES (*1): `jle` lets index 1000h pass, and the SEG_INFO read at SET_SELECTOR_ATTRIBUTES (*2) faults past the table (INT21_ED uses `jb`).
- SET_ALIAS_BASE (*1): the fit test takes AX:BX as an offset in the parent, the move as a linear base; and @@36 shifts SI right by 3 (INT21_ED (*1)) for a descriptor with aliases without shifting it back, so the wrong descriptor is patched.
- INT21_EA (*1): the `div` overflows when the segment would take 10000h or more pieces of the step.
- ALLOC_TASK_SELECTOR (*1): when all 20h ring selectors are present the search loops for ever.
- INT21_FUNC_5E_HANDLER (*2), AL 3: the setup string is copied to DS:DI, not ES:DI (FR_ES is never loaded); for AL 1 and 4 and up PK_FUNCTION is never set.
- INT21_60_TRUENAME (*3): a root current directory gives "C:\\NAME" (INT21_60_TRUENAME (*1)), and "X:name" uses the default drive's current directory (DL 0 at INT21_60_TRUENAME (*2)).
- CREATE_TASK (*2): when ALLOC_TASK_LDT fails, the task block and GDT entries ALLOC_TSS took are not given back.
- FREE_RESERVED_SELECTORS (*1): FREE_SEGMENT_PAGES does not keep BX or SI, so after the first nonzero entry the loop goes on from a wrong place.
- CLEAR_EXCEPTION_OWNER (*1): the owner is compared through ES (the communication area) while the table is in DS, and DESTROY_TASK calls it with AX 0, so a dying task's handlers are not removed.
- MOUSE_CALL_WITH_BUFFER (*1): the byte count replaces PK_CX, which the driver loads as CX for INT 33h, so function 9 always gets hot spot 40h and function 12h loses CX. MOUSE_SET_EVENT_HANDLER (*2): the old handler offset is lost, so function 14h returns the old selector with the real-mode handler's offset.
- INT13_DISK_HANDLER (*1): `ja` instead of `jae` lets AH 18h call through the handler's own first word. INT13_READ_SECTORS (*1), INT13_READ_SECTORS (*2): `div cx` keeps the caller's DX as its high word, and SI is not reset for each chunk. DISK_WRITE_SECTORS (*1): the whole AX (AH 3) is compared with 8, so every write traces 2Fh and aborts.

Checked and not bugs: CREATE_TASK (*1) fills the new TSS by loading TR with it and jumping to it, so the jump saves the registers into it and goes on as the new task; KSERVE_END_TASK (*1) writes at 5C4h, the T_SP0 ALLOC_TSS gives every task (right unless 1Ch arrives while TASK_ENTRY_SAVE has lowered T_SP0 for a call into the task, which is not settled); FIX_SELECTOR_FAULT (*2) changes CS only from the other selector and the data registers only from this one, which is all the exchange of two descriptors with the same base and size needs.

## Building

Install Borland C++ 2.0 and Turbo C 2.01 with `scripts/setup-toolchains.py`
([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make check` (or `../../.venv/bin/python
tools/build.py`).

## Reading the source

- The includes in [src/include/](src/include/) hold what the modules share. COMMAREA.INC has the
  communication area and the packets the driver and the kernel send each other, with the number of
  each request (RQ_*, KRQ_*, DF_*); PARAMS.INC the parameter block and the kinds of option;
  MESSAGES.INC the numbers of the trace messages. tools/build.py gives them all to TASM.
- To follow a DOS call of a program: INT21_PM_HANDLER and INT21_DISPATCH in KERNEL.ASM, a handler
  from INT21_TABLE, a packet with RQ_DOS_CALL and a DF_* function, then in M2.ASM WAIT_FOR_KERNEL,
  SERVE_DOS_CALL and the SERVE_DOS_* routine that the function picks.
- An instruction a comment speaks of is marked at its line: `; (*2)` is the second mark in its
  routine, and other routines write `NAME (*2)`.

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

[tools/gen/](tools/gen/) has the specs of the generated draft that the source began as, for
[../tools/genloop.py](../tools/genloop.py). They are kept for the record: the source no longer equals
the draft.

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
more were found later and are now labels: the kernel's re-entry offset in KERNEL_SELECTORS
(`dw 34C6h`, now KERNEL_REENTRY, found by running a padded build: a pad in KCODE before it hangs
the install), the driver's real mode interrupt reflectors (`add dx, 2C40h` and `sub bx, 2C44h`,
now REFLECTORS), the `AIA=` name STARTUP_CHECKS looks for (`mov si, 510h`, now AIA_ENV_NAME
in M1), and in M2 the four places where a request's interrupt number is patched into an `int`
(`cs:[3BD1h]` and others, now INTERRUPT_ONLY_INT+1 and so on), the stubs' jumps through
KERNEL_FAR_ENTRY (`cs:[35Bh]`) and the saved INT 2Fh vector (written as 120 bytes after another
variable).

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
