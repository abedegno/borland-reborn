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
- It is the compiler with the smaller record limit from before the release that is used here, as for the installers (inferred from those).
- **The stubs show the order of the declarations.** BCC 3.0 lists the public names of a module in the reverse of the order in which they were
  first declared, and TLINK 5.0 numbers the entries of a stub from the end of that list. So a stub has first the functions with a prototype in
  a header, in the order of the header, then the others as the source comes to them. This was tried with a small program.
  `tools/declared.py` gives the headers that order; it says which prototypes are still missing.
- Uninitialized variables lie in the reverse of the order of their first declaration; an `extern` in a header counts.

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
