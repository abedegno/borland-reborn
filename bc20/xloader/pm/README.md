# BCCX.OVY's protected-mode C

BCCX.OVY's compiler code is BCC.EXE's: the same C objects, overlays and all (see
[../../bcc/](../../bcc/)). What differs is the resident heap manager, which in BCCX.OVY is
the same C compiled for protected mode. This project holds those sources, matched byte for
byte against BCCX.OVY with exhume's tools.

| | |
|---|---|
| Sources | [src/heap/](src/heap/): bcc's heap sources, changed for protected mode |
| Header | [src/include/RHHEAP.H](src/include/RHHEAP.H): the protected-mode heap layouts (32-bit node keys and sizes, the free links at +12h/+14h, the control block's offsets) |
| Status | 41 files; 36 match the whole of their target |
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

## Still open

- Not yet matching: EMSBANK and HPRCLSPC (one jump each: BCC emitted a near jump that TASM
  shortened, adding a `nop`, in the original but not here), HPEVICT (two shifts of a 32-bit
  value use swapped registers), HPSLICE (the original reloads BX from `node` after an ES read).
- Protected-mode functions with no real-mode counterpart, not yet in any source: after
  BCC_READ_STATUS (98 bytes), HANDLE_IN_BANK_5 (8), NEW_BANK5_NODE (about 960),
  RELEASE_EMS_BANK (about 240), INIT_HEAP (54), and RH_HEAP_DISPATCH's two neighbours
  (RH_UPDATE_NODE_ADDRESS and BCC_POOL_RESOLVE_WORD, rewritten for selectors).
- The rest of the resident segment (swap file, EMS and XMS banks, the overlay manager) is
  still the TASM draft in [../src/ovy/bccx/](../src/ovy/bccx/).
- BCCX.OVY's build still assembles the draft. Linking these objects, and bcc's, into it is
  the next stage.
