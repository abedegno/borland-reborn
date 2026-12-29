/* target: TL_HPSHRINK */
/* opts: -mm -G -O -Z -p -r- -1 -B -TjNOSMART */
/* Role: far-memory heap: shrinks bank 0 to a given size (SHRINK_HEAP_TO), and
   the far entries GATHER_ALL_FREE_SPACE and SHRINK_HEAP_FULLY. */
/* Overview: SHRINK_HEAP_TO lowers the top of bank 0 by up to limit
   paragraphs so that memory can be given back; GROW_HEAP_TO undoes it.  The
   current top is saved in HEAP_SAVED_TOP (a program-DS long, written through
   ES).  Only when no block is fixed at the high end: blocks are reclaimed if
   needed, free space is gathered at the top, and the top free node is cut
   down (at least one paragraph is kept).  Returns the new top paragraph. */
/* TLINKX: TLINK's three functions (TLINK.EXE's HPSHRINK.C) with BCCX's
   protected-mode SHRINK_HEAP_TO arithmetic: the limit is multiplied to bytes
   (32-bit sizes) and the new top is converted back to paragraphs.  Unlike
   BCCX's version there is no selector check or save/restore, no bank-flag
   bit 8 around the work, and the free space is read from free_size directly
   (no RH_BANK_FREE_SPACE call).  -TjNOSMART (as TLINK.EXE's file): the
   far call from SHRINK_HEAP_FULLY to SHRINK_HEAP_TO stays a relocated
   far call; TASM's smart mode would make it push cs / call near. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
/* The saved top (program DS:0392 in TLINKX), by words: only its linked
   offset is used while the bank DS is active; the store goes through ES. */
extern unsigned int HEAP_SAVED_TOP[2];
extern unsigned int near pascal RECLAIM_FOR_SPACE(unsigned long needed,
    HeapNode near *first,HeapNode near *restart,HeapNode near *stop);
extern HeapNode near * near pascal GATHER_FREE_AT_HIGH_END(unsigned long needed,
    HeapNode near *stop,HeapNode near *start);

unsigned int far pascal _loadds SHRINK_HEAP_TO(unsigned int limit);

unsigned int far pascal _loadds GATHER_ALL_FREE_SPACE(void)
{
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    return (unsigned int)GATHER_FREE_AT_HIGH_END(0xffffffffUL,ACTIVE_HEAP.head,ACTIVE_HEAP.end);
}

/* far entry: SHRINK_HEAP_TO(FFFFh), shrink bank 0 as far as it goes;
   returns the new top paragraph. */
unsigned int far pascal _loadds SHRINK_HEAP_FULLY(void)
{
    return SHRINK_HEAP_TO(0xffffU);
}

unsigned int far pascal _loadds SHRINK_HEAP_TO(unsigned int limit)
{
    HeapNode near *node;
    unsigned long amount;
    _AX=limit;
    _DX=0x10;
    asm mul dx;
    *(unsigned int *)&amount=_AX;
    *((unsigned int *)&amount+1)=_DX;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    _ES=ACTIVE_HEAP.program_segment;
    *(unsigned int _es *)(unsigned int)&HEAP_SAVED_TOP[0]=((unsigned int near *)ACTIVE_HEAP.chain_tail)[0];
    *(unsigned int _es *)(unsigned int)&HEAP_SAVED_TOP[1]=((unsigned int near *)ACTIVE_HEAP.chain_tail)[1];
    if(ACTIVE_HEAP.end==ACTIVE_HEAP.chain_tail) {
        if(ACTIVE_HEAP.free_size<amount &&
           RECLAIM_FOR_SPACE(amount,ACTIVE_HEAP.current,ACTIVE_HEAP.head,ACTIVE_HEAP.end))
            amount=ACTIVE_HEAP.free_size;
        GATHER_FREE_AT_HIGH_END(amount,ACTIVE_HEAP.head,ACTIVE_HEAP.end);
        node=ACTIVE_HEAP.chain_tail->previous;
        if(node->flags&NODE_FREE) {
            if(node->size<=amount)
                amount=node->size-0x10;
            ACTIVE_HEAP.free_size-=amount;
            node->size-=amount;
            ACTIVE_HEAP.chain_tail->key=node->key+node->size;
            ACTIVE_HEAP.leading_fields[1]=ACTIVE_HEAP.chain_tail->key-
                ACTIVE_HEAP.leading_fields[0];
        }
    }
    /* new top in paragraphs: (base+size+15)>>4, a 32-bit sum shifted in AX:DX */
    _AX=((unsigned int *)ACTIVE_HEAP.leading_fields)[0];
    _DX=((unsigned int *)ACTIVE_HEAP.leading_fields)[1];
    asm add ax,word ptr DGROUP:ACTIVE_HEAP+4;
    asm adc dx,word ptr DGROUP:ACTIVE_HEAP+6;
    asm add ax,0Fh;
    asm adc dx,0;
    asm shr dx,1; asm rcr ax,1;
    asm shr dx,1; asm rcr ax,1;
    asm shr dx,1; asm rcr ax,1;
    asm shr dx,1; asm rcr ax,1;
    return _AX;
}
