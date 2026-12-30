# bc20/objxref: Borland C++ 2.0's OBJXREF.COM, as source

OBJXREF 3.0 is Borland's cross-reference of object modules: it reads object files,
libraries, linker response files and Turbo C project files, links them as TLINK would, and
reports who defines and who uses each public symbol, and how big each module's part of
each segment and class is. It shipped with Borland C++ 2.0 (1991) as a 37,957-byte `.COM`.
The C files in [src](src) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `BIN/OBJXREF.COM` of Borland C++ 2.0, 37,957 bytes, SHA-256 `835a536ac3c01b2f8633fb6e98980f45b55dfa924215023fc2087d494d1152e1` |
| Source | 3 C files; one of them is TLIB's |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 and Turbo C 2.01 with `scripts/setup-toolchains.py` (`--bc20` and
`--tc201`; [../../docs/SETUP.md](../../docs/SETUP.md)), then:

```sh
cd bc20/objxref
make check          # or: ../../.venv/bin/python tools/build.py
```

It ends with `OBJXREF.COM: byte-identical to the original (SHA-256 835a536a...)`. The new
file is `build/link/out/OBJXREF.COM`, with the linked `OBJXREF.EXE` and TLINK's map beside
it. `tools/gate.sh` also matches every source file against its part of the original with
Exhume (`tools/match.py`).

## The source

| File | What it does |
|---|---|
| [src/OBJXREF.C](src/OBJXREF.C) | everything of OBJXREF's own: reading, the tables, linking, sorting, the reports, `main()` |
| [../tlib/src/DEMANGLE.C](../tlib/src/DEMANGLE.C) | C++ names for the reports: TLIB's demangler, the same file |
| [src/PRJ.C](src/PRJ.C) | reading a Turbo C project file in its binary form |

They are in link order, which is the order of their code in OBJXREF.COM. OBJXREF.COM keeps
no symbols, so every name is descriptive.

## How Borland built it

The evidence is the bytes of OBJXREF.COM. [tools/build.py](tools/build.py) repeats each
step.

- **A packed EXE.** OBJXREF.COM is an EXE squeezed into a `.COM` that unpacks itself: a
  stub jumps to a trailer that restores the stub's bytes, relocates the image (the
  relocations are chained through the file, one chain per segment value) and expands it
  backwards in place (runs of literal bytes and runs of zeros), then starts it with the
  EXE's registers. [tools/compack.py](tools/compack.py) packs and unpacks it; packing the
  unpacked file gives OBJXREF.COM again, and the same holds for Turbo C++ 1.01's
  OBJXREF.COM, an earlier build, so the packer's rules are known, not guessed.
- **Compiler: Turbo C 2.01**, compact model, `-G -O -Z -d` for all three files. `-G` shows
  in the stack cleaned up with `add sp,N`, `-d` in duplicate strings kept once. The
  demangler is TLIB's file; TLIB compiled it without `-G` and `-d`.
- **One source file for OBJXREF's own code.** Turbo C 2.01 word-aligns each object's data,
  and the string literals of functions from all over OBJXREF's code follow its messages at
  odd offsets, in one pool. OBJXREF.C was 15,127 bytes of code in one file.
- **Startup code and library: Turbo C 2.01's own** `C0C.OBJ` and `CC.LIB`, unchanged.
- **Linker: Turbo C 2.01's TLINK 2.0**, `/c /m`.

## The version of Turbo C++ 1.01

`tools/build.py tc101` builds the `OBJXREF.COM` of Turbo C++ 1.01 (Turbo C++ 1.00 has the same file) from the same source, with `TC101` defined. The tools,
the switches, the library and the packer are the same. The copyright line and the ID block differ, and so does the demangler, `DEMANGLE.C`. Three
mistakes in it were corrected for Borland C++ 2.0:

- `dargs()` never counts what it puts into its 128-byte pool, so a long argument list writes past the end of it.
- A name that does not fit gets "..." without being cut first.
- The room for the arguments does not count the class name.

`kind` in `unmangle()` is `volatile` in both versions: without it, Turbo C 2.01 keeps `kind` in a register in the older version, and the original does not.
These come from reading the code; they have not been run.

## The version of Borland C++ 3.0

`tools/build.py bc30` (or `make bc30`) builds the `OBJXREF.COM` of Borland C++ 3.0 (40,261 bytes) from the same source, with `BC30`
defined. It needs `toolchains/BC30`. It still calls itself 3.0.

**What is new.** It reads the comment records that describe DLLs. A library made by `IMPLIB` has only such records, so before
3.0 every function of Windows was reported as undefined. Now each one is a module, named after its DLL, that defines one
name (`impdef()`). Both versions were run on a small library to check this: 2.0's reports `BEEP (-undefined-)`, 3.0's `BEEP (MYDLL (MY))`. A name that a module exports is entered as a symbol (`expdef()`). The demangler knows templates, classes in classes and
pointers to members; it is the one of 3.0's `TLIB`.

**What was corrected.** `adddef()` now returns its record. In the older versions it has no `return`.

**Found in the new code, kept as it is** (from reading it; not run):

- An import record without a name still records a definition, of whatever symbol the variable held before.
- `expdef()` reads the export's number only when the record has no second name.

**How it was built.** Borland changed the compiler: this one is made with the `BCC` of Borland C++ **2.0** and its TLINK, start-up module and library,
all as sold, and not with 3.0's. The switches are `-mc -G -O -Z -d -k- -y`. With `-y` (or `-v`) this compiler no longer joins equal ends of branches,
and the original has them separate. The program is then packed as before.

That compiler places uninitialised variables by another sum over their names than Turbo C 2.01 (the two rules are in
Exhume's `bssorder.py` and at the top of OBJXREF.C). No set of plain names was found that fits both orders, so 23 variables get another name
through `#define` when `BC30` is defined. These names were chosen for their place only.

## What the code shows

- **Where the variables are.** Turbo C 2.01 lays out a file's uninitialised variables in
  ascending order of a hash of the name, (first char + 4 &times; last char + 32 &times;
  length) &amp; 1023, ties in order of first sight. The names in OBJXREF.C were chosen to
  fall in the original's order and are declared in that order; a few (`numcls`, `modcnt`,
  `prjtxtbuf`, `allmodules`) are shaped by that rather than by style.
- **Spellings kept for their code** are marked `match:` in the source. One is a `goto` into
  a loop in PRJ.C, in two functions: the only spelling found that tests a field straight
  after `fread()` as the original does. None changes what OBJXREF does.
- **Found in the code, kept as it is:**
  - `segpiece()` takes a segment index as a `char`: in a module with more than 127
    segments, LEDATA for index 128 or more reads before the start of `segindex[]`.
  - After each library module, `load()` skips to the next page from the position in its
    8 KB buffer, which is right only for library pages up to 8 KB.
  - `O_CPUTS` (bit 15 of the flags) sends console messages through `cputs()`, but nothing
    sets it.
  - The sorts compare names ignoring case whether or not `/I` was given, and so does `/N`.
  - The usage text says "extentions" and the segment report "ABSOULTE"; the limit messages
    say "Modules defines".
  - `adddef()` has no `return` before 3.0, and `resolve()` stores what it leaves in DX:AX in a variable
    it never reads.
  - These come from reading the code; they have not been run.
- **Never used:** PRJ.C's `prjstring()` and the "Turbo C Configuration File" signature, and
  the `$*$*$*` ID block at the start of the data.
