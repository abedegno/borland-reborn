# bc20/xloader: Borland C++ 2.0's TLINKX, BCCX and BCX (loaders and protected-mode images), as source

Borland C++ 2.0 ships protected-mode versions of its linker and compiler for big jobs:
TLINKX and BCCX. Each one is two files. The `.EXE` is a real-mode DOS program, the loader,
and the `.OVY` is the protected-mode program it runs on TKERNEL.EXE (see
[../tkernel/](../tkernel/)). This project is all four files, and BCX.EXE, the loader of the
protected-mode IDE (its image, BCX.OVY, is in [../bcx/](../bcx/)). Their sources in
[src/](src/) rebuild them byte for byte: the loaders with Borland's tools alone, the `.OVY`
images with Borland's tools and our own YO writer.

## Status

| | |
|---|---|
| TLINKX.EXE | 31,568 bytes, SHA-256 `cbe244063f5ca3687b6e0235c7a79b8ed40a755ca995137b4af3dbc67a8c14f6`: **byte-identical** |
| BCCX.EXE | 32,850 bytes, SHA-256 `f23dd2a18f3273d0470536b2b0cc1d03b255575c621b350dee6742456cce36ac`: **byte-identical** |
| BCX.EXE | 33,918 bytes, SHA-256 `913811d854124b2ff184e923d2a13caf616cd8f30af770c12afbf7663a0d5eed`: **byte-identical** (see "BCX.EXE" below) |
| Source | one source for all three programs in [src/loader/](src/loader/), with `-DBCCX`, `/dBCCX` and the like for what differs: `main` in C ([MAIN.C](src/loader/MAIN.C)), the rest in assembler, by subject (see "Modules" below) |
| TLINKX.OVY | 136,772 bytes, SHA-256 `2a7922547c0abdcf82e627cd3728f09ccc3176390bb8014bfcf0b0f1d0563c6b`: **byte-identical**, its C built from source (tlink's demangler and run-time routines, [tlpm/](tlpm/)'s heap) with the assembler left, with our YO writer; the core is TLINK.EXE's source ([../tlink/src/core/](../tlink/src/core/)) with `/dTLINKX` |
| BCCX.OVY | 502,676 bytes, SHA-256 `b94b4fae451d17fe8c3895dc3d40277d40b71bb3dcc8815ffb4e43074d2c0429`: **byte-identical**, built from C (bcc's sources and [pm/](pm/)) and the assembler left, with our YO writer |
| The rest of the `.OVY` files | the assembler that is left, the tables and the overlay stubs: [src/ovy/](src/ovy/) |

## Building

Install Borland C++ 2.0, Turbo C 2.01 and Turbo C++ 1.01 with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)),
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
- **Modules** (src/loader/):

  | | |
  |---|---|
  | [MAIN.C](src/loader/MAIN.C) | `main`: finds the memory, the kernel and the `.OVY`, runs the task |
  | [SERVER.ASM](src/loader/SERVER.ASM) | takes the task's calls (INT 41h) to the server functions, and the loader's requests to the task |
  | [DEBUGGER.ASM](src/loader/DEBUGGER.ASM), [HOOKS.ASM](src/loader/HOOKS.ASM) | server functions 1000h and 1001h: run or step the real-mode program that is being debugged; the interrupts it is stopped by |
  | [PROGRAM.ASM](src/loader/PROGRAM.ASM) | server functions 1100h to 1106h: load, start and end that program |
  | [KERNEL.ASM](src/loader/KERNEL.ASM) | finds and starts TKERNEL.EXE, and calls its functions |
  | [MEMORY.ASM](src/loader/MEMORY.ASM) | how much extended memory there is |
  | [KEYS.ASM](src/loader/KEYS.ASM) | the IDE's keys; only in BCX.EXE |
  | SEGORDER.ASM, FIRST.ASM, LOADER.INC | the order of the segments (ours, see below), and the records that the modules share |

  The server functions are for BCX.OVY: the protected-mode IDE cannot run a real-mode program itself, so the debugger's lower half is in the
  loader. It is the same code as in BC.EXE, the real-mode IDE ([RUNDEBUG.ASM, TRAPINTS.ASM and LOADPROG.ASM](../bc/src/)), about 95 of 100
  instructions, and it has that source's names. What only the IDE knows (which line is this, is the breakpoint's condition true) the loader
  asks with requests 1 to 5. TLINKX.EXE and BCCX.EXE have all this too, unused.

  Borland had fewer files. TLINK writes relocations module by module, and their order shows five modules after C0: MAIN.C;
  SERVER.ASM; DEBUGGER.ASM and HOOKS.ASM together; PROGRAM.ASM; KERNEL.ASM and MEMORY.ASM together. Because of this order the first
  entry of the table of server functions is in HOOKS.ASM and the second in PROGRAM.ASM.
- **[MAIN.C](src/loader/MAIN.C)** is compiled by BCC 2.0 with `-ml -N -O -y -d -r-`: large
  model, stack checking, jump optimisation, line numbers, merged strings, no register
  variables. The line numbers matter: with them BCC merges common code only within a
  statement, as the original does. One source gives all three programs; BCCX's has the -Qx option
  and BCX's the -X option (`#ifdef OPTION`), and all have the same _BSS. Its data are all of the loader's _DATA and
  _BSS; BC 2.0 lays out _BSS by a hash of each name, so the variables' names are chosen for
  their places (see its header).
- **SEGORDER.ASM** declares the other code segments, empty, in image order, linked after MAIN: a
  device of ours, as the original got the order some other way.
- **Data.** C0's `_DATA` is 91h bytes; the loader's own data follows it, byte-aligned, before
  the library's.

## BCX.EXE

BCX.EXE starts the protected-mode IDE, BCX.OVY. It is in the IDE directory of the disks, not
in BIN. It is the same loader as BCCX.EXE, from the same sources. In the
assembler files only a few sizes differ (`ifdef BCX`); KEYS.ASM and FIRST.ASM are only in BCX.EXE.

What BCX.EXE does differently:
- **It has a keyboard module, [KEYS.ASM](src/loader/KEYS.ASM).** BC.EXE and BCX.OVY contain the same
  module. While the IDE runs, its INT 9 handler puts the IDE's own codes in the BIOS keyboard
  buffer for the shifted editing keys (Shift, Ctrl or Alt with Ins, Del, the arrows, and so on).
  It can also find SideKick and make it pop up, but BCX.EXE does not call the pop-up routine.
- **It does not start from a DOS shell of the IDE.** KEYS.ASM asks through INT 12h whether a
  copy is running, and a copy that is running answers through INT 11h. Then BCX.EXE prints
  "Cannot load BCX.OVY because real-mode version is already running."
- **It checks the version of the .OVY.** BCX.OVY has a version number at offset 5 of its first
  segment. BCX.EXE compares it with the version in its own debugger (HOOKS.ASM), all but
  the low byte, and stops when they differ.
- **It needs more memory:** 576 KB from a kernel that is already loaded (BCCX: 320 KB), or 706 KB of
  extended memory (BCCX: 450 KB).
- **Its option is `-X`,** also written `-x`, `/X` or `/x`, with the same numbers as BCCX's `-Qx`.

KEYS.ASM's code is at the start of the image, before the start-up code, though C0L.OBJ comes
first in the order of the relocations. We do this with [FIRST.ASM](src/loader/FIRST.ASM), which
declares the segment, empty, and is linked before C0L. It is our device, like SEGORDER.ASM; how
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

About the sources:
- The selectors are plain numbers, because the binding tool left no relocation table to show
  where they are.
- **TLINKX.OVY is built from source.** After the core come the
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
- **The core** is the linker of TLINK.EXE, from the same source: the 14 modules of
  [../tlink/src/core/](../tlink/src/core/), assembled with `/dTLINKX`, in segment CORE_TEXT. The differences are there under
  `ifdef TLINKX`:
  - the places of the variables ([TLXVARS.INC](../tlink/src/core/TLXVARS.INC)): most are 2 bytes higher;
  - segments are selectors, so the core loads them with the macros of
    [SELECTOR.INC](src/ovy/tlinkx/SELECTOR.INC) and calls the C code through the `segment at` selectors there;
  - INIT_MEMORY takes its memory from the extender (DOS_ALLOC_FAR) and jumps to UNUSED_FATAL_19, which nothing
    calls in TLINK.EXE, when there is none;
  - the output image is kept in 32 KB pages where TLINK.EXE uses 8 KB, so the page routines and the input
    buffer (4000h bytes from 1250h) have other constants;
  - the built-in names (BUILTIN_SYMBOLS) are in a segment of their own after the code.
- **[TLINKX.ASM](src/ovy/tlinkx/TLINKX.ASM)** comes first in the link. It declares the segments in the order of the image, each with its image address
  in a comment, and has what follows the code: the overlay library's data, the selector table,
  the place of BUILTIN_NAME_TEXT, TLINK's tables (TABLES_IMAGE) and FBOV_HEADER.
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
  Far calls go through [src/ovy/bccx/FARENTRY.ASM](src/ovy/bccx/FARENTRY.ASM), the entry points by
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
- The overlay manager is commented TASM source with bcc's names: OVREXMEM.ASM (bcc's OVREXMEM:
  EMS and extended memory, the callback table, the segment-not-present handler) and
  OVRMGR.ASM (bcc's OVRMGR: opening the overlay file, loading, relocating, trapping; the file handle's
  duplicate before it is bcc's HPDOSDUP.ASM), with
  the data names of [OVRDATA.INC](src/ovy/bccx/OVRDATA.INC); OVRDATA.ASM is their data, laid out field by field under OVRDATA.INC's names (with the
  fake VDISK header, TLINK's segment table of 188 entries and the event handlers by name). The out-of-memory handler is bcc's OOMHAND.C, compiled as it is.
- The rest of the assembler in [src/ovy/bccx/](src/ovy/bccx/):
  [OVERLAYS.ASM](src/ovy/bccx/OVERLAYS.ASM) has the overlay block's header, the order of the overlays and each one's
  relocation table, as TLINK wrote it behind the overlay's code;
  [SEGORDER.ASM](src/ovy/bccx/SEGORDER.ASM) has the order of the resident segments. RINIT, USAGE and TCHECK are three
  small functions of bcc's C files of those names. [LINK.LST](src/ovy/bccx/LINK.LST) is the order of the link.

[tools/gen/](tools/gen/) has the specs and fallback lists that the loaders' first draft was generated with, for
[../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). They are history: the sources are no longer one file for each program and
address range, and their names are other ones. The specs of the two `.OVY` drafts are gone: those files are built from C and from TLINK's source now.

## Changing the source

The core gives every address inside itself by name (see [../tlink/README.md](../tlink/README.md), "Changing the source"), so
its code can move. Its size in memory stays a multiple of 16 bytes by itself, because every module starts at a paragraph and TLDATA.ASM,
the last one, opens the code segment once more. The code after the core needs that:
- the core's far calls into the C code go to `org n` offsets in the `segment at` selectors of SELECTOR.INC (e.g. `org 5` / `F_LXMUL@`), and SELECTOR_TABLE gives each C
  segment's offset in its paragraph: both hold only while the code after the core moves by whole paragraphs;
- OVRGROUP_DATA's table gives selector 1Fh's size as 0BCA0h (CORE_TEXT's) and FBOV_HEADER gives an image
  offset, 11230h; neither changes with the core.

The sizes of the tables are TLBSS_SIZE (0B8C0h, in TABLES.INC) and TABLES_SIZE (0FCD8h, in TLXVARS.INC), and TABLES_IMAGE_REST
is computed from them. Still numbers: the selectors (1D7h, 1A7h, 197h, 1Fh ...) and offsets in TLINK's tables (TLBSS).

The descriptors follow the source: [tools/tlinkx_ovy.py](tools/tlinkx_ovy.py) reads every segment's base and limit from TLINK's map of
the link (and the tables' limit from TABLES_SIZE), so when the core changes size CORE_TEXT's limit, the base of every segment after
it, the image size and the entry point (EIP) follow by themselves.

**Run the padded builds yourself:** `make padtest` ([tools/padtest.py](tools/padtest.py)) pads a copy
of the core at eight points (3 to 7, 16, and about 300 bytes at each; 301 bytes before
CORE_START; TLINK's tables 256 bytes bigger), builds TLINKX.OVY and runs it on Borland's TKERNEL in QEMU
([../tools/pmjobs.py](../tools/pmjobs.py)): six links, whose programs, maps and logs must be what Borland's TLINKX.OVY gives. They are, for
every build. A negative control, 3 bytes inside the built-in names (BUILTIN_SYMBOLS, addressed as name+number), must fail and does. It needs QEMU, mtools
and the FreeDOS boot floppy ([../../docs/SETUP.md](../../docs/SETUP.md)). BCCX.OVY is not padded: its objects take their data addresses from bccx/symbols.tsv.
