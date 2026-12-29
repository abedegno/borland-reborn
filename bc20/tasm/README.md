# bc20/tasm: Borland C++ 2.0's TASM.EXE, as source

Turbo Assembler 2.51 is the assembler of Borland C++ 2.0. It shipped as a 106,521-byte
`.EXE` written in assembler. The 23 modules in [src/](src/) rebuild it byte for byte with
TASM 2.51 itself and TLINK 2.0.

## Status

| | |
|---|---|
| The original | `BIN/TASM.EXE` of Borland C++ 2.0, 106,521 bytes, SHA-256 `712e4127e470e056c8b7ddda802039f1fe64b509941ba8d820ff8bc7a955c57a` |
| Build | **byte-identical** to the original |
| Source | one file of [src/](src/) for each subject (see [The files](#the-files)), each with a head that says what it does. All code is decoded as instructions; the bytes left as `db` in the code segments are padding (a NOP or a 0 to an even address, the 0s probably TLINK's fill between Borland's own modules) and two word immediates (`81h` forms) TASM would shorten, each with a comment. Every routine is named and has a comment (its own, or a shared one above a group); jumps into the middle of a routine go to a named `label`. Local labels are `@@n`. The variables and tables in DGROUP are labels in DATA.ASM, public, each with its description; the other modules declare the ones they use as `extrn NAME:abs` (see [Changing the source](#changing-the-source)). The data is laid out item by item, messages one to a line, keyword lists word by word, tables of pointers into DGROUP as `dw DGROUP:name`, and code refers to messages and tables by name. Fields of TASM's heap blocks and records are named as equates by kind of block (equates, not STRUCs, because the symbol kinds overlay one offset): the symbol entry's header (`SYM_*`) and its kinds' parts (`UNDEF_*`, `LABEL_*`, `SEG_*`, `GRP_*`, `EXT_*`, `MEMBER_*`, `FIELD_*`, `EQU_*`, `STRUC_*`, `MLABEL_*`), symbol data blocks (`DATA_*`, `TEXT_*`, `MAC_*`, `STRUCD_*`, `REC_*`, `ALIAS_*`) and the lists hung off them (`MPARAM_*`, `MBODY_*`, `RFNODE_*`, `SMNODE_*`, `INST_*`), value records (`VALUE_*`), operand records (`OPND_*`), source records (`SRC_*`) and their text blocks (`TBLK_*`), include paths (`INCP_*`), object items and data stream entries (`OBJ_*`, `OSEG_*`, `OGRP_*`, `OEXT_*`, `OCOMM_*`, `OPUB_*`, `ODEP_*`, `SENT_*`, and `DLIST_*`, `DUP_*`, `DENT_*`, `ORG_*`, `FIXB_*`, `FIX_*`), the line and debug entry streams (`LNE_*`, `DQC_*`, `DLINE_*`, `DSTEP_*`, `DSCOPE_*`, `DSEND_*`, `DLOC_*`, `DSYM_*`), type, local symbol and MODEND items (`OMEM_*`, `OFLD_*`, `OSTR_*`, `OTYPE_*`, `OLOC_*`, `OMOD_*`), error records (`ERR_*`), the heap's free blocks and handle tables (`FBLK_*`, `HTAB_*`, `HFREE_*`), the PSP (`PSP_*`), the command line's option sets and @file stack (`OPTSET_*`, `RSTK_*`, `OPTTAB_*`), the listing's text buffers, field descriptors and layouts (`TBUF_*`, `LFLD_*`, `LAY_*`, `SCOL_*`, `SSEC_*`), cross-reference entries and records (`XENT_*`, `XREC_*`), the save blocks of nested structures, procedures, segments and DUPs (`SSAVE_*`, `PSAVE_*`, `GSAVE_*`, `DSAVE_*`), /m pass list entries (`PE_*`), operand pool blocks (`OPOOL_*`), the real-number work record (`RW_*`), DOS country information (`CTRY_*`) and OMF records (`OMFR_*`); a name whose comment says (inferred) is less certain. They are all in [RECORDS.INC](src/RECORDS.INC). The bits of the flag words, DOS function numbers and other codes are named in [CONST.INC](src/CONST.INC), the error messages' numbers in [ERRNUM.INC](src/ERRNUM.INC); [../tasmx/](../tasmx/) is built with these two files as well. They are used wherever the code addresses a block whose kind is known (about 3,110 references). 63 numeric offsets are left, none a field of a heap block whose kind could be told: 8 `[bp+n]` stack frame slots (INT18_HANDLER), bytes of strings and text, words of multiword numbers (the IEEE packing of REAL_TO_DOUBLE and REAL_TO_FLOAT, products of SIGNED_MUL and MUL_CHECKED), entries of DGROUP tables called through (DATA_VALUE_HANDLERS), a 3-byte macro-body line entry's length byte, NEW_OBJ_ITEM's clear of +1Ch and +1Eh before the item's kind is known, and FREE_PENDING_LISTS's `es:[0]`, a link of two kinds of save block. DGROUP variables read through `ss:` are named too. Its handler tables (34, with 1,041 entries) are `dw offset` entries that name the routines they point at, each routine public in its module. |

## The files

| File | What it has |
|---|---|
| MAIN | the start, the command line and its options, messages on the screen, the exit |
| MEMORY | memory blocks |
| LISTING, SYMTAB | the listing; the cross-reference and the symbol tables |
| SYMBOLS | the names a program defines: checking, defining, their places and values |
| MACROS, LEXER | macro arguments and expansion, the lines read; the tokens of a line |
| DOSCALLS, SOURCE, ERRORS | the calls of DOS; source, include and macro lines; errors and warnings |
| OBJECT, OMF | the object module in memory; its records in the file |
| LOCATION | the location counter, the bytes emitted, segments and procedures opened and closed, further passes |
| NUMBERS, OPERANDS, EXPRESS | numbers and reals; operands and operators as values; the parser of expressions |
| PROLOG | entry and exit code of procedures, PUBLIC, END, ORG and = |
| ENCODE, INSTRUCT | the bytes of instructions and data items; one routine for each instruction |
| DATADEFS, DIRECTIV | DB to DT and structure values; one routine for each directive |
| ASSEMBLE | the passes over a file, statement by statement |
| DATA | all tables, texts and variables |
| RECORDS.INC, CONST.INC, ERRNUM.INC | the fields of the records; flags and codes; error numbers |

[../tasmx/](../tasmx/) has the same files.

## Building

Install Borland C++ 2.0 and Turbo C 2.01 with `scripts/setup-toolchains.py`
([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make check` (or `../../.venv/bin/python
tools/build.py`).

## How Borland built it

- **Assembler.** TASM.EXE is hand-written assembler: 286 instructions, `enter`, and far
  calls between its four code segments (frames 0000h, 0F9Bh, 1455h and 1459h). DS and SS
  are DGROUP (frame 15F6h); the start-up code moves the stack into DGROUP.
- **The linker: TLINK 2.0** (Turbo C 2.01's), not TLINK 4.0: the header has TLINK 2.0's
  layout (relocation table at 22h, `fb 20` in the reserved bytes).
- **Modules.** TLINK writes the relocation table module by module, each module's fixups in
  the order TASM writes them. TASM.EXE's table shows the source was split into modules
  that each put code into several segments (the first one, for example, into CODE0, the
  second code segment and the fourth). The files of src/ are smaller than
  Borland's modules, cut where the relocations stay in the same order: Borland's first is
  MAIN.ASM with HEAP_INIT of MEMORY.ASM, the second MEMORY to SYMTAB, the third SYMBOLS to ERRORS,
  then OBJECT, OMF, LOCATION to ASSEMBLE, and DATA; their names and exact
  boundaries are not known, only the relocation order they must give. Inside a module TASM
  writes each segment's data in the order the segments were declared, and moves fixups of
  forward references; in Borland's third
  module CODE0's fixups come first, so SYMBOLS, MACROS and LEXER are linked before DOSCALLS, SOURCE
  and ERRORS.
- **`nosmart`.** TASM turns a far call to a label of the same segment into `push cs` and a
  near call. In the original those calls crossed module boundaries; here the few that stay
  inside one module are wrapped in `nosmart` / `smart`.

## Changing the source

The source is position-independent: code and data can be added or removed almost anywhere, by
any amount, and the linker places everything (the exceptions are listed below). The build is
still byte-identical.

**What makes it so.**
- **DGROUP names are link-time symbols.** The initialized data starts at DGROUP:1, right
  after the last byte of code, so any change in code length moves all of DGROUP. DATA.ASM
  defines every DGROUP name as a label and makes it public: the data items, the BSS (one
  `db n dup (?)` item per name) and the 7 variables at the bottom of the stack segment (STK
  is in DGROUP, so their offsets are group offsets). The code modules each
  declare `extrn NAME:abs` for only the names they use. With `abs`, `mov si, NAME`, `ds:[NAME]` and `NAME+k` keep the encodings an
  equate gave, but the linker supplies the value.
- **No address is written as a number.**
  - Routines passed in a register, routine pointers in variables and tables, and interrupt handlers
    are `offset NAME`. A label inside a routine that is reached this way is written `NAME equ $`,
    because a `NAME:` label would end the `@@` scope around it.
  - Variables, texts and tables are used by name; a place inside one is `NAME+k`. The end of a
    table has a label of its own (SYMTAB_SECTIONS_END).
  - Data in the code segments has names as well: 'TASM.CFG' (CONFIG_FILE_NAME) and the INT 18h
    routine table (INT18_TABLE). The stack's top is STACK_END, and the start-up code given back to
    the heap ends at STARTUP_CODE_END.

**What is not position-independent.**
- PARSE_THREE_OPERANDS (the last code of CODE0, in ASSEMBLE.ASM) runs on into C0F9B, whose
  `call near ptr $-6Ch` goes back to PARSE_SECOND_OPERAND's `@@3` at 0F944h. Code between
  0F944h and the end of CODE0 must keep its size, and nothing may be added after
  PARSE_THREE_OPERANDS in CODE0. The call cannot be written with a name: TASM refuses a near
  call to another segment, and with an extern TLINK 2.0 reports a fixup overflow.
- The `db 0` and `db 90h` fills that align code are placed by hand. When code moves they
  only cost speed.
- Tables that the code indexes as a whole (STATEMENT_HANDLER_TABLE, the keyword lists and their
  slots) and records addressed as `NAME+k` must stay in one piece. Put new data before or after
  them, not inside.
- Field equates (RECORDS.INC) are offsets inside a block, not addresses, so they
  do not move with the code or data.

**Rules for a change.**
- A DGROUP name used for the first time in a code module must be added to that module's `extrn`
  list.
- New data goes in DATA.ASM as a labelled item. If other modules use it, make it public. A new
  variable that starts without a value goes in its BSS.
- A routine that another module or a pointer reaches needs a label, made public where
  needed.

**How it was tested.** Besides `make check`, 21 padded builds were run beside Borland's
TASM.EXE in one DOS session (so the source files' times are the same). Five assemblies were
compared, with the date, time and output file names masked in the listings and logs:
macros, structures, records, cross-references, `/zi`, include files and `.386`, once
plainly and once with `/dEXTRA /m2 /w2`; errors and warnings with `/x`; `.model large,c`
procedures with arguments, locals, Ideal mode, elseif chains, `.fardata` and real numbers
with `/la /m3 /mx`; and explicit segments, groups and `org` with `/s /n /zd`. All 16 outputs
(OBJ, LST, XRF and console logs) were the same for every padded build. The pads were:
- 1, 2, 3 or 5 bytes in CODE0 in each code module, in C0F9B, in C1455 and in C1459;
- 16, 32 and 301 bytes in CODE0;
- 2 and 301 bytes at the start of DATA, a 7-byte string in the middle of DATA, and 7 bytes
  at the start of the BSS;
- 3, 5, 9 and 11 bytes between tables: after SYMTAB_SECTIONS, among the listing layout
  records, before TXT_ORG_100H and before STATEMENT_KEYWORDS;
- most of the above at once;
- C1459 made 55 bytes shorter (a line of the help text taken out).

As committed before this change, one byte of code or data anywhere made TASM hang or write
wrong output.

**Run the padded builds yourself:** `make padtest` (or `../../.venv/bin/python tools/padtest.py`).
It copies src/ to a scratch directory, puts in the pads, builds the copy with tools/build.py and
compares the padded TASM.EXE with Borland's on the sources in [tests/](tests/), in about ten
seconds. It runs a control without pads, pads of 1 to 11 bytes, of 16 and of about 300 bytes at
18 points (`--list` shows them), and a negative control: 2 bytes inside
STATEMENT_HANDLER_TABLE, which must make the outputs differ. It exits with 0 when all of them come out as
expected. After a change to src/, run it as well as `make check`; if a routine or table that a pad stands
before has been renamed, it says so (POINTS in tools/padtest.py).

**Memory headroom.** DOS TASM 2.51 has to hold every name of a module at once: each public,
extern, label or equate costs about 40 to 60 bytes, comments cost nothing. All modules here have
more than 200 KB left ("Remaining memory" in TASM's output). A module can be cut in two at a
routine that no short jump crosses; the new file goes into MODULES in tools/build.py, in link order,
and `make check` says whether the relocations kept their order.

[tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). `../../.venv/bin/python ../tools/genloop.py tools/gen/tasm.py --check` regenerated src/ while it was still the draft; the hand-edited source no longer matches it.
