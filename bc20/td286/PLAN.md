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
both have. They are taken from the original when the file is built. The debugger's image has the layout of the YO files of [xloader](../xloader/).

The debugger has 204 code segments, 315,168 bytes, about 2,500 functions. There are no overlays and no relocations: a far address
holds a selector, k * 16 + 15 for the code of segment k and k * 16 + 7 for the same bytes as data. A descriptor gives the paragraph where a segment
begins but not the byte, so the tool finds that from the code; the compile has confirmed it for every segment that is equal. DGROUP is selector CE7h, 64 KB.
All texts are in it: the far segments that TD.EXE has for messages are not there.

## How it was built

| | |
|---|---|
| Compiler | **Turbo C 2.01, `-mm -O -Z`, without the keyword `register`** (proved). Which of the 2.0 releases is not known: we have only 2.01 |
| Library | seg130 to seg204, a segment for each module, 9,042 bytes in 75 modules, and four with data alone. **All of it is equal**, code, data and addresses: [tools/library.py](tools/library.py). The compiler is Turbo C 2.01's with `-mm` alone (CRTINIT: `-mm -O -k`); the modules with assembler text need TASM 1.01 (proved with INTDOS, where TASM 2 gives other bytes). The sources are in rtl/ where Borland C++ 2.0's of `../rtl/lib` are not equal without a change |
| Library of TD286L | paragraphs 02CD to 0497, 7,352 bytes in 54 modules. **All of it is equal**, with the relocations: `tools/library.py --real`. The same compiler and assembler; the library is another: MALLOC, BRK, PUTC, VPRINTER and SEARCHP differ (`#ifdef TD286L` in the sources), and SETBLOCK and SYSTEM are only in this one |
| Assembler | TASM 1.01 gives the bytes of all assembler sources |
| Linker | TLINK 3.0 or later (measured): the TLINK of Turbo C 1.5 and 2.01 puts HINTTEXT's segment elsewhere. The link uses Turbo C++ 1.00's |
| Image | a tool of A.I. Architects', which we do not have. [tools/link.py](tools/link.py) does its work, below |

### From the DOS program to the image (proved: all 384,144 bytes are equal)

TLINK makes an ordinary DOS program with a detailed map. From these two:

- The descriptors: two for the PSP, two for each segment with code (data, then code), two for the stack, one for each segment of DGROUP. Empty segments
  have none. A base is the paragraph where the segment begins, and 100h more for the PSP.
- Each segment value that DOS would relocate becomes a selector. Where several segments begin in one paragraph it is the last one's: so calls
  of EMSERROR's function have RESIDENT's selector.
- DGROUP gets all its 64 KB.
- The header has the places of table and image and the first registers. SP is 80h, the size of C0's `_STACK`, although C0 sets SP itself.

The order of the modules in TLINK's list follows from the code, and for sources without code from their data: ERRTEXT and MSGTEXT stood behind LINESCAN,
TEXTS behind SERIAL. The start-up segment's helpers came from the library, all but C0: SPAWN's data lie behind SEARCHP's.

### The part in real mode (proved: all 22,442 bytes are equal)

The same compiler and linker made TD286L. TLINK keeps the relocations in the order of its modules, and that showed where the helpers of the start-up segment
stood among the library's: SETARGS and SETENVP behind ATEXIT, NOFLOAT behind CHMODA, SPAWN behind SEARCHP. TLINK's header was 600h bytes long; the tool of A.I.
Architects' put 200h more behind it, with the letters AI and the places of the kernel, the driver and the debugger.

### Not explained

Some places in the data are not explained, and the sources say so: six bytes in DRAG.C, one in ASKTEXT.C and two in READFILE.C that nothing uses.
So are the word 10h in `_BSSEND` and nine bytes behind `vectors` in TD286L.C.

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
| After S1 | 26 files, 28,669 bytes |
| After W4 | 1 more, 13,262 bytes |
| After H2 | 10 more, 4,965 bytes |
| After D4 | 34 files, 61,900 bytes |
| After all packages | 141 files, 306,117 bytes |
| Single functions of the unchanged sources, equal but for addresses | 652 of 1,514; 38,555 bytes |

[map/segments.tsv](map/segments.tsv) has every segment with the TD sources whose functions it has. Of the 129 segments before the library
all but five have a counterpart. Two are tiny and share a paragraph with the next one: seg077 (EMSERROR) and seg106 (EMPTY.C's function, one `retf`). Files that did not compile unchanged: 26, of which 16 for one reason, the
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
9. **Own code**, about 5,500 bytes: seg110 (A.I. Architects' stub for the kernel, assembler, as in ../xloader), seg117, seg118 (REALPART.C), and `dragWindow`'s module seg101, larger than TD's.

### The part in real mode (H2; read, and used by equal sources)

The program under test runs in real mode, and a small part of the debugger stays there with it. PROTECT.H has what is known of that side:

- `int 21h`, AH = E3h: a real-mode interrupt. AL is its number, DS:DX a block of nine registers (`realRegisters`), BX its size.
- `selectorFor(segment)` and `selectorInProgram(segment)` (seg118) turn a segment into a selector; the second one keeps up to 32 of them.
- `real` points to a block that both sides reach (`realPart`): the program's registers, what a service gets and gives, and copies of a few options.
  KEYLOG's `recordsKeys`, `playsKeys` and `inHook` are in it, because the interrupt handlers of the other side read them.
- `int 3` with a number in AX is a request to that part.

Without overlays there is no overlay manager either: TASKS.C switches with setjmp() and longjmp(), and main() only calls runDebugger().

### Switches of TASM

Turbo C 2.01 has no `-T`. Three sources with inline assembler are equal only with a switch of TASM's: EMS and FARMEM with /jNOSMART, KEYHOOK with /m5;
FLTTOLD and LDINT only without /m5. In a source it stands as `-TjNOSMART` in `td286 opts:`, and check286.py writes TASM.CFG. How Borland gave them is not known.

## Packages

**Package 0 is done**: BEEP, CLOCK, CURSTATE, FILENAME, MEMORY, RECTS, STRINGS, with the 12 files that needed nothing. Sizes are measured; "half" is
the same segment shared by two packages.

| | What | Segments | Bytes |
|---|---|---|---|
| H1, done | Messages and hint texts as near texts: TD.H, MESSAGES.H, TEXTS.H, HINTTEXT.H, ERRTEXT.C, MSGTEXT.C; first users | seg089, seg102, seg103, seg100, seg003, seg028 | 10,897 |
| H2, done | Calls of real-mode interrupts through a register block, selectors for real addresses, far memory | seg019, seg076, seg014, seg078, seg004, seg005, seg015, seg022, seg039, seg077, seg106 | 4,764 |
| H3, done | UNDOCLOS with ICONS, small windows tools | seg010, seg009, seg011, seg017, seg018, seg027, seg065 | 6,323 |
| W1, done | WINDOWS with WINFRAME | seg016 | 12,357 |
| W2, done | Lists and prompts | seg074, seg046, seg024, seg029 | 8,429 |
| W3, done | Menus, main loop | seg092, seg087, seg081 | 8,927 |
| W4, done | DIALOG | seg115 | 13,262 |
| W5, done | Screen, mouse, keyboard | seg082, seg083, seg084, seg090, seg112 | 9,241 |
| W6, done | Screen start, adapter, help, hot things | seg111, seg113, seg114, seg043, seg101 | 8,332 |
| F1, done | Files: reading, viewing | seg020, seg075 | 9,450 |
| F2, done | File, log, history and class windows | seg059, seg068, seg060, seg107, seg108, seg063, seg067 | 11,006 |
| S1, done | Symbols: LOOKUP, SYMBOLS, RECORDS, SEARCH in one module | seg034 | 9,291 |
| S2, done | Symbol table loader | seg038, seg023 | 11,161 |
| S3, done | Classes | seg109 | 9,615 |
| S4, done | Units, names, unmangling | seg045, seg036, seg091 | 9,143 |
| E1a, done | VALUES, first half | seg035 (half) | 7,975 |
| E1b, done | VALUES, second half | seg035 (half) | 7,975 |
| E2, done | C expressions | seg031, seg097 (half) | 11,040 |
| E3, done | Operators and calls | seg097 (half), seg095 (half) | 7,949 |
| E4, done | Parser, evaluation | seg095 (half), seg096 | 8,115 |
| E5, done | Pascal expressions | seg032 | 8,594 |
| E6, done | Assembler expressions, casts of numbers | seg033, seg041 | 8,628 |
| E7, done | Assembling, ASKBYTES | seg040, seg047, seg002, seg104 | 6,734 |
| E8, done | Disassembler | seg042 | 8,839 |
| D1a, done | CPU window, first half | seg058 (half) | 6,447 |
| D1b, done | CPU window, second half | seg058 (half), seg051 | 8,176 |
| D2, done | Inspector | seg064, seg052 | 7,584 |
| D3, done | Module and stack windows | seg061, seg062, seg116 | 9,507 |
| D4, done | Breakpoints | seg056, seg057, seg080, seg050 | 8,015 |
| R1, done | Running a program | seg098, seg105 | 8,962 |
| R2, done | Loading, start, configuration | seg099, seg030, seg026, seg053, seg049 | 8,261 |
| R3, done | Remote link, history, key log | seg048, seg069, seg085, seg007, seg025, seg037, seg088 | 9,503 |
| K1, done | Own code: the kernel's stub (seg110), services of the part in real mode, switch to the program | seg110, seg118, seg117, seg012, seg001 | 9,427 |
| L1, done | Long double library, conversions | seg119, seg120, seg121, seg122, seg123, seg124, seg125, seg129 | 3,712 |

The packages have 297,641 bytes. The library (seg130 to seg204), DGROUP and the link came after them, and are done.

### Facts from the packages

- **Locals** (S4, measured): Turbo C 2.01 lays them upwards and TD.EXE's compiler downwards, so declare each local in the block that uses it.
- **Enum variables get no register** in Turbo C 2.01; TD.EXE's compiler gives them one. An int that stays in memory although DI is free can be an enum.
- **An assignment in a test** has three forms that Turbo C 2.01 tells apart: `if ((x = f()) != 0)`, `x = f(); if (x)` and `if (x = f(), x)`.
- **Breakpoints** (D4): no message breakpoints and no test for Windows programs; `breakpointsMoved` is there and nothing uses it.
- **Two functions `plantHookHere`** (measured): OVERLAYS.C's is in the file, but the debugger's table has the one of REALPART.C, which asks the
  part in real mode. The same with `runShell`: TOOLS.C's is there, and DOSSHELL.C calls `realShell`.
- **seg110** is assembler, the stub of A.I. Architects' kernel. **seg001** is twelve assembler modules: the start, and helpers that are byte-equal
  to Turbo C 2.01's LXMUL, LDIV, LRSH, LLSH, LURSH, SCOPY and SPUSH. Its EXEC is Turbo C 1.5's; C0, SETARGV, SETENVP and SPAWN are changed for the kernel (K1).
- **Library**: Turbo C 2.01 with plain `-mm`, without `-O` and `-Z`.
- `fillMemory` and `moveMemory` (TARGET.H) take a `void far *` in all programs: TD286.EXE shows it, and TD.EXE keeps its bytes (D1).

## Order

1. H1, then H2: the headers that nearly all others read. H3 with them.
2. S1, W1 and W2: nearly everything calls them, and their names are used everywhere.
3. The other W, F, S, E and D packages side by side. A package works in shared sources, so it alone has its files for that time.
4. R1 to R3, K1 and L1. K1 needs [TKERNEL's](../tkernel/) names for the kernel's services.

## Tools (in build/, which git ignores)

| | |
|---|---|
| [tools/check286.py](tools/check286.py) | compiles with Turbo C 2.01, or assembles, and compares whole segments, all addresses and data; `--controls` makes six mistakes that it must find. It is not in build/ |
| work.py | a mirror of the shared sources, `refresh` with what others changed, `prove` for all programs, `patch` |
| fit.py | how far a source is from a segment; `-v` shows the differences |
| var.py | several forms of one place, against all programs that have the file |
| names.py | the place of a name in the uninitialised data, for both compilers |
| who.py, piece.py | which instructions name an address; a piece of a segment as instructions |
| TIPS.txt | the traps that all packages share |
| [tools/make286.py](tools/make286.py) | `make build`: the whole file |
| [tools/linkreal.py](tools/linkreal.py), [tools/real286.py](tools/real286.py) | the part in real mode: the link, and each source by itself |
| [tools/link.py](tools/link.py) | builds the debugger and compares it; a wrong address and a changed byte are its controls |

check.py does not compile for this program; tools/check286.py does.

## Traps

- After an edit in a shared file run all three programs' checks, and TD.EXE's `make build`.
- A regular expression for TD.EXE's overlays must allow `nop / push cs / call near` for a far call.
- Turbo C 2.01 wants CR LF in all files; check286.py converts copies.
- The start of a segment is a finding of the tool, not in the file. When the first bytes of a segment differ, suspect it.
- A far function called before its definition with `push cs / call near` is static here (inputKey, scrollListPane, rememberInput of DIALOG.C). TD.EXE and
  TPROF.EXE have it among the overlay's stubs, so there it is public.
- Turbo C 2.01 joins equal ends for `a ? b : c`, not for `if` and `else`. A value stored once behind the jump is `?:`; stored in both branches it is `if`.
- TD.EXE's compiler puts arrays and structures last in the frame, wherever they are declared. With inner blocks one source served both compilers in every
  function of DIALOG.C and of seg034 whose frames differed.
- A name of an uninitialised variable must fit up to three orders: Turbo C 2.01's, TD.EXE's and TDW's (build/names.py; build/W4/names4.py searches).
