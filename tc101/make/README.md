# MAKE 3.0 of Turbo C++ 1.01 (1990)

The source of Turbo C++ 1.01's `MAKE.EXE`, recovered from its bytes. MAKE 3.5 of Borland C++ 2.0 is in
[../../bc20/make](../../bc20/make/). Most functions are the same program a year earlier, but nearly every file differs, so 3.0
has a source of its own.

| | |
|---|---|
| The original | `BIN/MAKE.EXE` of Turbo C++ 1.01, 37,056 bytes, SHA-256 `59dcb50a34715c1ae97a9b96db5c99e84868c48e3a6aeea103064d6fd3a2daa9` |
| Turbo C++ 1.00's | differs in one byte, of the ID block that every tool of Borland's holds: `-DTC100` |
| Source | 13 C files and one assembler file |
| Build | both are **byte-identical** to the originals |

## Building

Install Turbo C++ 1.01 and 1.00, Turbo C 2.01, Turbo C 2.0's libraries and Borland C++ 2.0 (for TASM) with
`scripts/setup-toolchains.py` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make check`. The new files are
`build/link/out/MAKE.EXE` and `build/link100/out/MAKE.EXE`, with TLINK's map beside them.

## The source

| File | What it does |
|---|---|
| [src/IFEXPR.C](src/IFEXPR.C) | the expressions of `!if` and `!elif` |
| [src/MSGS.C](src/MSGS.C) | the messages, a file of data only |
| [src/MACRO.C](src/MACRO.C) | expanding `$(...)`, `$d(...)`, `$*`, `$<`, `$:`, `$.` and `$&` |
| [src/EXEC.C](src/EXEC.C) | running one command: the search for the program, COMMAND.COM for DOS's own commands, `<` and `>` |
| [src/PARSE.C](src/PARSE.C) | the makefile parser: rules, dependencies, commands and the `!` directives |
| [src/TABLES.C](src/TABLES.C) | the macro table, and the lists of targets, extensions and rules |
| [src/MAIN.C](src/MAIN.C) | `main()` and the options that take a string |
| [src/MAKEIN.C](src/MAKEIN.C) | reading the makefile a character at a time |
| [src/BUILD.C](src/BUILD.C) | deciding what is out of date and running its commands |
| [src/CONFIG.C](src/CONFIG.C) | the command line options, and `-W`, which writes them into MAKE.EXE |
| [src/ERRORS.C](src/ERRORS.C), [src/VMSG.C](src/VMSG.C) | fatal errors, errors and messages, with MAKE's own small `printf` |
| [src/FNSPLIT.C](src/FNSPLIT.C) | MAKE's own `fnsplit()` and `fnmerge()`. The bytes do not say whether they were one file or two |
| [src/SPAWN.C](src/SPAWN.C), [src/SWAP.ASM](src/SWAP.ASM) | `-S`: writing MAKE out to a swap file while a command runs |
| [src/include/MAKE.H](src/include/MAKE.H) | what the files share |

The files are in link order. MAKE.EXE keeps no symbols, so the names are ours, the same as in MAKE 3.5 for the same thing.

## How Borland built it

- **Compiler: Turbo C 2.01**, compact model, `-O -Z -d -a`. `-a` shows in the offsets of `struct macro` and `struct file`.
- **Library: Turbo C 2.0's `CC.LIB`**, not 2.01's: eight of the modules (`FSEEK`, `PUTC`, `MOVMEM` and others) exist in this form only
  in 2.0. `C0C.OBJ` is 2.01's.
- **`TABLES.C` was a file of its own.** In MAKE 3.5 its functions are in `MAIN.C`. Turbo C 2.01 writes a file's data before its code,
  and TLINK lists relocations in the order it meets them. In 3.0 the one in `hash()`'s code comes before the one in `main()`'s data,
  which one file cannot give.

## What MAKE 3.5 added

- macro text replacement, `$(name:old=new)`; `-D name=` with the value in the next argument
- the undocumented debugging output of `-=`, and assertions
- `.NAME` switches in small letters: 3.0 knows them in capitals only

## Bugs of Borland's

Marked `bug:` in the source. These were seen by running the rebuilt program:

- `$(name )`, with a blank before the `)`, hangs MAKE. 3.5 has the same code.
- A comment after blanks hangs MAKE when the file ends without a new line after it.
- `>>` fails when the file does not exist, except for commands that COMMAND.COM runs, such as `echo`.
- `.IGNORE` sets the flag of `-n`: the commands are printed and not run. 3.5 has the same code.

These were found by reading the code only: `docmds()` compares with a variable that may not be set; `unget()` of two characters can leave the
buffer; `findsig()` and the swapping code (SWAP.ASM) do not catch some failures.
