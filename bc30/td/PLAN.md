# TD.EXE, TPROF.EXE, TDW.EXE and TPROFW.EXE of Borland C++ 3.0

Work in progress. The sources are those of 2.0's in [../../bc20/td/src](../../bc20/td/src), [../../bc20/tprof/src](../../bc20/tprof/src) and
[../../bc20/tdw/src](../../bc20/tdw/src), with what changed under `#ifdef BC30`, and the new ones in [src](src), which
[TD286.EXE](../td286/README.md) of 3.0 has too.

| Program | Size | Code segments | Macros | Its tables |
|---|---|---|---|---|
| `TD.EXE` | 487,136 | 185, of which 132 overlaid | `BC30` | here |
| `TPROF.EXE` | 390,144 | 139, of which 80 overlaid | `PROFILER BC30` | [../tprof](../tprof) |
| `TDW.EXE` | 543,744 | 55 | `TDW BC30` | [../tdw](../tdw) |
| `TPROFW.EXE` | 411,648 | 42 | `TDW PROFILER BC30` | [../tprofw](../tprofw); 2.0 had no such program |

## Proved

- **Borland C++ 3.0's own BCC** compiled them, `-mm -O -d -Y -Z` for `TD` and `TPROF`: 45 segments of `TD.EXE` were equal before a source was
  changed for it. 2.0's compiler (Turbo C++ 1.00, changed) gives 9% of the functions, Turbo C 2.01 1%. The long double library is Turbo C 2.01's, as before.
- **The compiler is one from before the release.** Two things in `BCC.EXE` were still different, and `earlier30()` in
  [TDSTRIP's build.py](../../bc20/tdstrip/tools/build.py) puts them back: the smaller limit of a record (known from the relocation table of `TFREMOTE.EXE`), and what the
  compiler remembers. After `mov [si+4],ax` it knew that `AX` has `[si+4]`, and did not load it again. The released one has a branch in front of
  the lines that note this, so they are never reached. 11 sources of `TD.EXE` could not be matched without it, each because of one or two instructions; with it all
  are equal, and the installers, `TDRF`, `TDREMOTE` and `TFREMOTE`, which the same compiler builds, stay identical.
- **The stubs show the order of the declarations.** BCC 3.0 lists the public names of a module in the reverse of the order in which they were
  first declared, and TLINK 5.0 numbers the entries of a stub from the end of that list. So a stub has first the functions with a prototype in
  a header, in the order of the header, then the others as the source comes to them. This was tried with a small program.
  `tools/declared.py` gives the headers that order; it says which prototypes are still missing.
- Uninitialized variables lie in the reverse of the order of their first declaration; an `extern` in a header counts. `static` ones lie below all others: where they are
  mixed in the program they were not static (`ONLY_HERE` in `PRIVATE.H`). `tools/bss.py` shows where the variables of a source lie.

- **The menus are far data** in all four programs, but not in `TD286.EXE`: `MENU_FAR` in `TD.H`. Each table of items begins a segment, and the next
  `menu` lies behind it, because the source defines a menu before its items.
- **Some sources are compiled without `-Z`**, as in `TD286.EXE`: `ASKTEXT`, `YESNO`, `MSGBOX`, `PICKLIST` and `WINDOWS` so far. The sign of it: a pointer that is
  still in a register is loaded again.

## What the compiler shows of the source

2.0's compiler makes the same code of these pairs; that of 3.0 does not, so the originals show which one it was. `tools/respell.py` tries them.

| In the listing | In the source |
|---|---|
| `mov [bp-2],ax` / `cmp word ptr [bp-2],0` | `x = f(); if (x)`; with `or ax,ax` it is `if ((x = f()) != 0)` (for a variable on the stack) |
| other registers or places on the stack for the same instructions | another order of the local variables |
| a jump to the next instruction, at the end of a `switch` | the last case has a `break` |
| `xor ax,ax` only at the end, with a jump there and one over it | `if (c) { ... } else { ... return y; } return x;`, no early `return` |

## State

`TD.EXE`: all 155 sources that it shares or has for itself are equal ([matched.txt](matched.txt)). It is not linked yet. `TPROF.EXE` is next: its shared sources are mostly
equal, the profiler's own are being adapted. Its new parts, the coverage analysis and the counting of messages, have to be written.

## Conventions

- A source names its segments in a line `/* td bc30: ovrNNN */`, `/* tprof bc30: ... */`, `/* tdw bc30: segNNN_XXXX */` or `/* tprofw bc30: ... */`.
- Switches: a line `td bc30 opts:`; without one those of `opts30:` with `-Y`, then those of `opts:`. Sources with inline assembler that names `DGROUP` need `-B`.
- What only the installers of 3.0 lack is under `#if defined(BC30) && !defined(INSTALLER)`.
- Every change has to leave the finished programs equal: `TD`, `TPROF`, `TDW`, `TD286` and the installers of 2.0, `TD286` and the installers of 3.0.

## Commands

    ../../.venv/bin/python tools/setup.py                              once: the compiler
    ../../.venv/bin/python tools/find.py --tdbc30 [-v] [--write]       where each source stands, and how much of it is equal
    ../../.venv/bin/python ../../bc20/td/tools/check.py --tdbc30 [-q] [FILE.C ...]     the proof for a source
    ../../.venv/bin/python ../../bc20/td/tools/multiseg.py --tdbc30 FILE.C -d all      the differences
    ../../.venv/bin/python ../../bc20/td/tools/list.py ovr125 [OFFSET ...] --tdbc30    listing
    ../../.venv/bin/python tools/declared.py --tdbc30 [--write]        the order of the prototypes
    ../../.venv/bin/python tools/respell.py --tdbc30 [--write] FILE.C  tries the spellings of the table above
