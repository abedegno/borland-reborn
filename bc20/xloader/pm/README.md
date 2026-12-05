# BCCX.OVY's protected-mode C

BCCX.OVY's compiler code is BCC.EXE's: the same C objects, overlays and all (see
[../../bcc/](../../bcc/)). What differs is the resident heap manager, which in BCCX.OVY is
the same C compiled for protected mode. This project holds those sources, matched byte for
byte against BCCX.OVY with exhume's tools.

| | |
|---|---|
| Sources | [src/heap/](src/heap/): bcc's heap sources, changed for protected mode |
| Header | [src/include/RHHEAP.H](src/include/RHHEAP.H): the protected-mode heap layouts (32-bit node keys and sizes, the free links at +12h/+14h, the control block's offsets) |
| Status | 61 files, all matching the whole of their target |
| Targets | [targets/](targets/): `PM_<FILE>`; bases are file offsets in BCCX.OVY (image address + 0C34h) |

The protected-mode build:
- adds `-1` to most files' switches (186 instructions: `leave`, `push` of an immediate,
  shifts by a count);
- makes node keys and sizes, and the heap's free size, 32-bit;
- frees and maps LDT selectors where real mode handled paragraphs (HEAPMAIN's inline asm
  writes descriptors directly, as the real-mode file wrote segments);
- drops the RH_DISPATCH_NODE calls in HPTAG and HPUNTAG (the `0400h` test stays, with an
  empty body, documented).

Check one file:

```sh
../../../.venv/bin/python ../../../exhume/tools/match.py src/heap/RHUNLINK.C   # verdict
~/Exhume/.venv/bin/python tools/pmdiff.py src/heap/RHUNLINK.C                  # instruction diff
```

`tools/pmdiff.py` diffs the whole code segment, statics included, which match.py does not.

Where the protected-mode build needed it, the sources say so in comments: inline asm where
BCC's register choice could not be had from C (HPEVICT's 32-bit shifts, HPSLICE's BX reload),
pseudo-registers in place of asm lines so that BCC's jump-size estimate comes out as the
original's (EMSBANK), and one empty `asm ;` statement in HPRCLSPC for the same reason.

Functions the real-mode build has and this one does not: RH_MARK_FREE_AND_MERGE (HPSLICE.C;
its calls are gone from HPEXTEND, HPSHRNKN and HPRESIZE too). Functions only this build has:
RH_FORGET_NODE_SPACE (RHFORGET.C), RH_BANK_FREE_SPACE (HPBNKFRE.C), GATHER_BANK0_HIGH
(HPGATHB0.C), ALLOC_BLOCK_AT (HPALLOCB.C), BANK5_RELEASE_NODE, RELAY_IN_BANK_5,
SHUTDOWN_HEAP_BANKS and BCC_TOTAL_FREE_SPACE (added to the files they follow).

## Still open

- The rest of the resident segment is assembler, still the TASM draft in
  [../src/ovy/bccx/](../src/ovy/bccx/): bcc's HPDOSIO.ASM, OVREXMEM.ASM, OVRMGR.ASM and
  OVRLOAD.ASM, rewritten for protected mode (EMS and XMS banks, the swap file, the overlay
  manager). EXECMEM.C between them is BCC.EXE's object unchanged.
- BCCX.OVY's build still assembles the draft. Linking these objects, and bcc's, into it is
  the next stage.
