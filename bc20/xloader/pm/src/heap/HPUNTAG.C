/* target: PM_HPUNTAG */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: UNTAG_NODE clears a node's tagged flag and tells its bank. Entry
   points: UNTAG_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: UNTAG_NODE takes a block off probation (see HPRING.C and
   TAG_NODE in HPTAG.C): when flagged 800h, it clears the flag, gives the
   owner the segment form of the handle again (RH_UPDATE_NODE_ADDRESS mode
   4), tests for a NODE_OVERLAY node (real mode reports it to its callback,
   operation 7; protected mode does not) and takes the size out of
   tagged_size (32-bit in protected mode).  Called by RING_PUSH_NODE and before a node is
   re-filed as newest (MOVE_NODE_TO_RING_HEAD, CHANGE_HEAP_NODE_MODE,
   ADOPT_EXTERNAL_REGIONS). */
#include <dos.h>
#include "RHHEAP.H"
#include "HEAPNODE.H"
extern unsigned int near pascal CALL_NODE_CALLBACK(HeapNode near *node,
    unsigned int operation,void far *metadata,unsigned int option);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
void near pascal UNTAG_NODE(HeapNode near *node)
{
    if(node->flags&NODE_TAGGED) {
        node->flags&=~NODE_TAGGED;
        RH_UPDATE_NODE_ADDRESS(node,4);
        if(node->flags&NODE_OVERLAY) {
            /* real mode reports the node to its callback here
               (CALL_NODE_CALLBACK operation 7); the protected-mode build
               has the call compiled out and keeps only the test */
        }
        ACTIVE_HEAP.tagged_size-=node->size;
    }
}
