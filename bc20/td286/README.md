# bc20/td286: Turbo Debugger 286's TD286.EXE

TD286.EXE is Turbo Debugger running in the 286's protected mode. It shipped with Borland C++ 2.0. It is made from the same
source as [TD.EXE](../td/), version 2.51, but Turbo C 2.01 compiled it. **This is at its beginning: 19 of the debugger's sources
are equal to its segments, 8,480 of 315,168 bytes of code.** It cannot be built.

| | |
|---|---|
| The original | `IDE/TD286.EXE` of Borland C++ 2.0, 509,661 bytes, SHA-256 `592d98a785ce6fc06ea38f8e47b1c531765d4f1e7d6e8b9ec1fee3521f905831` |
| Matched | 19 sources shared with TD.EXE: every byte, address and datum of their segments |
| Left | the other 108 segments of the debugger, the library, the data, the link; and the protected-mode driver and kernel in front of it, relatives of [TKERNEL.EXE](../tkernel/) |

[PLAN.md](PLAN.md) has the format of the file, how the compiler was found, the kinds of difference and the packages.
[map/segments.tsv](map/segments.tsv) has every code segment with its counterpart in TD's sources. `symbols.tsv`, `dgroup.tsv` and
`matched.txt` are the tables of this program. [TD286INS](../td286ins/) is its installer.
