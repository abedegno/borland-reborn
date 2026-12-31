# TDW.EXE: Turbo Debugger for Windows

TDW.EXE of Borland C++ 2.0 (461,824 bytes, SHA-256 75b2194c...) is made from the sources of the debugger, [../td/src](../td/src),
as Turbo Profiler is. Where Windows needs something else, a source has `#ifdef TDW`.

| | |
|---|---|
| Code | 43 segments, 323,936 bytes |
| Equal and checked | **131 sources, 317,357 bytes, 2,319 functions** (matched.txt), and the texts of ERRTEXT.C, MSGTEXT.C and HINTTEXT.C |
| The library | 66 modules in segment 1 with the near heap, 6,539 bytes, equal but for the bytes that the linker fills in (tools/library.py) |
| The link | **byte-identical**: tools/link.py makes TDW.EXE from the sources |

How the work was divided, and what was known before it, is in [PLAN.md](PLAN.md).

## Checking

    ../../.venv/bin/python tools/setup.py                                once: the compiler, in build/toolchain/
    cd ../td; ../../.venv/bin/python tools/check.py --tdw                 all of them; or name one: src/screen/RECTS.C
    ../../.venv/bin/python tools/controls.py                             does the check find six deliberate mistakes?

A source says where its code is: `/* tdw: seg016_12A4 */`, or several places when it has several code segments.
A source checked alone cannot show that it calls the wrong function of another file, or uses the wrong variable. symbols.tsv does:
every equal source puts its names there (`--update`), and all must agree. Two of the six controls are found only by this.

symbols.tsv, dgroup.tsv and matched.txt are generated. After a function, a variable or a file of ../td/src got another name, make
them anew from the committed tree with

    ../../.venv/bin/python tools/tables.py

It checks every source against the new tables, and keeps the old ones when something is wrong.

## The library

`tools/library.py` makes the start-up module and the two libraries, and compares segment 1 with them. The C library is Borland C++ 2.0's,
but nine of its modules were compiled with another BCC than the released files: it differs from the one that was sold in one rule, which of two
equally good variables gets a register. OPEN and VPRINTER are Turbo C++ 1.01's, as in WRSETUP; CREAT is that library's source (src/lib/CREAT.C),
compiled anew. HEAP, IOCTL and IOERROR are older than the released ones. The start-up module has the tables of start and exit functions in
groups of their own, in front of the data, as Turbo C++ 1.01's has.

`TPROFW.EXE` of Borland C++ 3.0 was linked with the same library and uses more of it. Its modules that TDW.EXE does not have were proved there: SETARGV, ERREXIT, SIGNAL and
FSEEK are in src/lib, and the opening of tools/library.py says how each was compiled.

Two things are changed in objects, because no compiler or source of ours gives them: F_SCOPY begins at an even place, and the call of
`N_LXMUL@` in HEAP has a relocation for the loader. The code is the same in both.

## The link

`tools/link.py` compiles the sources that have a line `tdw:` and links them with TLINK 4.0 of Borland C++ 2.0. The order of the link is that of
the code in TDW.EXE. Microsoft's RC puts the icon in, with `-t` (runs in protected mode only) and `-k` (the segments stay in their order).

**Segments.** TLINK packs the segments of the sources into segments of up to 8,192 bytes, and that gives Borland's division. A segment that is in a
group never joins the one before it: segment 34 begins at LINESCAN.ASM, which therefore has a group of its own here (inferred).

**Uninitialised variables.** The compiler lists the names of an object by a sum made of the name's letters and length, and TLINK places
communal variables (`-Fc`) as it meets their names. So the order in DGROUP says something about each name. For some variables the name in our
sources cannot have been Borland's. ../td/src/include/TDWNAMES.H gives these another name for the linker, for this program only. Those names
fit the order; they are not Borland's, which are not known. A variable in `_BSS` between 78CEh and 8D86h was `static`: only global ones are communal.

**Relocations.** Their order inside a segment shows how an object was made. The compiler writes them from the end of a record to its beginning, TASM the
other way round: CURSOR, MOUSE, VIDEO, SCRNINIT and the library's HEAP went through TASM (`-B`). DUMPCMDS and DUMPWIN are one object. Some offsets have a
relocation of their own, which BCC writes only for the address of a far function; so HELP.H declares the table `topicLengths` as one (`match:`).

**Words without an owner.** DS:0752 (-2) and DS:3A78 (0) are read by nothing, nor is the byte DS:8E83. They stand in CMDLINE.C,
RESIDENT.C and TASKS.C. That CMDLINE.C and RESIDENT.C have the first two is inferred from TD286.EXE and TD.EXE, where the variables are used; the third is a guess.

## The compiler

Borland C++ 2.0's, `-mm -2 -WS -O -d -Z -v -Fc`, but not the one that was sold. It has the three changes that WRSETUP and WREMOTE
need (../wrsetup/tools/windows.py) and four more; tools/setup.py makes it.

The fourth: `|=`, `&=` and `^=` on a byte go by way of al, unless the right side is a plain char variable or parameter. That Borland's build had this
rule is inferred from the code: with it all of these places are right with `|=` in the source, and TD286.EXE, by Turbo C 2.01, shows
that `|=` is what the source has.

The fifth: when a source takes the address of a far function of its own, the segment is cs, but with a prototype before the definition
the linker fills it in. Turbo C++ 1.00 and 1.01 do so, and the test can be read in their code; Borland C++ 2.0 has it only for data.
That the build of TDW.EXE had it is inferred. All sources agree with it, and `countGlobals` and `openIfClosed` only so. WRSETUP.EXE and
WREMOTE.EXE come out byte-identical with it as well, so one build of the compiler can have made all three.

The sixth: an interrupt function ends with `pop bp` / `dec bp`, though nothing has done `inc bp`. It is a guess that rests on one function, breakHandler of TOOLS.C.

The seventh: with `-W` the released compiler gives TASM the switch `/o`, which makes it write other fixups. The relocations of DLLS and HANDLERS
show that Borland's build did not. The code is the same with both.
