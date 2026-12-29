# Plan for the IDE's own code in BC.EXE (bc20/bc)

`toolchains/BC20/IDE/BC.EXE` of Borland C++ 2.0: 1,018,928 bytes, SHA-256 `9b3de338...a3493`. This is the survey of the IDE's own code and the plan for it;
the compiler in the same program is described in [README.md](README.md). The survey's scripts are in `build/IDE/`, which is not kept in the repository.

Marks: **proved** = compiled and compared with BC.EXE's bytes; **measured** = counted by a script; **read** = from texts, callers and listings;
**inferred** = a conclusion that no test has confirmed. "Weak" in `ide-segments.tsv` is a guess.

## The numbers (measured: `evidence.py`, `corpus.py`, `classes.py`)

The 136 segments of the task have 432,590 bytes. [ide-segments.tsv](ide-segments.tsv) has a line for each: bytes, kind of code, shared bytes, package, what it is, on what
basis, callers, callees, the part of DGROUP it uses.

| Class | Segments | Bytes |
|---|---|---|
| the IDE's own code | 103 | 298,629 |
| data only: dialogs, menus, texts in overlays without a function | 24 | 68,959 |
| TLINK's core, ovr323 | 1 | 47,065 |
| other parts of the compiler and linker | 7 | 17,937 |
| 16 zero bytes, seg118 (counted in the first line) | 1 | |

`bc/segments.tsv` changed during this work: it now has ovr190 (12E0) as exact, and it lists the code in TLINK's segments 103 to 111, which was in no list
before. Of that, 7,708 bytes have no source: 0E86 868, 0EBC 343, 0ED6 250, 0EE6 589, 0F0B 75, 0F1E 1,868, 0F93 3,715. All but the first are called by
the IDE's screen code and editor engine. They are in packages A2, A3, E2 below, but **not in the 432,590 bytes** or in the shares.
Segment 112 (107C, 3,560) holds data, with `VDISK FAKE` and `BC.EXE`; I did not look further.

## What is shared (measured; the comparison is of instruction shapes, not of addresses)

| | Bytes | Per cent | Nearest programs |
|---|---|---|---|
| same shape | 3,333 | 0.8 | BCC 1,847, TLINK 635, TD 535 |
| similar, 80 alike and more | 57,481 | 13.3 | TLINK and TLINKX 46,196, BCC 4,932, TD 3,488, INSTALL 1,177 |
| own | 286,715 | 66.3 | |
| functions under 12 instructions, too small to tell | 7,061 | 1.6 | |
| no function reaches it | 9,041 | 2.1 | |
| data overlays | 68,959 | 15.9 | 2,387 are TLINK's messages; 783 of ovr383's 919 are in BCINST |

The limit of 80 is ours. **Without TLINK and the compiler's parts, 961 of 298,629 bytes have the same shape and 6,517 are similar: 2.5 per cent.** The editor,
windows, dialogs, menus, help and project manager have no known relative among the programs compared.
TD's windows, dialogs, inspectors and expressions are other code, although they do the same things.

What does help:

| Segments | Source | State |
|---|---|---|
| ovr323 47,065, ovr324 2,387 | bc20/tlink/src, bc20/xloader (TLINKX.OVY) | 82 to 100 per function; no function was compared after assembling |
| ovr203 3,586 | tlink/src/UNMANGLE.C | **proved** equal with `-mm! -p -Y -d`: code, `_DATA` 3390-35C4 and the place of its `_BSS`, A968 |
| ovr190, 199, 241, 248, 319, seg047 | bcc/src: INLINASM, STORAGE, CONVERT, EXPRPOOL, CPPSCOPE, PREPROC, OPTIONS, LEXER, OVRLOAD | 90 to 100 for most functions; `inbcc.py` names them |
| seg097 309 | td/src/float/FLTTOLD.C | **proved** equal, compiled by Turbo C 2.01: a library module |
| seg101 472 | td/src/float/LDTOTEXT.C | **proved** equal as src/LDTOTEXT.C, a form of its own, compiled by BCC with -B |
| seg030 | bc20/install DOSCALLS, INT21 | 70 same, 956 similar of 1,524 |
| seg058, seg042, ovr339 | td/src/screen/VIDEO.C, ADAPTER.C, IDADAPT.ASM | about 2.3 KB similar |
| ovr141, ovr163 | td/src/run/SWITCH.C, SCRNINIT code | about 0.7 KB similar |
| seg001 657 | xloader/src/loader/KEYS.ASM | read in the xloader README; not compared |
| ovr383 919 | bc20/temc, bc20/bcinst (editor commands) | knowledge of the format |

From the BCINST agent, read by it and not checked here: BCINST finds in BC.EXE a table of 16-byte items: word ID, word size, long file offset, and 4 bytes
it uses itself. IDs: 9 editor commands, 11 colours, 201 and up options, 252 memory model, 253 instruction set, 256 floating point, 323 default
extension, 410 full menus, 415 display mode, 419 search flags. Option names are in `bcinst/src/GLOBALS.PAS`: good names for the options here.

## Compiler and switches

**Proved** by source files, whole segments or parts, with every address and the order of the stubs (`tools/idecheck.py`). These were the first; `ide-matched.txt` has all:

| File | Segment | Subsystem | Bytes |
|---|---|---|---|
| ENABLE.C | ovr181, whole | menus | 124 |
| PARSENUM.C | ovr135, whole | dialogs | 201 |
| bcc/src/rtl/R5ALLOC.C | seg040, whole, resident | memory | 71 |
| CALLLINK.C | ovr126, whole | build | 220 |
| HELPFILE.C | ovr160, whole | help | 339 |
| EVALEND.C, SHOWCHAR.C | ovr200, ovr202, whole | debugger | 32, 230 |
| BREAKTAB.C | ovr136, 0000-0054 | breakpoints | 84 |
| SAVEDWIN.C | ovr146, 0000-02A3 | windows | 675 |
| SAVENAME.C | ovr155, 0000-001B | editor | 27 |
| td/src/float/FLTTOLD.C | seg097, whole | library; not in src/, because the source belongs to TD | 309 |
| MESSAGE.C (another agent) | ovr191, whole | messages | 4,549 |

- **Compiler: Borland C++ 2.0's own BCC** (`compilers.py`). All ten IDE files are equal with it. HELPFILE, SAVENAME and SCREENS are equal with no
  other compiler. Turbo C++ 1.00 and 1.01 fail in seven of the ten, TD's changed compiler in those three.
- **User interface: `-mm -p -Y -O -Z -d -y`. Debugger's evaluator and the message window: `-mm -p -Y -Z -d -y`, without `-O`** (`tools/ideopts.py`). Without `-O` seven of the eight files of the first
  kind fail (BREAKTAB does not tell); with `-O` EVALEND and SHOWCHAR fail.
- Which segment is which, measured: `jmp $+0`, which `-O` removes, is absent in nearly all UI segments and occurs in ovr191-199, 201 and 203, in seg042 and in the compiler. So start
  these without `-O`. One stray case each in seg011, ovr136, 143, 149, 163, 174: start with `-O`.
- `-p`: functions are pascal by default. `-Y`: near functions have `inc bp`; SHOWCHAR fails without it. Excluded by at least one file each: `-G`, `-r-`, `-1`, `-N`,
  `-K`, `-a`.
- `-d` is proved by the message window (12EC): without it `_DATA` is 2 bytes longer, because `""` is no longer the end of another text.
- `-y` (line numbers) is proved by FILENAME.C (0B03, 3,989 bytes): with it BCC joins equal ends of two branches only when they are whole statements, and without it the segment is 8 bytes
  shorter. The other 21 C files are equal with `-y` as well, so all of them have it now.
- `-Z` is proved by WINDOW.C (ovr186): without it 7,427 of its 9,774 bytes differ. The other 25 C files are equal with it and without it, so it is taken as the rule for all of them.
- **Undecided:** `-v` changes nothing in the matched files.
- No Turbo Pascal and no C++ was found (read). Objects are C records with function pointers and message numbers.

Assembler (read, from frames and registers): seg001, 037, 041; ovr141 mostly, ovr190, 323, 339, 352, 356, and the segments 103 to 111. ovr380, 381 and 382, the editor
engine, have frames but pass values in registers and keep their data in a far segment of their own through seg111. Whether they are assembler or C with much inline
assembler is **open**, and it is the largest open question of the plan: 21,207 bytes. Settle it first in E1.

## Link

- 389 entries in TLINK's table, 334 code segments in the first count, 265 overlaid (measured). VROOMM overlays: 2,462 interrupts `INT 3Fh` in the resident part, none `INT 0FEh` as in TD; TLINK's mark `01 00 fb 30 6a 72` (measured).
- Overlay order: IDE 115C-1333, compiler 1336-1575, TLINK 157A and 15B0, screen assembler and editor engine 15B6-1676 (measured).
- Start-up: seg000 has 80.7 per cent of driver/C0.ASM and RSTACK.ASM, from `bc/segments.tsv`. Stack 2000h.
- DGROUP: segment 384, paragraph 1678, 63,600 bytes; `_BSS` begins about DS:87C0. Far data 107C, far uninitialised 113 to 117.
- `_DATA` and `_BSS` go through the objects in one common order in which resident and overlaid files are mixed. `data.tsv` gives the ranges, and so a draft of the
  link order: 128, 011, 014, 134, 136, 021, 139, 024, 025, 143, 146, 148, 149, 150, 172, 151, 033, 157 ... 191-203, compiler, 339, 337, 327 (measured; the ends of the ranges are not exact).
- **The key of the names** (from 960, as in BC 2.0): consistent, not independently proved. Every matched file with two or more stubs fits, but I invented the names.
  In the compiler part the present names do not fit: 71 of 72 overlays are out of order. bcc's build sorts the overlays from a table, so its names were never held to the rule. Give IDE names in the spelling the
  source has, not in capitals, and let the key choose between good names. A function without a stub that has a neighbour as caller is `static`.
- The link came later: see "What an identical BC.EXE still needs".

## Packages

Sizes measured, roles mostly read. "/ n" is the part in data overlays. Large segments are divided with `part:`; two agents then share one file, so give both parts to one agent in turn where possible.

| | What | Segments | Bytes | Nearest source | Needs |
|---|---|---|---|---|---|
| A1 (done) | Handles, lists, DOS files, names, file input | seg019 030 040* 048 049 051 052 054 063, ovr133 184 | 8,194 | INSTALL | tools |
| A2 | Keys, mouse, time, status line, video | seg001 020 021 033 041 042 043 058, ovr339; 103 104 108 | 9,724 (+1,286) | TD VIDEO, ADAPTER; KEYS.ASM | A1 |
| A3 | Text windows of the screen library | seg056, ovr327 337 344 352 356 358 372; 106 107 110 | 6,742 (+2,707) | none | A1 |
| A4 | Critical errors, vectors, library rests | seg006 025 035 037 055 076 084 085 097* 101 | 3,384 | INSTALL, TD | A1, A2 |
| W1 | Windows | ovr186 | 9,774 | none | A1-A3 |
| W2 | Message boxes, scroll bars, saved windows, Output window | ovr134 146* 168 178 | 9,170 | none | W1 |
| D1 | Dialog engine, first half | ovr149 | 9.8 KB | none | W1 |
| D2 | Dialog engine, second half | ovr149 | 9.8 KB | none | D1 |
| D3 | List boxes; menu texts | ovr176 127 | 7,895 / 4,868 | none | D1 |
| M1 | Menu engine | ovr166 167 | 9,010 | none | W1 |
| M2 | Main loop, commands, status texts | ovr135* 172 173 179 181* | 11,638 / 1,612 | none | M1, W1 |
| O1 | Option dialogs | ovr119 121 123 124 129 130 | 11,328 / 10,368 | bcinst names | D1 |
| O2 | Dialogs of messages and preferences | ovr132 154 | 9,799 / 9,799 | same | D1 |
| O3 | Help-line texts and other data | ovr122 | 18,326 / 18,326 | none | data tool |
| E1 | Editor engine: calls, memory, command table | ovr380 381 383 | 10,597 / 919 | temc, bcinst | A1 |
| E2 | Editor engine, first half, and its register code 111 | ovr382 | 5.8 KB (+3,715) | none | E1 |
| E3 | Editor engine, second half | ovr382 | 5.8 KB | none | E2 |
| E4 | Editor windows, first half | ovr151 | 6.4 KB | none | E1, W1 |
| E5 | Editor windows, second half; find dialogs | ovr151 156 | 8.7 KB / 2,305 | none | E4, D1 |
| E6 | Editor buffers, save | ovr152 153 155* | 7,979 | none | E1, W1 |
| F2 | File dialog | ovr150 | 9,555 | none | D1, A1 |
| P1 | Project, configuration, desktop files | ovr139 140 | 7,931 | PRJCNVT, PRJCFG: file format | P3 |
| P2 | Project window | ovr170 171 175 | 6,453 / 1,111 | none | P3, W1 |
| P3 | Records of project items | ovr174 | 10,522 | same as P1 | A1 |
| T1 | Compile, make, link; command-line help | seg011, ovr162 | 6,762 / 947 | none | A1, P3 |
| T2 | Progress box, start of the IDE, opening files | seg013, ovr120 126* 142 148 163 | 8,329 / 2,783 | none | T1, D1 |
| T3 | Transfer programs | ovr182 | 9,840 | none | P3, D1 |
| T4 | Messages, small dialogs, transfer tables | ovr147 180 188 189 | 9,671 / 9,671 | none | data tool |
| H1 | Help file and pages | ovr159 160* 161 | 7,366 | thelp: shapes do not match | A1 |
| H2 | Help window and commands | ovr157 158 169 187 | 7,804 | none | H1, W1 |
| S1 | Symbol tables of the program | ovr192 193 | 8,281 | none | A1 |
| S2 | Loader of the debug information | ovr194 195 | 6,309 | none | S1 |
| S3 | Values as text | ovr201 202* | 7,785 | none | S1 |
| V1 | What an Inspector window shows, first half | ovr196 | 6.2 KB | none | S1 |
| V2 | What an Inspector window shows, second half | ovr196 | 6.2 KB | none | V1 |
| V3 | Classes and members in an Inspector | ovr197 200* | 6,255 | none | V1 |
| V4 | The evaluator: its entry points, and the questions of the compiler part about names, types and members | ovr198 | 9,824 | none | S1, S3 |
| G1 | Breakpoints | ovr136* 137 138 | 9,493 / 2,048 | none | D1, S1 |
| G2 | Run, step, load of the program | ovr141 143 145 | 8,384 | TD SWITCH | S2 |
| G3 | Watches, inspect commands, registers | ovr144 165 177 185 | 7,197 / 1,815 | none | V1, D1 |
| G4 | Inspector windows | ovr164 | 9,908 | none | G3, W1 |
| K1-K4 | TLINK in the IDE | ovr323 324 | 49,452 / 2,387, 12 KB each | tlink/src, xloader | tools; see below |
| C | Compiler and linker rests | seg047, ovr190 199 203 241 248 319 | 17,937 | bcc/src, tlink | **for the compiler agent** |
| B | Memory manager 02EE, program loading 0503, compiler start and stop 1173, file input 12B5, main 01E9 | seg024 039 014, ovr125 183 | 8,093 | none | A1 |
| M | Message window | ovr191, 128 | 7,132 | none | ovr191 done |

`*` = partly or wholly matched here. seg118 (16 bytes) belongs to the link. O3 is above 12 KB, but it is a list of texts that a script can write.

TLINK: the linker is the same source as TLINK.EXE's, the modules of `../tlink/src/core` with `/dIDE` (all but CMDLINE and EXTDICT); `idecheck.py` checks them here too, and the order of their stub entries. See `../tlink/README.md`, "The core".

Done: A1 to A4; C; E4, E5 (ovr156 is FINDDLG.C), E6; G3; H1, H2; M2; the resident data; B; M; M1; E1 to E3 (`src/editor`); D1 to D3; F2; K1-K4; P1, P2, P3; S1, S2, S3; T1, T2, T3; G1, G2 (with seg103), G4; V1, V2 (ovr196: what an Inspector shows), V3, V4; W1, W2; all data
overlays (O1-O3, T4, the menus and others). The text pages are in `src/pages`.
Since 29 December also G4 (ovr164, INSPWIN.C) and seg012 (IDESTATE.C): ovr123 (OPTFUNCS.C, what the option dialogs do) came last. Every segment in the table has its source now. Open: OVRDAT.ASM and OVRDATA.ASM, 2 bytes each.
Jump tables: `idecheck.py` and `ideasm.py` compare the entries of the tables too. A wrong entry was put into each of the 31 files with tables, and `idecheck.py` reported it every
time; `ideasm.py` did so in all samples (measured). So "equal" holds for the files here without a reserve. The hole was only in `compare.py` and `gather.py` of the compiler part.

## What an identical BC.EXE still needs

`make trial` links the whole program since 29 December 2026. 14 of 1,018,928 bytes differ:

- **Eight bytes of the header.** Five relocations stand in another order. The set is the same.
- **Six letters** of `BC.EXE` and `G:\` in the overlay manager's data (segment 117, 0C28 to 0C31): capitals at Borland, small ones here. A trial in an emulator gave capitals
  when a program was linked inside the IDE, and small letters with `TLINK.EXE`. So Borland most likely linked `BC.EXE` in an IDE (inferred).

Two things are not proved by this link. The tool corrects objects first ([link/kinds.tsv](link/kinds.tsv) counts how often): above all it puts the public names of 98 modules in the
order of Borland's stubs, which depends on names that are ours. And 31 bytes of data come from the original.

The table is from before the link. It is kept for what it says about the original; most of its right column is done.


| Point | What is known | What was missing |
|---|---|---|
| Order of the modules | overlays: IDE 115C to 1333, compiler 1336 to 1575, TLINK 157A and 15B0, screen library and editor engine 15B6 to 1676; `ide-dgroup.tsv` has places in `_DATA` and `_BSS` of the sources that are equal, and these follow the same order | one list of all modules, resident and overlaid, with the libraries. Many small objects without code or data leave a trace only in the 49 overlays that are only a header |
| Order of the entries in the overlays' stubs | C: the linker's key of the name, checked for every C file | assembler: `ideasm.py` checks it too since 29 December (TASM's hash of the name, `slot()`). Open: the order of the modules in an overlay |
| Stub of the linker, ovr323 | 13 modules, the 166 entries in the right order | the borders where no public name is near, and most of the names |
| Names in assembler | the linker sees the case of the name: a C name's key is that of its spelling | the names of modules named in capitals only are ours; another choice can change the order of a stub |
| The zero byte behind the last function of ovr178 | LISTKEY.C gives 1,525 of the 1,526 bytes; the byte at 05F5 is most likely alignment | in the link, an empty word-aligned LISTKEY_TEXT in the object behind LISTKEY.OBJ. A trial with TLINK /o gives the byte; the original object is unknown, and the real link has not tried it |
| Names that both parts use | `ide-symbols.tsv` has in column 4 the compiler part's name where ours is another one | one of the two must give way: a header of `#define`s for the compiler's sources, or renames there |
| Segment classes | the code of segments 103 to 111 is not in the overlay table; our sources have the class `code` for it | whether each class is right can only be seen in a link |
| DGROUP | segment 384, paragraph 1678, 63,600 bytes; `_BSS` begins about DS:87C0. The data of the resident files that have no code has sources now (SETTINGS, LINKOPTS, OPTVALUE, IDETEXT, BORDERS, SCRCOLRS, CATCH, KEYTABLE) | `ide-data-owners.tsv` has an owner for every byte from 0020 on, "pad" or "open". open are a few words without a reference. A6B8 to A967, the variables of MESSAGE.C and the debugger's files, are defined in C since 29 December; where no plain name gives the place, a `#define` lets the plain name stand for a longer one (DEBUGTAB.H), and `bcc/src` uses the longer names under `IDE`; the order of `_BSS` across all modules; which of the empty segments 007 to 017 belongs to which data file is inferred from the order |
| Data outside DGROUP | segments 112 to 118: OVREXMEM, OVRDAT, OVRMGR, OVRDATA, in this order; 117 is TLINK's segment table. `src/overlay` has OVRDAT and OVRDATA; the parts of OVREXMEM and OVRMGR (20 bytes each at 107C:0000 and 0070) are missing in `bcc/src/overlay`. Segment 388: the variables of the built-in linker, 42D0h bytes of class __GHOST__ (inferred from the size) | these two parts; the declaration of 388 in the IDE part of the linker |
| Library modules | seg000:027C-03E8 are seven modules of C?.LIB (H_LDIV, H_LLSH, H_LRSH, H_LURSH, F_LXMUL, H_SPUSH, H_SCOPY), the same bytes in BC 2.0, TC++ 1.00 and 1.01. No part of the segments 063 to 101 equals a module of the libraries compared (these and TC 2.0, 2.01); they are built from `bcc/src/rtl`, `bcc/src/float` and `src`. 069 to 088 stand in the alphabetical order of the library names, which suggests a private library (inferred). `ide-library.tsv` has a line for each | nothing for the bytes. DISK_FILE_TIME (118C:0000) is static in `bcc/src/rtl/FILETIME.C`, but EDBUFFER.C calls it, so it must be public in BC.EXE |
| Compiler part | 259 of 293 sources are equal; seg047, ovr190 199 203 241 248 319 are the rests | package C |
| Switches of the link | VROOMM overlays, TLINK 4.0 | the command line, the overlay options, and what wrote the header |

A trial link can begin before this is complete: a segment without a source can be an object made from the original's bytes and relocations, with the names of the
tables as its public names. Then each row above shows itself as a difference at a known place.

## Order

1. Tools and shared headers. **A1 alone**: seg048's six calls and `_seg` pointers appear in nearly every file. Then A2, A3, A4.
2. W1, E1, S1, P3 and the K trial at the same time: each opens a subsystem and fixes its records.
3. D1, then D2, D3; W2; M1; E2, E3; V1; T1; H1; S2, S3.
4. The rest. M2 near the end: it calls everything and gives good names. The data packages O and T4 after D1 has the dialog records.
5. DGROUP's data, link order, the link.

## Tools

All begin with `ide`; the others in `tools/` belong to the compiler part. Each says at the top how it is used.

| | |
|---|---|
| `idetest.py` | the check of everything in a clean copy, about a second for now |
| `idecheck.py` | compiles sources and compares code, addresses, `_DATA` and stubs; `-u` keeps names and places |
| `idelist.py` | listing of a segment |
| `idenames.py` | conflicts of names, the order key, merging a list of names |
| `ideopts.py` | a source under many switches |
| `idemirror.py` | a private copy for a package |
| `ideimage.py` | what the others share |

They use `../td/tools/image.py`, `targets.py` and `multiseg.py` and replace five places of them in memory; an assertion says when those files have changed.

Tables: `ide-symbols.tsv` (names; checked against the compiler part's `symbols.tsv`), `ide-matched.txt` (sources that are equal), `ide-dgroup.tsv` (which bytes of
`_DATA` and `_BSS` a source has; two sources cannot have the same), `ide-segments.tsv` (the survey), `ide.toml` (for Exhume).

`ide-data-owners.tsv` says who has each byte of DGROUP, `ide-library.tsv` lists the library modules. Still missing: the link,
which alone can prove the order of the modules and the key of the names.

## Traps

- `bc/segments.tsv` guesses some segments wrongly: 03A0 is DOS file calls, not messages; 0C25, 053C and 15DA are screen and video, not memory.
- Roles marked "calls" or "weak" come from callers alone and can be wrong: 0503 was called a screen exchange here, until its listing showed that it loads the program to debug.
- Texts of dialogs are not in DGROUP: `mov ax,480h` is a segment number of an overlay (number * 8), not a constant.
- A few forms in SAVEDWIN.C are there only to match (`_AX = at`), with a comment. A better source may exist.
- A name in the compiler part may stand for an IDE function: `MALLOC` is the IDE's own allocation in a locked handle (0524:0008).
