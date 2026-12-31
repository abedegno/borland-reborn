# bc30/td286: Turbo Debugger 3.0's TD286.EXE

`TD286.EXE` of Borland C++ 3.0 is Turbo Debugger 3.0 running in the 286's protected mode. **It is byte-identical: `make -C ../../bc20/td286 bc30`
builds all 545,919 bytes, 443,180 of them from source.** The other 102,739 bytes are A.I. Architects' protected-mode driver and kernel. They are cut from
your own copy while the build runs, and are not in the repository.

| | |
|---|---|
| The original | `IDE/TD286.EXE` of Borland C++ 3.0, SHA-256 `120041529c68c17b53e68d63d158f880bcd05873ee58045d307be550c2b107e4` |
| The debugger | 149 sources, 343,658 bytes of code, and 79 modules of the library |
| The part in real mode, `TD286L` | 20,972 bytes: its own modules, the kernel's stub and 50 modules of the library |
| Made with | Turbo C 2.01 (`-mm -O -Z -d`), and TLINK 5.0 of Borland C++ 3.0 |

Most sources are shared with [Turbo Debugger 2.51](../../bc20/td/src) and with 2.0's [TD286](../../bc20/td286); what 3.0 changed stands there under `#ifdef BC30`.
The modules that are new in 3.0 are in [../td/src](../td/src):

| Source | What |
|---|---|
| `symbols/NAMEHASH.C` | finds a name, and the symbols that have it, by a hash |
| `run/BRKGROUP.C`, `dialogs/GROUPDLG.C` | breakpoints in groups: on all functions of a module or a class |
| `views/CPUPANES.C` | the panes of the CPU window, which were in `CPUWIN.C` |
| `views/CLIPBRD.C`, `views/CLIPWIN.C` | the clipboard and its window |

[PLAN.md](PLAN.md) has how it was done, and the conventions.

    make -C ../../bc20/td286 bc30-check      each source by itself
    make -C ../../bc20/td286 bc30            the whole file

## What is new in Turbo Debugger 3.0

Read from the code; none of it was tried out.

- **Breakpoints** have a list of rules, each with its own conditions, actions and pass count, and belong to groups. Two new actions switch a group on and off.
- **The clipboard**: panes copy what is selected, as text and with its place, and dialogs paste it. The Clipboard window can keep a value as it was.
- **Names** are found by a hash instead of a binary search. The background task sorts the global symbols, which may now take more than 64K.
- **Symbol tables** are read up to version 3.10. New in them are the ranges in which a variable of optimized code lives (else "Variable not available"), and
  the options with which a module was compiled: the Module window's title says "(opt)".
- **C++**: templates, classes in classes, pointers to members, `const` and `volatile` member functions.
- A line can have several addresses, and the user picks one.
- The right mouse button opens the local menu at the mouse. Macros are removed from a pick list. The debugger can work over a network (NetBIOS).
- The disassembler is prepared for 32-bit segments, but nothing calls the function that switches it.

## Bugs in it

These were found by reading the source, which gives the program's exact bytes; **none was run**.

| Where | What |
|---|---|
| `ASSEMBLE.C` | `fcom`, `fcomp` and `ficom` without operands are assembled as `fcomp`, `fcompp` and `ficomp`: the table that is right for `fadd` and its like has them, too |
| `SYMLOAD.C` | `memset(&debugExtra, EXTENSION_SIZE, 0)` has its last two arguments exchanged and clears nothing |
| `CLIPBRD.C`, `clipText()` | the bytes that were copied from a File window are written over the file's name |
| `CLIPBRD.C`, `inspectClip()` | tests for a register twice, where the second test should be for a flag |
| `INSPECT.C`, `clipPart()` | copying a constant that is a string or a set gives the clip back, and then writes its kind to address 0 |
| `CPUPANES.C` | the table of the segment registers has `CS` twice more where `FS` and `GS` would stand |
| `BREAKS.C`, `disposeBreakpoint()` | the records of the rules are not given back |
| `HIERWIN.C`, `refreshTheHierarchy()` | takes the data of the window in front, whichever that is. 2.0 has this, too |
| `COMMANDS.C`, `toggleBreakpointAtCursor()` | looks into the front window before it tests that there is one |
| `FILEWIN.C`, `openFileAt()` | gives the file's name back twice when there is no memory for the window |

The comments in the sources name more.
