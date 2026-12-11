# bc20/tasmx: Borland C++ 2.0's TASMX.EXE, as source

TASMX.EXE is the protected-mode Turbo Assembler 2.51 of Borland C++ 2.0. It is a New
Executable (NE) program that DPMILOAD.EXE (see [../dpmiload/](../dpmiload/)) runs under a
DPMI host. Its DOS stub starts DPMILOAD.EXE, or plain TASM.EXE when no DPMI host is there.
It shipped as a 109,234-byte `.EXE`. The assembler files in [src/](src/) rebuild it byte for
byte.

## Status

| | |
|---|---|
| The original | `BIN/TASMX.EXE` of Borland C++ 2.0, 109,234 bytes, SHA-256 `d1cf3399545b567c58e30b18fa5cfa53c513f8c0bc7159e3def7e819b8e8d2cc` |
| Build | **byte-identical** to the original |
| Source | [STUB.ASM](src/STUB.ASM) (the DOS stub), [TASMX1.ASM](src/TASMX1.ASM) and [TASMX2.ASM](src/TASMX2.ASM) (SEG1, the first code segment of the protected-mode assembler, cut between the two modules at 0A8AAh), [TASMX2B.ASM](src/TASMX2B.ASM) (the other three code segments) and [TASMX3.ASM](src/TASMX3.ASM) (its data segment, DGROUP: every variable and table a label), with [DGROUP.INC](src/DGROUP.INC) (the fields of the heap blocks). The code is instructions throughout, named after [../tasm/](../tasm/)'s routines where they match, and commented: TASM's comment for each matched routine, adjusted for protected mode, and comments of their own for TASMX's routines and entry points. What is still bytes in the code is what TASM 2.51 cannot write: the opcode of four forward near jumps it would make short (their displacement is an expression), two word-immediate forms it would shorten, and the zero bytes that word-align the ends of the original modules; plus the text and tables of SEG4 (the command-line messages, the help screen, the option table). The data segment is laid out with labels: messages one to a line, the tables that point at them as offsets, the keyword tables as counted strings, and each variable of the uninitialized data its own item. The source can be changed by any size (see [Changing the source](#changing-the-source)). |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)),
then run `make check` (or `../../.venv/bin/python tools/build.py`).

## The source

- **Modules.** DOS TASM 2.51 runs out of memory assembling the whole program as one module, so
  the code is three modules and the data a fourth: TASMX1.ASM (SEG1 up to 0A8AAh), TASMX2.ASM (the
  rest of SEG1; its SEG1 is word aligned so that EVEN works), TASMX2B.ASM (SEG2, SEG3 and SEG4,
  and the entry point) and TASMX3.ASM (DGROUP). TASMX2.ASM and TASMX2B.ASM were one module, with
  only 11 KB left; split at SEG2, they have 169 KB and 269 KB (TASMX1.ASM 132 KB, TASMX3.ASM
  228 KB). `make check` prints what TASM reports for each. Each public, extrn, label or equate
  costs memory (about 40 to 60 bytes); comments cost nothing. If a module runs out, move a
  module boundary or split a module again (a new module goes into tools/build.py's MODULES, in
  link order) rather than dropping names.
- **Names.** The routines and their entry points are named after TASM.EXE's
  ([../tasm/src/](../tasm/src/)) where the code is the same: the two programs' code was aligned
  instruction by instruction, routine by routine, and a TASMX label that sits where TASM has a
  name (or that the same jumps and calls reach) has TASM's name. Where TASM has a name at an
  instruction TASMX had no label for, TASMX has it too, written `NAME label near` so that it does
  not end a `@@` scope. TASMX's own routines (the heap, the DPMI and DOS calls) and the entry
  points TASM has no name for (`NAME_1`, `NAME_2`...) have names of their own. One TASM name is
  not used because the code does not fit it: TASM's IS_RECORD_AX tests for a text macro or an
  alias (TASMX: IS_TEXT_OR_ALIAS). The variables and tables have TASM's names (TASMX3.ASM's
  labels), and code that loads a table's or message's address writes its name
  (`mov dx, CRLF_TEXT`) where TASM's does. 25 code addresses that the code passes as numbers
  had no label and got one for the change below (SUBST_FIND_PARAM, STATEMENT_MASM,
  ASSEMBLE_STATEMENT_2, the near stubs SYMTAB_VALUE_LINE_NEAR and the like...).
- **Comments.** Each routine's comment is TASM's for the routine of the same name, with two
  changes for protected mode: a record that TASM addresses by its segment in ES is a far
  pointer here (a handle in AX made an address ES:BP by HANDLE_ADDRESS), so "the symbol ES"
  reads "the symbol ES:BP"; and DGROUP addresses in TASM's comments are given as TASMX3.ASM's
  names, or as TASMX's offsets. Where TASM's comment covers several routines that TASMX puts
  apart, the others point at it ("see the comment at ..."). TASMX's heap (HEAP_INIT,
  ALLOC_BLOCK, HANDLE_ADDRESS and the rest) and its other own routines have comments written
  for TASMX. A few of TASM's comments do not fit the code, and TASMX's say so where it has the
  same routine: OPERAND_OVERRIDE_BODY (it builds the SYMTYPE and .TYPE flag byte, not a segment
  override), TRIAL_FAIL_OR_SHORT (MASM's `type PTR expression`), the WRITE_TYPEDEF entries (reached
  through a table, so "no caller found" is wrong), FATAL_XREF_WRITE (XREF_NOTE_NAME for every
  symbol; the 8Eh it passes is a code offset, XREF_NOTE_NAME_NEAR, not EQU_EMPTY_TEXT) and
  IS_TEXT_OR_ALIAS.
- **Records.** DGROUP.INC has TASM's equates for the fields of each kind of heap block: the
  symbol (`SYM_`, and by its kind `LABEL_`, `SEG_`, `MEMBER_`, `FIELD_`, `STRUC_`, `MLABEL_`...),
  its data block (`DATA_`, `TEXT_`, `MAC_`, `REC_`...) and the lists hung off it, the value record
  (`VALUE_`), the operand (`OPND_`), the source record (`SRC_`), the object item and stream entry
  (`OBJ_`, `OSEG_`, `OPUB_`...), the error record (`ERR_`), and the kinds named later in TASM's
  source (its FIELDS.INC: the heap's free blocks, the listing buffers, cross-reference entries,
  include paths, text blocks, data lists, stream, debug and type entries; its DGROUP.INC: the
  save blocks, pass list entries, operand pool and real-number work record). The offsets are TASM's: each kind
  was checked against the TASMX routine that builds it (NEW_SYMBOL, NEW_OPERAND,
  INIT_SOURCE_RECORD, NEW_OBJ_ITEM, ERROR_REPORT_FAR...), and at each of the 1,400-odd
  instructions where TASM's code names a field and TASMX's has the same instruction, the offset is
  the same. The code writes a field's name (`es:[bp+SYM_KIND]`, `[di+SRC_FLAGS]`) where TASM's
  writes it at the same instruction, where TASMX's own instructions differ but the block is plain
  (after NEW_OBJ_ITEM, say), and where another named field of the same block is used in the same
  straight run of code (about 3,050 references; 1,071 of them carried from TASM's later naming
  at the aligned instructions, and 59 more where TASMX's instructions differ from TASM's in the
  same routine: a link TASM loads into ES that TASMX passes to HANDLE_ADDRESS, say). The 71
  `[bp+N]`, `[bp]` and `[reg+N]` references left as numbers are the heap's own block headers in
  TASMX's heap routines, and the offsets TASM's source also leaves as numbers (bytes of text,
  words of multiword numbers, DGROUP tables called through, a hash table slot at ES:BP).
- **The data segment** (TASMX3.ASM): every variable and table is a label with its description,
  the initialized data up to 36A0h and the uninitialized data (from DATA_END) after it, then the
  stack (STACK_BOTTOM, 400h bytes, to STACK_TOP); each label of TASM's M7.ASM is here under the same name, at its
  address less 2 (TASM's names for the messages, fragments, texts and tables: `ERR_`, `FRAG_`,
  `TXT_`, `BANNER_TEXT`, `ERROR_MESSAGES`...), lines split where TASM puts a
  label inside one (`PROLOG_SUB_SP_VALUE`). Messages and texts are one to a line; the error
  message table (ERROR_MESSAGES: the message of each error number) and the fatal, fragment,
  symbol-table and generated-code tables are `dw offset` entries; error messages put their
  shared fragments in with `FRAG, F_NEED` and the like; the six keyword tables are counted
  strings. Names M7.ASM lacks are TASMX3.ASM's own, from the text or marked "(inferred)".

## How it is put together

- **The stub**: one code segment that holds its own data and messages (413h bytes), then a
  byte-aligned stack of C8h bytes. It is assembled with TASM 2.51 and linked with TLINK 4.0
  as a DOS program. The entry point starts with `int 3`, as DPMILOAD.EXE's does.
- **The program**: five segments. Four are code: the protected-mode builds of TASM.EXE's four
  code segments ([../tasm/](../tasm/)), close to them but not the same bytes. The fifth is
  DGROUP. They are assembled as four modules and linked with TLINK 4.0 into a DOS program, one
  segment after another.
- **The NE file: our own writer.** TLINK 4.0 writes NE files (`/Twe`), but not this one.
  TASMX.EXE has the NE header at a 512-byte boundary, the stub's size field ending where the
  NE header's tables end, NE flags 02h, and a checksum. That is Microsoft LINK 5.10's layout
  (the header's linker version is 5.10). [../tools/mz2ne.py](../tools/mz2ne.py) writes it from the
  DOS program and the stub, with the segments, entry point and stack that
  [tools/necfg.py](tools/necfg.py) reads from TLINK's map and the program at each build, as
  follows:
  - each place the DOS program's relocation table names becomes a selector fixup;
  - there is one relocation record for each pair of segments, its places chained from the
    highest offset down;
  - the checksum is the 32-bit sum of the file's doublewords.
  This is a native difference: Borland built the file with another linker, which we don't
  have.
- [tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). `../../.venv/bin/python ../tools/genloop.py tools/gen/tasmx.py` regenerates the draft that src/TASMX1.ASM and TASMX2.ASM started from (stub.py: src/STUB.ASM); the source has been edited by hand since (names, comments, the module split and the changes below), so `--check` no longer gives the committed source. The routine names in tools/gen/tasmx_names.tsv were updated to the reviewed source's on 2026-12-11 (each address takes the label the source has at that `;@` address), so a regenerated draft has today's names; it still does not equal the source. [../tools/ne2mz.py](../tools/ne2mz.py) makes the DOS image of TASMX.EXE's segments that the draft is generated from.

## Changing the source

The source can be changed by any size, in any segment, and the build still runs: every address
is a name that TASM and TLINK work out, none is a number that holds only at Borland's layout.
`make check` then says the build differs from the original, and build/link/TASMX.EXE is the
changed program. This was tested by padding (below).

- **DGROUP names are link-time symbols.** Each variable and table is a label in TASMX3.ASM, public
  there. Each code module declares the ones it uses in its `extrn NAME:abs` lines at the top. With
  an absolute external, `mov si, NAME`, `ds:[NAME]` and `NAME+k` keep the encodings the numbers
  had (word immediates and displacements, with a fixup), so the unchanged build stays
  byte-identical, and when data is added the code follows. A module that starts using a name it
  did not use needs the name added to its extrn lines (TASM says "Undefined symbol" until it
  is). A new variable is a new label in TASMX3.ASM, made public, and declared in the modules
  that use it.
- **Put new data between items, not inside one.** Where the code addresses a place inside a table
  or buffer it writes `NAME+k`, NAME the label of the item that holds it (the uninitialized data
  is one item per name, sized up to the next name, so `ENVIRONMENT_SEGMENT+19h` lies inside
  ENVIRONMENT_SEGMENT's item). Data inserted inside an item would move what `NAME+k` points at.
- **Code addresses are labels.** The routines the code passes as numbers (callbacks in SI or BX,
  handler words stored in DGROUP, the listing layouts, the option table) are `offset NAME`; the
  listing layout tables in TASMX3.ASM (LAYOUT_PAGE_HEADINGS ... LAYOUT_SYMTAB_PLAIN) give their
  field descriptors as `dw NAME`; the four hand-coded forward jumps are `db 0E9h` with
  `dw TARGET-($+2)`; `mov sp, STACK_TOP` sets the stack.
- **The NE header follows.** tools/necfg.py computes the segments' starts, lengths and memory
  sizes, the entry point and the stack from TLINK's map and the DOS program at each build
  (DGROUP's length in the file is where TLINK's image ends, the start of the uninitialized
  data). It used to be a fixed table, so any change in size gave a broken NE file.
- **SEG1 has 137 bytes of room.** It is FF77h bytes long, and a segment is at most 64K: a 138-byte
  addition fails with TLINK's "Segment SEG1 exceeds 64K". Larger additions to SEG1's code
  (TASMX1.ASM and TASMX2.ASM) need code moved to SEG2 (TASMX2B.ASM), which has about 44 KB of
  room, SEG3 or SEG4, and called far. `make check` prints the room left in SEG1.
- **Short jumps.** Most conditional jumps are short; code inserted between one and its target can
  put it out of range, which TASM reports ("Relative jump out of range"). Reverse the condition
  around a near `jmp`.
- **The stub** (STUB.ASM) addresses its buffers and messages by name too, and can change size:
  mz2ne.py pads it to a 512-byte boundary whatever its size.

**Padded builds.** Pads of nops in the code, bytes in the initialized data and `?` bytes in
the uninitialized data were put in at the start of SEG1, in TASMX1.ASM (before PARSE_HEX_LONG),
in TASMX2.ASM's SEG1 (before DIR_INCLUDE), in SEG2 (before HEADING_SYMBOLS), at the start of
SEG3, in SEG4 (before FIND_OPTION), at the start of the data (before EXIT_CODE), in its middle
(before MEMBER_VALUE_ROUTINES), at the start of the uninitialized data, before LINE_BUFFER and
before the stack: 1 or 3 bytes at each point; 16 bytes at each; 300 bytes at each point of
SEG2, SEG3, SEG4, the data and the uninitialized data, with 134 bytes in SEG1; odd sizes from 3
to 301 bytes; one byte in the data alone; seven in the uninitialized data alone; 137 bytes at
the start of SEG1; and 7 bytes in the stub's messages.
Each padded TASMX.EXE was run under a DPMI host (BC 3.0's DPMIRES with BC 2.0's DPMILOAD.EXE,
in DOSBox-X) on two test sources (simplified segments, STRUC, RECORD, macros with REPT and IRP,
conditionals, FPU instructions, EXTRN and PUBLIC, local labels, a listing with cross-reference,
/zi; Ideal mode with ARG, USES and LOCAL): the object files and listings (dates and times
aside) were the same as the original TASMX.EXE's in every case. The same pads in the source
before these changes give a TASMX.EXE that does not assemble the tests.

**Run the padded builds yourself:** `make padtest` (or `../../.venv/bin/python tools/padtest.py`).
It copies src/ to a scratch directory, puts in the pads, builds the copy with tools/build.py and
compares the padded TASMX.EXE with Borland's on the sources in [tests/](tests/), in about half a
minute: a control without pads, 1 to 7 bytes, 16 bytes and 300 bytes at the points above, 137
bytes in SEG1, and a negative control (2 bytes inside STATEMENT_HANDLER_TABLE, which must make
the outputs differ). It exits with 0 when all of them come out as expected. It needs DOSBox-X and
a DPMI host: Borland C++ 3.0's DPMIRES.EXE, DPMI16BI.OVL and DPMILOAD.EXE, from the directory
named by BC30_BIN or from toolchains/BC30/BIN (BC 3.0 is not one of the toolchains
scripts/setup-toolchains.py installs). Each assembly runs in a DOSBox-X session of its own: with
several in one session the host loses memory, and a padded TASMX could hang or list a `[BP+n]`
symbol without its "+". The host's "Protected mode error 8003" as TASMX exits comes or goes with
the offset of the stack, so the comparison leaves it out.
