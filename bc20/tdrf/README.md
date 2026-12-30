# bc20/tdrf: Turbo Debugger 2.51's TDRF.EXE, as source

TDRF works with the files of another machine over a serial line: it copies them both ways, lists, renames
and deletes them, and makes, removes and changes directories. TDREMOTE runs on the other machine. TDRF
shipped with Borland C++ 2.0 as a 17,378-byte `.EXE` written in C. The files in [src/](src/) rebuild it byte
for byte, with a Turbo C++ 1.00 compiler in which six bytes are changed.

## Status

| | |
|---|---|
| The original | `IDE/TDRF.EXE` of Borland C++ 2.0, 17,378 bytes, SHA-256 `e0e177843383416af3f0084271e4ab39bc48533d7dd555e47a34acd719f9055c` |
| Source | three C files and a header |
| Build | **byte-identical** to the original, with a changed compiler |

## Borland C++ 3.0's version

`make bc30` builds 3.0's `TDRF.EXE` 3.00 (21,580 bytes, SHA-256
`5a74dec6ac68d2e02cde7b9ada6984fa7b6766429d9dceffe84e9a8de82f4d60`), byte-identical too, from the same files with `BC30` defined and
one more, [NETBIOS.C](src/NETBIOS.C). It is built as [TDSTRIP](../tdstrip/) 3.00: 3.0's own BCC (`-mm -O -Z -d`) and TLINK 5.0, with
2.0's `CM.LIB` as released and the older start-up module.

- New is `-rn<L;R>`: the link can be a NetBIOS session over a network, between a machine called L (`LOCAL` when it is not given)
  and one called R (`REMOTE`). `-w` writes the names into the program too. The usage text does not mention `-rn-`, which goes back
  to the serial line.
- With `-w` a program file of 32,000 to 39,999 bytes is no longer too big, and a read error is noticed now.
- A name of 16 characters, the longest that `-rn` takes, is copied with a 0 behind it, which lands in the field after it. `callName`
  sets the local name first, so a remote name of 16 characters makes the local one empty (read, not run).

## Building

As [../tdstrip/](../tdstrip/), whose compiler, start-up module and library this uses: `make check` (or
`../../.venv/bin/python tools/build.py`).

## The sources

In the order of the link:

| File | What it has |
|---|---|
| [TDRF.C](src/TDRF.C) | the options and the commands |
| [WRITEOPT.C](src/WRITEOPT.C) | `-w`, which writes the options into the program file |
| [SERIAL.C](src/SERIAL.C) | the link: packets come in by interrupt and go out by waiting |
| [REMOTE.H](src/include/REMOTE.H) | the packets, and the commands to TDREMOTE |

## How Borland built it

With the compiler, switches (`TCC -mm -O -d`), library and linker of TDSTRIP.EXE;
[its README](../tdstrip/README.md) says what is known of them and what the change to the compiler is. The
library's BIOSKEY and FINDFIRS, also older than the released ones, are in this program only.

All names are descriptive, as the program has no symbols. Those of the uninitialised variables also give
the original's order. Two calls of `badOption`, and the ends of two branches, need a statement that does
nothing to come out as the original's; each has a `match:` comment.

## What the code shows

- A packet is a length and at most 129 bytes. The receiver answers the length with a 0 before the rest is
  sent. Version 3 of TDREMOTE does not need that wait, so TDRF knows versions 2 and 3.
- `copy`, `dir` and the others can be given as one letter. `-w` finds the options in the program file by the
  signature `$(*!@#$` before them.
- Two functions of SERIAL.C are never called: `setHandler` and `waitSecond`.

## Bugs

Each has a `bug:` comment at its place in the source. "Run" means seen by running the program: here with
Borland's TDREMOTE.EXE in a second DOSBox-X, joined by an emulated null-modem cable. "Read" means found in
the code only.

| | Where | |
|---|---|---|
| **TDRF hangs when midnight passes while it waits for TDREMOTE.** The clock's count starts again at 0, and never reaches the end of the wait. (Run once: started at 23:59:56 it had not ended when it was stopped 38 seconds after DOSBox-X began; started at 12:00:00 it did.) | `ticks`, `waitTicks` | run |
| `copyfrom X D:\SUB` makes `D:\SUB` the current directory of drive D. | `localDir` | run |
| `dir` shows the year 2026 as 126. | `directory` | run |
| When the input ends at `-w`'s question, `readLine` changes the byte before the buffer. | `readLine` | read |
| A read error at `-w` is not noticed: it is -1, and compared as 65535. | `writeOptions` | read |
