# TLINKX.OVY's protected-mode heap, as C

TLINKX.OVY is TLINK 4.0 rebuilt as a protected-mode program (see [../README.md](../README.md)).
Its heap manager is TLINK's heap (five banks, no swap file; [../../tlink/src/heap/](../../tlink/src/heap/))
compiled for protected mode the way BCCX.OVY's heap was ([../pm/](../pm/)). This project holds
those sources, matched byte for byte against TLINKX.OVY with exhume's tools.

| | |
|---|---|
| Sources | [src/heap/](src/heap/): 51 files, each TLINK's logic with BCCX's protected-mode idioms; each file's header says how it differs from both |
| Headers | [src/include/](src/include/): pm's, fitted to TLINKX: BCCX's 24-byte node; the heap record without BCCX's overlay_size, overlay_reserve and tagged_size (descriptor_block at +38h, tracked_nodes at +3Eh); the status hook takes no arguments, as in TLINK |
| Status | all 51 files match the whole of their target, and are linked into TLINKX.OVY's build (../tools/tlinkx_link.py), byte-identical |
| Targets | [targets/](targets/): `TL_<FILE>`; bases are file offsets in TLINKX.OVY (image address + 0244h) |

How TLINKX's build differs from BCCX's:
- the same switches (`-mm -G -O -Z -p -r- -1 -B`);
- TLINK's variant of each function (no handle ring, tag ring, tracked nodes or swap bank;
  bank 4 is the discard bank, the EMS bank is 3), with BCCX's 32-bit keys and sizes and its
  LDT selector handling;
- HEAPMAIN keeps BCCX's descriptor helpers but rebases four bank records 40h apart (BCCX: five,
  50h apart) and leaves the extender's LDT limit alone.

The program data offsets in DATA.H's comments are BCCX's; TLINKX's differ (HEAP_DESCRIPTOR_SEGMENTS
at 0396h, the status hook at 05EEh). match.py masks the bytes fixups write; the data names and the
calls between files are checked by the link into TLINKX.OVY (../tlinkx/symbols.tsv).

The assembler between EXTBANK and HPSTUBOV (image 0F68Dh..0FB5Bh: the protected-mode EMS and
extended-memory calls, as bcc's OVREXMEM) stays in [../src/ovy/tlinkx/TLINKX.ASM](../src/ovy/tlinkx/TLINKX.ASM).

Check one file:

```sh
../../../.venv/bin/python ../../../exhume/tools/match.py src/heap/RHLINK.C   # verdict (public functions)
~/Exhume/.venv/bin/python tools/pmdiff.py src/heap/RHLINK.C                  # whole segment, statics included
```
