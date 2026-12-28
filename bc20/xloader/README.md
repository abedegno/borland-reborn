# bc20/xloader: Borland C++ 2.0's TLINKX, BCCX and BCX (loaders and protected-mode images), as source

Borland C++ 2.0 ships protected-mode versions of its linker and compiler for big jobs:
TLINKX and BCCX. Each one is two files. The `.EXE` is a real-mode DOS program, the loader,
and the `.OVY` is the protected-mode program it runs on TKERNEL.EXE (see
[../tkernel/](../tkernel/)). This project is all four files, and BCX.EXE, the loader of the
protected-mode IDE (its image, BCX.OVY, is not here). Their sources in
[src/](src/) rebuild them byte for byte: the loaders with Borland's tools alone, the `.OVY`
images with Borland's tools and our own YO writer.

## Status

| | |
|---|---|
| TLINKX.EXE | 31,568 bytes, SHA-256 `cbe244063f5ca3687b6e0235c7a79b8ed40a755ca995137b4af3dbc67a8c14f6`: **byte-identical** |
| BCCX.EXE | 32,850 bytes, SHA-256 `f23dd2a18f3273d0470536b2b0cc1d03b255575c621b350dee6742456cce36ac`: **byte-identical** |
| BCX.EXE | 33,918 bytes, SHA-256 `913811d854124b2ff184e923d2a13caf616cd8f30af770c12afbf7663a0d5eed`: **byte-identical** (see "BCX.EXE" below) |
| Source | `main` is C again, one file for all three programs: [src/MAIN.C](src/MAIN.C) (BCCX's with `-DBCCX`, BCX's with `-DBCX`). The rest is four TASM modules per program in [src/tlinkx/](src/tlinkx/) and [src/bccx/](src/bccx/), with a comment on each routine. The data the code reaches is named: the server's data segment (S2F4, S32C in BCCX) and the debugger's vector hooks (S686) as labelled fields, the kernel stubs' state (KERNEL_STATE, with the names of TKERNEL.EXE's driver, which has the same block) and the data of `_LOAD_PROGRAM`, MAIN.C's and C0's variables by their C names (`extrn`, through DGROUP), and the register packets, the task's state, breakpoints and other records as STRUCs or equates. Each line carries its image address (`;@nnnnn`). All the code is instructions, the routines the generator did not reach too (the debugger's code walker and breakpoint handling, the server functions 1100h..1106h, the request stubs nothing calls, the EMS and extended-memory routines); the only instructions left as `db` are two `mov dx, S686`, where TASM pads the forward segment reference with a NOP. The other bytes are data: messages, tables, padding. BCCX's modules are TLINKX's at other addresses, with the same module boundaries; BCX is built from BCCX's modules and one of its own. |
| TLINKX.OVY | 136,772 bytes, SHA-256 `2a7922547c0abdcf82e627cd3728f09ccc3176390bb8014bfcf0b0f1d0563c6b`: **byte-identical**, its C built from source (tlink's demangler and run-time routines, [tlpm/](tlpm/)'s heap) with the assembler left, with our YO writer; the core (src/ovy/tlinkx/TLINKX.ASM) uses TLINK.EXE's names for its variables, record fields (STRUCs) and stack frames, and names its segments |
| BCCX.OVY | 502,676 bytes, SHA-256 `b94b4fae451d17fe8c3895dc3d40277d40b71bb3dcc8815ffb4e43074d2c0429`: **byte-identical**, built from C (bcc's sources and [pm/](pm/)) and the assembler left, with our YO writer |
| The `.OVY` sources | a thinner draft than the loaders' (below): [src/ovy/](src/ovy/) |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)),
then run `make check` (or `../../.venv/bin/python tools/build.py`). The build uses
[../trancopy/src/PUTC.C](../trancopy/src/PUTC.C).

## How Borland built them

- **A large-model Borland C++ 2.0 program**: C0L.OBJ, Borland's CL.LIB, and the loader's
  own code: `main` in C, the rest assembler. Its own fputc is the same one TRANCOPY.EXE has.
  BCCX.EXE's loader is TLINKX.EXE's, with three more library routines (`atol`, `movmem`,
  `strstr`) and a longer `main`. The rest is the same code at other addresses.
- **What the loader does**, from its messages: it checks for enough extended memory, finds
  `TKERNEL.EXE` along the `PATH`, starts the kernel unless it is already running, creates a
  protected-mode task for the `.OVY` file, and serves the task's requests. "Internal error:
  unhandled server function" names any request it does not know.
- **Modules.** TLINK writes relocations module by module, and the original order shows five
  modules after C0:
  - M1 is `main` and the functions after it, compiled C (fixups in descending order per
    record);
  - M2 is one assembler segment;
  - M2B has three code segments and, in a fourth (S6FE), the first entry of a two-entry
    table that M3 completes;
  - M3 and M3B are the rest.
- **M1 is [src/MAIN.C](src/MAIN.C)**, compiled by BCC 2.0 with `-ml -N -O -y -d -r-`: large
  model, stack checking, jump optimisation, line numbers, merged strings, no register
  variables. The line numbers matter: with them BCC merges common code only within a
  statement, as the original does. One source gives all three programs; BCCX's has the -Qx option
  and BCX's the -X option (`#ifdef OPTION`), and all have the same _BSS. Its data are all of the loader's _DATA and
  _BSS; BC 2.0 lays out _BSS by a hash of each name, so the variables' names are chosen for
  their places (see its header).
- **ORDER.ASM** declares the other code segments, empty, in image order, linked after M1: a
  device of ours, as the original got the order some other way.
- **Data.** C0's `_DATA` is 91h bytes; the loader's own data follows it, byte-aligned, before
  the library's.

## BCX.EXE

BCX.EXE starts the protected-mode IDE, BCX.OVY. It is in the IDE directory of the disks, not
in BIN. It is the same loader as BCCX.EXE, and the build makes it from the same sources:
MAIN.C compiled with `-DBCX`, and the five assembler files of [src/bccx/](src/bccx/) assembled
with `/dBCX`. In those files only a few sizes differ (`ifdef BCX`): the data segment has no
byte before it, so the data is one place lower. The segment names and the `;@` addresses in them are
BCCX.EXE's. [src/bcx/](src/bcx/) has what only BCX.EXE has.

What BCX.EXE does differently:
- **It has a keyboard module, [KEYS.ASM](src/bcx/KEYS.ASM).** BC.EXE and BCX.OVY contain the same
  module. While the IDE runs, its INT 9 handler puts the IDE's own codes in the BIOS keyboard
  buffer for the shifted editing keys (Shift, Ctrl or Alt with Ins, Del, the arrows, and so on).
  It can also find SideKick and make it pop up, but BCX.EXE does not call the pop-up routine.
- **It does not start from a DOS shell of the IDE.** KEYS.ASM asks through INT 12h whether a
  copy is running, and a copy that is running answers through INT 11h. Then BCX.EXE prints
  "Cannot load BCX.OVY because real-mode version is already running."
- **It checks the version of the .OVY.** BCX.OVY has a version number at offset 5 of its first
  segment. BCX.EXE compares it with the version in its own debugger module (M2B.ASM), all but
  the low byte, and stops when they differ.
- **It needs more memory:** 576 KB from a kernel that is already loaded (BCCX: 320 KB), or 706 KB of
  extended memory (BCCX: 450 KB).
- **Its option is `-X`,** also written `-x`, `/X` or `/x`, with the same numbers as BCCX's `-Qx`.

KEYS.ASM's code is at the start of the image, before the start-up code, though C0L.OBJ comes
first in the order of the relocations. We do this with [FIRST.ASM](src/bcx/FIRST.ASM), which
declares the segment, empty, and is linked before C0L. It is our device, like ORDER.ASM; how
Borland did it is not known. Twelve bytes of data after MAIN.C's are in KEYS.ASM. Only one of
them is used, and which module the others belong to is not known.

Bugs in Borland's code (marked `bug:` in MAIN.C):
- After a version mismatch, the program calls the routine that takes the INT 9 handler out.
  The handler is not in yet, and the routine only exchanges two addresses, so it puts the
  handler in. The program then ends, and the next key press runs memory that is free.
- The option is looked for anywhere in the command line, so a `-x` inside a file name is taken
  for it: `MY-X.PRJ` becomes `MY.PRJ`.

## The `.OVY` files

TLINKX.OVY and BCCX.OVY are protected-mode images in the extender's "YO" format:
- a 64h-byte header;
- a table of descriptors, a data (F2h) and a code (FAh) descriptor for each segment (60 in
  TLINKX.OVY, 378 in BCCX.OVY);
- the image, its segments one after another, starting with a 100h-byte block;
- the overlay block that TLINK writes for an overlaid DOS program: `FBOV`, the size of the
  overlay data, the offset of TLINK's segment table in the image, the number of segments,
  then the data. It is empty in TLINKX.OVY and 393 KB in BCCX.OVY.

So the images were linked by TLINK as overlaid DOS programs, and then a binding tool turned
each segment into a pair of descriptors and each relocation into a selector. That tool
didn't ship.

How they are built:
- **Assembled and linked:** TASM 2.51 assembles [src/ovy/](src/ovy/), and TLINK 4.0 links it
  into a DOS program holding the image and the overlay block.
- **Our YO writer:** [../tools/mz2yo.py](../tools/mz2yo.py) adds the header and the descriptor table.
  The descriptors and the header's start-up values are computed from TLINK's map of the
  linked program by [tools/tlinkx_ovy.py](tools/tlinkx_ovy.py) and
  [tools/bccx_ovy.py](tools/bccx_ovy.py) (with [tools/ovylayout.py](tools/ovylayout.py)):
  each keeps only the fixed part, the list of segments in selector order (30 in TLINKX.OVY,
  189 in BCCX.OVY, two descriptors each); every base is the segment's frame plus 100h and
  every limit its end less the frame, read from the map, with the few limits the originals
  give as plain numbers (FFFFh, FFFEh, ...) kept as numbers. The image size and the entry
  point (CS:EIP) come from the map too, the stack (SS:ESP) from its segment. build.py writes
  the result to build/link/<program>_ovy/YO.PY. This is a native difference: the tool is
  ours, not Borland's.

The sources are a first draft, thinner than the loaders':
- The selectors are plain numbers, because the binding tool left no relocation table to show
  where they are.
- **TLINKX.OVY is built from source past its core.** After the core (TLINKX.ASM) come the
  objects TLINK.EXE has after its own, in the same order, and
  [tools/tlinkx_link.py](tools/tlinkx_link.py) compiles and links them:
  - _TEXT: TLINKX's own two-instruction exit (in TLINKX.ASM), then F_LXMUL (CL.LIB), OVRHP
    (OVERLAY.LIB) and [../tlink/](../tlink/)'s STUB40.ASM;
  - tlink's SETJMP.ASM, UNMANGLE.C, the seven run-time routines and CHARCASE.C, exactly as
    TLINK.EXE has them;
  - the heap (CODE2): the 51 files of [tlpm/](tlpm/), TLINK's heap compiled for protected mode,
    with its assembler, [OVREXMEM.ASM](src/ovy/tlinkx/OVREXMEM.ASM), linked after EXTBANK;
  - the data segment (DGROUP, selector 1A7h) as TLINK.EXE's: tlink's HEAPHEAD.ASM, UNMANGLE.C's
    data, tlink's CTYPE.ASM, then [HEAPDATA.ASM](src/ovy/tlinkx/HEAPDATA.ASM), TLINK's heap
    variables with the protected-mode ones (a 32-bit saved top, HEAPMAIN.C's selectors).

  Each object sits in its own segment at its address, so TLINK gives it the frame the
  original's descriptor shows. A segment value becomes a selector, as Borland's binding tool
  made it: the tables are [tlinkx/objects.csv](tlinkx/objects.csv) (address and segment of each
  object) and [tlinkx/symbols.tsv](tlinkx/symbols.tsv) (selectors, and the addresses of heap
  functions other objects call, which are static in their sources; data references are
  resolved by the link). A far
  call keeps its offset as a fixup for TLINK, so the link itself places every function a far
  call names. Link order: [LINK.LST](src/ovy/tlinkx/LINK.LST).
- **TLINKX.ASM, the core:** decoded from the entry point, 214 routine starts found by matching
  [../tlink/](../tlink/)'s core (tools/gen/ovy_entries.json), and every instruction start of the
  core whose bytes occur exactly once in the image
  ([../tools/matchstarts.py](../tools/matchstarts.py)), with the core's names; and the start of
  each stretch an earlier draft left as bytes, less those tlink's source shows as data and those
  shaped like switch tables (tools/gen/tlinkx_raw.json, from
  [../tools/rawstarts.py](../tools/rawstarts.py)). It is the TLINK core rebuilt for protected
  mode, close to [../tlink/](../tlink/)'s source but not the same bytes. The core's routines, the
  variables of its tables (equates, matched to TLINK.EXE's routine by routine: most sit 2 bytes
  higher) and its messages (`M_` numbers, and the texts in the TLDATA segment with
  MESSAGE_TABLE) have TLINK.EXE's names. So do the fields of its records and its stack frames:
  the STRUCs and frame equates of ../tlink's TLINK.ASM are copied in unchanged (the heap records
  and frames are the same in this core; the addresses in their comments are TLINK.EXE's), and
  the operands use them (`es:[di+SD_LENGTH]`, `[bp+CG_GROUP_NAME]`). Left as numbers: 37
  operands that are not record fields, as in TLINK.ASM, with 6 `[bp+N]`; the code tables are
  named (see "Changing the source" below). The
  segments are named for what they hold, with the image address in a comment: CORE_TEXT, the
  `segment at` selectors of the C code (SEL_TEXT .. SEL_CODE2, whose far entry points carry
  TLINK.EXE's names: UNMANGLE, POOL_INIT, DOS_ALLOC_FAR, ...), OVRGROUP_DATA, the selector table,
  BUILTIN_NAME_TEXT and _TABLE, TLINK's tables (TABLES_IMAGE) and FBOV_HEADER.
  In this core INIT_MEMORY takes its memory from the extender (DOS_ALLOC_FAR) and jumps to
  UNUSED_FATAL_19, which nothing calls in TLINK.EXE, when there is none. The output image is
  kept in 32 KB pages (8000h bytes) where TLINK.EXE uses 8 KB, so the page routines
  (SWAP_IMAGE_PAGE, LOCATE_IMAGE_BYTE, IMAGE_WRITE) and the input buffer (4000h bytes from 1250h)
  differ in their constants. The routine names and comments follow ../tlink's TLINK.ASM after its
  reviews, renames included; numbers in the routine comments changed by the last review are this
  core's own (its buffers and pool records), and older comments may still give TLINK.EXE's. This source is no longer the generated draft, so `genloop.py tools/gen/tlinkx_ovy.py
  --check` no longer matches it.
- **BCCX.OVY is built from source.** Its code is BCC.EXE's compiler: the same C, compiled
  again. [tools/bccx_link.py](tools/bccx_link.py) compiles 280 objects and links them with
  the assembler that is left:
  - 208 of [../bcc/](../bcc/)'s sources (C, and the run-time's assembler) exactly as BCC.EXE
    has them;
  - 11 of them again with BCCX's values of STACK_FLOOR and DS_NUM
    ([../bcc/src/include/BUILD.H](../bcc/src/include/BUILD.H)): a larger stack, and a data
    segment 20h higher where the source names addresses as numbers;
  - the 61 files of [pm/](pm/), the far heap compiled for protected mode.

  Each object is converted for BCCX's link from committed tables: [bccx/objects.csv](bccx/objects.csv)
  (address, segment, frame), [bccx/symbols.tsv](bccx/symbols.tsv) (the DGROUP offset of every
  data name, the address of every code label an object names) and
  [bccx/externs.tsv](bccx/externs.tsv) (far references made through a numbered entry point).
  Far calls go through [src/ovy/bccx/STUBS.ASM](src/ovy/bccx/STUBS.ASM), the entry points by
  selector and offset; a call into another overlay goes to its thunk, `OV@name`, as TLINK's
  /o arranges it in BCC.EXE. The resident code is in the segments the descriptors show (one
  per code descriptor, so each has its own frame), not the draft's one big segment.
- The data segment is [../bcc/src/data/DGROUP.ASM](../bcc/src/data/DGROUP.ASM), BCC.EXE's,
  assembled with `/dBCCX`: BCCX's heap keeps 20h bytes more of variables in `_DATA` and 200h
  more in `_BSS`, written under `ifdef BCCX`. The link names each function a far pointer points
  at as BCCX reaches it (its entry thunk, `OV@name`, or its entry point at a selector).
- The overlay stubs (the entry thunks TLINK's /o writes, 127 segments) are
  [OVSTUBS.ASM](src/ovy/bccx/OVSTUBS.ASM): a header macro per stub and an entry per function,
  naming the function, so that TLINK writes its offset. TLINK's /o would write them itself, but
  not in Borland's entry order (see ../bcc/docs/MODDING.md).
- The overlay manager is commented TASM source with bcc's names: M00_05.ASM (bcc's OVREXMEM:
  EMS and extended memory, the callback table, the segment-not-present handler) and
  M00_06.ASM (bcc's OVRMGR: opening the overlay file, loading, relocating, trapping), with
  the data names of [OVRDATA.INC](src/ovy/bccx/OVRDATA.INC); M01_08.ASM is their data, laid out field by field under OVRDATA.INC's names (with the
  fake VDISK header, TLINK's segment table of 188 entries and the event handlers by name). The out-of-memory handler is bcc's OOMHAND.C, compiled as it is.
- The rest of the assembler in [src/ovy/bccx/](src/ovy/bccx/) (190 assembler files in all, in
  [LINK.LST](src/ovy/bccx/LINK.LST) order): each
  overlay's relocation table (`dw` tables, as TLINK wrote them after the overlay's code), the
  one-byte mark overlays, and a few gaps between objects.

[tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). The loaders' sources are no longer exactly the generated drafts (M1 is C, the kernel routines are named for C), so `genloop.py --check` no longer matches them. src/ovy/bccx/ and src/ovy/tlinkx/ are no longer the generated drafts: bccx_ovy.py and tlinkx_ovy.py are kept for the record. The names in tlinkx_names.tsv, bccx_names.tsv, tlinkx_ovy_names.tsv and ovy_entries.json were updated to the reviewed source's on 2026-12-11 (each address takes the label the source has at that `;@` address; those the source no longer labels, such as PRINT_BANNER, now C, keep the draft's name); the drafts still do not equal the source. bccx_ovy_names.tsv and bccx_entries.json name addresses BCCX.OVY's source no longer labels (its code is C) and are unchanged.

## Changing the source

TLINKX.ASM's core (CORE_TEXT) gives every address inside itself by name, as
[../tlink/](../tlink/)'s TLINK.ASM does (see its README), so its code can move:
- the tables the draft left as bytes have TLINK.ASM's labels, and those that hold code
  addresses are TLINK.ASM's `dw` lists (PASS1_RECORDS, PASS2_RECORDS, PASS1_COMENT_CLASSES,
  PASS2_COMENT_CLASSES, E6_CLASS_HANDLERS, P2_TYPE_HANDLERS, FIXUP_LOCATIONS,
  DEFAULT_SEGMENT_NAMES, DEF_SECTIONS, DEF_CLASS_HANDLERS, DEF_KEYWORDS), with
  IMAGE_PAGE_CALLBACK_PTR as `dw IMAGE_PAGE_CALLBACK, 1Fh`;
- 72 operands that gave a code or table address as a number use the name (`offset
  COMPARE_KEYS`, `offset EXTENSIONS+8`, `cs:OPTION_CHAR_CLASS[bx]`, ...);
- the two near jumps written as bytes are `db 0E9h` / `dw @@n-$-2`;
- DGROUP_ENV_SEGMENT is DGROUP:ACTIVE_HEAP, not 0;
- the tables' sizes are TLBSS_SIZE (0B8C0h) and TABLES_SIZE (0FCD8h), and TABLES_IMAGE_REST
  is computed from them;
- the predefined names (PREDEFINED_NAMES, in BUILTIN_NAME_TABLE) point at FAR_BUILTIN_NAMES+n.

The draft had also left the first instruction of P1_COMENT_E0 in the bytes after EXTENSIONS;
it is an instruction again. TLINKX.OVY stays byte-identical.

Still numbers: the selectors (1D7h, 1A7h, 197h, 1Fh ...), the offsets in selector 197h that the
core passes for built-in names (`mov si, 0B6h`: BUILTIN_NAME_TEXT comes after the core, and
TASM's one pass cannot take a forward reference to it), and offsets in TLINK's tables (TLBSS),
as in TLINK.ASM.

The descriptors follow the source: [tools/tlinkx_ovy.py](tools/tlinkx_ovy.py) reads every
segment's base and limit from TLINK's map of the link (and the tables' limit from
TABLES_SIZE), so when the core changes size CORE_TEXT's limit, the base of every segment after
it, the image size and the entry point (EIP) follow by themselves. What it cannot follow is
written in TLINKX.ASM as numbers, so **keep the core's size a multiple of 16 bytes** (change
the zeros at its end, `db 0Ch dup (0)` at 0BC94h, to make up the difference):
- the core's far calls into the C code go to `org n` offsets in the SEL_ segments (31 of
  them, e.g. `org 5` / `F_LXMUL@`), and SELECTOR_TABLE gives each C segment's offset in its
  paragraph: both hold only while the code after the core moves by whole paragraphs;
- OVRGROUP_DATA's table gives selector 1Fh's size as 0BCA0h (CORE_TEXT's) and FBOV_HEADER
  gives an image offset, 11230h; neither changes with the core.

A padded build checks this (2026-12-11, scratch copies, statically): TLINKX.ASM's core got
pads of 3, 16, 299, 5 and 301 bytes (624, 270h in all: before SET_DEFAULTS, P1_LCOMDEF,
TABLE_OVERFLOW, DELETE_OUTPUT and RESOLVE_EXPORTS). All 30 descriptor pairs of the padded
TLINKX.OVY matched the padded map (CORE_TEXT 0..0BF0Fh; bases _TEXT 0C010h, CODE2 0D0A0h,
TLINK's tables 11A80h; image 21660h bytes), EIP became 285h, and every other byte
of the image was the original's at its new place except 877 bytes of relative calls and jumps
and 827 of address words, each giving its target's new place; nothing after the core
changed. With 3, 16 and 300 bytes (319, not a multiple of 16) the descriptors were right
too, but the 31 far entry points above were all stale.

**Run the padded builds yourself:** `make padtest` ([tools/padtest.py](tools/padtest.py)) pads a copy
of TLINKX.ASM's core at seven points (3 to 7, 16, and about 300 bytes at each; 301 bytes before
CORE_START; TLINK's tables 256 bytes bigger), rounds the total up to 16 bytes at the core's end,
builds TLINKX.OVY and runs it on Borland's TKERNEL in QEMU ([../tools/pmjobs.py](../tools/pmjobs.py)):
six links, whose programs, maps and logs must be what Borland's TLINKX.OVY gives. They are, for
every build. A negative control, 3 bytes not rounded up, must fail and does. It needs QEMU, mtools
and the FreeDOS boot floppy ([../../docs/SETUP.md](../../docs/SETUP.md)), and takes about a minute
and a half. BCCX.OVY is not padded: its objects take their data addresses from bccx/symbols.tsv.

Before that the check was static: a copy of TLINKX.ASM got pads
of 3, 5, 5, 7, 16, 16, 299 and 301 bytes through the core (at its start, in the middle, before
code tables and data tables, late in the .DEF code) and was linked. Every line of the padded core
matched the original's, with each relative branch (3,800) and each address word (489) moved to
its target's new place. The only unchanged numbers that equal a moved core address are 22 that
are not addresses (TLBSS offsets, an opcode, flags, two letters, the computed heap size), the
same list a scan of the source gives; the same pads in the old source left 91.
