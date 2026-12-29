# TDW.EXE: survey and plan

**Done.** TDW.EXE is linked byte-identical from the sources; README.md says how. What follows is the plan as it was used, with what was known then.

"Proved" is what check.py --tdw says equal; "inferred" follows from the code; "guess" is said where it is one.

## 1. The file

- NE at 270h, written by TLINK (linker version 5.10), flags 30Ah, Windows 3.0, heap 4E20h, stack 7D0h, sectors of 512 bytes. No entry
  table, no imports by name. Resident name TDW, module text "Turbo Debugger for Windows". One icon and its group. The DOS stub is WREMOTE's.
- 47 segments: 43 of code (moveable, discardable), 044 (5,326 bytes), 045 = DGROUP (38,937), 046 (9,840), 047 (2,615).
- 8,150 relocated places: internal, or by ordinal from KERNEL, KEYBOARD and USER.
- The program calls itself version 2.51, as TD.EXE and TD286.EXE do.
- The library in seg001 is Borland C++ 2.0's (CM.LIB, CWINM.LIB), with OPEN, CREAT and VPRINTER from Turbo C++ 1.01's. Gaps remain.

## 2. The sources

- 135 of TD's 151 C sources compile for TDW. The others have inline assembler or belong to DOS.
- Without any change of the source 31 whole sources are equal.
- About 24,900 bytes of functions are like nothing in TD: the library, and code of its own. Most is in seg001, seg034, seg037, seg043,
  seg012, seg025 and seg041.

What differs, by kind:

1. **Several modules in one segment.** The linker packed them, and made far calls inside a segment near (`90 0E E8`). Not every call
   was made near: in seg023 45 stay far. Why is open; it matters for the link.
2. **`#pragma codeseg`.** The overlays that only cut a large source in pieces are not there (ASSEMBLE, BREAKWIN, CPUWIN, DISASM,
   NAMING, PASCAL, VALUES, VIEWFILE, a part of MODWIN). The panes are still apart, and lie before their window.
3. **Another order of functions.** Some functions that TD has in a pane's overlay stand in the middle of the window's code. The source
   can have that order for both: STACKWIN and VARWIN are done so.
4. **Pieces of their own.** A function is sometimes used as one of another segment although it lies just before: a sign of a file of
   its own. READFILE's and VARWIN's last parts are made with a `#pragma codeseg` for TDW; that they were files is a guess.
5. **Two of our sources may be one.** WINDOWS and WINFRAME are mixed in seg003, EVALUATE and EXPRTEXT in seg028. In TD.EXE they lie in
   different segments (WINDOWS in a resident one), which `#pragma codeseg` can do.
6. **Texts and data**, as the mark "r&cjw" of the configuration file.
7. **Windows itself**: screen, keyboard, memory, the debugged program, DLLs, messages.

Spelling: the order of the factors in `a * b` shows in TDW and not in TD.EXE. TDW has both orders, and no swap rule that was tried
explains them, so they are taken for the source's (inferred).

## 3. Packages

"All" is the code of the sources, "open" the functions not even found by shape. A package of more than 12 KB is to be cut by source.

The packages are worked on side by side. Nobody edits a source of another package; a header that two of them need goes through its owner.

- **A** (a53d78583d0f6181b): 3, 4, 5, CLASSES VIRTBASE CLSTREE of 6, EMS, all **done**; the library, the link; the tables, tools/ and this plan
- **B** (a638032aaa79e180d): 9 and 8
- **C** (a6f728fec125ab22a): 11, 10, HISTORY UNDOSTEP of 6, and STEPDONE SWITCH HANDLERS with what Windows has in their place
- **D** (ab17bdf09b47a1058): 12, TDW's own code in seg012, seg025 and seg043, 7, then all of seg034 (with VIDEO and SCRNINIT of 10)
- **E** (a8de0b3a134a19144): 13 without the library and the link

| | Sources | All | Open |
|---|---|---:|---:|
| 1 | **done**: the 37 of matched.txt; guards for `#pragma codeseg` | 31,035 | 0 |
| 2 | windows: WATCHES HISTWIN HIERWIN CLASSWIN FPUWIN FILEWIN LOGWIN BREAKWIN INSPECT MODWIN, **done** | 30,439 | 10,311 before piece 1 |
| 3 | WINDOWS with WINOPEN, ICONS with UNDOCLOS, DIALOG MENUS, **done** | 33,625 | 7,829 |
| 4 | expressions: PARSER with MEMBNODE and CASTS, EVALUATE with EXPRTEXT, CPARSE with CCASTS, PASPARSE ASMPARSE, **done** | 33,151 | 10,288 |
| 5 | OPERATE with CALLNODE and EVALNODE, VALUES FINDVAR, **done** | 29,917 | 13,975 |
| 6 | CLASSES with VIRTBASE, CLSTREE **done**; HISTORY with UNDOSTEP | 16,352 | 3,849 |
| 7 | symbols: LOOKUP SYMBOLS RECORDS NAMELIST SYMLOAD OVERLAYS UNMANGLE | 24,628 | 15,993 |
| 8 | DISASM ASSEMBLE ASMOPER CPUWIN DUMPCMDS VIEWFILE, **done** | 41,910 | 13,843 |
| 9 | CMDLINE CONFIG STARTUP DISKTAB HEXTOOLS FILENAME ASKFILE HELP TOOLS COMMANDS MAINLOOP KEYS, **done** | 27,694 | 8,682 |
| 10 | screen, system: VIDEO SCRNINIT SCREENS CURSOR CURSTATE USERSCRN MEMORY BEEP | 7,863 | 4,859 |
| 11 | the debugged program: RUN PROGMEM NOPROG MSGWIN MSGBREAK DLLS LOADPROG GETINFO MAIN DRAG | 19,740 | 10,705 |
| 12 | floating point and library: LDCMP FLTTOLD PASREAL XCVT REALCVT TABPAGES | 1,962 | 1,471 |
| 13 | the library in segment 1, **done** (tools/library.py); KEYLOG TASKS KEYHOOK DOSSHELL RESIDENT HINTTEXT, the text segments 044, 046, 047, and seg036:17E4; the link | | |

What the packages taught:

- A window's pane functions lie before the window's own in TDW, in one segment. Look for the order of the functions first: most of what
  seems to differ comes from a wrong place.
- TDW's order fits TD.EXE, too, for each overlay keeps its own. But the order of the overlays is that in which the source first names
  them (MODWIN.C), and only tools/link.py of TD sees it, not check.py.
- TDW is compiled with -v: at the end of a block with variables the compiler does not join equal tails. Its code shows the inner blocks.
- `b = f(); if (b)` and `if ((b = f()) != 0)` give the registers another order in TDW, and the same in TD.
- Some of our sources were one source in TDW ([files.tsv](files.tsv)). The sign is `push cs` and a near call without a nop before it,
  to a function of another file: the compiler had already seen it. The including source takes the other in under #ifdef TDW, in parts
  where the functions are mixed, and image.py stages it.
- Equal statements that TDW does not join. After one join the compiler drops all later blocks with the same target, equal or not
  (bcc/src/codegen/CROSSJMP.C). A scope that has variables and is left at its end gives another target than a `break` in it. So it
  matters whether `break` stands inside the block or behind it, and in which block a variable is declared (PASPARSE.C).
- Uninitialised variables that are not static are common variables (-Fc), and the linker puts them elsewhere. When check.py says
  "_BSS has several bases", one of ours is static and should not be (DIALOG.C).
- Addresses: a function whose address is taken with cs in its own source had no prototype before its definition; one whose segment
  comes from the linker had. No function that is taken with cs is used before its definition. So a prototype that only the
  function's own source could need must go when check.py --tdw shows `push cs` against a number.
- Messages have other numbers in TDW from somewhere between 34 and 87 on: "DLL already in list" is 87 there and 90 in TD.
- ASMPARSE: all code and _DATA are equal; the references to _BSS show two bases (7A5B, 7A60).
- HEXTOOLS probably begins at 086E and not at 08CE.
- Lines `tdw:` in sources that are not in matched.txt are guesses until check.py says otherwise. build/x/heads.txt has them all.
