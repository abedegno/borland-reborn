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
| Source | [STUB.ASM](src/STUB.ASM) (the DOS stub), [TASMX1.ASM](src/TASMX1.ASM) and [TASMX2.ASM](src/TASMX2.ASM) (the four code segments of the protected-mode assembler; the first is cut between the two modules at 0A8AAh) and [TASMX3.ASM](src/TASMX3.ASM) (its data segment, DGROUP), with [DGROUP.INC](src/DGROUP.INC) (the names of the variables, and the OPERAND record). The code is instructions throughout, named after [../tasm/](../tasm/)'s routines where they match, and commented: TASM's comment for each matched routine, adjusted for protected mode, and comments of their own for TASMX's routines and entry points. What is still bytes in the code is what TASM 2.51 cannot write: four forward near jumps it would make short, three word-immediate forms it would shorten, and the zero bytes that word-align the ends of the original modules; plus the text and tables of SEG4 (the command-line messages, the help screen, the option table). The data segment is laid out with labels: messages one to a line, the tables that point at them as offsets, the keyword tables as counted strings. |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)),
then run `make check` (or `../../.venv/bin/python tools/build.py`).

## The source

- **Modules.** DOS TASM 2.51 runs out of memory assembling the whole program as one module, so
  the code is two modules and the data a third. TASMX2.ASM is the tight one: TASM reports about
  26 KB left after it. Each public or other symbol costs memory there; comments cost nothing. If
  TASMX2.ASM runs out, move the module boundary (TASMX2.ASM's part of SEG1 starts at 0A8AAh, the
  end of TASMX1.ASM; its SEG1 is word aligned so that EVEN works) rather than dropping names.
- **Names.** The routines are named after TASM.EXE's ([../tasm/src/](../tasm/src/)) where they
  match; TASMX's own routines and the entry points inside routines (`NAME_1`, `NAME_2`...) have
  names of their own. DGROUP.INC has TASM's names for the variables, at TASMX's offsets.
- **Comments.** Each routine's comment is TASM's for the routine of the same name, with two
  changes for protected mode: a record that TASM addresses by its segment in ES is a far
  pointer here (a handle in AX made an address ES:BP by HANDLE_ADDRESS), so "the symbol ES"
  reads "the symbol ES:BP"; and DGROUP addresses in TASM's comments are given as DGROUP.INC
  names, or as TASMX's offsets. Where TASM's comment covers several routines that TASMX puts
  apart, the others point at it ("see the comment at ..."). TASMX's heap (HEAP_INIT,
  ALLOC_BLOCK, HANDLE_ADDRESS and the rest) and its other own routines have comments written
  for TASMX.
- **Records.** The OPERAND structure in DGROUP.INC names the fields of an operand record (the
  names are inferred from the code; TASM's source writes numbers). The code uses the names
  where a dataflow over the code proves that ES:BP holds an operand: after `les bp, dword ptr
  ds:[LEFT_OPERAND]` (or RIGHT_, MIDDLE_), through calls to routines that keep ES:BP or return
  an operand there. Other `[bp+N]` references are still numbers: symbol, segment and object
  records, and operands the dataflow cannot follow.
- **The data segment** (TASMX3.ASM): every DGROUP.INC name is a label; messages and texts are
  one to a line, named from their text (`MSG_`, `ERR_`, `TXT_`); the error message table
  (DGROUP.INC's ERROR_KIND_PREFIXES, TASM's name; it holds the message of each error number,
  not prefixes) and the fatal, fragment, symbol-table and generated-code tables are `dw offset`
  entries; error messages put their shared fragments in with `FRAG, F_NEED` and the like; the
  six keyword tables are counted strings. Names DGROUP.INC lacks are TASMX3.ASM's own, from the
  text or marked "(inferred)".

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
