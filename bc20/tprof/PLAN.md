# Plan for TPROF.EXE (bc20/tprof)

Turbo Profiler 1.11 of Borland C++ 2.0: 331,104 bytes, SHA-256 `efb56ba6...5ac6a`. It comes from the source tree of
TD.EXE. This is a survey. Nothing of it is in the shared tables; everything was made and stays in `bc20/td/build/TPROF/`.
Snapshot of TD used: the 146 sources in `td-matched.txt`.

Marks: **proved** = compiled and compared with TPROF.EXE's bytes; **measured** = counted by a script; **read** = from texts, callers and listings.

## The numbers (measured: `survey.py`, `classes.py`, `segments.tsv`, `classes.tsv`)

128 code segments, 258,281 bytes: 51 resident (101,425) and 77 overlaid (156,856). TLINK's table has 256 entries (TD: 360).
DGROUP is seg250, paragraph 1C3E, 38,866 bytes (TD: seg354, 1B67, 40,946).

| Class | Segments | Bytes | |
|---|---|---|---|
| library, seg001 | 1 | 18,697 | same older library as TD's; more than 100 modules found; not found: 72D-95D, 21C0-2245 and 3D65-40C0 |
| same shape as a TD segment | 48 | 71,671 | instructions, registers and stack offsets agree |
| similar | 44 | 91,924 | 80 alike, or half the bytes in functions that TD has |
| its own | 35 | 75,989 | a few TD functions are spread in them |

The limits of "similar" are ours. Resident and overlaid differ between the programs: TD's seg003 and seg038 are overlays here;
TD's ovr094-096, ovr140, ovr152 and ovr167 are resident here.

## What TD's sources give (proved: `all.sh`, `both.py`, `files.tsv`)

The check is tools/multiseg.py with two constants replaced. It resolves every fixup with the image and compares code, `_DATA`, and the order
of the stubs. Control: 140 of 140 C sources are equal in TD.EXE by it (`part:` sources HANDLERS.C and SWITCH.C are not covered).

| | Files | Bytes of TPROF |
|---|---|---|
| C source unchanged | 40 | 53,011 |
| OVERLAY.ASM (link order changed, below) and IDADAPT.ASM | 2 | 6,544 |
| with `#ifdef PROFILER`, or a name changed | 16 | 29,761 |
| **equal now** | **58** | **89,316 of 239,584 without the library, 37 per cent** |

OVRHALT.ASM is equal too; it is inside seg001. The 56 C files also agree with each other: 864 names, each with one address (`tprof-symbols.tsv`).

`fequal.py` compares single functions: 1,036 TPROF functions, 110,742 bytes, are equal to an unchanged TD function but for
addresses and near-call distances. That is an upper guide; it does not check the addresses.

Same shape, but the unchanged source is not equal:

| Source | TPROF | Difference |
|---|---|---|
| MOUSE.C | seg031 | one constant: 3 instead of 2 |
| ASKTEXT.C, PICKLIST.C | ovr119, ovr123 | number of the hint text: 176 for 232, 180 for 231 |
| CONFFILE.C | ovr103 | the mark is "rw&cw", in TD "cw&rw" |
| SERIAL.C | ovr104 | code equal; stub order: overlaid here, so the names count; `receive` has an entry, so it is not static |
| EMPTY.C | ovr137 | code equal; the function has an entry, so it is not static |
| HINTTEXT.C | ovr101 | the function is equal, the 7,532 bytes of texts are another list. Not done |

`files.tsv` has all 95 files with the places that differ.

## Kinds of difference in the similar segments

1. **`#ifdef` in shared source** (the usual one). Proved: KEYS, FARMEM, MEMORY, WINDOWS, WINFRAME, READFILE, HEXTOOLS (functions or lines
   that only one program has), SEARCH (a function more). Constants: `W_WATCHES` is 99 and `W_EVERY` 17.
2. **Another record.** Proved: DISKTAB.C needs no edit of its own. `symbolTables` in E1.H is 4 bytes longer in TPROF, and one `long` after
   `sortedNames` makes the file equal; the five other places tried do not. SYMLOAD.C differs in fewer places with it. What the field is for is not known.
3. **Another version of the function.** Read: `compareAddresses` in PROGMEM.C subtracts linear addresses, where TD compares segment and
   then offset; the title function in ICONS.C keeps its variables in other registers. MEMINFO.C, LOADPROG.C, PASUNITS.C,
   PROGMEM.C and CONFIG.C have such functions. These need a second body under `#ifdef`, or a common older form.
4. **Moved.** TD's ADDRLOOK.C and part of SYMRECS.C are together in ovr088 (51 functions for 22); one function of ADDRLOOK.C is in seg013 and two in ovr089.

**Worked example** (`example.py`; result in `shared/`): 16 sources and two headers with `#ifdef PROFILER` and `-DPROFILER` in the compiler's
command. The same files give TD's bytes without the macro (140 of 140) and TPROF's with it (56 files). Some
names in it are stand-ins that only satisfy the stub order (SERIAL.C, LISTPANE.C). TD does not limit these names, as both files are
resident there: choose good ones with tools/names.py and use them in both programs, without `#define`.

## Compiler, switches, linker

Proved with 51 of the 56 C files (`compilers.py`, `compilers.txt`; the five of the long double library, by Turbo C 2.01, left out):

| Compiler | Switches | Equal |
|---|---|---|
| changed Turbo C++ 1.00 | as in the sources | 51 |
| | without -d / without -Z / -Z everywhere | 50 (UNMANGLE) / 44 / 50 (WINFRAME) |
| | without -O / without -Y / with -G / -K / -a / -1 / -r- | 2 / 17 / 15 / 21 / 28 / 5 / 8 |
| Turbo C++ 1.00 / 1.01 / Borland C++ 2.0 | as in the sources | 20 / 14 / 9 |

- So it is the same compiler, `-mm -O -d -Y -Z`. `-d` is needed: UNMANGLE.C fails without it in TPROF.
- The second changed rule holds too: `quickSortNumbers`, the one function that shows it, is equal at ovr129_006B (855 bytes, but for addresses).
  TPROF was not compiled with the first rule alone.
- WINOPEN.C needs no `-Z` and VIDEO.C needs it, in both programs.
- Linker: `INT 0FEh` in all 956 stub interrupts, and TLINK's bytes `01 00 fb 30 6a 72 00 00`, as in TD.EXE. That means 3.0 to 4.0 with `/o#fe`; it does
  not tell which. No link was made.
- The link order is another one. **Proved for the overlay manager:** its part `OVRDATA` comes after OVRDAT and OVRDETEC in TPROF. With that block of
  OVRDATA.INC moved, code, data and relocations are equal. So the parts are separate modules, as the comments there say. Split OVERLAY.ASM's data into modules, or
  give the include file an `IFDEF PROFILER`.

## Packages

Sizes measured; roles read. `=` is the share that is already equal but for addresses.

First the ones with a finished TD source. Work in that source with `#ifdef PROFILER`; TD must stay equal.

| | What | TPROF segments (TD source) | Bytes | = |
|---|---|---|---|---|
| S1 | Small resident files | seg005 306 (MAIN), seg013 247 (from LOOKUP), seg015 833 (VECTORS), seg018 55, seg019 755 (CURSTATE), seg025 613 (EMS), seg034 1717 (PROGMEM), seg037 1491 (OVERLAYS), seg041 396 (UNDOCLOS), seg043 1801 (TOOLS) | 8,214 | 5,638 |
| S2 | Disassembler | seg021 5970, seg022 597, seg023 1327 (DISASM) | 7,894 | 2,297 |
| S3 | File view, File window, icons | seg024 6117, ovr108 807 (VIEWFILE), ovr140 651, ovr141 231 (FILEWIN), ovr135 1323 (ICONS) | 9,129 | 5,140 |
| S4 | Symbol table | ovr088 5524, ovr089 173 (LOOKUP, RECORDS), ovr090 3271 (SYMBOLS), ovr095 222 | 9,190 | 3,915 |
| S5 | Symbol table loader | ovr129 9792 (SYMLOAD), ovr124 67 (TABLESET) | 9,859 | 5,182 |
| S6 | Classes, members, units | ovr092 4358 (CLASSES), ovr093 381 (VIRTBASE), ovr099 1607 (MEMBERS), ovr132 1366 (UNITS) | 7,712 | 3,753 |
| S7 | Start, configuration, loading, remote | ovr065 983 (CMDLINE), ovr069 426 (OPTIONS), ovr113 3656 (CONFIG), ovr114 448 (MEMINFO), ovr125 1327 (LOADPROG), ovr126 889 (DOSSHELL), ovr127 1597 (REMOTE) | 9,326 | 4,051 |
| S8 | Main loop, hint texts | ovr117 2792 (MAINLOOP), ovr101 7616 (HINTTEXT) | 10,408 | 967 |

Then the profiler's own.

| | What (read) | TPROF segments | Bytes |
|---|---|---|---|
| P1 | Running the program; interrupt handlers and timer | seg008 4895, seg009 2801 (mostly assembler: 4 of 19 functions have a frame) | 7,696 |
| P2 | Times as text, state messages, shared reads of the results, desktop, main menu commands | seg003 1634, seg004 1178, seg011 2051, ovr066 3040, ovr067 1440 | 9,343 |
| P3 | Areas: list, window, files .tfa; statistics files .tfs | ovr068 1817, ovr075 1555, ovr076 579, ovr077 2331, ovr078 1494 | 7,776 |
| P4 | Counters of the areas, and the symbol records for them | ovr087 5679, ovr094 3421, ovr096 508, ovr097 702, ovr098 575 | 10,885 |
| P5 | Execution Profile window | ovr079 4869, ovr080 2201 | 7,070 |
| P6 | Routines and Module windows, choosing areas in them | ovr071 2291, ovr072 3160, ovr073 1348, ovr074 1010 | 7,809 |
| P7 | Printing; Overlays and Callers windows | ovr070 1747, ovr081 2569, ovr083 1616, ovr084 503 | 6,435 |
| P8 | Interrupts window and its statistics | seg010 5092, ovr082 3715 | 8,807 |
| P9 | File activity window | seg007 5055 | 5,055 |
| P10 | CPU window, address input | ovr085 5776 (3.4 KB like TD's CPUWIN.C), ovr086 1884 | 7,660 |

Left: 150,268 bytes, 71,732 in S and 78,536 in P. The library's three gaps, DGROUP, the message segments and the link come after them.

## Order

1. The tools with `--tprof` (next section), the 16 `#ifdef` files, and the first symbol table with the 864 names.
2. S1 and S4: nearly everything calls them, and they fix the prototypes and `symbolTables`. S3, S5, S6 and S7 beside them.
3. P2 and P4 together: the times, the area record and the counters are what all windows of the profiler show.
4. P3, then P5, P6, P7, P8, P9 at the same time. P1 after P4.
5. P10 and S2. (CPUWIN.C came into TD's matched.txt after the snapshot, so it was not compared here in its finished form.) S8 last: the hint numbers come from the menus and dialogs of the other packages.

S packages edit files that belong to TD. So TD's own packages should be merged first, or an S package gets sole use of its files.

## The tools for both programs, without a copy

Keep one `src/` and one `tools/` in bc20/td. bc20/tprof gets its tables (`symbols.tsv`, `matched.txt`, `dgroup.tsv`, `map/`), the
profiler's own sources, and an `exhume.toml` and profile with `-DPROFILER`. A source for both names both places:

```
/* target: ovr166 */
/* tprof: ovr123 */
```

- **image.py**: a `Program` record: name, path, SHA-256, home of the tables, `exhume.toml`, header keyword (`target` or `tprof`).
  `program(argv)` picks it with `--tprof`. `Image.__init__` takes it and keeps `im.program`; its default path is TD's. `symbols()` (line 219) has
  `R/symbols.tsv` as a default argument, fixed when the class is made: take `im.program.home` at the call. All else is general and reads TPROF now.
- **multiseg.py**: three things only. Line 39 `s.para==0x1B67` becomes `im.dgroup`; lines 154 and 214 take the symbols path from `im.program`; line 18
  loads `cfg` at import, so move it into `run()`. `segments()` must read the program's keyword, and `also target:` needs `also tprof:`. `both.py` runs the first two this way for 140 and 56 files.
- **check.py**: `im = image.Image()` (29), `exhume.toml` (18, 35), `build/TD.EXE` (27), `src/` (30), `targets/` (63, 66) and `matched.txt` (80) from the program.
  For TPROF send every C file to `multiseg.run()`, not to match.py and verify.py: Exhume reads only `target:`, and multiseg checks the same without target tables. Tested here on all 140 TD files.
  `matched.txt` must be compared with the sources that have the program's keyword, not with all of `src/`.
- **verify.py**: line 30 `I.Image()` gets the program from `--config`. Not needed for TPROF if check.py uses multiseg.
- **targets.py**: `names()` reads `target:` by a fixed expression: add the keyword. `write()` (51) and `main` (61) take the program's home. Its function list must skip what the
  preprocessor leaves out: it reads the text, so a function under the other program's `#ifdef` is counted, and the "N functions" check fails. Smallest answer: drop
  `#ifdef PROFILER` / `#ifndef PROFILER` / `#else` parts in `names()` before the search. **This also hits TD's own check**, as soon as a TD source gets a
  profiler-only function (SEARCH.C). `also at:` and `part:` offsets are per program too.
- **asmcheck.py** (not asked, but needed): `DG`, `PLACE`, `GROUPS`, `EXTERN`, `LINKER` per program; `asmboth.py` has TPROF's for three files.
- **setup.py**: also write `build/TPROF.EXE` (956 bytes changed), only if Exhume's own tools are to read it. profile/bssorder.py needs no change.
- compare.py, list.py, similar.py: `image.Image()` with the program; list.py's `--tprof` should then load the names.

Not tried: match.py and verify.py on TPROF, and the parametrised tools themselves; only the replacements in `both.py` and `asmboth.py` ran.

## Traps

- A name in a file that is resident in TD and overlaid here must fit TPROF's stub order, and the other way round. Check both before a name is final.
- `static` cannot be seen in a resident file. TPROF shows two wrong ones: `receive` in SERIAL.C and `nothing` in EMPTY.C.
- An edit in a shared header can change TD: after each S file run TD's whole check, not only the file's.
- Window kinds, hint numbers and message numbers differ. Never copy a number from TD.

## Files here

`all.sh` does the whole comparison in under a minute (`setup.py` and `survey.py` first, once); the others say at the top what they do.
