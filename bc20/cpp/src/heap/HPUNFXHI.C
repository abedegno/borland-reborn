/* target: HPUNFXHI */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p -B -zCCODE2 */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/HPUNFXHI.C; compiled by Turbo C 2.01 (see CPPHEAP.H). */
/* Role: far-memory heap: UNFIX_HIGH_NODE releases a node that was fixed at the high end of
   the heap. Entry points: UNFIX_HIGH_NODE. */
/* Overview: UNFIX_HIGH_NODE, the mirror of UNFIX_LOW_NODE: clears flag NODE_FIXED_HIGH;
   when the node is the innermost fixed-high block (it is end), end moves up
   past it and any free or unfixed nodes above, the free ones going on the
   free list; returns 1, else 0. */
#include "CPPHEAP.H"
#include "HEAPNODE.H"
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
unsigned int near pascal UNFIX_HIGH_NODE(HeapNode near *node)   /* Clears a node's fixed-high flag. If it was the lowest fixed-high block, moves end up past it and returns 1, else 0. */
{
    node->flags &=~NODE_FIXED_HIGH;
    if(node==ACTIVE_HEAP.end) {
        while(node!=ACTIVE_HEAP.chain_tail
            && !(node->flags&NODE_FIXED)) {
            if(node->flags&NODE_FREE)
                ADD_FREE_NODE(node);
            node=node->next;
        }
        ACTIVE_HEAP.end=node;
        return 1;
    }
    return 0;
}
