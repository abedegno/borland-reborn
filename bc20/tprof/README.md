# bc20/tprof: Turbo Profiler's TPROF.EXE

TPROF.EXE is the profiler that shipped with Borland C++ 2.0, version 1.11: 331,104 bytes. **`make build` compiles all of it from
source and links it, and the result is byte-identical to Borland's file.** The program that
it makes was run, too: the tests in [../td/tests](../td/tests/README.md) give the same screens with it as
with Borland's, apart from measured times. It is made from the same sources as Turbo Debugger, so its
recovered code is in [../td/src](../td/src/): a source that both programs use has a line `/* tprof: ovrNNN */` with its
segments here, and `#ifdef PROFILER` where the two differ. `src/` in this directory is for what only the profiler has.

| | |
|---|---|
| The original | `IDE/TPROF.EXE` of Borland C++ 2.0, 331,104 bytes, SHA-256 `efb56ba6da635c8ac0defeea819457a8a37cd5d221d410cf7806ef5ef1b5ac6a`; 128 code segments, 258,281 bytes |
| Sources | 92 sources shared with Turbo Debugger, 153,020 bytes, and 29 of the profiler's own, 88,236 bytes: how it takes its samples (`COLLECT.C`, `TIMER.C`), the areas and their counters (`AREAS.C`, `ROUTINES.C`, `ROUTSYM.C`, `ROUTCNT.C`, `MODLINES.C`), the File activity window (`FILESWIN.C`), the Interrupts window (`INTCOUNT.C`, `INTWIN.C`), the Execution Profile window (`PROFWIN.C`), the Routines and Module windows (`ROUTWIN.C`, `SRCWIN.C`), the CPU window (`CODEWIN.C`, `ADDRTEXT.C`), finding names (`FINDNAME.C`), printing with the Overlays and Callers windows (`PRINT.C`, `OVERWIN.C`, `CALLWIN.C`), the Areas window and its files (`AREAWIN.C`) and the main menu's commands, times, state and statistics files (`MAINCMDS.C`, `TIMES.C`, `RUNNING.C`, `AREALIST.C`) |
| Library | `seg001`, 18,697 bytes, proved from 110 modules ([map/library.tsv](map/library.tsv)); a few of them are sources and count above, too |
| Data | the texts and tables: `PROFTEXT.C`, `PROFERR.C`, and `MSGTEXT.C` of `../td` |
| Not known | which object gave the segments' classes their order; `../td/tools/link.py` has a small stand-in for it. Some files with only overlaid code could stand elsewhere in the link |

`make check` tests each source by itself, as in [../td](../td/README.md): every byte, address and overlay entry of the segments is right. The compiler
is the same changed one. The tools are those of `../td`, with `--tprof`.

`symbols.tsv`, `dgroup.tsv` and `matched.txt` are the tables of this program; [map/segments.tsv](map/segments.tsv) has every
code segment with its counterpart in TD.EXE. The names are descriptive, not Borland's. Those in `LISTPANE.C` and `SERIAL.C`
were chosen to fit the order of the overlay entries here.
