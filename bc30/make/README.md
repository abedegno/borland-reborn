# bc30/make: Borland C++ 3.0's MAKE.EXE and MAKER.EXE, as source

MAKE 3.6. Borland C++ 3.0 has the program twice: `MAKE.EXE` runs in protected mode under Borland's DOS extender, and `MAKER.EXE` is for
computers where that cannot be used. The files in [src/](src/) rebuild both byte for byte. What only `MAKE.EXE` has is in `#ifdef PROTMODE`
(see [below](#makeexe-for-protected-mode)).

## Status

| | `MAKE.EXE` | `MAKER.EXE` |
|---|---|---|
| Bytes | 89,857 | 59,398 |
| SHA-256 | `f243784d5a122b242cf22b85e67e70b1af663841bf0bb9eccf0b76d8d495ca38` | `6a061de7546b1a4e51a303bf8799283f87dfcb308ea542838f469c17cc889a9a` |
| Build | **byte-identical** | **byte-identical** |
| Changes of size | **Possible** | **Possible** |

Copies of both with bytes added in every file of MAKE's own still work like Borland's (see [Changing the source](#changing-the-source)).

Borland's own names are lost, so all names are ours, except those of the files `makein.c` and `config.c`, which are in the program's assertions.

## Building

Install the toolchains with `scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make maker` or
`make make-exe` in `bc30` (or `../../.venv/bin/python tools/build.py`, with `--protected` for `MAKE.EXE`). Each takes a few seconds. The new files are
`build/link/out/MAKER.EXE` and `build/protected/out/MAKE.EXE`.

## Changing the source

`make maker-padtest` in `bc30` builds copies of MAKER with a function and an array added to every C file, and bytes at eight places of
`SWAP.ASM`, and runs them on the makefiles in [tests/](tests/) with eleven sets of options. Copies with 1 to 7, 16 and about 300 bytes at every
place at once printed and wrote the same as Borland's program. The test takes about a quarter of a minute.
`make make-padtest` does the same with `MAKE.EXE` under the DOS extender, with more places in its assembler files and nine sets of options (`-S` does
nothing there). It takes about a minute. Neither tries `-W`, which changes the
program file itself: the 26 bytes from `autodep` on must stay together, right after `signature` (see [CONFIG.C](src/CONFIG.C)).

## The files

| File | What it does |
|---|---|
| [src/BUILD.C](src/BUILD.C) | deciding what is out of date and running its commands: `{ }` batches, in-line files, `.AUTODEPEND` checks of object files |
| [src/MAKEIN.C](src/MAKEIN.C) | reading the makefile a character at a time |
| [src/MAIN.C](src/MAIN.C) | `main()`, and what it needs for the options and environment variables |
| [src/PATHDUP.C](src/PATHDUP.C) | one function: a copy of a directory name, ending in `/` |
| [src/TABLES.C](src/TABLES.C) | the macro table, and the lists of targets, extensions, rules and `-I` directories |
| [src/PARSE.C](src/PARSE.C) | the makefile parser: rules, dependencies, commands, in-line files and the directives |
| [src/SKIP.C](src/SKIP.C) | skipping the parts of `!if` that are not taken |
| [src/EXEC.C](src/EXEC.C) | running one command: the search for the program, `COMMAND.COM` for DOS's own commands, `<` and `>` |
| [src/MACRO.C](src/MACRO.C) | expanding macros |
| [src/MSGS.C](src/MSGS.C) | the messages, a file of data only |
| [src/IFEXPR.C](src/IFEXPR.C) | the expressions of `!if` and `!elif` |
| [src/CONFIG.C](src/CONFIG.C) | the command line options, and `-W`, which writes them into the program |
| [src/ERRORS.C](src/ERRORS.C), [src/VMSG.C](src/VMSG.C) | errors and messages, with MAKE's own small `printf` |
| [src/REDIRECT.C](src/REDIRECT.C) | opening and closing the files of `<` and `>` |
| [src/SPAWN.C](src/SPAWN.C), [src/SWAP.ASM](src/SWAP.ASM) | `-S`: writing MAKE out to a swap file while a command runs |
| [src/FNAMES.C](src/FNAMES.C) | `MAKE.EXE` only: `fnsplit()` and `fnmerge()` of the library, compiled as one file of MAKE's |
| [src/FAULT.ASM](src/FAULT.ASM), [src/BREAK.ASM](src/BREAK.ASM) | `MAKE.EXE` only: protection faults and Ctrl-Break |
| [src/MAKE.DEF](src/MAKE.DEF) | `MAKE.EXE` only: TLINK's module definition file |
| [src/rtl/](src/rtl/) | `MAKE.EXE` only: the modules of its library that no release has |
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

It has the same C files, compiled with Borland C++ 2.0's BCC again, in the large model for the 80286 (`-ml -2 -O -Z -d -a -y -DPROTMODE`). What is different:

- Ctrl-Break and protection faults are caught, with the handler of [TLINK 5.0](../tlink/). After Ctrl-Break, MAKE ends with exit code 0.
- `-S` and `.SWAP` do nothing under the DOS extender. The help does not have `-S` and `-d`.
- The run-time library is one for the DOS extender, which none of the products has. It is 3.0's from before the release: the modules are in the same order
  in it but for two, `read()` and `write()` have no second name yet, and [src/rtl](src/rtl) has the ones whose code is different. They check handles against
  `_nfile`, `puts()` accepts NULL, and some of 2.0's bugs are gone. The other modules are 3.0's as released.
- The start-up code is Borland's `C0.ASM` of 3.0 without two things: the lines that set the BIOS's midnight flag again, and the variable `__brklvl`.
  [tools/build_protected.py](tools/build_protected.py) takes them out of the copy in `toolchains`, so Borland's file is not in this repository.

**The compiler of the library was not the released one.** 3.0's BCC counts the jumps to a place twice, once in the function that finds the place a jump ends at
and once more where that function is called. A place that nothing jumps to any more still has a count, and with `-O` alone the dead jumps there stay in the
program. The library of `MAKE.EXE` has none of them. With the first count taken out (three bytes of `BCC.EXE`) every C module of it comes out right,
and without that change `OPEN`, `READ`, `FSEEK`, `PUTC` and `FNSPLIT` have one to five jumps too many. The build makes this change in a copy.

**The order of the relocations shows the files.** TLINK writes those of a segment file by file. That is how it is known that `pathdup()` was in a file by itself,
that `msg()` is in the file of `vmsg()` and not with the errors, and that `fnsplit()` and `fnmerge()` were compiled together.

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
