# bc30/cpp: Borland C++ 3.0's CPP.EXE, as source

The preprocessor, 130,601 bytes. The sources in [src/](src/), with files that did not change since [2.0](../../bc20/cpp), rebuild it byte for
byte. It runs in protected mode under Borland's DOS extender. It is made from the sources of the compiler `BCC.EXE`: much of it, such
as the expression parser and the types of C++, is only there because the compiler needs it.

## Status

| | |
|---|---|
| The original | `BIN/CPP.EXE` of Borland C++ 3.0, SHA-256 `5cb06b1930a95fc6c573f7419799d153e9e0be541e668c9f9b9c73a8539ec792` |
| Build | **byte-identical** to the original: the stub, the header, all 26 segments, the table of entries, the relocations and their order |
| Language | C, except what was assembler in the original: the scanner, the start, the interrupt handlers, the small heap, long doubles |
| Names and comments | Every function and variable has a name and every file says what it is for. Some numbers of operators and options are still without a name (see below) |
| Changes of size | **Possible.** Copies with bytes added in every C file and in 15 places of the assembler files still work like Borland's |

Borland's own names are lost. Names are 2.0's where the function is the same, and ours elsewhere.

## Building

Install the toolchains with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make cpp` in `bc30`
(or `python3 tools/build.py`). It takes about ten seconds.

    make cpp-padtest                                                build copies of other sizes and compare what they do
    ../../.venv/bin/python tools/match.py --all                     compile every source and compare it with the program
    ../../.venv/bin/python tools/match.py EXPRPOOL --dis all        show the differences in one file

`cpp-padtest` runs 16 jobs on [tests/](tests/) and on Borland's own headers, among them `windows.h` and `iostream.h`, and compares the 29
outputs with those of Borland's program. TASM refuses a source when a short jump no longer reaches, so a large addition to the
scanner can need a longer jump.

`match.py` compares the code of a file, and the address of every name with [symbols.tsv](symbols.tsv). `--update` adds the names of an equal
file there.

## The files

| Folder | What is in it |
|---|---|
| `src/driver/` | the start (`C0.ASM`), `main` (`CPPMAIN.C`), the files of the command line (`DRIVER.C`), `TURBOC.CFG` (`CONFIG.C`), the options (`OPTIONS.C`), what is set up for a file (`SEGNAMES.C`), the output (`PREPFILE.C`, `OUTPUT.C`), Ctrl-C, device errors and protection faults (`CTRLC.ASM`, `CRITERR.ASM`, `FAULT.ASM`), and empty functions in place of the compiler's back end (`NOBACK.C`) |
| `src/lexer/` | the scanner, macros and directives (`SCANNER.ASM` and its `.INC` files); files, numbers, strings and `#if` in C (`LEXER.C`); looking one token ahead (`PEEK.C`) |
| `src/expr/` | the expression parser (`EXPRPARS.C`), conversions (`ASSIGN.C`), the nodes (`EXPRPOOL.C`), constants (`SIMPLIFY.C`) |
| `src/types/` | the records of types, their sizes, and whether two of them go together |
| `src/parser/` | the beginning of a declaration (`DECLSPEC.C`) and its declarators (`CDECLR.C`), which a cast or `sizeof` needs |
| `src/diag/` | errors and warnings, and all messages of the compiler (`MESSAGES.INC`) |
| `src/heap/` | the memory: `MEMORY.C` over Borland's heap library, and small blocks in `HEAPLIST.ASM` |
| `src/float/`, `src/rtl/` | the parts of the library that changed since 2.0 |
| `src/include/` | the headers. Begin with [TREES.H](src/include/TREES.H): names, types and expressions |
| `src/CPP.DEF`, `src/driver/ORDER.ASM` | the order of the segments and entries, and the attributes of the segments |
| `../tlink/src/` | the DOS stub, and the program's side of the heap library (`YOMCLNT.ASM`), as in `TLINK` |
| `../../bc20/cpp/src/rtl/`, `float/` | the rest of the library, as in 2.0 |

## How Borland built it

- **The compiler** was Borland C++ 3.0's own `BCC`, as it was sold, with `-ml -2 -Y -O2 -p`. 2.0's `CPP` was made with `-mm -O -Z`. `OPTIONS.C` and
  `COMPEND.C` were compiled with 2.0's `BCC`. Files with the line `opts: -B` went through the assembler, which shows in the order of their
  relocations. The library was compiled with Turbo C 2.01, and two of its files with 2.0's `BCC`.
- **Variables** without a value are laid out by 3.0's `BCC` in the reverse order of their first declaration in the file, and a declaration in a
  header counts. So the file that has the variables defines a name such as `LEXER_C`, and the header leaves them out there.
- **TLINK 5.0** puts neighbouring code segments with the same attributes into one, up to 8 KB. The order of the modules follows from the
  order of their data.
- **Where one file ends and the next begins** shows in the relocations. All of a block of 1 KB of compiled code are in one list, from the
  last to the first, and a relocation of a whole segment has the place where the module begins. This showed that `PREPFILE.C` is one file, that `FINDTYPE.C` is
  one of its own, and that the function at the beginning of `MEMORY.C` belongs there.
- **An empty file** stood before `OUTPUT.C`. TLINK shortens the calls inside a file only when its segment is the first of those that it
  puts together, and in `OUTPUT.C` they are long. `EMPTY.ASM` stands for it.
- **The entries.** A segment that can move is called through a table, which has an entry for every public name, in the order of the linker's
  symbols. That depends on a number that Borland's compiler made from the letters of each name, so our names
  would give another order. `ORDER.ASM` lists the names in Borland's.
- **What only the compiler needs** is often still there: the option tables have all of `BCC`'s options, `REPLACE_EXTENSION` is never called, and the gaps
  between the variables are those that only `BCC` uses (`unused_...`).

## Compared with 2.0

Names, types and expressions are records that are reached through far pointers. In 2.0 they were offsets into a heap with a swap file. The
numbers of the operators from `+` on are one higher. Put right since 2.0: the lost carry when a number is rounded to `double`; the
last word of an exact quotient; a subtraction that leaves only the last bit.

## Mistakes in Borland's program

They are in [../FINDINGS.md](../FINDINGS.md), and marked `bug:` in the sources.

## Not known

- The names of the operators 2Ah, 3Ah, 3Dh, 3Eh, 40h, 43h and 44h, which `CPP` never makes. `EOP_KEEP` (45h) and `EOP_MEMBER_PTR` (46h) are guesses, as are
  `UNEVALUATED`, `DATA_IS_FAR` and `Symbol.owner`. The sources of `BCC` will show them.
- What the functions of `NOBACK.C` that nothing calls do in the compiler.
