/* target: CODE_2_RH1A2F */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -B -k */
/* Role: far-memory heap: shrinks the heap to a given size (SHRINK_HEAP_TO). Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: far entry that lowers the top of bank 0 by up to limit
   paragraphs, probably before TASM or TLINK is run (no C caller names it),
   so that DOS memory can be given back; GROW_HEAP_TO undoes it.  The
   current top is saved in HEAP_SAVED_TOP_KEY (a program-DS word, written
   through ES).  Only when no block is fixed at the high end: blocks are
   reclaimed if needed, free space
   is gathered at the top, and the top free node is cut down (at least one
   paragraph is kept).  Returns the new top paragraph. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
/* The option word in DGROUP. It is reached through ES, because DS is the bank here. */
extern unsigned int near pascal RH_AVAILABLE_SPACE(void);
extern unsigned int near pascal RECLAIM_FOR_SPACE(unsigned int needed,
    HeapNode near *first,HeapNode near *restart,HeapNode near *stop);
extern HeapNode near * near pascal GATHER_FREE_AT_HIGH_END(unsigned int needed,
    HeapNode near *stop,HeapNode near *start);
/* Lowers the top of bank 0 by up to limit paragraphs; returns the new top paragraph. */
unsigned int HEAP_ENTRY SHRINK_HEAP_TO(unsigned int limit)
{
#ifdef TC101
    register HeapNode near *node;
    volatile unsigned int amount=limit;     /* not in a register */
#else
    HeapNode near *node;
    unsigned int amount=limit;
#endif
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    _ES=ACTIVE_HEAP.program_segment;
#ifdef TC101
    _AX=ACTIVE_HEAP.chain_tail->key;
    asm mov word ptr es:[offset DGROUP:HEAP_SAVED_TOP_KEY],ax;
#else
    *(unsigned int _es *)(unsigned int)&HEAP_SAVED_TOP_KEY=
        ACTIVE_HEAP.chain_tail->key;
#endif
    if(ACTIVE_HEAP.end==ACTIVE_HEAP.chain_tail) {
        if(RH_AVAILABLE_SPACE()<amount &&
           RECLAIM_FOR_SPACE(amount,ACTIVE_HEAP.current,ACTIVE_HEAP.head,ACTIVE_HEAP.end))
            amount=RH_AVAILABLE_SPACE();
        GATHER_FREE_AT_HIGH_END(amount,ACTIVE_HEAP.head,ACTIVE_HEAP.end);
        node=ACTIVE_HEAP.chain_tail->previous;
        if(node->flags&NODE_FREE) {
            if(node->size<=amount)
                amount=node->size-1;
            ACTIVE_HEAP.free_size-=amount;
            node->size-=amount;
            ACTIVE_HEAP.chain_tail->key=
                node->key+node->size;
            ACTIVE_HEAP.leading_fields[1]=
                ACTIVE_HEAP.chain_tail->key-
                ACTIVE_HEAP.leading_fields[0];
        }
    }
    return ACTIVE_HEAP.leading_fields[0]+ACTIVE_HEAP.leading_fields[1];
}
