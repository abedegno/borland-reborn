/* target: HPUNFXLO */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p -B -zCCODE2 */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/HPUNFXLO.C; compiled by Turbo C 2.01 (see CPPHEAP.H). */
/* Role: far-memory heap: UNFIX_LOW_NODE releases a node that was fixed at the low end of
   the heap. Entry points: UNFIX_LOW_NODE. */
/* Overview: UNFIX_LOW_NODE clears a node's fixed-low flag (8).  When the
   node is the innermost fixed-low block (its next is head), head moves down
   over it and over any free or unfixed nodes below it, up to the next fixed
   block or chain_head, and the free ones go on the free list; returns 1.
   Otherwise the node stays where it is inside the fixed region; returns 0. */
#include "CPPHEAP.H"
#include "HEAPNODE.H"
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
unsigned int near pascal UNFIX_LOW_NODE(HeapNode near *node)   /* Clears a node's fixed-low flag. If it was the highest fixed-low block, moves head down past it and returns 1, else 0. */
{
    node->flags &=~NODE_FIXED_LOW;
    if(node->next==ACTIVE_HEAP.head) {
        while(node!=ACTIVE_HEAP.chain_head
            && !(node->flags &NODE_FIXED)) {
            if(node->flags &NODE_FREE)
                ADD_FREE_NODE(node);
            node=node->previous;
        }
        ACTIVE_HEAP.head=node->next;
        return 1;
    }
    return 0;
}
