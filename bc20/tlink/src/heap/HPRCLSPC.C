/* target: H_HPRCLSPC */
/* opts: -mm -G -O -Z -p -r- -B -zCCODE2 */
/* Role: far-memory heap: RECLAIM_FOR_SPACE walks the nodes, giving up reclaimable ones
   until the needed space is free. Entry points: RECLAIM_FOR_SPACE. */
/* Overview: the heap's last step before an allocation fails: reclaim
   blocks (move them to another bank or discard them, RH_RECLAIM_NODE) until
   RH_AVAILABLE_SPACE reaches the amount needed.  HEAP_ALLOC_NODE, the fixed
   allocators, RESIZE_NODE, SHRINK_HEAP_TO and SET_MEMORY_LIMIT call it on
   bank 0.  Nodes that are free, fixed or locked (flags 4, 8, 10h, 8000h) are
   never taken, and in the first two walks neither are recently used nodes
   (ring entries newer than the tag cursor; see HPRING.C).  Reclaiming a node
   may free and merge descriptors, so after each attempt the walk checks
   whether the node was released (previous 0) and steps on from a live one. */
/* CODE_2:0E22..0F0A, RECLAIM_FOR_SPACE: try to reclaim nodes until RH_AVAILABLE_SPACE
   reaches needed.  It walks the node chain from first to stop, then once
   more from restart to stop, skipping nodes flagged 801Ch and nodes in the
   handle ring that are newer than the HANDLE_RING_TAG_CURSOR cursor.  Then it walks
   the whole handle ring (as HPDESC's DISCARD_OVERLAY_NODES does), skipping nodes
   flagged 8018h.  Returns 0 once enough space is free, else 1000h.

   Compiled through TASM (-B).  Inline asm does the ring-age test and the
   ring walk, because the ring is in the program's DS (through ES).
   The age test's "mov al,[bx+0Dh]" reads node->ring_slot through the BX the
   preceding C test left loaded with node, as the original does (0E43).
   Segment set-up: _ES=ACTIVE_HEAP.program_segment (0E46, 0EB8), as in HPALLOCH.
   Documented exception (pseudo-register read): _CX at 0ED2, the ring slot's
   node the asm loaded. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
extern unsigned int near pascal RH_RECLAIM_NODE(HeapNode near *node);
extern unsigned int near pascal RH_AVAILABLE_SPACE(void);

unsigned int near pascal RECLAIM_FOR_SPACE(unsigned int needed,HeapNode near *first,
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
