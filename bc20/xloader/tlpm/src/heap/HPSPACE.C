/* target: TL_HPSPACE */
/* opts: -mm -G -O -Z -p -r- -zCCODE2 */
/* Role: far-memory heap: HEAP_SPACE_BELOW_LIMIT returns the heap space still available
   below the limit. Entry points: HEAP_SPACE_BELOW_LIMIT. */
/* Overview: far entry: the free bytes of bank 0, i.e. bank 0's 32-bit
   ACTIVE_HEAP.free_size (+1Ch) read with DS set to HEAP_DESCRIPTOR_SEGMENTS[0].
   TLINK.EXE's real-mode version converted the 16-bit paragraph count to
   bytes with inline asm (rol 4, split into DX:AX) and fell off the end;
   in protected mode free_size is already a 32-bit byte count, so TLINKX's
   is a plain C return (no asm, no -B).  BCCX.OVY has no counterpart file. */
#include "RHHEAP.H"
#include "DATA.H"

long far pascal _loadds HEAP_SPACE_BELOW_LIMIT(void)
{
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    return ACTIVE_HEAP.free_size;
}
