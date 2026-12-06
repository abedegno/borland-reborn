/* target: PM_HPRESIZH */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Protected mode: the same C as BCC.EXE's HPRESIZH.C, built with -1 (186 code) against
   the protected-mode node and control layout in RHHEAP.H. */
/* Role: far-memory heap: RESIZE_HANDLE_BLOCK changes the size of the block behind a handle.
   Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: shrinks the block behind a handle word to request bytes
   (SHRINK_NODE) when that changes its size in units, and moves overlay_size (the
   total of 400h nodes, probably overlay code) by the difference; the
   unsigned difference is negative when shrinking.  SHRINK_NODE assumes the
   new size is smaller, so callers probably only shrink.  Keeps the caller's
   DS.
   Protected mode: the node size and RH_ROUND_REQUEST's result are 32-bit, so
   the difference is an unsigned long and overlay_size is added as a long.  The
   handle's bank selector comes from HEAP_DESCRIPTOR_SEGMENTS, as in
   BCC_POOL_RESOLVE_WORD's callers. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int near pascal BCC_POOL_RESOLVE_WORD(unsigned int handle,
    unsigned int far *offset);
extern unsigned long near pascal RH_ROUND_REQUEST(unsigned int request);
extern void near pascal SHRINK_NODE(HeapNode near *node,unsigned int request);

static void near pascal RESIZE_HANDLE_BLOCK(unsigned int far *handle,unsigned int request)
{
    unsigned int node_offset;
    unsigned long difference;
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[
        BCC_POOL_RESOLVE_WORD(*handle,(unsigned int far *)&node_offset)];
    difference=RH_ROUND_REQUEST(request)-
        ((HeapNode near *)node_offset)->size;
    if(difference) {
        SHRINK_NODE((HeapNode near *)node_offset,request);
        ACTIVE_HEAP.overlay_size+=difference;
    }
    asm pop ds;
}
