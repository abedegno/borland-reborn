# bc30/make: Borland C++ 3.0's MAKER.EXE, as source

MAKE 3.6 for real mode, 59,398 bytes. Borland C++ 3.0 has the program twice: `MAKE.EXE` runs under Borland's DOS extender,
and `MAKER.EXE` is for computers where that cannot be used. The files in [src/](src/) rebuild `MAKER.EXE` byte for byte. `MAKE.EXE` is not done yet, but the same source has its
code too, in `#ifdef PROTMODE` (see [below](#makeexe-for-protected-mode)).

## Status

| | |
|---|---|
| The original | `BIN/MAKER.EXE` of Borland C++ 3.0, SHA-256 `6a061de7546b1a4e51a303bf8799283f87dfcb308ea542838f469c17cc889a9a` |
| Source | 13 C files and one assembler file, and four library modules in [../../bc20/rtl](../../bc20/rtl/) |
| Build | **byte-identical** to the original |
| Changes of size | **Possible.** Copies with bytes added in every file still work like Borland's (see [Changing the source](#changing-the-source)) |

Borland's own names are lost, so all names are ours, except those of the files `makein.c` and `config.c`, which are in the program's assertions.

## Building

Install the toolchains with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make maker` in
`bc30` (or `../../.venv/bin/python tools/build.py`). It takes a few seconds. The new file is `build/link/out/MAKER.EXE`.

## Changing the source

`make maker-padtest` in `bc30` builds copies of MAKER with a function and an array added to every C file, and bytes at eight places of
`SWAP.ASM`, and runs them on the makefiles in [tests/](tests/) with eleven sets of options. Copies with 1 to 7, 16 and about 300 bytes at every
place at once printed and wrote the same as Borland's program. The test takes about a quarter of a minute. It does not try `-W`, which changes the
program file itself: the 26 bytes from `autodep` on must stay together, right after `signature` (see [CONFIG.C](src/CONFIG.C)).

## The files

| File | What it does |
|---|---|
| [src/BUILD.C](src/BUILD.C) | deciding what is out of date and running its commands: `{ }` batches, in-line files, `.AUTODEPEND` checks of object files |
| [src/MAKEIN.C](src/MAKEIN.C) | reading the makefile a character at a time |
| [src/MAIN.C](src/MAIN.C) | `main()`, the macro table, and the lists of targets, extensions and rules |
| [src/PARSE.C](src/PARSE.C) | the makefile parser: rules, dependencies, commands, in-line files and the directives |
| [src/EXEC.C](src/EXEC.C) | running one command: the search for the program, `COMMAND.COM` for DOS's own commands, `<` and `>` |
| [src/MACRO.C](src/MACRO.C) | expanding macros |
| [src/MSGS.C](src/MSGS.C) | the messages, a file of data only |
| [src/IFEXPR.C](src/IFEXPR.C) | the expressions of `!if` and `!elif` |
| [src/CONFIG.C](src/CONFIG.C) | the command line options, and `-W`, which writes them into the program |
| [src/ERRORS.C](src/ERRORS.C), [src/VMSG.C](src/VMSG.C) | errors and messages, with MAKE's own small `printf` |
| [src/REDIRECT.C](src/REDIRECT.C) | opening and closing the files of `<` and `>` |
| [src/SPAWN.C](src/SPAWN.C), [src/SWAP.ASM](src/SWAP.ASM) | `-S`: writing MAKE out to a swap file while a command runs |
| [src/include/MAKE.H](src/include/MAKE.H) | what the files share |

The files are in the order of their code in the program.

## How Borland built it

As [MAKE 3.5 of Borland C++ 2.0](../../bc20/make/): with Borland C++ 2.0's BCC in the compact model, `-O -Z -d -a -y` (`VMSG.C` without `-a`), and not with
the compiler it was sold with. The library is the same mixture of Turbo C++ 1.01's and Borland C++ 2.0's, too. MAKER uses one module more of it that
neither product has: `CTIME`, with one of the changes that Borland C++ 2.0's has against Turbo C++ 1.01's, but not the others.

## New since MAKE 3.5

- Wildcards in targets and dependencies, `::` rules, `&` before a command, rules with paths (`{dir}.c{dir}.obj`), `.PRECIOUS` and `.SUFFIXES`.
- Macros with `D`, `B`, `F` and `R` (`$(@D)`), `$@`, `$**` and `$?`, and `!ifdef` and `!ifndef`.
- `!if` compares strings.
- Options `-N` (more like NMAKE), `-d` (the directory of the swap file), `-e`, `-m`, `-p`, `-q` and `-r`.
- DOS's list of memory blocks is found with function 52h. 3.5 had a table with one address for each version of DOS.

## `MAKE.EXE`, for protected mode

It has the same C files. They were compiled with Borland C++ 2.0's BCC again, in the large model for the 80286 (`-ml -2 -O -Z -d -a -y`). With `-DPROTMODE` the
sources here give the same instructions for all of them, addresses left out, but the program is not linked from source yet. What is different:

- Ctrl-Break and protection faults are caught, with the handler of [TLINK 5.0](../tlink/). After Ctrl-Break, MAKE ends with exit code 0.
- `-S` and `.SWAP` do nothing under the DOS extender. The help does not have `-S` and `-d`.
- The rest is a run-time library for the DOS extender, which none of the products has. It was compiled with Borland C++ 3.0's own BCC and only `-O`, from
  about the source of 3.0's library. [src/rtl](src/rtl) has the modules that were changed: they check handles against `_nfile`, `puts()` accepts NULL,
  and some of 2.0's bugs are gone. `PUTS`, `FLUSHALL`, `DOSCMD`, `FBRK`, `EXIT` and `WRITE` give the original's code, addresses left out, and so do
  `VPRINTER`, `BSEARCH`, `SETVBUF`, `TZSET`, `GETDATE`, `SETUPIO`, `XFFLUSH`, `FFLUSH` and `STPCPY` from [2.0's library](../../bc20/rtl/).
  `OPEN`, `READ` and `FSEEK` here, and `PUTC` and `FNSPLIT` of 2.0's library, still have one to five jumps too many that no code reaches: the original's compiler
  left them out, the released one does so only with `-Ob`, which changes other jumps as well. The start-up code, the heap and the last modules (`CTIME`, `IOCTL` and
  the ones that ask the DOS extender) are not written yet.

## What the code shows

- **Where each file's variables are.** The compiler lays out a file's uninitialised variables in the order of a hash of the name. The names were chosen
  to give the original's order, which is why some of them are longer than one would write.
- **Three of 3.5's bugs are gone**: `.IGNORE` now ignores errors, `$(name )` with a space no longer hangs, and `$(name:old=new)` no longer changes the macros after it.
- **Bugs in the original, kept as they are.** The first four were seen by running Borland's program, the others are from reading the code:
  - A makefile whose last line is a comment after blanks, with no newline at the end, hangs MAKE, as in 3.5.
  - `>=` and `<=` on strings do the same as `>` should: `"abc" >= "abc"` is false. And `>` compares the strings again with the rest of the line behind
    them, so `"abc" > "abc"` is true.
  - With `-d`, the swap file is made beside the directory and not in it: `-dC:\SW` gives `C:\SWSWAP00.$$$`.
  - A wildcard in a target with its directory in the form `name<dir>` finds nothing, because the directory is put after the name.
  - A target such as `dir\name` with no extension gets the extension `ir\name`, as in 3.5.
  - `.SWAP` in a makefile does nothing.
  - `-W` on a file without MAKE's signature never ends, as in 3.5.
  - MAKE's own `printf` prints nothing for 0 with `%d` or `%x`, as in 3.5.
