# Plan for TD286.EXE (bc20/td286)

Turbo Debugger 286, version 2.51, of Borland C++ 2.0: 509,661 bytes, SHA-256 `592d98a7...f905831`. It comes from the source of
[TD.EXE](../td/), version 2.51 as well, but it was built by another compiler.

Marks: **proved** = compiled and compared with the bytes; **measured** = counted by a script; **read** = from texts and listings.

## The file (measured; the parts add up to the exact size)

| Place | |
|---|---|
| 0 - 57AAh | the real-mode part, an MZ file. At 600h the record `AI` with the places of the other three |
| 57AAh - 132BAh | A.I. Architects' protected-mode driver, an MZ file |
| 132BAh - 1EA4Dh | their kernel, an MZ file |
| 1EA4Dh - end | the debugger, an `XP` image: a header of 68h bytes, 417 descriptors, 5CF20h bytes of image |

Driver and kernel are relatives of [TKERNEL.EXE](../tkernel/), not the same: about 75,000 bytes are in runs of 24 or more that
both have. They are not part of this plan. The debugger's image has the layout of the YO files of [xloader](../xloader/).

The debugger has 204 code segments, 315,168 bytes, about 2,500 functions. There are no overlays and no relocations: a far address
holds a selector, k * 16 + 15 for the code of segment k and k * 16 + 7 for the same bytes as data. A descriptor gives the paragraph where a segment
begins but not the byte, so the tool finds that from the code; the compile has confirmed it for the 19 segments that are equal. DGROUP is selector CE7h, 64 KB.
All texts are in it: the far segments that TD.EXE has for messages are not there.

## How it was built

| | |
|---|---|
| Compiler | **Turbo C 2.01, `-mm -O -Z`, without the keyword `register`** (proved). Which of the 2.0 releases is not known: we have only 2.01 |
| Library | seg130 to seg204, a segment for each module, 9,045 bytes. Older than Turbo C++ 1.00's and younger than Turbo C 1.5's; the banner has 1987. About ten modules are the same as in a released library (measured) |
| Assembler, linker | not known, not tried |

Whole segments that are equal with TD's sources unchanged, every address checked:

| | Files |
|---|---|
| Turbo C 2.01 `-mm -O -Z -Dregister=` (with `-d` or `-K`: the same) | 12 |
| with the keyword `register` | 6 |
| without `-O` / without `-Z` / with `-G` / with `-a` / `-ml` | 2 / 7 / 9 / 11 / 5 |
| Turbo C++ 1.00 | 3 |

On a sample of 12 files Turbo C 1.5 and Turbo C++ 1.01 were far worse, too. Borland C++ 2.0 was not tried.

### `register`

This program must be compiled without nearly all of the 3,973 `register` keywords in the shared sources (proved). They were hardly ever
Borland's: they stood for a third changed rule of TD.EXE's compiler. Turbo C++ 1.00 takes 2 off a parameter's score for SI and DI,
TD.EXE's compiler nothing, as Borland C++ 2.0 (one byte, `../tdstrip/tools/library.py`). With that rule 81 lines with the keyword are left, and TD.EXE and
TPROF.EXE, built in a copy of the tree, are still byte-identical (proved). In a few functions the uses decide between
`if ((x = f()) != 0)` and `x = f(); if (x)`.

### `-Z` is not for all modules

Modules were compiled with `-Z` or without it. Proved without (the whole segment is equal only so): PICKLIST (seg003), ASKTEXT (seg100), MSGBOX (seg102), YESNO
(seg103). Inferred without, from single functions: WINDOWS with WINOPEN (seg016, 12 functions against 2) and HISTORY (seg105, 2 against 1). In all other
segments 219 functions are found only with `-Z` and none only without. A source says it in a line `td286 opts:`.

## What TD's sources give (proved)

| | |
|---|---|
| Unchanged | 12 files, 3,296 bytes |
| After package 0 (below) | 19 files, 8,480 bytes |
| After H1 | 25 files, 19,378 bytes |
| Single functions of the unchanged sources, equal but for addresses | 652 of 1,514; 38,555 bytes |

[map/segments.tsv](map/segments.tsv) has every segment with the TD sources whose functions it has. Of the 129 segments before the library
all but five have a counterpart, and two (seg077, seg106) are empty. Files that did not compile unchanged: 26, of which 16 for one reason, the
hint text's `_loadds`.

## Kinds of difference

1. **A form that TD.EXE's compiler does not tell from ours.** The most frequent one, and no `#ifdef`: Turbo C 2.01 shows the true form, and TD.EXE stays equal.
   `p = f(); if (p)` for `if ((p = f()) != 0)`; `*s += n` for `*s = *s + n`; `(old = inportb(x)) | 3`; **variables declared in an inner block**
   (`colourPart`, `absolutePath`), which gave one source for both where no order of the declarations did.
2. **Modules.** Segments of TD.EXE are one module here: UNDOCLOS and ICONS (seg010), WINDOWS and WINFRAME (seg016), LOOKUP, SYMBOLS, RECORDS and SEARCH
   (seg034), CPARSE and CTYPE (seg031), DUMPCMDS and DUMPWIN (seg051), PARSER, CASTS and MEMBNODE (seg095), EXPRTEXT and EVALUATE (seg096), OPERATE and FUNCNODE
   (seg097), CLASSES and VIRTBASE (seg109). Calls between them are near.
3. **Texts are near.** `message far *` and the tables are near pointers, and a call passes one word less.
4. **Real-mode interrupts** go through the kernel: `int 21h` with AH = E3h, the interrupt's number in AL and a block of registers. Seen for 10h (seg114), 33h (seg090) and 67h (seg076).
5. **Real addresses** need a selector: a function gives one for 0040h and the like (`usePage`, seg082).
6. **Far memory** is DOS's own, a selector for each block (`MEMORY.C`, equal).
7. **Segments may end in data.** HINTTEXT.C has its texts in the segment of its code (`-zRHINTTEXT_TEXT`), as in TD.EXE, but `hintText` is `huge`: Turbo C 2.01
   has no `_loadds`. It reads the texts through `_CS & ~8`, the data selector of the same segment.
8. **Names.** Turbo C 2.01 places uninitialised variables by (first letter + 4 * last letter + 32 * length) mod 1024 of the name. So this program limits
   the names, as the overlay stubs do in TD.EXE. `cursorPlace` had to become `cursorPosition`.
9. **Own code**, about 5,500 bytes: exception entries (seg110, assembler), seg117, seg118, and `dragWindow`'s module seg101, larger than TD's.

## Packages

**Package 0 is done**: BEEP, CLOCK, CURSTATE, FILENAME, MEMORY, RECTS, STRINGS, with the 12 files that needed nothing. Sizes are measured; "half" is
the same segment shared by two packages.

| | What | Segments | Bytes |
|---|---|---|---|
| H1, done | Messages and hint texts as near texts: TD.H, MESSAGES.H, TEXTS.H, HINTTEXT.H, ERRTEXT.C, MSGTEXT.C; first users | seg089, seg102, seg103, seg100, seg003, seg028 | 10,897 |
| H2 | Calls of real-mode interrupts through a register block, selectors for real addresses, far memory | seg019, seg076, seg014, seg078, seg004, seg005, seg015, seg022, seg039, seg077 (empty), seg106 (empty) | 4,764 |
| H3 | UNDOCLOS with ICONS, small windows tools | seg010, seg009, seg011, seg017, seg018, seg027, seg065 | 6,323 |
| W1 | WINDOWS with WINFRAME | seg016 | 12,357 |
| W2 | Lists and prompts | seg074, seg046, seg024, seg029 | 8,429 |
| W3 | Menus, main loop | seg092, seg087, seg081 | 8,927 |
| W4a | DIALOG, first half | seg115 (half) | 6,631 |
| W4b | DIALOG, second half | seg115 (half) | 6,631 |
| W5 | Screen, mouse, keyboard | seg082, seg083, seg084, seg090, seg112 | 9,241 |
| W6 | Screen start, adapter, help, hot things | seg111, seg113, seg114, seg043, seg101 | 8,332 |
| F1 | Files: reading, viewing | seg020, seg075 | 9,450 |
| F2 | File, log, history and class windows | seg059, seg068, seg060, seg107, seg108, seg063, seg067 | 11,006 |
| S1 | Symbols: LOOKUP, SYMBOLS, RECORDS, SEARCH in one module | seg034 | 9,291 |
| S2 | Symbol table loader | seg038, seg023 | 11,161 |
| S3 | Classes | seg109 | 9,615 |
| S4 | Units, names, unmangling | seg045, seg036, seg091 | 9,143 |
| E1a | VALUES, first half | seg035 (half) | 7,975 |
| E1b | VALUES, second half | seg035 (half) | 7,975 |
| E2 | C expressions | seg031, seg097 (half) | 11,040 |
| E3 | Operators and calls | seg097 (half), seg095 (half) | 7,949 |
| E4 | Parser, evaluation | seg095 (half), seg096 | 8,115 |
| E5 | Pascal expressions | seg032 | 8,594 |
| E6 | Assembler expressions, casts of numbers | seg033, seg041 | 8,628 |
| E7 | Assembling | seg040, seg047, seg002 | 6,636 |
| E8 | Disassembler | seg042, seg104 | 8,937 |
| D1a | CPU window, first half | seg058 (half) | 6,447 |
| D1b | CPU window, second half | seg058 (half), seg051 | 8,176 |
| D2 | Inspector | seg064, seg052 | 7,584 |
| D3 | Module and stack windows | seg061, seg062, seg116 | 9,507 |
| D4 | Breakpoints | seg056, seg057, seg080, seg050 | 8,015 |
| R1 | Running a program | seg098, seg105 | 8,962 |
| R2 | Loading, start, configuration | seg099, seg030, seg026, seg053, seg049 | 8,261 |
| R3 | Remote link, history, key log | seg048, seg069, seg085, seg007, seg025, seg037, seg088 | 9,503 |
| K1 | Own code: exception entries, protected-mode services, switch to the program | seg110, seg118, seg117, seg012, seg001 | 9,427 |
| L1 | Long double library, conversions | seg119, seg120, seg121, seg122, seg123, seg124, seg125, seg129 | 3,712 |

The packages have 297,641 bytes. Then the library (seg130 to seg204), DGROUP and the link.

## Order

1. H1, then H2: the headers that nearly all others read. H3 with them.
2. S1, W1 and W2: nearly everything calls them, and their names are used everywhere.
3. The other W, F, S, E and D packages side by side. A package works in shared sources, so it alone has its files for that time.
4. R1 to R3, K1 and L1. K1 needs [TKERNEL's](../tkernel/) names for the kernel's services.

## Tools (in build/, which git ignores)

| | |
|---|---|
| [tools/check286.py](tools/check286.py) | the same check as below on ../td itself, with `--controls`; it is not in build/ |
| `refresh.sh` | a mirror of ../td in `build/repo`, with the changes to shared files carried over; writes `common.patch` (sources) and `tools.patch` (image.py) |
| `check286.py [FILE.C]` | compiles with Turbo C 2.01 and compares whole segments, all addresses and data, by TD's multiseg.py |
| `controls.py` | six deliberate mistakes that must be found, and two files that must pass |
| `both.sh FILE.C` | a source against TD.EXE, TPROF.EXE and TD286.EXE |
| `forms.py`, `perm.py` | forms of a function, and orders of its declarations, against TD.EXE and TD286.EXE at once |
| `fd.py`, `ls.py`, `near.py` | the difference of an object's functions, a listing, the share of equal functions by file |

`tools.patch` gives image.py the third program and the reader for the `XP` image. check.py does not yet compile with Turbo C 2.01 for this program; that is in check286.py.

## Traps

- After an edit in a shared file run all three programs' checks, and TD.EXE's `make build`.
- A regular expression for TD.EXE's overlays must allow `nop / push cs / call near` for a far call.
- Turbo C 2.01 wants CR LF in all files; check286.py converts copies.
- The start of a segment is a finding of the tool, not in the file. When the first bytes of a segment differ, suspect it.
