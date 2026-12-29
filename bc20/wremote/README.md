# bc20/wremote: Turbo Debugger 2.51's WREMOTE.EXE, as source

WREMOTE runs under Windows on the machine with the program to debug, and does what Turbo Debugger for
Windows, on another machine, asks of it over a serial line. [TDREMOTE](../tdremote/) is the same for DOS programs.
It shipped with Borland C++ 2.0 as a 22,528-byte Windows `.EXE` written in C, with some inline assembler. The
files in [src/](src/) rebuild it byte for byte, with a Borland C++ 2.0 compiler that has three changes.

## Status

| | |
|---|---|
| The original | `IDE/WREMOTE.EXE` of Borland C++ 2.0, 22,528 bytes, SHA-256 `c3c7c46e2d7ff0c5d37566cc7af7dce79d5c447e009ccab13fa426613a0fc8d1` |
| Source | five C files and a header, and a picture for the icon |
| Build | **byte-identical** to the original, with a changed compiler |

## Building

As [../wrsetup/](../wrsetup/), whose compiler, start-up module, library, stub and tools this uses:
`make check` (or `../../.venv/bin/python tools/build.py`).

## The sources

In the order of the link:

| File | What it has |
|---|---|
| [WREMOTE.C](src/WREMOTE.C) | the settings, from WREMOTE.INI and the command line, and the main loop |
| [DEBUG.C](src/DEBUG.C) | the debugged program, through WINDEBUG.DLL |
| [SERIAL.C](src/SERIAL.C) | the link, through Windows's driver |
| [COMMANDS.C](src/COMMANDS.C) | carries out each request |
| [KEYBOARD.C](src/KEYBOARD.C) | the keyboard, as WREMOTE has no window; the kind of processor; the numeric processor |
| [WREMOTE.H](src/include/WREMOTE.H) | the packets and requests |

[WREMOTE.RC](src/WREMOTE.RC), [WREMOTE.PIC](src/WREMOTE.PIC) and [WREMOTE.DEF](src/WREMOTE.DEF) are the
icon and the module definition.

## How Borland built it

As WRSETUP; [its README](../wrsetup/README.md) says what is known of the compiler, the library and the stub. What
is different:

- **Switches**: `-Fc` as well, which puts the global variables behind the library's. KEYBOARD.C has inline
  assembler (`-B`) and no `-WS`.
- **Resource compiler**: `RC -T`, which marks the program as one for protected mode only.
- **Library**: `malloc` and its relatives, and `ioctl`, are older than the released ones:
  [HEAP.C](../wrsetup/rtl/HEAP.C) and [IOCTL.C](../wrsetup/rtl/IOCTL.C), written from this program's code.

All names are descriptive, as the program has no symbols; those of the uninitialised variables also give the
original's order. Odd shapes have a `match:` comment. The largest is `keyboard`, which leaves its results in `ax`
instead of returning them. TASM must be told `nosmart` for the processor test.

## What the code shows

- The protocol is that of [TDRF](../tdrf/), with eight more requests, for Windows's handles, modules and
  windows. WREMOTE tells the other side of itself when a module is loaded or unloaded. It says that it
  is version 3; TDREMOTE says 2. It does not answer a packet's length.
- WINDEBUG.DLL has one entry, which takes a block that is laid out like that of OS/2's `DosPtrace`.
- The keys come from a hook in Windows that is in no manual, `USER.321`. KEYBOARD.C turns them into the BIOS's
  codes, so that `keyboard` can stand for interrupt 16h. Its only use here is Ctrl-Break, which ends WREMOTE.
- The 486 is found by the alignment check flag.
- Not used: the functions at the end of WREMOTE.C and KEYBOARD.C.

## Bugs

Each has a `bug:` comment at its place in the source. "Read" means found in the code only: WREMOTE needs
Windows and a second machine, and has not been run.

| | Where | |
|---|---|---|
| **The starting directory's drive is not selected.** The letter is missing from the sum, so DOS is asked for drive 60h. The directory is changed on its drive only. | `WinMain` | read |
| **Moving memory uses a wrong length**: the offset to move to. | `moveMemory` | read |
| A byte written at the end of a segment goes one byte too low. | `writeByte` | read |
| The numeric processor's registers are never read from the program, nor written to it. | `readFpu` | read |
| A message or question of WINDEBUG.DLL while the program is loading: the message's segment is its offset, and the answer to the question is what happens to be in `ax`. | `loadProgram`, `noAnswer` | read |
| When more bytes have come in than the packet needs, it is never taken. A length above 129 writes past the buffer. | `poll` | read |
| A request with a directory on another drive makes it the current one there, as in TDREMOTE. | `localDir` | read |
| The End key counts as two keys. After an accent without a letter the second character is wrong. | `event`, `translateKey` | read |
| The task's stack pointer is used before the test for NULL. | `fetchRegs` | read |
| `calloc` in the library does not notice a product above 64 KB. | `HEAP.C` | read |
