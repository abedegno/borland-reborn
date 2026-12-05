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
| Source | the generated first draft: the driver [src/driver/M0..M4.ASM](src/driver/) and the kernel [src/kernel/KERNEL.ASM](src/kernel/KERNEL.ASM). The routines are named and most have a comment. The data the code reaches through DS is named by `equ` at the top of each module (857 references), by the segment DS holds at each use: the kernel's data and variables, the driver's, the GDT and IDT aliases, the low memory vectors, a task's blocks; where DS is not known the offset is still a number. The selectors the kernel loads through `cs:` are named in KERNEL_SELECTORS (SEL_KERNEL_DATA and the rest). Each line still carries its image address (`;@nnnnn`). Both are traced from their entry points and also from the start of each stretch an earlier draft left as bytes, less what looks like a table (tools/gen/kernel_raw.json, driver_raw.json, from [../tools/rawstarts.py](../tools/rawstarts.py)); the driver also follows switch tables. Since then the code that tracing missed has been decoded from the tables that reach it: the IDT (now `GATE` entries naming each handler), INT_STUBS (a `rept` of 256 stubs) and INT_COMMON, five jump tables (now `dw offset` tables), the driver's far entry table and its kernel-call stubs, and the routines found after a `ret`, 154 routines in all, now named and commented, with local `@@` labels inside them; each decoded line was checked against the original bytes in TASM's listing, and the instructions TASM 2.51 writes another way are left as bytes. What is still bytes is mostly data: the kernel's variables (K081), the driver's messages and machine database (M4), and a few short stretches between `dw seg` relocations. |

## Building

Install Borland C++ 2.0 and Turbo C 2.01 with `scripts/setup-toolchains.py`
([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make check` (or `../../.venv/bin/python
tools/build.py`).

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
  S000 and S9FA are byte-aligned, so the modules' pieces follow each other without gaps; a
  table of far pointers in S000 writes its segment words as `seg` of an earlier label, so
  that TASM does not treat them as forward references.
- **TASM traps met.** `.386p` for the whole file makes TASM reserve four bytes for every
  forward conditional jump, so the files are `.286p` and the few 386 instructions (with a
  66h prefix: `lidt fword ptr`) are bytes, as are the other instructions TASM encodes
  differently from the original.
- **The kernel: one module**, with all its segments declared at the top so that the segment
  words of its start-up table are not forward references; its last segment is empty, which
  gives the header's minimum allocation of one paragraph.

[tools/gen/](tools/gen/) has the specs and fallback lists the draft was generated with, for [../tools/genloop.py](../tools/genloop.py) (see [../tools/](../tools/)). The source has started to move on from the generated draft (inline strings the generator read as code, forward jumps), so `../tools/genloop.py tools/gen/driver.py --check` (kernel.py: src/kernel/) no longer matches it; the specs are kept for the record.
