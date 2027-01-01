# bc30/cpp: Borland C++ 3.0's CPP.EXE, as source

The preprocessor, 130,601 bytes, runs in protected mode under Borland's DOS extender. It is made from the sources of the compiler
`BCC.EXE`, so this is also the beginning of that one. Work has just started: the program does not link yet.

## What is known

- **The compiler** is Borland C++ 3.0's own `BCC`, as it was sold, with `-ml -2 -Y -O2 -p`. `-Y` shows in the `inc bp` of the near functions,
  `-O2` in variables kept in CX and DX and in returns that are written out at each place. 2.0's `CPP` was made with `-mm -O -Z`.
- **The sources** are 2.0's, [../../bc20/cpp](../../bc20/cpp), worked over: names, types and expressions are records that are reached through far pointers
  ([TREES.H](src/include/TREES.H)). In 2.0 they were offsets into a heap with a swap file. The numbers of the operators from `+` on are one
  higher than in 2.0.
- **Segments** of the program: 1 to 3 the start, `main` and the memory; 4 to 12, 15, 16, 20 and 21 the compiler's files, several in one segment;
  14 the messages; 17 and 18 the library; 19 `DGROUP`; 24 to 26 the client of the DOS extender. Inside a segment, `push cs` and a near call stand
  for a far call that TLINK made shorter.

## Files that are equal

| File | Segment | What it does |
|---|---|---|
| [src/expr/EXPRPOOL.C](src/expr/EXPRPOOL.C) | 7 at 0000 | makes the nodes of expressions, converts an expression to a type, marks the variables it uses |

## Checking

    ../../.venv/bin/python tools/match.py --all             compile every source and compare it with the program
    ../../.venv/bin/python tools/match.py EXPRPOOL --dis all        show the differences in one file

The tool compares the code, and the address of every name with [symbols.tsv](symbols.tsv). `--update` adds the names of an equal file there.
