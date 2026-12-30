/* target: CODE_2_RH0DCB */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: RH_RECLAIM_NODE decides whether a node can be given up to make
   room, moving it to another bank (flag NODE_MAY_MOVE_OUT) or discarding it (flag NODE_DISCARDABLE). Entry points:
   RH_RECLAIM_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: one step of reclaiming bank-0 space (called by
   RECLAIM_FOR_SPACE in HPRCLSPC.C).  A node flagged NODE_MAY_MOVE_OUT is first moved to
   another bank (MOVE_NODE_OUT); failing that, a node flagged NODE_DISCARDABLE is
   discarded (DISCARD_NODE); see HPEVICT.C.  Nodes flagged 400h (probably
   overlay code) are spared while such nodes use less than their reserve
   overlay_reserve (bank_flags & 40h, set by RH_AVAILABLE_SPACE) unless the allocation
   may use the reserve (bank_flags & 1).  Returns 0 when the node was given up,
   else 1002h. */
#include "RHHEAP.H"
#include "HEAPNODE.H"
extern unsigned int near pascal MOVE_NODE_OUT(HeapNode near *node);
extern unsigned int near pascal DISCARD_NODE(HeapNode near *node);
unsigned int near pascal RH_RECLAIM_NODE(HeapNode near *node)   /* Tries to give up node by moving it to another bank or discarding it; returns 0 on success, else 1002h. */
{
    if((ACTIVE_HEAP.bank_flags&0x40) && (node->flags&NODE_OVERLAY)
       && !(ACTIVE_HEAP.bank_flags&1))
        return 0x1002;
    if((node->flags&NODE_MAY_MOVE_OUT) && !MOVE_NODE_OUT(node))
        return 0;
    if((node->flags&NODE_DISCARDABLE) && !DISCARD_NODE(node))
        return 0;
    return 0x1002;
}
