# bc20/tprof: Turbo Profiler's TPROF.EXE

TPROF.EXE is the profiler that shipped with Borland C++ 2.0. It is made from the same sources as Turbo Debugger, so its
recovered code is in [../td/src](../td/src/): a source that both programs use has a line `/* tprof: ovrNNN */` with its
segments here, and `#ifdef PROFILER` where the two differ. `src/` in this directory is for what only the profiler has.

| | |
|---|---|
| The original | `IDE/TPROF.EXE` of Borland C++ 2.0; 128 code segments, 258,281 bytes |
| Matched | 92 sources shared with Turbo Debugger, 153,020 bytes, and 29 of the profiler's own, 88,236 bytes: how it takes its samples (`COLLECT.C`, `TIMER.C`), the areas and their counters (`AREAS.C`, `ROUTINES.C`, `ROUTSYM.C`, `ROUTCNT.C`, `MODLINES.C`), the File activity window (`FILEACT.C`), the Interrupts window (`INTCOUNT.C`, `INTWIN.C`), the Execution Profile window (`PROFWIN.C`), the Routines and Module windows (`ROUTWIN.C`, `SRCWIN.C`), the CPU window (`CODEWIN.C`, `ADDRTEXT.C`), finding names (`FINDNAME.C`), printing with the Overlays and Callers windows (`PRINT.C`, `OVERWIN.C`, `CALLWIN.C`), the Areas window and its files (`AREAWIN.C`) and the main menu's commands, times, state and statistics files (`MAINCMDS.C`, `TIMES.C`, `RUNNING.C`, `AREALIST.C`) |
| Library | `seg001`, 18,697 bytes, proved from 110 modules ([map/library.tsv](map/library.tsv)); a few of them are sources and count above, too |
| Left | every code segment is covered. The owners of a few uninitialised variables, one header for each subject, and the link |

"Matched" means the same as in [../td](../td/README.md): every byte, address and overlay entry of the segments is right. In
`../td`, `../../.venv/bin/python tools/check.py --tprof` checks all of them, with the same changed compiler.

`symbols.tsv`, `dgroup.tsv` and `matched.txt` are the tables of this program; [map/segments.tsv](map/segments.tsv) has every
code segment with its counterpart in TD.EXE. The names are descriptive, not Borland's. Those in `LISTPANE.C` and `SERIAL.C`
were chosen to fit the order of the overlay entries here.
