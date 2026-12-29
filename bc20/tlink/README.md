# bc20/tlink: Borland C++ 2.0's TLINK.EXE, as source

TLINK 4.0 ("Turbo Link") is the linker of Borland C++ 2.0. It shipped as a 72,585-byte
`.EXE`: a core written in 286 assembler, a C++ name demangler in C, a few run-time library
routines, and the far-memory heap Borland used in its 1991 tools (the same library as in
BCC.EXE and CPP.EXE, in a cut-down version). The files in [src/](src/) rebuild it byte for
byte with Borland's own tools and a plain TLINK link.

## Status

| | |
|---|---|
| The original | `BIN/TLINK.EXE` of Borland C++ 2.0, 72,585 bytes, SHA-256 `81701462d0c3f59d774dd7b0f193eb9945ef9568dfec14b5abacf5a4d02c837c` |
| Build | **byte-identical** to the original |
| The core | the 14 modules in [core/](src/core/) (0000h..BF90h of the image; see "The core") and its data [core/TLDATA.ASM](src/core/TLDATA.ASM) assemble to the original bytes. All of the core is decoded as instructions and tables (the object-record and COMENT dispatch tables, the fixup methods, the .DEF lexer and keywords), every routine is named and has a comment, and the messages are named (`M_` numbers in MESSAGES.INC, `MSG_` texts and `MESSAGE_TABLE` in TLDATA.ASM). The variables of TLINK's tables (the segment DS points at) are named by `equ` in TABLES.INC, 515 of them with a comment each; only the ten lines where the code points DS somewhere else (DGROUP, a stub's EXE header, a far string) still use numbers. The records the core keeps in the heap and in its buffers are STRUCs in RECORDS.INC (38 of them: the segment's two parallel entries SEGDEF_ENTRY and SEGMENT_ENTRY, the output frame FRAME_ENTRY, SYMBOL_ENTRY, NAME_ENTRY, MODULE_ENTRY, the pool record POOL_REC, the communal, import, export and .DEF records, the NE entry table, and the Turbo Debugger records), and their fields are used by name (`es:[di+SD_LENGTH]`); the stack frames of the 45 routines that set up BP are named the same way (`[bp+CG_GROUP_NAME]`). Each field and slot has a comment with the routines it comes from, "(inferred)" where it is a guess. Numbers are left only where they are not record fields: 37 operands (text of a counted name, an OMF record in the input buffer, the FBOV header and the `_COMDEF_` name being built, a sort array) and 6 `[bp+N]` (variable arguments, BP pointing into a code table). Every line still carries its address (`;@05606`). |
| The rest | written as source: the demangler, the heap, the library routines and the data, with comments |

## Building

Install Borland C++ 2.0 and Turbo C 2.01 with `scripts/setup-toolchains.py`
([../../docs/SETUP.md](../../docs/SETUP.md)). Then run `make check` (or `../../.venv/bin/python
tools/build.py`). `make gate` also matches each file against its part of the original with
Exhume, and checks the core line by line ([tools/asmcheck.py](tools/asmcheck.py)).

The build ([tools/build.py](tools/build.py)) compiles and assembles every module, takes two
modules from Borland C++ 2.0's libraries as they are (`F_LXMUL` from `CL.LIB`, `OVRHP` from
`OVERLAY.LIB`), reorders the fixups of one object (below), and links everything with TLINK
4.0 in the order of its `LINK_ORDER` list.

## The parts

In the order they are linked, which is their order in the image:

| Source | Image | What it is |
|---|---|---|
| [ORDER.ASM](src/ORDER.ASM) | | declares the segments, empty, in TLINK.EXE's order |
| [core/](src/core/), 14 modules | 0000..BF90 | the linker: options, object and library reading, segment layout, fixups, the map, the EXE |
| [core/TLDATA.ASM](src/core/TLDATA.ASM) | 10190.., 117E0.. | its messages and tables, the stack, and 31K of uninitialised data |
| [asm/SETJMP.ASM](src/asm/SETJMP.ASM) | BF90 | far pascal `SETJMP` and `LONGJMP` |
| [UNMANGLE.C](src/UNMANGLE.C) | BFFE | the C++ name demangler: `@Cls@member$qi` becomes `Cls::member(int)` |
| [data/CTYPE.ASM](src/data/CTYPE.ASM) | | the character table `_ctype` |
| `F_LXMUL` (CL.LIB), `OVRHP` (OVERLAY.LIB) | CDF8, CE0F | the long multiply; `__FAR_RETURN` |
| [asm/STUB40.ASM](src/asm/STUB40.ASM) | CE10 | three bytes nothing calls (`int 40h`, `retf`) |
| [rtl/](src/rtl/) | CE13.. | far pascal string routines shared with BCC.EXE (compare, length, set, copy, move, append) |
| [CHARCASE.C](src/CHARCASE.C) | CE4F | letter case through `_ctype` |
| [heap/](src/heap/) | D029..10185 | the far-memory heap: banks in conventional memory, EMS and extended memory |
| [data/HEAPDATA.ASM](src/data/HEAPDATA.ASM), [data/HEAPHEAD.ASM](src/data/HEAPHEAD.ASM) | | the heap's DGROUP variables |
| [data/OVRDATA.ASM](src/data/OVRDATA.ASM) | 112F0, 11380 | the EMS and extended-memory state of the overlay library |

## The core

The linker in TLINK.EXE, in TLINKX.OVY ([../xloader/](../xloader/)) and in the IDE, BC.EXE ([../bc/](../bc/)) and in protected mode
BCX.OVY ([../bcx/](../bcx/)), is one source. TASM's `/dTLINKX`, `/dIDE` and `/dBCX` (besides `/dIDE`) choose the lines that differ, and
the linker is the same in all four, byte for byte. Each line has its address: `;@` in TLINK.EXE, `;=` in TLINKX.OVY where that one
has a line of its own, and `;+` in the segment of BC.EXE. The few lines that only BCX.OVY has are without one. In the order of the image:

| Module | What it does | TLINK | BC.EXE | BCX.OVY |
|---|---|---|---|---|
| [TLSTART](src/core/TLSTART.ASM) | the entry point, the memory and the order of the work: RUN calls the options, the memory set-up and the link. In the IDE only RUN and the signature are left: IDEHOST has the rest. | 0000 | 0000 | 0000 |
| [CMDLINE](src/core/CMDLINE.ASM) | the command line, response files and TLINK.CFG: the options and the names of the files. Not in the IDE, which fills in the options itself (GET_OPTIONS in IDEHOST). | 0360 |  |  |
| [PASS1](src/core/PASS1.ASM) | the object records in the first pass: names, segments, groups, publics, externals and communals go in the tables, and what the second pass will need is counted. | 10C0 | 00C6 | 00C6 |
| [PASS2](src/core/PASS2.ASM) | the object records in the second pass: data goes in the image with its fixups applied; line numbers and the debug information of the modules are written. | 24D0 | 14DF | 14D3 |
| [EXTDICT](src/core/EXTDICT.ASM) | a library's extended dictionary: which modules need which, so that the library is not searched symbol by symbol. Not in the IDE. | 4440 |  |  |
| [DEBUGINF](src/core/DEBUGINF.ASM) | the debug information of the whole program, for Turbo Debugger: sizes, places in the file, segments and global symbols. | 4910 | 3471 | 3465 |
| [POOLS](src/core/POOLS.ASM) | the pools of the tables: far-heap blocks that grow; the larger tables have four of them. | 54E0 | 414D | 4141 |
| [LINK](src/core/LINK.ASM) | the link itself: reading modules, communals, stubs and frames of segments, the layout, the EXE header, the map's segments and publics, and PERFORM_LINK, which does it in order. | 5780 | 446D | 4461 |
| [SUPPORT](src/core/SUPPORT.ASM) | what the other modules share: the pages of the output image, the cache of object modules, the list of files, the hash table of names, sorting, small routines for the map, and searching files. | 87D0 | 7612 | 7487 |
| [TEXTOUT](src/core/TEXTOUT.ASM) | text for the map file and the console: characters, numbers and names (C++ names demangled). | 97B0 | 8776 | 85E9 |
| [NEWEXE](src/core/NEWEXE.ASM) | a new executable (Windows, OS/2): its relocations, module references, stub program, header and segment table. | 9A90 | 8AF5 | 8968 |
| [DEFFILE](src/core/DEFFILE.ASM) | the module definition file (.DEF), and what comes from it: exports, imports, ordinals, the entry table and the tables of names of a new executable. | A4F0 | 968A | 94FD |
| [IDEHOST](src/core/IDEHOST.ASM) | the linker's side towards the IDE, in place of the command line, the files of DOS and the messages on the screen. Only in the IDE. |  | B139 | AFAC |
| [REPORT](src/core/REPORT.ASM) | the messages: FATAL, ERROR and WARNING with a message number and arguments. | BDE0 | B5F6 | B469 |
| [LASTERR](src/core/LASTERR.ASM) | the number of the last error message. The IDE compares it with the numbers it gets; a warning has a higher one. | BF80 | B5F2 | B465 |

[TLDATA.ASM](src/core/TLDATA.ASM) has the messages. The include files: [LINKER.INC](src/core/LINKER.INC) takes in the others and opens the code
segment; [TABLES.INC](src/core/TABLES.INC) has the variables, with a comment each, and [TLVARS.INC](src/core/TLVARS.INC) (both IDEs) and
[TLXVARS.INC](src/core/TLXVARS.INC) (TLINKX) have their other places; [RECORDS.INC](src/core/RECORDS.INC) the records; [MESSAGES.INC](src/core/MESSAGES.INC) the messages' numbers;
[ROUTINES.INC](src/core/ROUTINES.INC) the routines that one module has and another calls.

**What BCX.OVY has of its own.**
- The linker's own names are a segment of their own, as in TLINKX.OVY (NAMES_SEGMENT in LINKER.INC), and one more variable has its number.
- Before it reads the free pointer of a pool with LES, it has the heap fetch the block; BC.EXE does so after LES (TOUCHSEG and RELOADSEG in LINKER.INC).
  LES with the selector of a block that is not there would be stopped in protected mode (inferred).
- Variables have moved by 4 and by 2 bytes (TLVARS.INC).

**Where the borders are from.** In BC.EXE the linker is an overlay, and its stub has an entry for each of its
166 public routines. TASM writes the public names of a module in the order of its hash table (the names of
TASM's own words are in it too), and TLINK makes the stub's entries of a module from the last name to the first.
So the entries fall into groups, one for each module, and a group shows which addresses the module covers. That gives the 13 modules of the IDE; CMDLINE
and EXTDICT are only in TLINK.EXE and TLINKX.OVY. There every module starts at a paragraph: the zeros before each border, which were bytes in the
source, come from TLINK now. In the IDE the modules follow each other at any byte. A border inside a run of code that has
no public routine near it is known only as far as these two things show it.

**The names.** Borland's names are not in the programs. The order of the stub's entries gives a test for them, and only some names pass.
- The handlers of the object records very probably had the plain names of the records, with a 1 or 2 where the two
  passes both have one: `SEGDEF`, `EXTDEF`, `FIXUPP1`, `LEDATA2`. Seven of seven in pass 2 are in the right order with these
  names, and so are the ones of pass 1 but two: `LPUBDEF` comes too late (TASM's word `END` has its place), and so it is
  LPUBDEF_1 here, and `COMDEF` comes before `LCOMDEF`, and so it is READ_COMDEF here. This is statistics and not proof.
- All other names are ours. They say what the routine does, and each was chosen so that the order comes out as in BC.EXE; that is why
  some have an unusual form (BYTE_IN_HEX, FOUR_HEX_DIGITS). `../bc/tools/idecheck.py` checks the order, so a
  public routine cannot get another name without a look at it.

## TLINK 3.01 and 3.00

The same source gives the linkers of [Turbo C++ 1.01 and 1.00](../../tc101/) (1990), byte for byte: `make tc101` (53,510 bytes, SHA-256
`85b3e87c...`) and `make tc100` (53,414 bytes, `9e6e32c0...`). `TC101` chooses the lines of both, `TC100` besides it those of 3.00.
A line that only 3.01 has carries its address as `;~`. [TL3VARS.INC](src/core/TL3VARS.INC) has the places of their variables.

What 4.0 has and they do not:
- Windows and OS/2 programs, .DEF files and TLINK.CFG: no NEWEXE, DEFFILE, REPORT and LASTERR.
- Messages by number. In 3.01 each text stands behind the call that prints it.
- Four pools for the names, symbols and modules: 3.01 has one table of modules.
- Two tables for the segments: 3.01 has both records in one of 14h bytes.
- Coverage records in the debug information.

3.01 already takes `/2` and `/w`, which its help does not list; we found nothing that uses the byte they set. In 3.00 they turn on NEW_EXE_OUTPUT.
From 3.00 to 3.01 about twenty places changed: a segment's size is checked with the alignment of its parts, a stack segment
is found when it belongs to no group, and a few tests for overlays and fixups are different.

Turbo C 2.0 compiled the C files, but Turbo C++ 1.01 the five heap files that have no `compiler:` line. The heap is an older version of
the library, the one in CPP.EXE of Turbo C++ 1.01, and comes from [../cpp/src/heap](../cpp/src/heap/). TLINK 3.01 links both.

## How Borland built it

- **The core: TASM**, 286 instructions, near calls, `enter`/`leave`. Two places need care
  with TASM 2.51's single pass: a near jump the original kept near (written as an opcode byte
  and a displacement), and a short jump followed by two NOPs.
- **The demangler: Borland C++ 2.0**, compact model (near code, far data), pascal calls, no
  `-O`. The stack is its own segment, so the argument arena's pointers are `_ss` pointers.
  It has a code segment of its own (`-zC`): in TLINK.EXE the library's `_TEXT` starts at
  LXMUL, not at the demangler. Its three statics are named so that BC 2.0's `_BSS` order,
  which follows a hash of the name, is TLINK.EXE's.
- **The run-time routines and CHARCASE: Turbo C 2.01** (CRLF line ends; Turbo C makes empty
  objects of LF files). CHARCASE needs `-O`.
- **The heap**: Borland C++ 2.0, medium model, pascal, all files in one code segment
  (`-zCCODE2`). The files come from BCC.EXE's sources ([../bcc/](../bcc/)) with TLINK's differences: five
  banks instead of six (no swap file), 20-byte descriptors from offset 140h instead of 22
  bytes from 1E0h, banks 40h bytes (4 paragraphs) apart instead of 50h, the discard bank
  is 4 not 5, no handle ring or tagging, no overlay calls, no out-of-memory retries, a
  shorter control block (no `overlay_size`, `overlay_reserve`, `tagged_size`), and an out-of-memory hook
  that takes no arguments. Some files hold several functions, as the relocation order
  shows: HPSHRINK.C (three functions), HPTAGS.C and HPHSIZE.C (as bc20/cpp found for CPP.EXE).
  Files whose fixups come in ascending order went through TASM (`-B -TjNOSMART`); smart
  mode off keeps `lea` and far calls as written. DOSMEM.C (DOS memory blocks) is TLINK's
  own.
- **One step that is not a plain compile or link**: [tools/fixorder.py](tools/fixorder.py)
  moves one fixup of HPSHRINK.OBJ to the front, where TLINK.EXE's relocation table has it
  (the same in BCC.EXE and CPP.EXE). No source gives that order;
  [tools/fixorder.tsv](tools/fixorder.tsv) gives the evidence.
- **The linker: TLINK 4.0**, no options that change the EXE. Segments come out by class in
  the order TLINK first meets each class (ORDER.ASM).

## What the code shows

- TLINK demangles C++ names for its messages and map file itself. A malformed name ends
  the text with "..." through a `LONGJMP`.
- `_ctype` is not the BC 2.0 library's: only TAB and LF count as spaces, not VT, FF or CR.
- The heap keeps a `YOM` signature in its data, the name of Borland's overlay and memory
  library (OVERLAY.LIB's OVRHP comes from `YOMHP.ASM`).
- Some of Borland's code does less than its names promised. An unknown object record type is not
  an error: BAD_RECORD and SKIP_TYPDEF are NOPs that fall into LEAVE_REST_OF_RECORD, whose count
  (SKIPPED_RECORD_COUNT) is cleared once, before pass 1, and never read.
- SUM_DEBUG_COUNTS adds the modules' counts into the Turbo Debugger header at 4D8h, all but one:
  the count of coverage records (MD_COVERAGE_COUNT) goes to `es:[3E6h]`, which is
  RECORD_DATA_SEGMENT, overwritten in pass 2 before anything reads it.
- WRITE_FAR_STRING reads OUTPUT_POINTER through the string's segment; it works because its only
  caller passes a string in TLINK's tables.
- The environment segment is kept at DGROUP:0 (DGROUP_ENV_SEGMENT), the first word of
  HEAPHEAD.ASM's ACTIVE_HEAP: STARTUP writes it there, and FIND_PROGRAM_PATH and FETCH_STUB_EXE read it.
- A .DEF file's SEGMENTS line may give a number after the class; DEF_SEGMENT_FIRST stores it
  (DSEG_NUMBER) and nothing reads it. An EXPDEF export (COMENT A0h) keeps the raw OMF flag byte,
  which later code reads with the .DEF meanings (8 ordinal given, 1 resident), so an EXPDEF's
  ordinal is lost and its name is always resident (seen by running).
- TLINK.EXE keeps no symbols. Names come from [../bcc/](../bcc/) and [../cpp/](../cpp/) where the code is shared, and
  are descriptive elsewhere.

## Changing the source

The core (src/core/) can grow or shrink: every address in it that points at code or at
data in its own segment (CODE0) is a name, so TASM and TLINK work out the value wherever the code
ends up.
- 45 operands that gave data in CODE0 as a number use the table's name plus an offset
  (`offset EXTENSIONS+8`, `cs:DEF_CHAR_CLASSES[bx]`, ...); new
  labels: TYPE_COUNT_BYTES, E6_EXTRA_LENGTHS, FIXUP_TARGET_FORMATS, COMMON_SEGDEFS,
  DEBUG_TYPE_TABLE, OSFIXUP_NAME_SLOTS, PATH_PREFIX.
- The two tables of pointers that were bytes are `dw` lists: DEF_KEYWORDS (each entry points at
  its name, DEF_KEYWORD_NAMES+n) and PREDEFINED_NAMES (the name, S_CODE ..., and the variable that
  gets it, CODE_NAME ...).
- The near jump written as bytes at 04BF0h is `db 0E9h` / `dw DEBUG_OVERFLOW-$-2`.
- DGROUP_ENV_SEGMENT is DGROUP:ACTIVE_HEAP (an external), not 0.
- The size of TLINK's tables is TLBSS_SIZE (7AC0h) where the core uses it (CHECK_MEMORY,
  CLEAR_TABLES). It is in core/TABLES.INC, and core/TLDATA.ASM reserves that much.

Still numbers: offsets in TLINK's tables (TLBSS), such as `mov di, 0C4Eh`. The core alone lays
TLBSS out, from offset 0 of its own paragraph, so code or data growth does not move them.

How it was tested: `make check` and `make gate` stay byte-identical. Then a scratch copy got pads
of 3, 5, 7, 16, 16, 299 and 301 bytes in the core (at the start of the code, before EXTENSIONS,
MODULE_ENTRY_SIZES, READ_MODULE, DEFAULT_STUB, DEF_CHAR_CLASSES and FIND_DEF_KEYWORD), 301 bytes at
the start of TLDATA, and then TLBSS_SIZE raised to 7BD2h. The padded TLINK.EXE ran
five links under exhume's dosrun: TASM's seven objects with /m /s /l, a Windows link with a .DEF
file (/Twe), /v with a module that names a default library, /t, and /d with a TLINK.CFG. Its
output (the screen log, the five programs and the five maps) was the same, byte for byte, as the
unpadded TLINK.EXE's. The same pads without these changes failed at once (`Fatal: Unable to open
file 'm1...'`, `Fatal: t.def (1) : Syntax error`).

**Run the padded builds yourself:** `make padtest` (or `../../.venv/bin/python tools/padtest.py`).
It copies src/ to a scratch directory, puts in the pads, builds the copy with tools/build.py and
links six jobs with the padded TLINK.EXE and with Borland's, in about half a minute: the five
above (inputs in [tests/](tests/), assembled, compiled and put in libraries with Borland's tools
at the start of the run; TASM's objects from ../tasm/src) and TLINK's own objects. It runs a
control without pads, pads of 3 to 7 bytes, of 16 and of about 300 bytes with TLBSS made larger,
TLBSS alone, and a negative control (3 bytes before the first entry of PREDEFINED_NAMES, which must make the
outputs differ), and exits with 0 when all of them come out as expected. The pads at "the start of the
code" go before SET_DEFAULTS, and a further run (corestart) puts 301 bytes before CORE_START and
DATA_SEGMENT. That run found GET_OPTIONS setting DATA_SEGMENT_PTR to the number 10h; it now says
`offset DATA_SEGMENT`. `make padtest-tc101` and `make padtest-tc100` do the same with the two older linkers and five jobs.

## Tools

- [tools/build.py](tools/build.py): the build and the comparison.
- [tools/gate.sh](tools/gate.sh): matches every file, checks the core, runs the build.
- [tools/padtest.py](tools/padtest.py): the padded-build tests (`make padtest`), with
  [../tools/padlib.py](../tools/padlib.py).
- [tools/segdiff.py](tools/segdiff.py): one file's code against its target, with a diff.
- [tools/asmcheck.py](tools/asmcheck.py): an assembly module against the image, line by line.
- [tools/disasm.py](tools/disasm.py): a range of the image, with relocations marked.
- [tools/relorder.py](tools/relorder.py): the relocation order the compiled objects give,
  against TLINK.EXE's.
- [tools/symcheck.py](tools/symcheck.py): names the objects need that none defines.
- [tools/mktarget.py](tools/mktarget.py): a target table for a heap file from BCC.EXE's (../bcc).
