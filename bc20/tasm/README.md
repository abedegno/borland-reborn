# bc20/tasm: Borland C++ 2.0's TASM.EXE, as source

Turbo Assembler 2.51 is the assembler of Borland C++ 2.0. It shipped as a 106,521-byte
`.EXE` written in assembler. The seven modules in [src/](src/) rebuild it byte for byte with
TASM 2.51 itself and TLINK 2.0.

## Status

| | |
|---|---|
| The original | `BIN/TASM.EXE` of Borland C++ 2.0, 106,521 bytes, SHA-256 `712e4127e470e056c8b7ddda802039f1fe64b509941ba8d820ff8bc7a955c57a` |
| Build | **byte-identical** to the original |
| Source | [M1.ASM](src/M1.ASM) .. [M7.ASM](src/M7.ASM), from the generated draft, now edited by hand. All code is decoded as instructions; the bytes left as `db` in the code segments are padding (a NOP or a 0 to an even address, the 0s probably TLINK's fill between Borland's own modules) and three word immediates (`81h` forms) TASM would shorten, each with a comment. Every routine is named and has a comment (its own, or a shared one above a group); jumps into the middle of a routine go to a named `label`. Local labels are `@@n`. The variables and tables in DGROUP are named in [DGROUP.INC](src/DGROUP.INC) as equates, and M7.ASM defines the same names as labels (it sets `DATA_MODULE`, which leaves the equates out): its data is laid out item by item, messages one to a line, keyword lists word by word, tables of pointers into DGROUP as `dw DGROUP:name`, and code refers to messages and tables by name. Fields of TASM's heap blocks are named in DGROUP.INC as equates by kind of block (equates, not STRUCs, because the symbol kinds overlay one offset): the symbol entry's header (`SYM_*`) and its kinds' parts (`UNDEF_*`, `LABEL_*`, `SEG_*`, `GRP_*`, `EXT_*`, `MEMBER_*`, `FIELD_*`, `EQU_*`, `STRUC_*`, `MLABEL_*`), symbol data blocks (`DATA_*`, `TEXT_*`, `MAC_*`, `STRUCD_*`, `REC_*`, `ALIAS_*`) and the lists hung off them (`MPARAM_*`, `MBODY_*`, `RFNODE_*`, `SMNODE_*`, `INST_*`), value records (`VALUE_*`), operand records (`OPND_*`), source records (`SRC_*`), object items and data stream entries (`OBJ_*`, `OSEG_*`, `OGRP_*`, `OEXT_*`, `OCOMM_*`, `OPUB_*`, `ODEP_*`, `SENT_*`) and error records (`ERR_*`); a name whose comment says (inferred) is less certain. They are used where a type dataflow over the code knows the kind of block ES or DS holds (about 1,860 references); about 1,060 `es:[n]`, 50 `ds:[n]` and 200 `[reg+n]` references, where it does not (mostly object stream entries, the save blocks of nested procedures, structures and segments, the pass list, handle tables and listing buffers), are still numbers. DGROUP variables read through `ss:` are named too. Each line still carries its image address (`;@0FB18`). Its handler tables (34, with 1,041 entries) are `dw offset` entries that name the routines they point at, each routine public in its module. |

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
  second code segment and the fourth). M1..M7 reproduce that split; their names and exact
  boundaries are not known, only the relocation order they must give. Inside a module TASM
  writes each segment's data in the order the segments were declared, and moves fixups of
  forward references; in M3 the second segment's piece therefore comes before the first's
  in the source, so that its labels are defined before CODE0's code refers to them.
- **`nosmart`.** TASM turns a far call to a label of the same segment into `push cs` and a
  near call. In the original those calls crossed module boundaries; here the few that stay
  inside one module are wrapped in `nosmart` / `smart`.

[tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). `../../.venv/bin/python ../tools/genloop.py tools/gen/tasm.py --check` regenerated src/ while it was still the draft; the hand-edited source no longer matches it.
