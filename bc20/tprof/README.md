# bc20/tprof: Turbo Profiler's TPROF.EXE

TPROF.EXE is the profiler that shipped with Borland C++ 2.0. It is made from the same sources as Turbo Debugger, so its
recovered code is in [../td/src](../td/src/): a source that both programs use has a line `/* tprof: ovrNNN */` with its
segments here, and `#ifdef PROFILER` where the two differ. `src/` in this directory is for what only the profiler has.

| | |
|---|---|
| The original | `IDE/TPROF.EXE` of Borland C++ 2.0; 128 code segments, 258,281 bytes |
| Matched | 63 sources shared with Turbo Debugger, 103,439 bytes, and 25 of the profiler's own, 86,219 bytes: how it takes its samples (`COLLECT.C`, `TIMER.C`), the areas and their counters (`AREAS.C`, `ROUTINES.C`, `ROUTSYM.C`, `ROUTCNT.C`, `MODLINES.C`), the File activity window (`FILEACT.C`), the Interrupts window (`INTCOUNT.C`, `INTWIN.C`), the Execution Profile window (`PROFWIN.C`), the Routines and Module windows (`ROUTWIN.C`, `SRCWIN.C`), the CPU window (`CODEWIN.C`, `ADDRTEXT.C`), printing with the Overlays and Callers windows (`PRINT.C`, `OVERWIN.C`, `CALLWIN.C`), the Areas window and its files (`AREAWIN.C`) and the main menu's commands, times, state and statistics files (`MAINCMDS.C`, `TIMES.C`, `RUNNING.C`, `AREALIST.C`) |
| Left | the profiler's own code is done. The sources that have a counterpart in Turbo Debugger but differ in places ([PLAN.md](PLAN.md), S1 to S8), the rest of the library, the data and the link |

"Matched" means the same as in [../td](../td/README.md): every byte, address and overlay entry of the segments is right. In
`../td`, `../../.venv/bin/python tools/check.py --tprof` checks all of them, with the same changed compiler.

`symbols.tsv`, `dgroup.tsv` and `matched.txt` are the tables of this program; [map/segments.tsv](map/segments.tsv) has every
code segment with its counterpart in TD.EXE. The names are descriptive, not Borland's. Those in `LISTPANE.C` and `SERIAL.C`
were chosen to fit the order of the overlay entries here.
