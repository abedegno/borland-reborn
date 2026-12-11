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
| The core | [core/TLINK.ASM](src/core/TLINK.ASM) (0000h..BF90h of the image) and its data [core/TLDATA.ASM](src/core/TLDATA.ASM) assemble to the original bytes. All of the core is decoded as instructions and tables (the object-record and COMENT dispatch tables, the fixup methods, the .DEF lexer and keywords), every routine is named and has a comment, and the messages are named (`M_` numbers in TLINK.ASM, `MSG_` texts and `MESSAGE_TABLE` in TLDATA.ASM). The variables of TLINK's tables (the segment DS points at) are named by `equ` at the top of TLINK.ASM, 515 of them with a comment each; only the ten lines where the code points DS somewhere else (DGROUP, a stub's EXE header, a far string) still use numbers. The records the core keeps in the heap and in its buffers are STRUCs after the equates (38 of them: the segment's two parallel entries SEGDEF_ENTRY and SEGMENT_ENTRY, the output frame FRAME_ENTRY, SYMBOL_ENTRY, NAME_ENTRY, MODULE_ENTRY, the pool record POOL_REC, the communal, import, export and .DEF records, the NE entry table, and the Turbo Debugger records), and their fields are used by name (`es:[di+SD_LENGTH]`); the stack frames of the 45 routines that set up BP are named the same way (`[bp+CG_GROUP_NAME]`). Each field and slot has a comment with the routines it comes from, "(inferred)" where it is a guess. Numbers are left only where they are not record fields: 37 operands (text of a counted name, an OMF record in the input buffer, the FBOV header and the `_COMDEF_` name being built, a sort array) and 6 `[bp+N]` (variable arguments, BP pointing into a code table). Every line still carries its address (`;@05606`). |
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
| [core/TLINK.ASM](src/core/TLINK.ASM) | 0000..BF90 | the linker: options, object and library reading, segment layout, fixups, the map, the EXE |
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
  (`-zCCODE2`). The files come from the bcc20 reconstruction with TLINK's differences: five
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
  an error: BAD_RECORD and SKIP_TYPDEF are NOPs that fall into SKIP_RECORD, whose count
  (SKIPPED_RECORD_COUNT) is cleared once, before pass 1, and never read.
- SUM_DEBUG_COUNTS adds the modules' counts into the Turbo Debugger header at 4D8h, all but one:
  the count of coverage records (MD_DEBUG_BLOCK_COUNT) goes to `es:[3E6h]`, which is
  RECORD_DATA_SEGMENT, overwritten in pass 2 before anything reads it.
- PUT_FAR_STRING reads OUTPUT_POINTER through the string's segment; it works because its only
  caller passes a string in TLINK's tables.
- The environment segment is kept at DGROUP:0 (DGROUP_ENV_SEGMENT), the first word of
  HEAPHEAD.ASM's ACTIVE_HEAP: STARTUP writes it there, and FIND_PROGRAM_PATH and READ_STUB read it.
- A .DEF file's SEGMENTS line may give a number after the class; DEF_SEGMENT_FIRST stores it
  (DSEG_NUMBER) and nothing reads it. An EXPDEF export (COMENT A0h) keeps the raw OMF flag byte,
  which later code reads with the .DEF meanings (8 ordinal given, 1 resident), so an EXPDEF's
  resident flag and ordinal seem to be lost (from reading the code, not tested).
- Some routines were misnamed and are renamed: PROCESS_DEF_IMPORTS (it walks IMPORT_LIST, not the
  exports), P1_COMDEF_NAMES and RESOLVE_COMMUNALS (they read and resolve communals; both can warn
  "%s conflicts with module %s"), MARK_BITMAP_SEGMENTS (it marks segments, not externals), and
  the variable DEBUG_SEGMENT_BASE (a segment's offset in its frame, not its length). A later
  review renamed more: MARK_DEBUG_SEGMENT and DEBUG_SEGMENT_BITMAP (segment indexes, not
  externals), RECORD_32BIT and BAD_RECORD_LENGTH (an odd record type, and a record over 2300h
  bytes), PUBLIC_SORT_KEYS, COMPARE_PUBLIC_ADDRESSES, COMPARE_PUBLIC_VALUES and BUILD_PUBLIC_LIST
  (they sort public symbols, not segments), NE_ADD_RELOCATION (it builds every NE relocation),
  FIND_SYMBOL_DEBUG_SCOPE and WRITE_SOURCE_ENTRY.
- A third review checked every other routine. It renamed 44 whose names said something false
  (each comment gives the old name as "formerly"). The biggest group is the layout and output
  phases, which were named after one side step: CHECK_GROUPS is ASSIGN_FRAMES, CHECK_STACK is
  LAYOUT_FRAMES, SEGMENT_IN_TWO_GROUPS is LINK_COMBINED_SEGMENTS, ENTRY_POINT_ADDRESS is
  WRITE_DEBUG_HEADER, MAP_ENTRY_POINT is WRITE_EXE_HEADER, CHECK_COMMON_SIZES and COMMON_TOO_BIG
  are ALLOCATE_COMMUNALS and ALLOCATE_COMMUNAL, RESET_SEGMENT_MARKS is BUILD_DEBUG_SEGMENTS,
  NUMBER_DEBUG_SYMBOLS is WALK_DEBUG_SYMBOLS, WRITE_DEBUG_SEGMENTS is WRITE_DEBUG_TABLES,
  FIND_SEGTABLE_NAMES is DEFINE_EXEINFO_SYMBOLS, DEF_DEFAULTS is READ_DEF_OR_DEFAULTS and
  EXPORT_NON_PUBLIC is RESOLVE_EXPORTS. The NE output routines are now BUILD_NE_HEADER (was
  NE_CHECK_DATA), WRITE_NE_HEADER (WARN_NO_START), WRITE_NE_STUB (STUB_HEADER_ROOM),
  BUILD_NE_SEGMENT_ENTRY (NE_ALIGNMENT), WRITE_NE_RELOC_COUNTS (WRITE_NE_SEGMENT_DATA),
  NE_COUNT_IMPORT_RELOCS (NE_VIRDEF_IMPORT) and SKIP_ORDINALS_BUNDLE (FIRST_BUNDLE). The output
  image is kept in pages for every output kind, not only COM files, and there is no swap file:
  COM_OFFSET, COM_OFFSET_KEEP and ADDRESS_TO_COM_OFFSET are LOCATE_IMAGE_BYTE, LOCATE_IMAGE_BYTE_KEEP
  and ADDRESS_TO_IMAGE_BYTE, and OPEN_IMAGE_PAGES is FLUSH_IMAGE_PAGES. The routines named for
  overlays that handle the floating-point fixup names FIARQQ..FJCRQQ are FIND_FP_FIXUP_NAME (was
  FIND_LOCATION_KIND) and NE_FLOAT_OSFIXUP (OVERLAY_MANAGER_FIXUP). The command line is read by
  NEXT_CMDLINE_CHAR (a lexer, was PARSE_OPTION) and READ_FIELD (one field, was READ_CONFIG);
  FILE_LIST_OPTION (NE_IGNORE_OVERLAYS) and OVERLAY_OPTION_OFF (RESET_PASS) act on the /o and /v
  markers in the file lists. The others: FINISH is FAIL_EXIT (the error exit), MODEND_START is
  MODEND_NEXT_MODULE, APPLY_FIXUPS is LIDATA_RELOCATIONS, P1_SCAN_FIXUPS is LIDATA_REPEAT_COUNT,
  COUNT_RELOCATION is RELOC_TABLE_OVERFLOW, FIXUPP_THREADS is P1_FIXUPP_NE, DATA_SCOPE_SEGMENT is
  DATA_VIRDEF_SEGMENT, DECODE_SELF_RELATIVE is DECODE_IN_FRAME, COMPARE_BY_FRAME is
  COMPARE_SEGMENT_ORDER, FIND_ENTRY_7EE is FITS_PACKED_FRAME, FIND_NAME_ENTRY is DEBUG_NAME_NUMBER,
  IGNORE_RECORD is STOP_RECORDS (record F1h ends the reading of a file), DEF_NAME_HASH is
  DEF_FIND_OR_ADD_NAME and UNUSED_PUT_NAME is UNUSED_PUT_MODULE_NAME. Many other comments were
  corrected, and the bugs this review found are in [../FINDINGS.md](../FINDINGS.md).
- TLINK.EXE keeps no symbols. Names come from bcc20 and bc20/cpp where the code is shared, and
  are descriptive elsewhere.

## Changing the source

The core (src/core/TLINK.ASM) can grow or shrink: every address in it that points at code or at
data in its own segment (CODE0) is a name, so TASM and TLINK work out the value wherever the code
ends up.
- 45 operands that gave data in CODE0 as a number use the table's name plus an offset
  (`offset EXTENSIONS+8`, `offset BUILTIN_NAMES+0CEh`, `cs:DEF_CHAR_CLASSES[bx]`, ...); new
  labels: TYPE_COUNT_BYTES, E6_EXTRA_LENGTHS, FIXUP_TARGET_FORMATS, COVERAGE_KIND_TABLE,
  DEBUG_TYPE_TABLE, OVERLAY_MANAGER_SLOTS, PATH_PREFIX.
- The two tables of pointers that were bytes are `dw` lists: DEF_KEYWORDS (each entry points at
  its name, DEF_KEYWORD_NAMES+n) and PREDEFINED_NAMES (BUILTIN_NAMES+n and the variable that
  gets the name, CODE_NAME ...).
- The near jump written as bytes at 04BF0h is `db 0E9h` / `dw DEBUG_OVERFLOW-$-2`.
- DGROUP_ENV_SEGMENT is DGROUP:ACTIVE_HEAP (an external), not 0.
- The size of TLINK's tables is TLBSS_SIZE (7AC0h) where the core uses it (CHECK_MEMORY,
  CLEAR_TABLES). core/TLDATA.ASM still reserves the space as `db 7AC0h dup (?)`: change both.

Still numbers: offsets in TLINK's tables (TLBSS), such as `mov di, 0C4Eh`. TLINK.ASM alone lays
TLBSS out, from offset 0 of its own paragraph, so code or data growth does not move them.

How it was tested: `make check` and `make gate` stay byte-identical. Then a scratch copy got pads
of 3, 5, 7, 16, 16, 299 and 301 bytes in the core (at the start of the code, before EXTENSIONS,
BUILTIN_NAMES, READ_MODULE, DEFAULT_STUB, DEF_CHAR_CLASSES and FIND_DEF_KEYWORD), 301 bytes at
the start of TLDATA, and then TLBSS_SIZE raised to 7BD2h in both files. The padded TLINK.EXE ran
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
TLBSS alone, and a negative control (3 bytes inside BUILTIN_NAMES, which must make the outputs
differ), and exits with 0 when all of them come out as expected. The pads at "the start of the
code" go before SET_DEFAULTS, and a further run (corestart) puts 301 bytes before CORE_START and
DATA_SEGMENT. That run found GET_OPTIONS setting DATA_SEGMENT_PTR to the number 10h; it now says
`offset DATA_SEGMENT`.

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
- [tools/mktarget.py](tools/mktarget.py): a target table for a heap file from bcc20's.
