# bc20/thelp: Borland C++ 2.0's THELP.COM, as source

Turbo Help 2.0, by David Stafford, is a TSR. It shows the Turbo C++ help file
(`TCHELP.TCH`) on top of any program. Press the hot key (keypad 5) and a window opens with
help for the word under the cursor. The window has links between topics, an index, a
history (Alt-F1), and a way to paste examples into the program underneath (Ctrl-P). It is
built on the TesSeRact TSR library. It shipped as a 10,448-byte `.COM` written in
assembler. The three files in [src/](src/) rebuild it byte for byte.

## Status

| | |
|---|---|
| The original | `BIN/THELP.COM` of Borland C++ 2.0, 10,448 bytes, SHA-256 `f25591824c4416d10460c9ae49580dd3bc7ff93a51cd7fe45325ba6ccd484930` |
| Source | three TASM files: [TESS.ASM](src/TESS.ASM) (the TesSeRact kernel), [THELP.ASM](src/THELP.ASM) (THELP itself), [TSRINST.ASM](src/TSRINST.ASM) (TesSeRact's installer) |
| Build | **byte-identical** to the original |

## Building

Install Borland C++ 2.0 with `scripts/setup-toolchains.py --bc20`
([../../docs/SETUP.md](../../docs/SETUP.md)), then run `make check` (or `../../.venv/bin/python
tools/build.py`).

## How Borland built it

- **Three modules, linked by TLINK 4.0 as a `.COM` (`/t`).** The layout of THELP.COM shows
  three modules:
  - The TesSeRact kernel comes first. It holds the entry point, the interrupt handlers and
    the INT 2Fh interface, at 100h to FA8h.
  - THELP's own code comes next. It runs from FA9h to 27D1h, and only THELP refers to
    anything in that range.
  - TesSeRact's installer comes last, from 27D2h. The linker took it from the library
    after THELP.
- **THELP: TASM 2.51, one pass.** Eighteen forward jumps keep the `nop` that a single pass
  leaves. The keyboard handler compares with the end of the BIOS keyboard buffer. It names
  that address through a segment `at 40h`, because only an offset into such a segment
  gives the 16-bit immediate that THELP.COM has (`cmp di, offset kbend`).
- **TesSeRact: MASM.** In the library's two modules, ADD, SUB and CMP use the short
  sign-extended immediate (83h). OR and AND never do: they always use the full word
  (81h). That is MASM's habit. TASM uses the short form in every mode (MASM51, QUIRKS),
  except under `NOSMART`, which gives OR, AND and XOR the full word and still shortens ADD,
  SUB and CMP: MASM's encoding exactly. So the 16 OR and AND instructions concerned are each
  written between `nosmart` and `smart`.

## What the code shows

- THELP rewrites its own code:
  - Four `jmp near` instructions at the start of the resident part get new targets when
    the viewer switches between a topic and the index. The targets are what to draw, how
    to find a link, and what Tab and Shift-Tab do.
  - When snow checking is off (`/S-`), the calls that wait for the CGA retrace before each
    write to the screen are patched into plain `stosw`.
- `/W` writes the options (hot key, colours, help file name, switches) back into THELP.COM
  itself.
- The resident part keeps E558h bytes, well past the end of the file: the topic text, the
  screen under the window and the link table live there.
- The data of the transient part is reused as buffers once THELP is resident.
- In TesSeRact's table of hooked interrupts, the old-vector slot of the INT 24h record is
  the INT 2Fh entry's `jmp`.
- TesSeRact protects its copyright: TsrInstall adds up the bytes of the line
  `Copyright (c) 1986, 1987, 1988 TesSeRact Development Team` and beeps for ever if they do
  not come to E0h.
- The first bytes after the entry jump are `ESC [2J` and Ctrl-Z, so `TYPE THELP.COM` clears
  the screen and stops. The zero byte after them is the critical error flag TesSeRact uses
  when DOS reports a version above 4 (the OS/2 box), where it does not search DOS for the
  real one.
- TsrInstall patches another TSR, by its signature SideKick (inferred from `SK`): if the INT 8 handler is preceded by the bytes `SKBI`, it looks
  for a conditional jump (74h) near the start and makes it unconditional (EBh).
- TesSeRact will not pop up over a graphics screen. If the program allows it (INT 16h
  AX=55FFh), it stuffs the key 7000h to ask the program to switch to text, tries again 32
  ticks later, and stuffs the key again after the popup. On mode 7 it checks for a Hercules
  card in graphics mode.
- Ctrl-C and Ctrl-Break empty TesSeRact's queue of keys to type.
- `/U` checks that INT 9 still points into THELP by a checksum of the first 27 bytes of the
  handler (9DAh) before it asks TesSeRact to unload (INT 2Fh function 12h).
- An undocumented `/I` prints "Written by David Stafford".
- THELP.COM keeps no symbols. The names in THELP.ASM are descriptive. For TesSeRact the
  library's own names are not known: the names describe what each routine or variable does,
  and the INT 2Fh handlers are named from what each function does. Names the code alone
  does not settle are marked "(inferred)". No name is an address any more: the data that
  THELP and TesSeRact reached by number (the INT 21h table, the history, the nibble table,
  the options' place in the file, the copyright line) is named.
