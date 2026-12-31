# TD.EXE, TPROF.EXE, TDW.EXE and TPROFW.EXE of Borland C++ 3.0

All four are rebuilt byte for byte. The sources are those of 2.0's in [../../bc20/td/src](../../bc20/td/src), [../../bc20/tprof/src](../../bc20/tprof/src) and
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
- **It also knew an address again.** `farMemmove(areasByName + spot, areasByName + spot + 1, n)` in `TPROF.EXE`'s `dropArea()` computes the address once and adds 2 for
  the second argument. BCC 3.0's pass has a rule for just these six operations (index, 1, shift, segment, offset, add), and the released compiler uses it only when the segment is in a
  register. Here it is pushed from memory. With that condition taken away the plain source gives the bytes, and all other programs stay as they are. The rule has no case for a
  multiplication, so three lines further on the address in `runCounters[]` is computed twice, as in Borland's file.
- **The stubs show the order of the declarations.** BCC 3.0 lists the public names of a module in the reverse of the order in which they were
  first declared, and TLINK 5.0 numbers the entries of a stub from the end of that list. So a stub has first the functions with a prototype in
  a header, in the order of the header, then the others as the source comes to them. This was tried with a small program.
  `tools/declared.py` gives the headers that order; it says which prototypes are still missing.
- Uninitialized variables lie in the reverse of the order of their first declaration; an `extern` in a header counts. `static` ones lie below all others: where they are
  mixed in the program they were not static (`ONLY_HERE` in `PRIVATE.H`). `tools/bss.py` shows where the variables of a source lie.

- **The menus are far data** in all four programs, but not in `TD286.EXE`: `MENU_FAR` in `TD.H`. Each table of items begins a segment, and the next
  `menu` lies behind it, because the source defines a menu before its items.
- **Some sources are compiled without `-Z`**, as in `TD286.EXE`: `ASKTEXT`, `YESNO`, `MSGBOX`, `PICKLIST` and `WINDOWS`, in `TDW.EXE` also `WINVIDEO`. The sign of it: a pointer that is
  still in a register is loaded again.

## What the compiler shows of the source

2.0's compiler makes the same code of these pairs; that of 3.0 does not, so the originals show which one it was. `tools/respell.py` tries them.

| In the listing | In the source |
|---|---|
| `mov [bp-2],ax` / `cmp word ptr [bp-2],0` | `x = f(); if (x)`; with `or ax,ax` it is `if ((x = f()) != 0)` (for a variable on the stack) |
| other registers or places on the stack for the same instructions | another order of the local variables |
| a jump to the next instruction, at the end of a `switch` | the last case has a `break` |
| `mov ax,mem` / `mov di,ax` for a variable in a register | `int x = f;` in the declaration; as a statement, `x = f;`, it is `mov di,mem` |
| a small variable on the stack although CX is free | it gets its value inside an index: `table[n = first]` |
| one `jmp` more behind an `else` with inline assembler | a `return;` at the end of that part |
| `xor ax,ax` only at the end, with a jump there and one over it | `if (c) { ... } else { ... return y; } return x;`, no early `return` |

More of the kind, each tried with the compiler:

| The source | What the compiler makes |
|---|---|
| an `if` with a constant 0; an empty `default: break;` or `case X: break;`; `else break;` | a `jmp` that leads to the next instruction or is never reached |
| `if (failed \|\| ended) break; } while (1)` | a `jne` to a `jmp` |
| `for (;;) { ... if (f()) continue; break; }` | two dead jumps that `do ... while` does not have |
| `f(n = expr)` | the value goes through `AX` into the register, and `AX` is pushed |
| `if (--n == 0)` | `AX` is loaded first; not with `n--; if (n == 0)` |
| `!c` for a `char` in a compound condition | widened to an `int`; `c == 0` gives `cmp byte` |
| `register` | decides for a local variable that is used twice |
| variables that are used equally often | get registers in the order of their declarations; two of one name in two blocks count for themselves |
| `pointer + index` with a `long` index | the pointer is loaded first; with an `unsigned` one the index |
| `(line - 2) * typeSize(x)` | `AX` is pushed for the call; not with `typeSize(x) * (line - 2)` |
| an inner `if` in front of an `else` | one dead `jmp` more than with a `return` |
| `else x; goto done;` at the end of a function | a jump to the next instruction; with `else { ... } goto done;` a second one that is never reached |
| `if (0) { return; }` | not removed completely: jumps stay |
| a variable declared in an inner block | can get `DX` |
| `char far a[83] = "..."` | shares the segment of the array before; declared `extern` first and defined without the size it has its own |

## State

**`TD.EXE` is byte-identical**: `tools/link.py` compiles its 157 sources, links them and compares the whole file.
**`TPROF.EXE` is, too** (`--tprof`, 121 sources). **So are `TDW.EXE`** (`tools/link_windows.py`,
141 sources) **and `TPROFW.EXE`** (`tools/link_windows.py --tprof`, 105 sources).

### What the link showed

- **TLINK 5.0**, 3.0's own, with `/m/s/c /o#FE /oOVRCODE`: the stubs call interrupt `FEh`, as in 2.0's. `CM.LIB` is 2.0's as sold. The program was linked on 1 November 1991: a date lies
  in front of the name of the file, behind the table of segments.
- The order of the objects follows from the code, the data and the uninitialized data together. The overlay of `VIRTBASE` lies between the two of `CLASSES`, so `CLASSES.C` has to name that
  segment before its own second one.
- `VIDEO.C` went through the assembler (`-B`): its relocations are in ascending order. That does not show in the code.
- `ERRTEXT`, `MSGTEXT` and `TEXTS` are only data. `NETBIOS.C` is [TDRF's](../../bc20/tdrf/src).
- `TPROF.EXE` was linked on 29 October 1991, three days before `TD.EXE`. Its sources without code (`PROFTEXT`, `PROFERR` and `MSGTEXT`) leave an empty segment in the table of
  segments, which shows their place: `PROFERR` stands behind `VIRTBASE` now.
- **Variables that follow each other at an odd address are of one file**, for TLINK begins each file's at an even one. So one file has those of 2.0's `ROUTINES`, `ROUTCNT` and
  `FINDNAME`. `TPROFW.EXE` shows the whole of it: one source had `ISROUT`, `ROUTSYM`, `ROUTINES`, `ROUTCNT`, `MODLINES`, `FINDNAME` and `BLOCKS`.
- `TIMER.C` has four bytes in front of a `static` table that nothing uses. What they were is not known.

### What the link of `TDW.EXE` showed

- TLINK 5.0 with `/Tw/c/m/s`, then Microsoft's RC, `-k -t`. The library, the start-up module and the stub are those of [2.0's `TDW.EXE`](../../bc20/tdw/README.md). `tools/resources.py`
  makes the icon and its group from a picture in text, `../tdw/src/TDW.PIC`.
- **The compiler lists communal variables in the reverse of the order in which a source first declares them**, and TLINK places them as it meets their names. So the
  uninitialized data shows the order of the declarations in Borland's headers, for each source that is the first to use a variable. 15 sources needed another order; the places
  say `match:`. 2.0's compiler went by a sum of the letters instead, which is why `TDWNAMES.H` has other names for some variables. 3.0 does not need those.
- What only one source uses was `static` here (it lies in `_BSS`), but not in `TD.EXE`: `ONLY_HERE` in `PRIVATE.H`.
- Seven bytes that nothing uses lie between the variables of `SWITCH` and `STEPDONE`. `TD.EXE` has those of `REMOTE.C` there, seven bytes, too. So that source was
  part of the link without its functions (inferred).
- **A far call within a segment becomes a near one only when its target is in the first source of that segment.** This holds in all 55 code segments.
- Segments that Windows loads at the start (`PRELOAD`) are packed only with others of that kind, so all their sources have to be named.
- The class of a far segment that is not initialized decides that it comes last: `-zFHELPDATA` for `HINTTEXT.C`; the name is ours.
- `_A000H` and the like, selectors that Windows gives as addresses, were declared as functions. For a variable the compiler writes another kind of relocation, and
  TLINK 5.0 then marks it as one to be added to.

### What the link of `TPROFW.EXE` showed

Borland C++ 2.0 had no Turbo Profiler for Windows. Nearly all of its code is that of `TPROF.EXE` or of `TDW.EXE`; two sources are its own ([../tprofw/src](../tprofw/src)): `PROGVECT.C` sets
an interrupt vector of the program that is measured, by letting that program call DOS.

- **It was compiled without `-Fc`**, unlike `TDW.EXE`. So the uninitialized variables of each source lie together, as in `TPROF.EXE`, in the reverse of the order of their first declaration.
- **The segments show which sources were one.** A call with `push cs` and a near `call`, but no `nop`, is the compiler's own, so both functions are of one source. In this way `ROUTINES.C`
  has six others in it (above), and `AREAS.C` has what were `AREALIST.C` and `BLKCOUNT.C` here before.
- **Its library is older than that of 2.0's `TDW.EXE` lets one see**, for it needs more of it ([library.py](../../bc20/tdw/tools/library.py)). Under Windows the start-up routines were one source,
  `SETARGV.C`, `ERREXIT.C` had one function, and `SIGNAL.C` still took interrupts as under DOS. `CTIME` is Turbo C++ 1.01's source. The first three and `ABORT` were compiled without the second change that
  `windows.py` makes to the compiler, and their interrupt functions have no `dec bp`.
- **TASM's records can be seen in the relocations of `TIMER.C`.** A record ends where data have no value (`db ?`), and otherwise after about 980 bytes in front of an address. Borland's ends 15 bytes
  sooner than it would if all variables in the code had no value. So the last three had one.
- Two bytes that nothing uses lie behind the library's variables. Only a communal variable comes there. That it is one of `PROFERR.C` is a guess, and that `PROFERR` and `MSGTEXT` stand behind
  `OVERLAYS` is one of several places that fit.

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
    ../../.venv/bin/python tools/link.py [--tprof] [--objects] [-v]    builds TD.EXE or TPROF.EXE and compares it
    ../../.venv/bin/python tools/link_windows.py [--tprof] [--objects] [-v]   builds TDW.EXE or TPROFW.EXE and compares it
    ../../.venv/bin/python tools/declared.py --tdbc30 [--write]        the order of the prototypes
    ../../.venv/bin/python tools/respell.py --tdbc30 [--write] FILE.C  tries the spellings of the table above
