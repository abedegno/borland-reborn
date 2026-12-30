# TC.EXE, the IDE of Turbo C++ 1.01

`make trial-tc101` in `bc20/bc` builds `TC.EXE` 1.01 (887,104 bytes, 24 September 1990) from the sources of the IDE, the compiler and the linker
in this repository, with `TC101` defined, links it with Turbo C++ 1.01's own TLINK 3.01, and compares it with the original
(`toolchains/TC101/IDE/TC.EXE`, not in the repository). The result is byte-identical:
SHA-256 `16a2fee8ac511f81b7cc20988aa57e54dddaad9c286503bc1232471a8155b869`.

All code and data come from sources, except 24 bytes of zeros in three places of the data (`DS:1806`, `DS:2AB8`, `DS:2CAA`), whose variables are not known.

One thing is written after the link: the order of the relocations in three segments (`relocations.tsv`), which our objects do not give. No byte of code or data changes.

## It can change size

`make padded-tc101` links `TC.EXE` with padding between everything, about 46,000 bytes and 3,100 pieces ([how](../README.md#the-padded-link)).
All 30,836 addresses in DGROUP that TLINK writes stand for the same byte as in Borland's file. `tests/tcsession.py` then runs both programs in QEMU with
the same keys: every menu and dialog, compiling with errors and without, running, the debugger, the editor, a project of two files. The 123 screens
were the same with two different paddings, except for the available memory, and so were the `.OBJ` and `.EXE` files. The project and desktop files
differ in a few bytes of unset memory, as in 2.0.

The runs found what no comparison of bytes can show:

- `WARNING_ENABLED_TABLE` was tied to a variable that only happened to stand 310 bytes in front of the warnings' flags. It is the array `WARNING_SWITCH_STATE`, counted from the first
  warning, message 310.
- The records of the current token and of the scanner's token were cut in two where TCC.EXE has a padding byte and TC.EXE none.
- One byte of `KIND_DEBUG_TYPES`, the type number of `void`, had been taken for alignment.

`CIDSTART.ASM`, the first 28 bytes of DGROUP, keeps its place: the start-up code knows it by number.

## What 1.01 tells about itself

- The IDE's own files were compiled with `-mm -p -Y -O -Z -d -y`, the compiler's part with `-mm -p -Y -O -Z -y -d` and `IDE` defined. TCC.EXE has word
  alignment (`-a`), TC.EXE has not, so the data in `bcc/tc101/data` has padding only under `ifndef IDE`.
- TCC 1.01 as it was sold reads memory that it did not set (bit fields), so each source is compiled in a DOS session of its own.
- The order of the relocations shows that `SYMBOLS.C` and `MOUSE.C`, which have assembler lines, did not go through TASM: Borland's compiler for
  this file could assemble them itself. Its `mov dl, al` is 88 C2, which is what the built-in assembler of BC 2.0 writes.
- The compiler's heap was one file, compiled through TASM.
- There is no `#pragma codeseg` in this IDE, though TCC.EXE 1.01 has it.
- The editor has no undo. What are two functions in 2.0, a command and its inner part, is one function in 1.01 (`EDIT.INC`).

## The tables

| file | what |
|---|---|
| `places.tsv` | places of sources that the tool cannot find by their code: data, and functions that are in the program more than once |
| `gather.tsv` | segments put together from functions of several sources |
| `names.tsv` | addresses of names that no source gives |
| `relocations.tsv` | runs of relocations whose order our objects do not give |
| `link.tsv`, `kinds.tsv`, `targets.tsv` | written by the tool: the sources and their places, corrections in the objects, the best result |
