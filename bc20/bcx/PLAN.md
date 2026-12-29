# BCX.OVY: the plan

BCX.OVY (`toolchains/BC20/IDE`, 1,020,724 bytes, SHA-256 `68c403b6...169dc9`) is the IDE of Borland C++ 2.0 as BCX.EXE loads it in protected mode.
It is `BC.EXE` compiled once more: the aim is one source tree, [../bc/src](../bc/src) and [../bcc/src](../bcc/src), with `#ifdef BCX` where the programs
differ. BCX.EXE itself is done, in [../xloader](../xloader).

A trial link gives the identical file, with fillers (package 9). What is known is marked: measured, read (in the code), inferred.

## What the file is (measured)

| | BCX.OVY | BC.EXE |
|---|---|---|
| segments in TLINK's table | 391 | 389 |
| overlays (with content) | 266 (217) | 265 (216) |
| code | 882,986 bytes | 881,245 |
| entries in the overlays' stubs | 2,208 | 2,195 |
| relocations of the overlays | 19,250 | 18,952 |
| DGROUP | 64,608 bytes | 63,600 |

Header of 64h bytes, 784 descriptors (a data and a code one for each of 392 segments), the image (151,776 bytes, at 18E4h), then `FBOV` and 862,560 bytes of
overlays. The header of the DOS program that TLINK wrote was 1C00h bytes.

Of BC.EXE's 4,045 functions 3,733 (735,657 of 823,390 bytes) are the same but for addresses; 112 are too short to say.
[segments.tsv](segments.tsv) pairs the segments: 276 the same, 6 empty, 17 with other code, 4 with other data; BCX.OVY's seg062 is new.
The order of the overlays and of the data modules is another one ([dgroup-map.tsv](dgroup-map.tsv)).

## What the sources give now (measured)

| | equal | |
|---|---|---|
| the IDE's own code, `tools/ovycheck.py` | 161 of 187 files, 251,070 bytes | code, addresses, _DATA, order of the stubs |
| the compiler and the heap, `tools/compilercheck.py` | 227 of 280 sources, 411,674 bytes | code and addresses; with the small patch of package 1 |

So the switches are BC.EXE's: `-mm -p -Y -O -Z -d -y` for the user interface, without `-O` for the evaluator, `-mm -p -Y` for the compiler. The heap has
xloader/pm's (`-1` for most files). The two numbers have 315 bytes in
common (CTRLBRK.C is rtl's RCTRL23 and RIRQ1B). Together the equal sources cover 662,429 of the 882,986 bytes of code (`tools/coverage.py`).

## The checks

    ../../.venv/bin/python tools/ovycheck.py [FILE ...]           the IDE's sources; --src DIR for a copy, -u writes the tables
    ../../.venv/bin/python tools/compilercheck.py [--src DIR]     the compiler's and the heap's
    ../../.venv/bin/python tools/controls.py                      do both find deliberate mistakes?
    ../../.venv/bin/python tools/coverage.py                      the bytes that the equal sources cover, each counted once
    ../../.venv/bin/python tools/ovysurvey.py                     the functions, into functions.tsv

A source keeps its line `target: ovr141`, BC.EXE's number; segments.tsv translates. An assembler file whose place cannot be derived has
`/* bcx place: SEGMENT ovr141:0000 */`. symbols.tsv, dgroup.tsv and matched.txt hold what equal sources have proved. The checks run one compile job at a time.

## Packages

1. **The compiler.** `build/compiler-bcx.patch` has STACK_FLOOR and three groups of data addresses that the source has as numbers (BUILD.H, EXTDECL.C, CGOPER.C,
   ASMCODE.C). Four sources have jump tables that lead elsewhere, **in BC.EXE as well**: CPPCAST (2 entries), EXPRDISP (14), EXPRPARS (1), OPPREC (1).
   bc/tools/compare.py does not see them. Then TRUNCVAL (unclear), DIAGFMT (does not compile here), LMULOVF.
2. **The debugger under protected mode: done**, once its patch is in ../bc/src (`build/patch/debugger-bcx.patch`): RUNDEBUG.ASM, LOADPROG.ASM, HANDLES.ASM and
   COPYPROG.C are equal in both programs, 5,795 bytes here. When haveExtended is set, BCX.EXE loads, runs and stops the program in real mode, by INT 41h;
   include/BCXSERV.INC has the functions. Handles are 7007h, 700Fh, ... instead of F000h, F001h, ..., so that they look like selectors. After the merge:
   `ovycheck.py -u`.
3. **The evaluator**: SYMBOLS (134 new instructions; two copies of copyProgram that make a descriptor through INT 21h E803h first), FRAMES (117), CALLS (16),
   LOADSYM (20), INSPITEM (170), CLASSES (58), EVALUATE (80), the options in ovr199 (19), SHOWVAL (438).
4. **The heap**, seg044, 21,338 bytes: 15,533 are BCCX.OVY's to the byte. HPALLOC, HPRESIZE, RHAPI, HEAPMAIN, HPDISP and HPSELECT differ (2,845 bytes are in neither
   program); the overlay manager is BCCX's OVREXMEM.ASM and OVRMGR.ASM.
5. **The linker**: done. ovr383 (46,668 bytes), its messages ovr384 (2,387) and its names, segment 386 (403), are equal, from
   ../tlink/src/core. TLINK.EXE, TLINKX.OVY and BC.EXE have the same source.
6. **BUILD.C** (24 new instructions; an overlay here, resident in BC.EXE), seg062 (new: numbers as text, 206 bytes, NUMTEXT.ASM's neighbour).
7. **The run-time library's 20 sources** that are not found, and the 27 that BC.EXE does not have either.
8. **DGROUP**: the order of the modules is found and the segment table comes out right. Left as fillers: 510 bytes of `_DATA`, 736 of `_BSS`, 12 behind the
   linker's names. CIDSYMB and CIDREST of BC.EXE's data modules do not fit: BCX.OVY has other variables there.
9. **The link** (`build/LINK`, `./run.sh -d`): 1,020,724 bytes, identical. BC.EXE's trial link with a switch `--bcx`, then `tools/dosform.py`.
   - From sources: 934,688 bytes, 99.4% of the segments. That is with changes that are only delivered (packages 2 to 5, LONGTEXT.C, `CODE8` of INLINASM.ASM with
     word alignment, programRoom outside LOADPROG.ASM).
   - Fillers, 5,250 bytes: the linker's messages ovr384 (2,387; the link tool has no place for one segment of TLDATA.ASM yet), ovr123 (960), the overlay
     manager (576), the data of package 8, 69 bytes in resident segments.
   - Corrections in the objects before the link, as for BC.EXE: names and classes of segments, public names added or taken away, the order of the entries (96
     cases), the order of the relocations in C data (1,006). Each is something that the sources or our switches do not give yet.
   - A trial of a changed program is still to be done: some sources of the heap (OVREXMEM.ASM, OVRMGR.ASM, HEAPMAIN) have selectors as numbers, right only while no
     segment moves.

   The tools join bc's when those move to `../bc/tools`.

1 to 3 do not depend on each other.
