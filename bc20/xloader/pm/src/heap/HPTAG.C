/* target: PM_HPTAG */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: TAG_NODE marks a node as tagged, adds its size to the tagged total
   and tells its bank. Entry points: TAG_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: TAG_NODE puts a block on probation in the handle ring (see
   HPRING.C), called from RING_PUSH_NODE and RING_ADVANCE_CURSOR.  Locked
   nodes (8000h) are skipped.  A 400h node (probably overlay code) is first
   reported to its callback (operation 6) in real mode only; the protected-
   mode build tests the flag but makes no call.  The node is flagged 800h, its
   size added to tagged_size, and its handle switched to the descriptor-index
   form (RH_UPDATE_NODE_ADDRESS mode 2), probably so that the next use of
   the block goes through the heap.  UNTAG_NODE (HPUNTAG.C) undoes it. */
#include <dos.h>
#include "RHHEAP.H"
#include "HEAPNODE.H"
extern unsigned int near pascal CALL_NODE_CALLBACK(HeapNode near *node,
    unsigned int operation,void far *metadata,unsigned int option);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
void near pascal TAG_NODE(HeapNode near *node)
{
    if(node->flags&NODE_LOCKED)
        return;
    if(node->flags&NODE_OVERLAY) {
        /* real mode reports the node to its callback here
           (CALL_NODE_CALLBACK operation 6); the protected-mode build has the
           call compiled out and keeps only the test */
    }
    ACTIVE_HEAP.tagged_size+=node->size;
    node->flags|=NODE_TAGGED;
    RH_UPDATE_NODE_ADDRESS(node,2);
}
