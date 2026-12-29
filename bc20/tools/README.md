# bc20/tools: tooling the Borland C++ 2.0 projects share

The projects that began as generated assembler drafts (tasm, tasmx, tkernel, xloader) share
these tools; each project's `tools/gen/` keeps only its specs and fallback lists. The C projects
have their own tools, and `../../scripts/` and Exhume (`../../exhume`) serve every project.

## Making and checking a draft

- [genloop.py](genloop.py): makes a draft, or checks one. `genloop.py SPEC` generates the
  draft, assembles and links it in DOS, compares the result with the original, and adds
  fallbacks until the image is identical. `genloop.py SPEC --check` regenerates the draft from
  the saved fallback list and compares it with the committed source. Its docstring lists what a
  spec gives beyond exegen's keys (`SRC`, `BUILD`, `ORIGINAL`, `POST`).
- [exegen.py](exegen.py): the generator. It writes TASM source for an executable's segments
  from a spec, decoding what it traces from the entry points and writing the rest as bytes.
  With `SWITCHES` it also follows BCC's switch statements: their case tables become data and
  their cases are traced.
- [rawstarts.py](rawstarts.py): the start of each run a draft left as bytes in its code, for a
  spec's entries (assembler programs: in compiled C a run may be a switch table).
- [dosbuild.py](dosbuild.py): TASM and TLINK in headless DOS, and a TASM listing parser.
- [libscan.py](libscan.py): finds the library modules an executable was linked with, and
  their public names by address.
- [coverage.py](coverage.py): writes [../COVERAGE.md](../COVERAGE.md), every file on the disks with the source it has here;
  `--check` says whether the page is up to date.
- [fbcheck.py](fbcheck.py): checks that every instruction left as bytes is one TASM cannot write (see below).
- [rawdecode.py](rawdecode.py), [rawfix.py](rawfix.py), [lstcheck.py](lstcheck.py): decode a
  hand-edited draft's remaining bytes in place, from entry points found in its tables (an IDT,
  jump tables, far entry tables), with LLVM's llvm-mc instead of capstone; rawfix.py puts back
  as bytes every decoded line TASM rejects or writes differently, by lstcheck.py's comparison of
  the listing with the original. Used on TKERNEL, whose sources the generator can no longer
  regenerate.
- [draftsurvey.py](draftsurvey.py): helps to name the labels of a draft: who refers to each, its first lines, and the messages near it.
- [matchstarts.py](matchstarts.py): carries a decoded draft's instruction starts, with its names,
  over to another build of the same program (TASM.EXE to TASMX, TLINK.EXE to TLINKX.OVY).

From a project directory, for example:

```sh
../../.venv/bin/python ../tools/genloop.py tools/gen/tasm.py --check
```

The check holds only while a draft is as generated. Once names and comments are added to a
project's source, the spec and the fallback list stay as the record of how it began.

## Checking that a source can change size

- [padlib.py](padlib.py): the padded-build test the assembler projects share (`make padtest` in
  tasm, tasmx, tlink and xloader). It copies a project's src/ to a scratch directory, puts in pads of
  chosen sizes at points named by their `;@` addresses, builds the copy with the project's own
  tools/build.py, runs the padded program and Borland's on the project's tests/, and compares the
  outputs. Each project's tools/padtest.py says where the pads go and what to run. tkernel has
  its own padtest.py, which runs the kernel in DOSBox-X and QEMU.
- [qemudos.py](qemudos.py): runs a batch of DOS commands under FreeDOS in QEMU, for the programs
  that switch tasks through 286 task state segments (TKERNEL and all it runs). For programs with a
  full screen, that need keys while they run, there is [../td/tests/rundos.py](../td/tests/README.md),
  which uses the same machine.
- [pmjobs.py](pmjobs.py): the BCCX and TLINKX jobs tkernel's and xloader's tests run there.

## Image formats

- [ne2mz.py](ne2mz.py), [mz2ne.py](mz2ne.py): a New Executable's segments as a DOS image for
  the generator, and the writer that makes TASMX.EXE's NE file from a DOS program and its stub
  (the layout of Microsoft LINK 5.10, which Borland used).
- [yo2mz.py](yo2mz.py), [mz2yo.py](mz2yo.py): the same for the A.I. Architects extender's "YO"
  images, TLINKX.OVY and BCCX.OVY.
- [revfix.py](revfix.py), [bcccuts.py](bcccuts.py): re-cut a TASM object's data records and
  sort their fixups as BCC writes them, and find BCC's record cuts from an executable's
  relocation order (for an assembler stand-in of a module that was C).

## What stays as bytes

Every instruction is written as an instruction, except the few whose bytes TASM 2.51 cannot
produce: those are `db` lines with the instruction in the comment. [fbcheck.py](fbcheck.py) finds
each one and checks it is one of these (it exits 1 on anything else):

| Kind | The original's bytes | What TASM writes for the same instruction |
|---|---|---|
| word immediate that fits a byte | `81 4D 0A 08 00` `or word ptr [di+0Ah], 8` (BCC's code, and some hand-written TASM 1.0) | `83 4D 0A 08` |
| accumulator word immediate that fits a byte | `3D 05 00` `cmp ax, 5` | `83 F8 05` |
| word displacement that fits a byte | `8B B7 40 00` `mov si, [bx+40h]` (a field defined later in the original's source) | `8B 77 40` |
| register to register, direction bit clear | `00 D4` `add ah, dl` | `02 E2` |
| near jump a short one reaches | `E9 7E 00` | `EB 7E 90`, even for `jmp near ptr` and a known target |
| size prefix before REP | `66 F3 AB` | `F3 66 AB` |
| a jump whose address is patched at run time | `EA` or `E9` and data words | (no instruction has no operand) |

The TASM column is TASM 2.51's own listing for each instruction, the same in its default, QUIRKS
and MASM51 modes; an operand defined later in the file does not help either (TASM's single pass
back-patches it into the short form and pads with NOP: `83 4D 0A 08 90`, `EB 02 90`). There is
no TASM syntax for these encodings. Everything else TASM can write
is written as an instruction, with these generator rules behind it (exegen.py): `assume ds:` for a
segment's own variables; a near extern for a routine a module also calls near; the padding NOP of
a forward jump taken off the data after it; LEA of a direct address under `nosmart`; 32-bit
operands and FS/GS under `.386p`; far calls and jumps with no relocation through a far label in an
absolute segment (`FAR_NAMES`); near branches into another segment grouped or written relative to
`$`; cross-source near calls in the hand-written modules written `call near ptr $+n`.

Count per draft (2026-12-05): TASMX 7, TKERNEL 12, the two loaders 4, TLINKX.OVY 1, BCCX.OVY 176
(169 of them BCC's word immediates), TASM 3; the hand-written modules of THELP 20, DPMILOAD 2,
TKINST 2, MAKE 1, BCC 1.
