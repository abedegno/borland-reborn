/* target: TL_HPRCLSPC */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: RECLAIM_FOR_SPACE walks the nodes, giving up reclaimable ones
   until the needed space is free. Entry points: RECLAIM_FOR_SPACE. */
/* Overview: the heap's last step before an allocation fails: reclaim
   blocks (move them to another bank or discard them, RH_RECLAIM_NODE) until
   the heap's free_size reaches the amount needed.  Nodes that are free,
   fixed or locked (flags 4, 8, 10h, 8000h) are never taken.  Reclaiming a
   node may free and merge descriptors, so after each attempt the walk checks
   whether the node was released (previous 0) and steps on from a live one. */
/* TLINKX image 0D5CB..0D650, RECLAIM_FOR_SPACE: walks the node chain from
   first to stop, then once more from restart to stop.  Returns 0 once enough
   space is free, else 1000h.
   This is TLINK's version (no handle ring: no ring-age test and no last ring
   walk, which BCCX's has; free_size read directly, not RH_AVAILABLE_SPACE),
   built for protected mode as BCCX's: needed and free_size are 32-bit (a
   dx:ax compare, ret 0Ah), 186 code (-1: leave).  No inline asm, so no -B. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
extern unsigned int near pascal RH_RECLAIM_NODE(HeapNode near *node);
extern unsigned int near pascal RH_AVAILABLE_SPACE(void);

unsigned int near pascal RECLAIM_FOR_SPACE(unsigned long needed,HeapNode near *first,
    HeapNode near *restart,HeapNode near *stop)
{
    HeapNode near *node;
    unsigned char first_round;
    first_round=1;
    node=first;
    for(;;) {
        do {
            if(!(node->flags&(NODE_FIXED|NODE_FREE|NODE_LOCKED))) {
                if(!RH_RECLAIM_NODE(node) && ACTIVE_HEAP.free_size>=needed)
                    return 0;
                if(!node->previous) {
                    while(!node->previous) node=node->next;
                    node=node->previous;
                }
            }
        } while((node=node->next)!=stop);
        if(first_round==0) break;
        node=restart;
        first_round=0;
    }
    return 0x1000;
}
