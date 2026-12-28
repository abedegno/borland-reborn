# bc20/winstub: Borland C++ 2.0's WINSTUB.EXE, as source

WINSTUB is the DOS program at the front of a Windows program. When the Windows program is started from the
DOS prompt, this part runs: it prints "This program must be run under Microsoft Windows." and stops with exit
code 1. A module definition file names it with `STUB 'WINSTUB.EXE'`.
[src/WINSTUB.ASM](src/WINSTUB.ASM) rebuilds it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/WINSTUB.EXE` of Borland C++ 2.0, 578 bytes, SHA-256 `e2f123dddba236861c1a8ad2c5b94e8504c7275419f0fac53e7b390943f6763b` |
| Source | one TASM module |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## How Borland built it

TASM 2.51 and TLINK 3.0 or later. The marker in the header shows the linker: TLINK 2.0 writes another one,
and 3.0, 3.01 and 4.0 all give this file. The build uses the two from Borland C++ 2.0. The program has no
symbols: the names are descriptive.
