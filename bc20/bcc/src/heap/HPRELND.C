/* target: CODE_2_RH0845 */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: RH_RELEASE_DESCRIPTOR frees a node: drops its bank copy and ring
   entry, unfixes it, and returns it to the free list. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: RH_RELEASE_DESCRIPTOR frees a used block in the active bank; it
   is every bank's default release hook (release_node) and is called directly for
   handle pages.  Despite the name it frees the block, not just the
   descriptor.  It takes the node out of the tracked totals (bank 0), releases
   the copy kept in another bank (flag NODE_HAS_COPY), clears its ring slot, releases
   a fixed-low or fixed-high fix, then puts the space on the free list and
   merges it when it lies in the movable area, or merges it outside the list
   when it lies in a fixed region.  Returns 0. */
#include "RHHEAP.H"
#include "HEAPNODE.H"
extern unsigned int near cdecl CALL_BANK_HOOK(unsigned int bank,unsigned int operation,...);
extern void near pascal RING_REMOVE_NODE(HeapNode near *node);
extern unsigned int near pascal UNFIX_NODE(HeapNode near *node);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
extern void near pascal RH_COALESCE_FREE(HeapNode near *node);
extern void near pascal RH_MARK_FREE_AND_MERGE(HeapNode near *node);
unsigned int near pascal RH_RELEASE_DESCRIPTOR(HeapNode near *node)   /* Frees a used node in the active bank (the default release hook); returns 0. */
{
#ifdef TC101
    volatile unsigned int result=1;     /* not in a register */
#else
    unsigned int result=1;
#endif
    if((ACTIVE_HEAP.bank_flags&4) && (node->flags&NODE_RECLAIMABLE)) {
        --ACTIVE_HEAP.tracked_nodes;
        ACTIVE_HEAP.tracked_size-=node->size;
    }
    if(node->flags&NODE_HAS_COPY)
        CALL_BANK_HOOK(node->bank_bits>>3,BANK_RELEASE_NODE,
                         ((struct HeapReleaseNode near *)node)->bank_handle);
    if(node->flags&NODE_IN_RING)
        RING_REMOVE_NODE(node);
    if(node->flags&NODE_FIXED)
        result=UNFIX_NODE(node);
    if(result && node->key>=ACTIVE_HEAP.head->key && node->key<ACTIVE_HEAP.end->key) {
        ADD_FREE_NODE(node);
        RH_COALESCE_FREE(node);
    } else
        RH_MARK_FREE_AND_MERGE(node);
    return 0;
}
