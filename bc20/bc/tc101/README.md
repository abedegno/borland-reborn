# TC.EXE, the IDE of Turbo C++ 1.01

`make trial-tc101` in `bc20/bc` builds `TC.EXE` 1.01 (887,104 bytes, 24 September 1990) from the sources of the IDE, the compiler and the linker
in this repository, with `TC101` defined, links it with Turbo C++ 1.01's own TLINK 3.01, and compares it with the original
(`toolchains/TC101/IDE/TC.EXE`, not in the repository). The result is byte-identical:
SHA-256 `16a2fee8ac511f81b7cc20988aa57e54dddaad9c286503bc1232471a8155b869`.

810,084 bytes come from sources. The other 4,754 bytes of code and data (0.6%) have no matching source yet, and the link takes them from the
original: the preprocessor's overlay (330, 4,682 bytes) and some small pieces. So the identical file does not prove those bytes.

## What 1.01 tells about itself

- The IDE's own files were compiled with `-mm -p -Y -O -Z -d -y`, the compiler's part with `-mm -p -Y -O -Z -y -d` and `IDE` defined. TCC.EXE has word
  alignment (`-a`), TC.EXE has not, so the data in `bcc/tc101/data` has padding only under `ifndef IDE`.
- TCC 1.01 as it was sold reads memory that it did not set (bit fields), so each source is compiled in a DOS session of its own.
- The order of the relocations shows that `SYMBOLS.C` and `MOUSE.C`, which have assembler lines, did not go through TASM: Borland's compiler for
  this file could assemble them itself. Its `mov dl, al` is 88 C2, which is what the built-in assembler of BC 2.0 writes.
- The compiler's heap was one file, compiled through TASM.
- The editor has no undo. What are two functions in 2.0, a command and its inner part, is one function in 1.01 (`EDIT.INC`).

## The tables

| file | what |
|---|---|
| `places.tsv` | places of sources that the tool cannot find by their code: data, and functions that are in the program more than once |
| `gather.tsv` | segments put together from functions of several sources |
| `names.tsv` | addresses of names that no source gives |
| `relocations.tsv` | runs of relocations whose order our objects do not give |
| `link.tsv`, `kinds.tsv`, `targets.tsv` | written by the tool: the sources and their places, corrections in the objects, the best result |
