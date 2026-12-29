# TDW.EXE: Turbo Debugger for Windows

TDW.EXE of Borland C++ 2.0 (461,824 bytes, SHA-256 75b2194c...) is made from the sources of the debugger, [../td/src](../td/src),
as Turbo Profiler is. Where Windows needs something else, a source has `#ifdef TDW`.

| | |
|---|---|
| Code | 43 segments, 323,936 bytes |
| Equal and checked | **55 sources, 127,113 bytes** (matched.txt), and six more sources that these include there: together 1,028 functions |
| Same shape only | 1,884 of the 2,320 functions of the sources that compile, 196,741 bytes, addresses left out: a search, no proof |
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

## The compiler

Borland C++ 2.0's, `-mm -2 -WS -O -d -Z -v -Fc`, but not the one that was sold. It has the three changes that WRSETUP and WREMOTE
need (../wrsetup/tools/windows.py) and two more; tools/setup.py makes it.

The fourth: `|=`, `&=` and `^=` on a byte go by way of al, unless the right side is a plain char variable or parameter. That Borland's build had this
rule is inferred from the code: with it all of these places are right with `|=` in the source, and TD286.EXE, by Turbo C 2.01, shows
that `|=` is what the source has.

The fifth: when a source takes the address of a far function of its own, the segment is cs, but with a prototype before the definition
the linker fills it in. Turbo C++ 1.00 and 1.01 do so, and the test can be read in their code; Borland C++ 2.0 has it only for data.
That the build of TDW.EXE had it is inferred. All 47 sources agree with it, and `countGlobals` and `openIfClosed` only so. WRSETUP.EXE and
WREMOTE.EXE come out byte-identical with it as well, so one build of the compiler can have made all three.
