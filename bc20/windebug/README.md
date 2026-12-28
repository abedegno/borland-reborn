# bc20/windebug: WINDEBUG.DLL, probably Microsoft's

WINDEBUG.DLL (12,800 bytes, SHA-256 `9845fa72b6b865a7999dab748eefe32f25d4f10c2d58e8609e8f613c54f34175`) shipped with
Borland C++ 2.0 in the same directory as Turbo Debugger for Windows. It lets one Windows program debug another; TDW.EXE and
[WREMOTE.EXE](../wremote/) load it. There is no source for it here: it is probably not Borland's
program, as with HC.EXE, RC.EXE and RCPP.EXE.

The file has no copyright line, so this is an inference. It rests on:

- No compiler's or start-up module's text of Borland's, and neither company's name.
- It was linked by Microsoft's LINK: the header has a checksum and linker version 5.1, and the stub at the front is
  LINK's own ("This program cannot be run in DOS mode."). That alone proves little, as WRT.EXE has the same version.
- The far functions have the prologue of Microsoft's assembler macros for Windows (`mov ax, ds`, `nop`,
  `inc bp`, `push bp`).
- It has the word "BURGERMASTER", the name that Microsoft's Windows kernel has for its table of memory blocks.

## What it has

One segment of 2C59h bytes, assembler in the places that were looked at; the entries `WINDEBUG` (1) and
`WEP` (2); imports from KERNEL only. [WREMOTE's DEBUG.C](../wremote/src/DEBUG.C) shows how it is
called: the block, the commands and what it reports.
