# bc20/tdnmi: Borland C++ 2.0's TDNMI.COM, as source

TDNMI is a small resident program for people who debug with a hardware breakout switch. The switch raises
the non-maskable interrupt (NMI), which Turbo Debugger takes as a break. The machine blocks further NMIs
until a port is reset, and programs can turn them off. TDNMI enables them again about twice a second, on the
timer tick. With `-p` it also arms the switch of a Periscope I board. [src/TDNMI.ASM](src/TDNMI.ASM) rebuilds
it byte for byte.

## Status

| | |
|---|---|
| The original | `IDE/TDNMI.COM` of Borland C++ 2.0, 644 bytes, SHA-256 `61eab1f6001588567316998875041c3693b6309abd3bbfb026c4e7146e42bec7` |
| Source | one TASM module |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)), then run
`make check` (or `../../.venv/bin/python tools/build.py`).

## How Borland built it

TASM 2.51 and TLINK `/t`. TLINK 2.0, 3.0, 3.01 and 4.0 all give the same file, so which one Borland used
cannot be told. The build uses the two from Borland C++ 2.0. The program has no symbols: the names are
descriptive.

## Bugs in the original

| Bug | Known from |
|---|---|
| `-p` followed by a blank and anything else (`-p 280`) sets the board's address to 0, so no board is armed. No message says so. | run |
| The characters `: ; < = > ? @` inside the address are taken as the hex digits 3 to 9: `-p1:` gives port 13h. | run |
| Only the model byte FCh counts as an AT. A PS/2 with an 80386 has F8h and is handled as an XT, through ports it does not have. | read |

"Run" means that the original program was started in DOSBox-X and the address it had stored was read from
its resident part.
