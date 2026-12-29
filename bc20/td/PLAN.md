# Plan for the rest of TD.EXE

What is left is 159 segments: `seg001` (the library, 14,165 bytes) and the 158 segments, 325,330 bytes, in the
packages below. [README.md](README.md) has what is known, [map/segments.tsv](map/segments.tsv) every
segment.

## Rules for working at the same time

An agent takes one package. It may write only:

- `src/NAME.C` or `src/NAME.ASM`, one for each of its segments. Eight letters, and no name that is in `src/` already;
- `src/include/XX.H`, where XX is its package: its own structures, variables and functions, and those of other packages that it
  calls and that TD.H does not have yet;
- `targets/SEGMENT.tsv` of its segments (the tools write them);
- scratch in `build/XX/`.

These belong to one person, who merges: `src/include/TD.H`, `symbols.tsv`, `dgroup.tsv`, `matched.txt`, `map/`, `tools/`,
`profile/`, README.md and this file. So an agent never uses `--update`. What it wants changed there goes into its
report: declarations for TD.H, better roles, bugs, traps.

To merge a package, run `tools/check.py --update`. It stops when two files give one address different names, or one
name two addresses. Settle those, and move what several packages need into TD.H. Then `make check` must be green and
`tools/survey.py` must have no notes. In `map/roles.tsv` the finished segments get `done`.

## Commands

In `bc20/td`:

```
../../.venv/bin/python tools/setup.py                       once: compiler, library, copy of TD.EXE
../../.venv/bin/python tools/list.py ovr147 [OFFSET ...]     listing, with the names known so far
../../.venv/bin/python tools/list.py ovr104 --tprof          the same for a segment of TPROF.EXE
../../.venv/bin/python tools/similar.py ovr147               the most similar functions of TPROF.EXE
../../.venv/bin/python tools/compare.py src/FILE.C [-n 40]   compile, and show where the code differs
../../.venv/bin/python tools/check.py src/FILE.C             whole segment, addresses, strings, stub order
../../.venv/bin/python tools/names.py FILE                   names that give the right stub order
make check                                                   everything; must be green before and after a merge
```

A source begins like this, with `-Y` for resident files too:

```
/* target: ovr147 */
/* opts: -mm -O -d -Y -Z */	(try without -Z, too: some files may need that)
/* TYPENAME.C: names for values of types */
```

A file is finished when `tools/check.py` calls it "equal and verified". A segment that is matched in part stays out of
`src/` or is reported as partial.

If the emulator that Exhume needs is not installed, set `EXHUME_DOS` and `EXHUME_EMU2` as Exhume's own documentation says.
With emu2 a file takes under a second.

## Traps

1. **`pascal` arguments are pushed from the left**: the first one is at the highest offset from BP. `ret N` means `pascal`.
   A `cdecl` function ends in a plain `retf`, and its first argument is at `[bp+6]` (`[bp+4]` when it is near).
2. **`inc bp` at the start is a near function** under `-Y`, so the arguments begin at `[bp+4]`. Such functions are
   `static ... near`. In the listing they have no stub.
3. **Registers.** SI and DI go to the first `register` variables, then DX, CX and BX. A parameter that is used twice or less needs
   `register` to get one. The order of the declarations decides which is SI. A parameter without `register` can still
   take DI after a local variable. When SI and DI are the wrong way round, change the declarations first.
4. **Locals** are laid out in the order in which they are declared. An address taken with `lea` shows the size of a structure.
5. **One assignment inside another.** `mov [x], ax; push ax` is `f(x = y)`. `(l->count -= n) > 0` keeps the value in AX,
   and two statements would load it again. `if ((p = f()) != 0)` gives `or ax, ax`.
6. **`char` in a test.** `cmp byte ptr [x], 0` is `x == 0` or `x` as the first part of an `||`. `mov al, [x]; cbw; or ax, ax`
   is `!x`.
7. **`90 0E E8`** (nop, push cs, call near) is a far call to the same overlay that TLINK shortened. Write a plain far call.
   `compare.py` still shows it as a difference when nothing else is wrong, and `check.py` does not. A far call to a
   function above it in the same file is `push cs; call` without the nop.
8. **Overlays name a segment by 8 times its number**, resident code by its paragraph. `list.py` resolves both.
9. **Names decide the stub order.** Use `names.py` when `check.py` says "stub order". The key is made of the name as it is
   spelled, so `pascal` names must be looked up in the spelling of the source. The same key gives the order of
   uninitialised variables that are defined in a file.
10. **Not every string is a literal.** Texts at DGROUP 5443h to 5605h and about 5AF0h to 5BC8h are shared; `check.py` then says
    that "_DATA references disagree on the base". Declare them as `extern char name[]`.
11. **Error messages** are `ovr170_019A(&errors[n])`, with 6 bytes for each entry of `seg303`. The entries are far pointers.
12. **`mov ax, SEG; push ax; mov ax, OFFSET; push ax`** is a function pointer, often to a stub.
13. **`inportb` and `outportb`** are instructions only with Turbo C++ 1.01's DOS.H, which `setup.py` takes.
14. **`-d` joins equal strings of one file.** If a file has one text twice, it is there without `-d`.
15. **Inline assembler** needs `-Tm2` when a jump goes forward over it, or an extra `nop` follows the jump. For an extern's
    offset write `DGROUP:name`. It also makes the compiler save SI and DI in ways that plain C does not. Look at `../tdremote/src/CPU.C` and
    `../tdconvrt/src` for examples. Files that have no `push bp; mov bp, sp` at all are assembler and stay TASM source.

## Packages

`=` is a segment whose shape is exactly the same in TPROF.EXE and `~` one that is at least 80 per cent alike. Those are worth
doing first, because the same source then serves the profiler. "Calls" has the packages it calls most, the commonest first.

| | What | Segments and bytes | Bytes | Functions | Calls |
|---|---|---|---|---|---|
| A1 (done) | Overlay manager | seg002 5545= | 5545 | 49 | - |
| A2 (done) | Long double library | seg048 1718=, seg049 114, seg050 464, seg051 309=, seg052 458=, seg053 153, seg054 139=, seg055 401, seg056 479= | 4235 | 25 | - |
| A3 (done) | Assembler parts and video | seg017 648, seg023 883~, seg024 837, seg028 814=, seg030 999=, ovr116 1626= | 5807 | 80 | B1 C1 A4 A1 C2 |
| A4 (done) | Memory, DOS, small tools | seg003 774=, seg005 701~, seg006 352, seg021 2479~, seg027 404=, ovr074 15=, ovr075 1211= | 5936 | 91 | A3 A1 B1 C1 B5 |
| B1 (done) | Screens | seg010 1552=, seg012 551=, seg014 394=, seg029 1846=, seg031 1523=, seg035 758~ | 6624 | 86 | A3 B2 C2 B5 B4 |
| B2 (done) | Main loop, menus, keys, mouse | seg009 1241=, seg015 2302=, seg019 3103=, ovr076 5126=, ovr103 2794~, ovr104 9920=, ovr105 2533 | 27019 | 149 | B5 B1 C1 B3 B4 |
| B3 (done) | List pane and dialog boxes | seg038 3927~, ovr117 13635= | 17562 | 35 | B5 B1 B2 E1 B4 |
| B4 (done) | Prompts, messages, help | ovr107 1874~, ovr129 333=, ovr130 244=, ovr156 3394=, ovr159 3191=, ovr165 261, ovr166 443=, ovr168 588=, ovr170 633=, ovr171 222= | 11183 | 93 | B3 B5 A4 B1 B2 |
| B5 (done) | Windows | seg020 9436~, ovr088 1345~, ovr106 3199~, ovr169 1569= | 15549 | 123 | B1 B2 A3 D4 D3 |
| C1 (done) | Running the program | seg016 2467, seg039 7265, seg041 2616, seg042 732, seg043 1526 | 14606 | 131 | C2 A4 C3 A3 E1 |
| C2 (done) | Breakpoints and program memory | seg033 2357, seg040 1704~, seg046 845, ovr109 811, ovr161 394 | 6111 | 100 | A4 B5 C3 E1 A3 |
| C3 (done) | Loading and the state of the program | seg047 1409, ovr090 265, ovr108 1815, ovr131 593, ovr132 1023, ovr152 1587~, ovr155 1404~, ovr158 2159, ovr160 454~, ovr189 199 | 10908 | 90 | E1 C2 A4 C4 B1 B2 |
| C4 (done) | Remote and Windows messages | ovr162 2575, ovr187 2449, ovr188 2875= | 7899 | 79 | A4 B3 B5 C3 B4 |
| C5 (done) | Start, configuration, DOS shell | seg034 412~, ovr102 915~, ovr126 1139~, ovr127 513=, ovr128 3780~, ovr164 1001 | 7760 | 37 | B1 A4 B5 C1 B4 |
| D1 (done) | Breakpoint windows | ovr097 1443, ovr120 3114, ovr121 762, ovr163 1610 | 6929 | 40 | B3 C2 B5 B4 B2 |
| D2 (done) | Watches, variables, inspectors | ovr067 1707, ovr068 563, ovr101 641, ovr180 1237, ovr181 810, ovr182 4829, ovr183 2158 | 11945 | 103 | B5 E8 B3 B1 E2 |
| D3 (done) | Log and file windows | seg004 6381~, ovr069 1807, ovr070 150, ovr073 1438, ovr124 986, ovr125 197~ | 10959 | 80 | B4 B5 B3 B2 B1 |
| D4 | CPU and dump windows | ovr098 1641, ovr099 191, ovr100 75, ovr122 5466, ovr123 7927 | 15300 | 149 | B5 B4 C2 B1 D7 |
| D5 (done) | Class windows | ovr110 1112, ovr111 598, ovr112 734, ovr113 955, ovr118 3181 | 6580 | 73 | B5 E3 B3 E1 B1 |
| D6 (done) | Module, stack, history windows | ovr173 715, ovr174 480, ovr175 3249, ovr176 590, ovr177 1656, ovr184 403, ovr185 300 | 7393 | 90 | B5 B3 C3 D3 E1 |
| D7 (done) | Coprocessor window | seg022 781, ovr178 1034, ovr179 1448 | 3263 | 37 | B5 B3 E2 C2 A4 |
| E1 (done) | Symbol table access | ovr071 5=, ovr086 675=, ovr087 293=, ovr119 1931~, ovr139 1960, ovr141 4190, ovr142 3088~, ovr143 558= | 12700 | 110 | A3 C3 A4 E7 C2 |
| E2 (done) | Expression machinery | ovr077 5169, ovr078 758, ovr079 1581, ovr080 1333, ovr081 3132, ovr082 5589, ovr083 2210, ovr084 606 | 20378 | 114 | E8 E1 A2 E3 C2 |
| E3 (done) | Names and members | ovr114 8738, ovr115 1395, ovr146 2273 | 12406 | 91 | E1 C2 E8 E2 E7 |
| E4 (done) | C expressions | ovr133 5347, ovr134 1484 | 6831 | 22 | E2 E8 A4 E1 E3 |
| E5 (done) | Pascal expressions | ovr135 6124, ovr136 1715, ovr137 765 | 8604 | 32 | E2 E8 E1 D7 A4 |
| E6 (done) | Assembler expressions | ovr138 5616 | 5616 | 27 | E2 E8 A4 E1 E3 C3 |
| E7 (done) | Symbol table loader, C++ names | ovr072 2542=, ovr085 616, ovr089 10148~ | 13306 | 65 | E1 A4 A3 A1 C3 C2 |
| E8 (done) | Values and types as text | ovr144 6385, ovr145 2689, ovr148 2032, ovr149 2637, ovr150 2805, ovr151 1623 | 18171 | 93 | E1 C2 E3 E2 C3 |
| F1 | Assembler | ovr091 5036, ovr092 1108, ovr093 2935 | 9079 | 38 | E2 E8 E6 D7 E1 |
| F2 (done) | Disassembler | ovr094 6934~, ovr095 711, ovr096 1481~ | 9126 | 40 | D7 C2 C3 E1 |

Besides these there is `seg001`, the library. `library.tsv` explains all of it. Left to do: `SETARGV`, `REALCVT`, `EXEC` and
the overlay manager's messages as source, together 1,822 bytes. A1 is best placed for the messages.

## Order

Every package can be started at any time, because a call only needs a declaration. But the names and structures of the lower ones
save the others from guessing. A good order is:

1. **A1, A2, A3, A4, B1, B5, E1.** `window` is found out in B5 and the records of the symbol table in E1. Merge these
   before the rest starts.
2. **B2, B3, B4, C1, C2, C3, E2, E3, E8, D7, F2.**
3. **C4, C5, D1 to D6, E4, E5, E6, E7, F1.**

A2 needs `../bcc/src/float`; copy what is needed and do not change it there. `seg053` has to be written new. E1, E7 and E3 should start from
`../tdconvrt/src/include/DEBUGTAB.H`, which has the records of the symbol table. C4 should use the protocol in `../tdremote`.
`ovr104` in B2 and `ovr188` in C4 are mostly tables in the code segment. Decide how to write those before anything else in them.

`ovr117` (13,635 bytes), `ovr089` (10,148), `seg020` (9,436), `ovr114` (8,738), `ovr123` (7,927) and `seg039` (7,265) are the
largest. Give each of them an agent of its own if a package turns out too long.

## After the packages

- One definition of the records that several headers have: `fullItemState`, `fullListPane` and the more `DF_` and `DC_` flags of B3.H
  should replace those of B4.H and B5.H; `listSource.unknown4` is the value of a line, `void * (*)(void far *context, int n)`; a list with
  flag 80h has a `list **` where an input line has `initial`. `readableName()` in E1.H as UNMANGLE.H has it. The colours that B3.H
  explains belong into `colourSet` of TD.H.
  `colourLine()`'s line is an int. `modulePlace` in B5.H is E1.H's `sourcePlace`. `activeCall` in RUN.C and `callOfStack` in COMMANDS.C
  are E8.H's `activation`. E1.H has no include guard, and C1.H and D3.H both have an `askWhereTo` (two functions, one pascal).
  Colours in TD.H: `unknown2` with `background` is a source line, `unknown0` with `unknown12[1]` one with a breakpoint.
  `lockedHandle()`'s second argument seems to be `isGlobal`.
  `hints`, `menuItem`, `menu` and `mouseEvent` in B5.H as B2.H has them; then the `#define`s at the start of B2.H can go. `dialog` in
  B4.H has a third bit behind `open` (`markedDialog` in D1.H and COMMANDS.C); every initialised dialog needs a value for it then.
  `nextAddress()` and `textToRange()` in B4.H: the last parameter says where the value is, not its size. A4.H and HWBREAK.H differ
  about `activateHardwareBreaks()`. The scanners of all languages give an int (`tokenReader`), so the casts of `nextToken` can go.
- `ovr144` to `ovr151` share texts and variables: one source with `#pragma codeseg`, it seems, as `DISASM.C` is.
- DGROUP: the initialised data of every file in link order, the shared texts, and the uninitialised part by the key of the names.
- The 155 small data segments with messages, and their four tables.
- The link: the order of the files, which `data` and `bss` in segments.tsv suggest, with resident and overlaid files mixed. Then
  `TLINK /o#fe` and a comparison of the whole file. Only that will show which TLINK it was.
