# TD286.EXE of Borland C++ 3.0: Turbo Debugger 3.0

545,919 bytes, SHA-256 `12004152...550c2b107e4`. Built as [2.0's](../../bc20/td286/PLAN.md) from the same sources, most of which are in
[../../bc20/td/src](../../bc20/td/src). New modules are in [../td/src](../td/src), where the other debuggers of 3.0 can use them.

## Proved

- **Turbo C 2.01, `-mm -O -Z -d`**, with `-DTD286 -DBC30`: sources that did not change at all give equal segments.
- The linker is newer than 2.0's: a far call within a segment has become `nop`, `push cs` and a near call.
- Turbo C 2.01 takes `#elif` only after `#if`, not after `#ifdef`.

## Conventions

- A source names its segment in a line `/* td286 bc30: segNNN */`. The switches are those of `td286 opts:` unless there is a line `td286 bc30 opts:`.
- What is different in 3.0 stands under `#ifdef BC30`. A number that only moved is `BY_VERSION(before, from30)` (TD.H).
- Numbers of helps moved in blocks: 1 to 51 not at all, 114 to 148 by 3, 150 to 314 by 2, 317 to 320 by 14, 322 by 13, 324 to 326 by 12, 328 to 504
  by 11, 506 to 566 by 10, from 567 on by 14.
- `../tools/td286.py -l segNNN[:OFFSET]` lists 3.0's code. Names from map/names.tsv are drafts.

## New modules

| Segment | What |
|---|---|
| seg014 | the panes of the CPU window, which were in CPUWIN.C before |
| seg035 | lookups in the pages of the symbol table |
| seg053, seg060 | groups of breakpoints: all functions of a module or class |
| seg109, seg110 | the Clipboard window, and the clipboard |
| seg111 | the remote link over a network (NetBIOS) |

## The link

- `TEXTS` stood behind `CURSTATE` in the linker's list, and `SWITCH` behind `PROGMEM`; in 2.0's they stood elsewhere. Their data show it.
- The image's header has 6 where 2.0's has 5, and so have the first two descriptors: probably the version of the tool that made it (inferred).
- The real-mode part's header takes 600h bytes, and the record `AI` is at 400h (2.0: 800h and 600h).

## What was learnt about Turbo C 2.01

- The order of the declarations decides which of two variables gets SI or DI, and the variables of an inner block get registers first.
- In a block the variable that is declared last is nearest to BP; blocks beside each other share their room.
- Uninitialized variables are ordered by a hash of the name. Of two with the same hash the one that is seen first comes first, and an `extern` in a header counts.
- An unused statement such as `count;` counts as a use when the registers are given out.
- `if (a && b) f();` and `if (a) { if (b) f(); }` can differ in which of two equal ends is kept.
- A far call to a `static` function that was declared before has no `nop` in front of its `push cs`.

## Checks

    make -C ../../bc20/td286 bc30-check     each source, and both libraries
    make -C ../../bc20/td286 bc30           the whole file
    ../../.venv/bin/python ../../bc20/td286/tools/check286.py --bc30 [-q] [FILE.C ...]
