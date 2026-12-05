/* target: TL_HPGROW */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: GROW_HEAP_TO grows bank 0 back up to a requested top
   after SHRINK_HEAP_TO. */
/* Overview: far entry that raises bank 0's top to request bytes, or to the
   top SHRINK_HEAP_TO saved (HEAP_SAVED_TOP_KEY) when request is 0, by adding
   free space with EXTEND_HEAP. */
/* TLINKX: TLINK's logic with BCCX's 32-bit keys.  Unlike BCCX's protected-mode
   version there is no selector check, no paragraph-to-byte multiply (the
   request is taken as a byte count, zero-extended) and no DS restore around
   the call; unlike TLINK.EXE the saved top is a 32-bit key.  Public, as in
   TLINK.EXE (BCCX's was static). */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
/* The 32-bit top saved by SHRINK_HEAP_TO (program DS:0392 in TLINKX; DATA.H
   has BCC's 16-bit view at another address). */
extern unsigned long HEAP_SAVED_TOP;
extern HeapNode near * near pascal EXTEND_HEAP(unsigned long amount);

void far pascal _loadds GROW_HEAP_TO(unsigned int request)
{
    unsigned long limit=request;
    if(!limit)
        limit=HEAP_SAVED_TOP;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    if(ACTIVE_HEAP.chain_tail->key<limit)
        EXTEND_HEAP(limit-ACTIVE_HEAP.chain_tail->key);
}
