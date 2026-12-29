# bc20/td: Turbo Debugger 2.5's TD.EXE

TD.EXE is the debugger that shipped with Borland C++ 2.0: 433,008 bytes, written mostly in C, with 175 code segments of
which 123 are overlays. **All of the debugger's own code is recovered as source, but the program cannot be linked from it yet.**
Each source is proved by itself against its segments. The data that no source owns and the link are
still to do; [PLAN.md](PLAN.md) has what is left.

## Status

| | |
|---|---|
| The original | `IDE/TD.EXE` of Borland C++ 2.0, 433,008 bytes, SHA-256 `f5d7c7ed5f6985c3523ad9397d33382020ab64ca44b15bb35fab33c7905ba54c` |
| Matched | all 175 code segments, 344,442 bytes, with the data that their sources define: 153 sources with about 2,500 functions, and `seg001`, the run-time library, from 101 modules, of which four are sources here |
| Data | the 155 segments with messages (`ERRTEXT.C`, `MSGTEXT.C`), and the shared texts and tables of DGROUP that belong to no code (five files): `tools/datacheck.py` compares them |
| Not finished | about 250 uninitialised variables and some tables that no source defines yet; the link |

"Matched" means that the whole segment compiles to the same bytes and that every address, string and overlay entry in
it is the right one.

## The order of the headers

The compiler writes the public names, the outside names and the uninitialised variables in the order of a key that it makes of
each name. When two names have the same key, the one seen later comes first. So in a few sources the order of the `#include`s
decides about the object file: after a change there, `make check` must be green. A missing prototype is the other trap: the
compiler then calls a `pascal` function as a C function and says nothing, unless `#pragma warn +pro` is on.

`LONGDBL.H` and the files of Turbo C 2.01 that read it have lines that end with CR and LF; that compiler needs them.

## Checking

Install Turbo C 2.01, Turbo C++ 1.00, Turbo C++ 1.01 and Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)).
Then run `make check`. It makes the changed compiler and a copy of TD.EXE in `build/` the first time, and compiles and
compares every source in `src/`. That one command must stay green.

In the copy of TD.EXE the 1,437 `INT 0FEh` in the overlay stubs are `INT 3Fh`, because Exhume looks for that number. The
comparison is with this copy; nothing else in it is changed.

## The files

| | |
|---|---|
| `src/*.C`, `src/*.ASM` | the matched sources; the first lines name the segment or segments and the switches |
| `src/include/` | 68 headers, one for each subject; the first comment says what for. Each reads the headers that it needs, so a source names only what it uses |
| `targets/`, `symbols.tsv`, `dgroup.tsv`, `matched.txt` | Exhume's tables; `tools/check.py --update` writes them |
| `profile/`, `exhume.toml` | the settings for Exhume |
| [map/](map/README.md) | the map: every segment, library module and data segment, and the tests of compiler and linker |
| [tools/](tools/) | each has its description at the top |

## How Borland built it

Tested here:

- **Compiler: the changed Turbo C++ 1.00 that also builds [../tdstrip](../tdstrip/README.md)**, medium model, with
  `-mm -O -Y`. It is Turbo C++ 1.00 with two rules changed. It stores the high word of a `long` or far pointer
  first (six bytes). And when it joins equal ends of two branches, two variables count as the same when both are in the same
  register, as in Borland C++ 2.0; `quickSortNumbers()` in `SYMLOAD.C` matches only with that, and no other file is against it.
  The first 16 files, resident and overlaid ones, were tried with every compiler we have: all match with this one. With Turbo C++ 1.00 as it was sold 11 match, with 1.01
  8, with Borland C++ 2.0 5, and with Turbo C 2.01 none. No released compiler builds these files.
  That Borland used a pre-release compiler is an inference.
- **Switches** ([map/compiler.tsv](map/compiler.tsv)). `-O` and `-Y` are needed, `-Y` in resident files too: it makes the
  `inc bp` in near functions. `-G`, `-K`, `-N`, `-a`, `-1`, `-r-` and `-ml` can be ruled out. `-d` and `-v` make no
  difference in the first 16 files. We use `-d` as TDSTRIP does. `VIDEO.C` matches only with `-Z`, `WINFRAME.C`
  only without it, and all other files with both. So either Borland did not use it for every file, or one of these two sources
  is not yet as it was.
- **Linker: a TLINK from 3.0 to 4.0, with `/o#fe`** ([map/linker.txt](map/linker.txt)). That switch puts `INT 0FEh` in the
  stubs. The reason must be that the debugged program may use 3Fh itself. All three versions sign the file with the same
  bytes, so the version is not known. The smaller programs of the same product used 3.0.
- **Library** ([map/library.tsv](map/library.tsv)). Segment `seg001` is the start-up module and the library of TDSTRIP
  and TDCONVRT, which is older than any released one. `NEARHEAP` is the changed one of
  [../tdconvrt/rtl](../tdconvrt/rtl/). It matches with Borland C++ 2.0's TASM and `NOSMART`, and not without that switch.
- **Four parts of the library have no equal module anywhere**: `SETARGV`, `REALCVT` and `EXEC` in older versions, and the
  error messages of the overlay manager. They are `src/SETARGV.ASM`, `REALCVT.C`, `EXEC.ASM` and `OVRHALT.ASM` now. The first three
  names rest on the parts that are the same.

Inferred:

- The overlay manager (`seg002`, now `src/OVERLAY.ASM`) is VROOMM in a version older than any released `OVERLAY.LIB`; it was
  assembled by TASM 2.51 with `NOSMART`, or one that does the same: TASM 1.01 makes it 7 bytes shorter. No released module of it
  was found in the file. Some of its functions resemble those in `../bcc`.
- `seg048` to `seg056`, the software `long double` library, were compiled by **Turbo C 2.01**, not by the changed compiler:
  it matches all nine, Turbo C++ 1.00 and 1.01 five of them, the changed compiler two and Borland C++ 2.0 none. That
  Borland kept it as a library compiled earlier is an inference. Comparing, rounding and most conversions are the same
  code as in BCC.EXE (`../bcc/src/float`), the arithmetic is another version of it, and `seg051`, `seg053` and `seg056`
  have no counterpart there. These files have CR LF line ends, which Turbo C 2.01 needs.
- Inline assembler goes through TASM with `NOSMART` in the smaller programs, and the profile is set up that way here. The
  sources in assembler here are matched with it, too.

## Names

No name of Borland's was found: not in TD.EXE, nor in the TD.EXE of TASM 1.0, TDREMOTE, TDINST or TDW.EXE that we
looked at. All names here are descriptive. The compiler lists the functions of a file by a sum over the
letters of the name, and TLINK gives out the overlay stubs in that order. So the names of overlaid functions must also
give the right order, and some are odd for that reason (`changeName`, `cutPairs`). They are not evidence of the original
names. The sum is made of the name as the source spells it, which
Exhume does not know for `pascal` functions; `profile/bssorder.py` looks the spelling up.

`match:` marks an odd shape that is there only for the bytes.

## Bugs

The sources mark 144 places with `bug:`. Nearly all were found by reading, and not one was tried in the running debugger. The
table has the first ones only.

| | Where | |
|---|---|---|
| A wait that goes over midnight lasts about a day. | `waitTicks` | read |
| When the text that was typed holds no bytes, its memory is not given back. | `askBytes` | read |
| When a name is replaced by a longer one, the rest of the line is copied upwards over itself and is damaged. | `changeName` | read |
