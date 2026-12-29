/* target: HPRCLNOD */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p -zCCODE2 */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/HPRCLNOD.C, with "CPP.EXE:" at the differences; compiled by Turbo C 2.01 (see CPPHEAP.H). */
/* Role: far-memory heap: RH_RECLAIM_NODE decides whether a node can be given up to make
   room, moving it to another bank (flag NODE_MAY_MOVE_OUT) or discarding it (flag NODE_DISCARDABLE). Entry points:
   RH_RECLAIM_NODE. */
/* Overview: one step of reclaiming bank-0 space (called by
   RECLAIM_FOR_SPACE in HPRCLSPC.C).  A node flagged NODE_MAY_MOVE_OUT is first moved to
   another bank (MOVE_NODE_OUT); failing that, a node flagged NODE_DISCARDABLE is
   discarded (DISCARD_NODE); see HPEVICT.C.  Returns 0 when the node was
   given up, else 1002h.  (BCC.EXE's version first spares overlay-code nodes,
   flag 400h, within their reserve; CPP.EXE has no overlays.) */
#include "CPPHEAP.H"
#include "HEAPNODE.H"
extern unsigned int near pascal MOVE_NODE_OUT(HeapNode near *node);
extern unsigned int near pascal DISCARD_NODE(HeapNode near *node);
unsigned int near pascal RH_RECLAIM_NODE(HeapNode near *node)   /* Tries to give up a node to make room, moving it to another bank (flag NODE_MAY_MOVE_OUT) or discarding it (flag NODE_DISCARDABLE), and returns 0 on success, else 1002h. */
{
    /* CPP.EXE: no test of the overlay-code reserve (ACTIVE_HEAP.bank_flags
       and flag NODE_OVERLAY); CPP.EXE's code starts with the flag 20h test. */
    if((node->flags&NODE_MAY_MOVE_OUT) && !MOVE_NODE_OUT(node))
        return 0;
    if((node->flags&NODE_DISCARDABLE) && !DISCARD_NODE(node))
        return 0;
    return 0x1002;
}
