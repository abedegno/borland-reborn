# Borland C++ 2.0 (1991)

Every command-line program of Borland C++ 2.0, recovered as source that rebuilds it byte for byte with
Borland's own tools, and most of the IDE's and the debugger's programs. One directory per program. The shared tooling is [`../scripts/`](../scripts/) and
[Exhume](https://github.com/abedegno/Exhume) (`../exhume`); the toolchains are installed in
`../toolchains` ([../docs/SETUP.md](../docs/SETUP.md)).

Each directory has its own README, with its status, how to build it and what the code shows, and a
`make check` that rebuilds the program and compares it with the original (the compiler has a command of its own,
see [bcc/](bcc/)). The bugs found in Borland's code are listed in [FINDINGS.md](FINDINGS.md), every file of the
disks in [COVERAGE.md](COVERAGE.md).

**To change a program**, edit its `src/` and run `make check` again. It compiles and links as before, and then says
that the program differs from the original. The new program is left in the directory's `build/`; the README there or the last
line says where. The compiler has another build for changes, the [modding build](bcc/docs/MODDING.md).

## Words used in these READMEs

| | |
|---|---|
| byte-identical | the file that the build makes is the original, byte for byte: the SHA-256 is the same |
| match | a source matches when it compiles to the original's bytes, but for the addresses that the linker fills in. These are checked by themselves ("verify") |
| DGROUP | the segment with the program's near data: `_DATA` (variables with a value), `_BSS` (without one), and often the stack |
| fixup, relocation | a place in an object file that the linker fills in; a segment address in an `.EXE` that DOS changes when it loads the program |
| overlay, stub | code that is loaded from the file only when it is called; the small resident piece through which it is called (Borland's overlay manager is named VROOMM) |
| changed compiler | some programs were built with a compiler that Borland did not sell. The build changes a few bytes of a released one to get its rules |
| `match:` | a comment at a form of the source that is there only because the bytes need it |
| `bug:` | a comment at a mistake of Borland's |
| padded build | a build with extra bytes put in, to show that the program still works when things move |

## The compiler

| Directory | Program | Status |
|---|---|---|
| [`bcc/`](bcc/) | **Borland C++ 2.0** (1991), `BCC.EXE`, the command-line compiler | Complete: rebuilds byte-identical (SHA-256 `dd5744b9...`) |
| [`cpp/`](cpp/) | **Borland C++ 2.0** (1991), `CPP.EXE`, the standalone preprocessor | Complete: rebuilds byte-identical (SHA-256 `39879c60...`) |

## Linker, assembler and librarian

| Directory | Program | Status |
|---|---|---|
| [`tlink/`](tlink/) | **Borland C++ 2.0** (1991), `TLINK.EXE` 4.0, the linker (assembler, C and the far-memory heap) | Complete: rebuilds byte-identical (SHA-256 `81701462...`); the assembler core is named and commented, its heap records as structures. The same source gives TLINK 3.01 and 3.00 of Turbo C++ |
| [`tasm/`](tasm/) | **Borland C++ 2.0** (1991), `TASM.EXE` 2.51, the assembler (assembler) | Complete: rebuilds byte-identical (SHA-256 `712e4127...`); named and commented, data and most block fields named |
| [`tlib/`](tlib/) | **Borland C++ 2.0** (1991), `TLIB.EXE` 3.01, the librarian | Complete: rebuilds byte-identical (SHA-256 `b06333a7...`) |

## Protected mode

| Directory | Program | Status |
|---|---|---|
| [`tkernel/`](tkernel/) | **Borland C++ 2.0** (1991), `TKERNEL.EXE`, the protected-mode kernel of BCCX, TLINKX and TASMX (assembler) | Complete: rebuilds byte-identical (SHA-256 `ffe579ec...`); decoded, named and commented, its records as structures |
| [`tkinst/`](tkinst/) | **Borland C++ 2.0** (1991), `TKINST.EXE` 2.0, the installer of the protected-mode kernel (C and assembler) | Complete: rebuilds byte-identical (SHA-256 `6f84a44c...`; header padded after the link) |
| [`dpmiload/`](dpmiload/) | **Borland C++ 2.0** (1991), `DPMILOAD.EXE` 1.000, the loader of the protected-mode tools (assembler) | Complete: rebuilds byte-identical (SHA-256 `9a84d9da...`) |
| [`tasmx/`](tasmx/) | **Borland C++ 2.0** (1991), `TASMX.EXE` 2.51, the protected-mode assembler (assembler, NE) | Complete: rebuilds byte-identical with our NE writer (SHA-256 `d1cf3399...`); named and commented, with TASM's names |
| [`xloader/`](xloader/) | **Borland C++ 2.0** (1991), `TLINKX.EXE`/`.OVY` and `BCCX.EXE`/`.OVY`, the protected-mode linker and compiler with their loaders (C and assembler) | Complete: all four rebuild byte-identical (the `.OVY` files with our YO writer); the loaders decoded, named and commented, the `.OVY` files built from C with the assembler left |
| [`emstest/`](emstest/) | **Borland C++ 2.0** (1991), `EMSTEST.COM`, the expanded-memory test (Turbo Pascal 3) | Rebuilds byte-identical (SHA-256 `eb811fd7...`) with a patched TP 3.02A; the source is recovered in full |

## Utilities

| Directory | Program | Status |
|---|---|---|
| [`make/`](make/) | **Borland C++ 2.0** (1991), `MAKE.EXE` 3.5, the program maintainer | Complete: rebuilds byte-identical (SHA-256 `cdcc73cc...`) |
| [`grep/`](grep/) | **Borland C++ 2.0** (1991), `GREP.COM` 3.0, the file searcher (assembler) | Complete: rebuilds byte-identical (SHA-256 `a4c9faa6...`) |
| [`touch/`](touch/) | **Borland C++ 2.0** (1991), `TOUCH.COM` 3.0, sets files' date and time | Complete: rebuilds byte-identical (SHA-256 `8a7077f3...`) |
| [`objxref/`](objxref/) | **Borland C++ 2.0** (1991), `OBJXREF.COM` 3.0, the cross-reference of object modules | Complete: rebuilds byte-identical (SHA-256 `835a536a...`) |
| [`tcref/`](tcref/) | **Borland C++ 2.0** (1991), `TCREF.EXE` 2.0, the cross-reference reporter for TASM (assembler) | Complete: rebuilds byte-identical (SHA-256 `78570a17...`) |
| [`trigraph/`](trigraph/) | **Borland C++ 2.0** (1991), `TRIGRAPH.EXE` 1.0, the converter of ANSI trigraphs (C++) | Complete: rebuilds byte-identical (SHA-256 `b9810f09...`) |
| [`thelp/`](thelp/) | **Borland C++ 2.0** (1991), `THELP.COM` 2.0, the help TSR (assembler) | Complete: rebuilds byte-identical (SHA-256 `f2559182...`) |
| [`trancopy/`](trancopy/) | **Borland C++ 2.0** (1991), `TRANCOPY.EXE` 2.0, the copier of the IDE's Transfer menu (C++) | Complete: rebuilds byte-identical (SHA-256 `bb66a1e9...`) |

## The IDE's programs

The integrated environment (`BC.EXE`), Turbo Debugger, Turbo Profiler and the Windows tools are
also on the Borland C++ 2.0 disks. Their smaller programs
and Turbo Debugger and Turbo Profiler for DOS and for Windows are done. The IDE is nearly done: `BCX.OVY`, for protected mode, links identical and `BC.EXE` differs in 14 bytes, both with a tool that corrects some objects first. `HC`, `RC` and `RCPP` are Microsoft's, `WRT` is not
Borland's either, and `UNZIP` is PKWARE's:

| Directory | Program | Status |
|---|---|---|
| [`xloader/`](xloader/) | `BCX.EXE`, the loader of the protected-mode IDE | Complete: `main` in C, one source with `TLINKX.EXE` and `BCCX.EXE`; the rest in TASM; byte-identical |
| [`prjcfg/`](prjcfg/) | `PRJCFG.EXE`, project files to configuration files and back | Complete: C, byte-identical |
| [`prjcnvt/`](prjcnvt/) | `PRJCNVT.EXE`, Turbo C's project files to the IDE's | Complete: C, byte-identical |
| [`prj2mak/`](prj2mak/) | `PRJ2MAK.EXE`, project files to makefiles | Complete: C, byte-identical |
| [`temc/`](temc/) | `TEMC.EXE`, the editor macro compiler | Complete: C, byte-identical |
| [`bgiobj/`](bgiobj/) | `BGIOBJ.EXE`, which makes an object file of a graphics driver or font | Complete: C, byte-identical |
| [`implib/`](implib/) | `IMPLIB.EXE`, import libraries for Windows DLLs | Complete: C, byte-identical, but only with one byte of the compiler changed: Borland used a compiler that was not released |
| [`impdef/`](impdef/) | `IMPDEF.EXE`, `.DEF` files from DLLs | Complete: C++, byte-identical in the same way |
| [`tdump/`](tdump/) | `TDUMP.EXE`, shows what is in EXE, OBJ, LIB and overlay files | Complete: C, byte-identical, with Turbo C++ 1.00 as sold |
| [`tdstrip/`](tdstrip/) | `TDSTRIP.EXE`, takes Turbo Debugger's symbols out of a program | Complete: C and one assembler module, byte-identical, but only with six bytes of Turbo C++ 1.00's compiler changed: again one that was not released |
| [`tdrf/`](tdrf/) | `TDRF.EXE`, Turbo Debugger's file transfer over a serial line | Complete: C, byte-identical in the same way |
| [`tdmap/`](tdmap/) | `TDMAP.EXE`, makes Turbo Debugger's symbols from a linker's map | Complete: Turbo Pascal 6.0 and one assembler module, byte-identical |
| [`tdpack/`](tdpack/) | `TDPACK.EXE`, takes duplicates out of the symbols | Complete: Turbo Pascal 6.0 and one assembler module, byte-identical |
| [`tdmem/`](tdmem/) | `TDMEM.EXE`, shows what is in memory | Complete: Turbo Pascal 5.5, byte-identical |
| [`tddev/`](tddev/) | `TDDEV.EXE`, shows the device drivers | Complete: Turbo Pascal 5.5, byte-identical |
| [`td386/`](td386/) | `TD386.EXE` and `TF386.EXE`, the virtual-86 monitors of the debugger and the profiler | Complete: one source in TASM, both byte-identical; its records as structures |
| [`tdh386/`](tdh386/) | `TDH386.SYS`, the device driver for the 386's debug registers | Complete: TASM, byte-identical |
| [`tdnmi/`](tdnmi/) | `TDNMI.COM`, for boards with a breakout switch | Complete: TASM, byte-identical |
| [`winstub/`](winstub/) | `WINSTUB.EXE`, the DOS part of a Windows program | Complete: TASM, byte-identical |
| [`readme/`](readme/) | `README.COM`, shows the README file | Complete: TASM, byte-identical |
| [`wremote/`](wremote/) | `WREMOTE.EXE`, the Windows end of the debugger's serial link | Complete: C, byte-identical, but only with about 50 bytes of Borland C++ 2.0's compiler changed, for three general rules: again one that was not released |
| [`wrsetup/`](wrsetup/) | `WRSETUP.EXE`, its settings | Complete: C, byte-identical in the same way |
| [`windebug/`](windebug/) | `WINDEBUG.DLL`, lets one Windows program debug another | Not recovered: probably Microsoft's |
| [`install/`](install/) | `INSTALL.EXE`, puts Borland C++ on the hard disk: an interpreter and its script | Complete: C and assembler, byte-identical |
| [`td286ins/`](td286ins/) | `TD286INS.EXE`, the earlier `TKINST`, for the 286 debugger's kernel | Complete: C and assembler, byte-identical, but only with one byte of Turbo C++ 1.00's compiler changed: again one that was not released |
| [`tdconvrt/`](tdconvrt/) | `TDCONVRT.EXE`, makes Turbo Debugger's symbols from Microsoft CodeView's | Complete: C, byte-identical with the same changed compiler as `tdstrip` |
| [`tdremote/`](tdremote/) | `TDREMOTE.EXE`, the other machine's end of remote debugging | Complete: C, byte-identical in the same way |
| [`tfremote/`](tfremote/) | `TFREMOTE.EXE`, the same for Turbo Profiler | Complete: one source with `TDREMOTE`, byte-identical in the same way |
| [`td/`](td/) | `TD.EXE`, Turbo Debugger 2.51 | Complete: C and assembler, byte-identical, 433,008 bytes, with the same changed compiler as `tdstrip` |
| [`tprof/`](tprof/) | `TPROF.EXE`, Turbo Profiler 1.11 | Complete: one source with `td`, byte-identical, 331,104 bytes |
| [`tdinst/`](tdinst/) | `TDINST.EXE`, which changes the settings of Turbo Debugger | Complete: C, one source with `td`, byte-identical, with the same changed compiler |
| [`tfinst/`](tfinst/) | `TFINST.EXE`, the same for Turbo Profiler | Complete: one source with `TDINST`, byte-identical; `make check` in `tdinst` builds both |
| [`tdw/`](tdw/) | `TDW.EXE`, Turbo Debugger for Windows | Complete: C, one source with `td`, byte-identical, but only with Borland C++ 2.0's compiler changed: again one that was not released |
| [`td286/`](td286/) | `TD286.EXE`, Turbo Debugger in the 286's protected mode | Partly: one source with `td`, and the file comes out byte-identical, but A.I. Architects' driver and kernel in it are taken from the original |
| [`bc/`](bc/) | `BC.EXE`, the IDE | Nearly: all of its code has a source. `make trial` links it, with some objects corrected first, and 14 of 1,018,928 bytes differ. A build 54,000 bytes larger ran like the original (`make padded`) |
| [`bcx/`](bcx/) | `BCX.OVY`, the IDE in protected mode | Links identical: one source with `bc`; `make trial-bcx` there links it from the sources, with some objects corrected first |
| [`bcinst/`](bcinst/) | `BCINST.EXE`, which changes the settings of the IDE | Complete: Turbo Pascal 5.5 and TASM, byte-identical, 110,608 bytes |
| [`msgfilters/`](msgfilters/) | `GREP2MSG.EXE`, `IMPL2MSG.EXE`, `RC2MSG.EXE`, `TASM2MSG.EXE`, the Message window's filters | Complete: rebuild byte-identical from the sources Borland shipped as examples |

## Support

| Directory | Program | Status |
|---|---|---|
| [`rtl/`](rtl/) | the run-time libraries: C, C++, iostreams, maths, emulator, overlay manager, graphics, and the four for Windows (`CWINS`, `CWINC`, `CWINM`, `CWINL.LIB`); the same sources build those of Turbo C++ 1.01 | Complete: every module as source; the library files rebuild byte-identical, but `OVERLAY.LIB` and `GRAPHICS.LIB`, which link the same |
| [`rtl/src/`](rtl/) | the run-time library Borland linked its own 1990-91 utilities with | The modules no released library has, as C (used by `bc20/tlib` and `bc20/make`) |
| [`bgi/`](bgi/) | the six graphics drivers, `CGA.BGI` to `IBM8514.BGI` | Complete: TASM, byte-identical |
| [`tools/`](tools/) | the scripts that several of these projects share | |
| [`port/`](port/) | `BCC.EXE` as a native compiler and library, for decompiling Borland-built games | Complete: every function checked against BCC.EXE; 1874 of 1880 corpus compiles identical; native binaries and a library |

## The compiler at a glance

- **295 sources** in 15 subsystem directories: 259 C files (Borland C++ 2.0 and Turbo C 2.01)
  and 36 hand-written TASM modules. The original's own split into compiled C and hand-written
  assembly is kept: assembly was never forced into C, and compiled code was never left as
  assembly.
- **Every name is recovered or descriptive**: about 3,100 functions, globals and labels, 300
  record fields (`src/include/FIELDS.H`), 40 record layouts (`src/include/RECORDS.H`),
  message, token, type-kind and operator constants.
- **Every file is documented**: a role line, an overview and function comments
  (about 10,000 lines of comments), with [a source map](bcc/docs/SOURCE-MAP.md) and
  [how the compiler is organised](bcc/docs/SUBSYSTEMS.md).
- **Findings**: likely bugs in the original, duplicated code, dead code, and how Borland's
  compiler worked inside: [bcc/docs/FINDINGS.md](bcc/docs/FINDINGS.md). Some highlights:
  the parser is hand-written recursive descent with an operator-precedence expression parser
  (no yacc); the code generator's tail merging shaped how the original source had to be
  written; `strrchr` reads one byte before an empty string; freed precompiled-header file
  space is never reused.
