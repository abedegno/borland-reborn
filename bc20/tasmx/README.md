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
| Source | [STUB.ASM](src/STUB.ASM) (the DOS stub), [TASMX1.ASM](src/TASMX1.ASM) and [TASMX2.ASM](src/TASMX2.ASM) (the four code segments of the protected-mode assembler; the first is cut between the two modules at 0A8AAh) and [TASMX3.ASM](src/TASMX3.ASM) (its data segment, DGROUP), with [DGROUP.INC](src/DGROUP.INC) (the names of the variables and tables, and the fields of the heap blocks). The code is instructions throughout, named after [../tasm/](../tasm/)'s routines where they match, and commented: TASM's comment for each matched routine, adjusted for protected mode, and comments of their own for TASMX's routines and entry points. What is still bytes in the code is what TASM 2.51 cannot write: four forward near jumps it would make short, three word-immediate forms it would shorten, and the zero bytes that word-align the ends of the original modules; plus the text and tables of SEG4 (the command-line messages, the help screen, the option table). The data segment is laid out with labels: messages one to a line, the tables that point at them as offsets, the keyword tables as counted strings. |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)),
then run `make check` (or `../../.venv/bin/python tools/build.py`).

## The source

- **Modules.** DOS TASM 2.51 runs out of memory assembling the whole program as one module, so
  the code is two modules and the data a third. TASMX2.ASM is the tight one: TASM reports about
  11 KB left after it. Each public, label or equate costs memory there (about 40 to 60 bytes;
  DGROUP.INC's equates cost it in both code modules); comments cost nothing. If TASMX2.ASM runs
  out, move the module boundary (TASMX2.ASM's part of SEG1 starts at 0A8AAh, the end of
  TASMX1.ASM; its SEG1 is word aligned so that EVEN works) rather than dropping names. About 200
  of DGROUP.INC's equates are used only in TASMX1.ASM: guarding them with `ifndef` in TASMX2.ASM
  would give back some 9 KB there.
- **Names.** The routines and their entry points are named after TASM.EXE's
  ([../tasm/src/](../tasm/src/)) where the code is the same: the two programs' code was aligned
  instruction by instruction, routine by routine, and a TASMX label that sits where TASM has a
  name (or that the same jumps and calls reach) has TASM's name. Where TASM has a name at an
  instruction TASMX had no label for, TASMX has it too, written `NAME label near` so that it does
  not end a `@@` scope. TASMX's own routines (the heap, the DPMI and DOS calls) and the entry
  points TASM has no name for (`NAME_1`, `NAME_2`...) have names of their own. One TASM name is
  not used because the code does not fit it: TASM's IS_RECORD_AX tests for a text macro or an
  alias (TASMX: IS_TEXT_OR_ALIAS). DGROUP.INC
  has TASM's names for the variables and tables, at TASMX's offsets, and code that loads a table's
  or message's address writes its name (`mov dx, CRLF_TEXT`) where TASM's does.
- **Comments.** Each routine's comment is TASM's for the routine of the same name, with two
  changes for protected mode: a record that TASM addresses by its segment in ES is a far
  pointer here (a handle in AX made an address ES:BP by HANDLE_ADDRESS), so "the symbol ES"
  reads "the symbol ES:BP"; and DGROUP addresses in TASM's comments are given as DGROUP.INC
  names, or as TASMX's offsets. Where TASM's comment covers several routines that TASMX puts
  apart, the others point at it ("see the comment at ..."). TASMX's heap (HEAP_INIT,
  ALLOC_BLOCK, HANDLE_ADDRESS and the rest) and its other own routines have comments written
  for TASMX. A few of TASM's comments do not fit the code, and TASMX's say so where it has the
  same routine: OPERAND_OVERRIDE_BODY (it builds the SYMTYPE and .TYPE flag byte, not a segment
  override), TRIAL_FAIL_OR_SHORT (MASM's `type PTR expression`), the WRITE_TYPEDEF entries (reached
  through a table, so "no caller found" is wrong), FATAL_XREF_WRITE (XREF_NOTE_NAME for every
  symbol; the 8Eh it passes is a code offset, not EQU_EMPTY_TEXT) and IS_TEXT_OR_ALIAS.
- **Records.** DGROUP.INC has TASM's equates for the fields of each kind of heap block: the
  symbol (`SYM_`, and by its kind `LABEL_`, `SEG_`, `MEMBER_`, `FIELD_`, `STRUC_`, `MLABEL_`...),
  its data block (`DATA_`, `TEXT_`, `MAC_`, `REC_`...) and the lists hung off it, the value record
  (`VALUE_`), the operand (`OPND_`), the source record (`SRC_`), the object item and stream entry
  (`OBJ_`, `OSEG_`, `OPUB_`...) and the error record (`ERR_`). The offsets are TASM's: each kind
  was checked against the TASMX routine that builds it (NEW_SYMBOL, NEW_OPERAND,
  INIT_SOURCE_RECORD, NEW_OBJ_ITEM, ERROR_REPORT_FAR...), and at each of the 1,400-odd
  instructions where TASM's code names a field and TASMX's has the same instruction, the offset is
  the same. The code writes a field's name (`es:[bp+SYM_KIND]`, `[di+SRC_FLAGS]`) where TASM's
  writes it at the same instruction, where TASMX's own instructions differ but the block is plain
  (after NEW_OBJ_ITEM, say), and where another named field of the same block is used in the same
  straight run of code. The `[bp+N]` and `[reg+N]` references left as numbers (about 1,200) are
  where TASM's source also writes a number (its dataflow could not tell the block's kind), and the
  heap's own block headers in TASMX's heap routines.
- **The data segment** (TASMX3.ASM): every DGROUP.INC name below 36A0h is a label, with
  DGROUP.INC's description; each label of TASM's M7.ASM is here under the same name, at its
  address less 2 (TASM's names for the messages, fragments, texts and tables: `ERR_`, `FRAG_`,
  `TXT_`, `BANNER_TEXT`, `LAYOUT_LISTING`, `ERROR_MESSAGES`...), lines split where TASM puts a
  label inside one (`PROLOG_SUB_SP_VALUE`). Messages and texts are one to a line; the error
  message table (ERROR_MESSAGES: the message of each error number) and the fatal, fragment,
  symbol-table and generated-code tables are `dw offset` entries; error messages put their
  shared fragments in with `FRAG, F_NEED` and the like; the six keyword tables are counted
  strings. Names M7.ASM lacks are TASMX3.ASM's own, from the text or marked "(inferred)".

## How it is put together

- **The stub**: one code segment that holds its own messages (413h bytes), then a
  byte-aligned stack of C8h bytes. It is assembled with TASM 2.51 and linked with TLINK 4.0
  as a DOS program. The entry point starts with `int 3`, as DPMILOAD.EXE's does.
- **The program**: five segments. Four are code: the protected-mode builds of TASM.EXE's four
  code segments ([../tasm/](../tasm/)), close to them but not the same bytes. The fifth is
  DGROUP. They are assembled as one module and linked with TLINK 4.0 into a DOS program, one
  segment after another.
- **The NE file: our own writer.** TLINK 4.0 writes NE files (`/Twe`), but not this one.
  TASMX.EXE has the NE header at a 512-byte boundary, the stub's size field ending where the
  NE header's tables end, NE flags 02h, and a checksum. That is Microsoft LINK 5.10's layout
  (the header's linker version is 5.10). [../tools/mz2ne.py](../tools/mz2ne.py) writes it from the
  DOS program and the stub, as follows:
  - each place the DOS program's relocation table names becomes a selector fixup;
  - there is one relocation record for each pair of segments, its places chained from the
    highest offset down;
  - the checksum is the 32-bit sum of the file's doublewords.
  This is a native difference: Borland built the file with another linker, which we don't
  have.
- [tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). `../../.venv/bin/python ../tools/genloop.py tools/gen/tasmx.py --check` regenerates src/TASMX1.ASM and TASMX2.ASM (stub.py: src/STUB.ASM) and compares it with the committed source. [../tools/ne2mz.py](../tools/ne2mz.py) makes the DOS image of TASMX.EXE's segments that the draft is generated from.
