# tc101/tour: TCTOUR.EXE of Turbo C++ 1.01, as source

`TCTOUR` starts the guided tour. It checks that the tour's files are there and that 370 KB of memory is free,
and runs `TCTOUR.OVL`, which is an ordinary program under another name: the player of Software Garden's
Demo II. The player is not Borland's and is not here.

    ../../.venv/bin/python tools/build.py       builds it and compares it with Borland's: byte-identical

It needs Turbo C++ 1.01, Turbo Pascal 5.5 and Turbo Pascal 6.0 in `../../toolchains`
([../../docs/SETUP.md](../../docs/SETUP.md)). The source is one file, [TCTOUR.PAS](src/TCTOUR.PAS). The program has no
symbols, so all names are descriptive. Turbo C++ 1.00 has the same file.

## The compiler

Borland built it with a Turbo Pascal that was not released, from between 5.5 and 6.0:

- The run-time library in it is 5.5's, every byte but for addresses. 6.0's is another.
- The program's own code follows two rules that 6.0 has and 5.5 does not. A comparison as a value is
  `mov al,0; jne; inc ax`, and an index is multiplied with `mov ax,13; mul i`. With 5.5 the code is 7
  bytes longer.

So [build.py](tools/build.py) compiles the source with both. It takes the program's own code from 6.0's file and
the library, the data and the header from 5.5's, and writes 5.5's addresses into the code. Nothing else is changed.

The data has 4 bytes that no code uses. A `match:` comment in the source says what is done about them.

## Bugs

These were only read in the code:

- Two of the tour's parts, `TCTOUR1.CBT` and `TCTOUR3.CBT`, are not looked for at the start.
- The files are looked for in the current directory only, so the tour has to be started from its own.
