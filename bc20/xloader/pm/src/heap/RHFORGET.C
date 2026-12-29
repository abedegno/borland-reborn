/* target: PM_RHFORGET */
/* opts: -mm -G -O -Z -p -r- -B -1 */
/* Role: far-memory heap: RH_FORGET_NODE_SPACE gives a bank-0 node's space back when the node
   stops being a bank-0 block (its contents were moved or discarded). Entry point:
   RH_FORGET_NODE_SPACE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the last step of letting go of a bank-0 node (see HPEVICT.C and HEAPMAIN.C's
   overview for flags and banks).  The node's tracked totals are taken off (its count in the
   program's TRACKED_NODES word and its size in tracked_size) when bank_flags has 4 set and the
   node is flagged 20h or 40h.  A node flagged 2000h has a copy in another bank: the copy's
   bank (bank_bits>>3) is told to drop it (CALL_BANK_HOOK operation 1, with the handle held
   at +18h).  A node flagged NODE_IN_RING is taken out of the handle ring (RING_REMOVE_NODE).  Then
   the node joins the free list and merges with its free neighbours.  The return value is 0.
   Protected mode: there is no real-mode counterpart in bcc/src; the flags and the bank
   handle follow MOVE_NODE_OUT's layout (RHHEAP.H). */

#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"

/* from HPEVICT.C and the other heap sources: */
extern unsigned int near cdecl CALL_BANK_HOOK(unsigned int bank,unsigned int operation,...);
extern void near pascal RING_REMOVE_NODE(HeapNode near *node);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
extern void near pascal RH_COALESCE_FREE(HeapNode near *node);
/* the program's word counting tracked nodes, at DS:06DCh (see RHHEAP.H) */
extern unsigned int near TRACKED_NODES;
#define TRACKED_SIZE (ACTIVE_HEAP.tracked_size)

unsigned int near pascal RH_FORGET_NODE_SPACE(HeapNode near *node)
{
    if((ACTIVE_HEAP.bank_flags&4) && (node->flags&NODE_RECLAIMABLE)) {
        _ES=ACTIVE_HEAP.program_segment;
        asm dec word ptr es:TRACKED_NODES;
        TRACKED_SIZE-=node->size;
    }
    if(node->flags&NODE_HAS_COPY)
        CALL_BANK_HOOK(node->bank_bits>>3,BANK_RELEASE_NODE,((struct HeapReleaseNode near *)node)->bank_handle);
    if(node->flags&NODE_IN_RING) RING_REMOVE_NODE(node);
    ADD_FREE_NODE(node);
    RH_COALESCE_FREE(node);
    return 0;
}
