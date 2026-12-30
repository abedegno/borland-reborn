# bc20/wrsetup: Turbo Debugger 2.51's WRSETUP.EXE, as source

WRSETUP is a small Windows program for the settings of [WREMOTE.EXE](../wremote/), the Windows end of a
debugging session over a serial line: speed, port, starting directory, and whether to stop the clock's
interrupts and to quit with Turbo Debugger. It keeps them in WREMOTE.INI. It shipped with Borland C++ 2.0
as a 10,752-byte Windows `.EXE` written in C. The files in [src/](src/) rebuild it byte for byte, with a
Borland C++ 2.0 compiler that has three changes.

## Status

| | |
|---|---|
| The original | `IDE/WRSETUP.EXE` of Borland C++ 2.0, 10,752 bytes, SHA-256 `bc1d64323cf083ba8ab225a16135a2f7376a15962d6d79dc181a6959d18d4a2a` |
| Source | one C file and a header, the resources, a picture for the icon, and the DOS stub in assembler |
| Build | **byte-identical** to the original, with a changed compiler |

## Building

Install Borland C++ 2.0 and Turbo C++ 1.01 in `toolchains/` ([../../docs/SETUP.md](../../docs/SETUP.md)),
then run `make check` (or `../../.venv/bin/python tools/build.py`).

## The sources

| File | What it has |
|---|---|
| [WRSETUP.C](src/WRSETUP.C) | the window, its two dialogs, and WREMOTE.INI |
| [WRSETUP.H](src/include/WRSETUP.H) | the numbers that the C file and the resources share |
| [WRSETUP.RC](src/WRSETUP.RC) | the menu and the dialogs |
| [WRSETUP.PIC](src/WRSETUP.PIC) | the icon, a character for each dot; [icon.py](tools/icon.py) makes the `.ICO` |
| [WRSETUP.DEF](src/WRSETUP.DEF) | the module definition |
| [STUB.ASM](src/STUB.ASM) | the DOS program at the front, also WREMOTE's |
| [HEAP.C](rtl/HEAP.C), [IOCTL.C](rtl/IOCTL.C) | two older library modules, which only WREMOTE uses |

## How Borland built it

[windows.py](tools/windows.py) does all of this, for both programs.

- **Compiler**: a build of BCC 2.0 that was probably not released: BC++ 2.0's BCC gives nearly this code, but no
  switch gives all of it. Three changes to a copy of BCC.EXE in `build/` do, each explained in windows.py:
  which of two equal variables gets a register (the byte that [../implib/](../implib/) needs too), the use of a value that is
  already in a register, and the place of `mov ds, ax` in functions that Windows calls. The third change
  takes the place of the code for `-N`, which therefore does not work in the copy. The changes are our
  inference of what the other build did, not Borland's code.
- **Switches**: `BCC -c -ms -2 -WS -O -d`.
- **Start-up module**: BC++ 2.0's C0W.ASM with the line "Turbo C++ - Copyright 1990 Borland Intl." and
  without `__WinAllocFlag`.
- **Library**: BC++ 2.0's CWINS.LIB and CS.LIB, with VPRINTER and OPEN of Turbo C++ 1.01. No CS.LIB as sold
  (Turbo C++ 1.00, 1.01 or BC++ 2.0) gives the originals, nor do VPRINTER and OPEN of 1.00. For WREMOTE,
  HEAP and IOCTL are older than the released ones, and the first five modules of CWINS.LIB come in another order.
- **Linker**: `TLINK /Tw /c` of BC++ 2.0 (4.0).
- **Resources**: Microsoft's RC.EXE 3.00, as shipped by Borland; it runs in the DOS emulator. It has to be run
  in two steps, `RC -r` and then `RC`, to give the original's order of the resources.
- **Stub**: "This program requires Microsoft Windows." is not the text of Borland's own
  [WINSTUB.EXE](../winstub/). Its header has a checksum, which TLINK does not write, so the file probably came
  from Microsoft's Windows development kit. TASM and TLINK make the code from STUB.ASM, and `stub()` in
  windows.py writes the 512 bytes of the header. The checksum is copied as a number: we did not find
  how to work it out from the file.

All names are descriptive, as the program has no symbols; those of the uninitialised variables also give
the original's order. One `(void)0;` in WRSETUP.C, with a `match:` comment, keeps two calls apart that
the compiler would join.

## What the code shows

- The speeds 38400 and 115000 are stored as 3 and 4. WREMOTE takes these as orders to program the serial port
  itself, as Windows's driver does not know such speeds. 115000 is really 115200.
- Either of these two asks first: "This baud rate may not work reliably on all systems."

## The version of Borland C++ 3.0

`make bc30` builds that of 3.0, **byte-identical**, with `src/WRSETUP3.DEF` for the linker. It is for Turbo Profiler's remote driver as well. What is new:

- The link can be a serial line or a network. The network has a name for this computer, `REMOTE` at first, of up to 16 characters. The dialog
  switches off the half that does not belong to the chosen link. `WREMOTE.INI` gets the entries `Type` and `RemoteName`.
- 3.0's own BCC compiled it, with `-O -Z -d`, and TLINK 5.0 linked it. The headers and the library are still 2.0's: the `HIWORD()` of 2.0's
  `WINDOWS.H` has an `& 0xFFFF` that shows in the code.
- The table of the resources' names is sorted, which RC does not do. So another program made the `.RES` file, probably 3.0's
  Resource Workshop (inferred). `sort_names()` in [tools/windows.py](tools/windows.py) sorts it.

## Bugs

It has a `bug:` comment at its place in the source. "Read" means found in the code only: WRSETUP needs
Windows, and has not been run.

| | Where | |
|---|---|---|
| The settings are saved only when WRSETUP is closed. When Windows ends while it is open, they are lost. | `saveSettings` | read |
