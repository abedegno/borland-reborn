/* target: PM_HPRCLNOD */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: RH_RECLAIM_NODE decides whether a node can be given up to make
   room, moving it to another bank (flag NODE_MAY_MOVE_OUT) or discarding it (flag NODE_DISCARDABLE). Entry points:
   RH_RECLAIM_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: one step of reclaiming bank-0 space (called by
   RECLAIM_FOR_SPACE in HPRCLSPC.C).  In protected mode, when bank_flags has
   8 set, the node is first tried with MOVE_NODE_OUT and the call returns 0
   at once if that moved it (the flag test below is then skipped).  A node
   flagged NODE_MAY_MOVE_OUT is moved to another bank (MOVE_NODE_OUT); failing that, a
   node flagged NODE_DISCARDABLE is discarded (DISCARD_NODE); see HPEVICT.C.  Nodes flagged 400h (probably
   overlay code) are spared while such nodes use less than their reserve
   overlay_reserve (bank_flags & 40h, set by RH_AVAILABLE_SPACE) unless the allocation
   may use the reserve (bank_flags & 1).  Returns 0 when the node was given up,
   else 1002h. */
/* Protected-mode difference: the bank_flags & 8 test at the top is not in
   BCC.EXE's source (the bit's meaning is not yet recorded; its call goes
   to the same MOVE_NODE_OUT as the 20h test in BCCX.OVY); the other
   tests are the real-mode ones.  The -1 switch (186 code) is the
   protected-mode setting for this heap; it does not change these bytes. */
#include "RHHEAP.H"
#include "HEAPNODE.H"
extern unsigned int near pascal MOVE_NODE_OUT(HeapNode near *node);
extern unsigned int near pascal DISCARD_NODE(HeapNode near *node);
unsigned int near pascal RH_RECLAIM_NODE(HeapNode near *node)
{
    if((ACTIVE_HEAP.bank_flags&8) && !MOVE_NODE_OUT(node))
        return 0;
    if((ACTIVE_HEAP.bank_flags&0x40) && (node->flags&NODE_OVERLAY)
       && !(ACTIVE_HEAP.bank_flags&1))
        return 0x1002;
    if((node->flags&NODE_MAY_MOVE_OUT) && !MOVE_NODE_OUT(node))
        return 0;
    if((node->flags&NODE_DISCARDABLE) && !DISCARD_NODE(node))
        return 0;
    return 0x1002;
}
