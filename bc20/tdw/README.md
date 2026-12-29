# TDW.EXE: Turbo Debugger for Windows

TDW.EXE of Borland C++ 2.0 (461,824 bytes, SHA-256 75b2194c...) is made from the sources of the debugger, [../td/src](../td/src),
as Turbo Profiler is. Where Windows needs something else, a source has `#ifdef TDW`.

| | |
|---|---|
| Code | 43 segments, 323,936 bytes |
| Equal and checked | **74 sources, 196,802 bytes** (matched.txt), with the nine more sources that these include there: together 1,424 functions |
| The library | 65 modules in segment 1, 5,842 bytes, equal but for the 436 bytes that the linker fills in (tools/library.py) |
| Not linked yet | there is no build of the whole program |

The rest, and in what order, is in [PLAN.md](PLAN.md).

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
but eight of its modules were compiled with another BCC than the released files: it differs from the one that was sold in one rule, which of two
equally good variables gets a register. CREAT, OPEN and VPRINTER are Turbo C++ 1.01's, as in WRSETUP. The start-up module, HEAP, IOCTL and IOERROR
are older than the released ones. Open: IOCTL and F_SCOPY begin at an even place, which their object files do not ask for.

## The compiler

Borland C++ 2.0's, `-mm -2 -WS -O -d -Z -v -Fc`, but not the one that was sold. It has the three changes that WRSETUP and WREMOTE
need (../wrsetup/tools/windows.py) and three more; tools/setup.py makes it.

The fourth: `|=`, `&=` and `^=` on a byte go by way of al, unless the right side is a plain char variable or parameter. That Borland's build had this
rule is inferred from the code: with it all of these places are right with `|=` in the source, and TD286.EXE, by Turbo C 2.01, shows
that `|=` is what the source has.

The fifth: when a source takes the address of a far function of its own, the segment is cs, but with a prototype before the definition
the linker fills it in. Turbo C++ 1.00 and 1.01 do so, and the test can be read in their code; Borland C++ 2.0 has it only for data.
That the build of TDW.EXE had it is inferred. All 47 sources agree with it, and `countGlobals` and `openIfClosed` only so. WRSETUP.EXE and
WREMOTE.EXE come out byte-identical with it as well, so one build of the compiler can have made all three.

The sixth: an interrupt function ends with `pop bp` / `dec bp`, though nothing has done `inc bp`. It is a guess that rests on one function, breakHandler of TOOLS.C.
