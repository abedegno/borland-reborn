# TDW.EXE: Turbo Debugger for Windows

TDW.EXE of Borland C++ 2.0 (461,824 bytes, SHA-256 75b2194c...) is made from the sources of the debugger, [../td/src](../td/src),
as Turbo Profiler is. Where Windows needs something else, a source has `#ifdef TDW`.

| | |
|---|---|
| Code | 43 segments, 323,936 bytes |
| Equal and checked | **37 sources, 439 functions, 31,035 bytes** (matched.txt); 31 of them without any change |
| Same shape only | 1,884 of the 2,320 functions of the sources that compile, 196,741 bytes, addresses left out: a search, no proof |
| Not linked yet | there is no build of the whole program |

The rest, and in what order, is in [PLAN.md](PLAN.md).

## Checking

    ../../.venv/bin/python tools/setup.py                                once: the compiler, in build/toolchain/
    cd ../td; ../../.venv/bin/python tools/check.py --tdw src/RECTS.C    code, addresses, data and names
    ../../.venv/bin/python tools/controls.py                             does the check find six deliberate mistakes?

A source says where its code is: `/* tdw: seg016_12A4 */`, or several places when it has several code segments.
A source checked alone cannot show that it calls the wrong function of another file, or uses the wrong variable. symbols.tsv does:
every equal source puts its names there (`--update`), and all must agree. Two of the six controls are found only by this.

symbols.tsv and dgroup.tsv are generated. After a name was changed in ../td/src they are out of date: make them anew.

## The compiler

Borland C++ 2.0's, `-mm -2 -WS -O -d -Z -v -Fc`, but not the one that was sold. It has the three changes that WRSETUP and WREMOTE
need (../wrsetup/tools/windows.py) and a fourth: `|=`, `&=` and `^=` on a byte with a constant go by way of al. tools/setup.py makes
it. That Borland's build had this rule is inferred from the code: with it all of these places are right with `|=` in the source, and
TD286.EXE, by Turbo C 2.01, shows that `|=` is what the source has. Two places are still wrong (HELP, ASMOPER; see PLAN.md).
