/* target: CODE_2_RH0C86 */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: UNTAG_NODE clears a node's tagged flag and tells its bank. Entry
   points: UNTAG_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: UNTAG_NODE takes a block off probation (see HPRING.C and
   TAG_NODE in HPTAG.C): when flagged 800h, it clears the flag, gives the
   owner the segment form of the handle again (RH_UPDATE_NODE_ADDRESS mode
   4), reports a NODE_OVERLAY node to its callback (operation 7) and takes the size
   out of tagged_size.  Called by RING_PUSH_NODE and before a node is
   re-filed as newest (MOVE_NODE_TO_RING_HEAD, CHANGE_HEAP_NODE_MODE,
   ADOPT_EXTERNAL_REGIONS). */
#include <dos.h>
#include "RHHEAP.H"
#ifdef TC101
#include "RHOUT.H"
#endif
#include "HEAPNODE.H"
extern unsigned int near pascal CALL_NODE_CALLBACK(HeapNode near *node,
    unsigned int operation,void far *metadata,unsigned int option);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
void near pascal UNTAG_NODE(HeapNode near *node)   /* Takes node off probation when tagged: clears 800h, restores its handle form and tagged_size. */
{
    if(node->flags&NODE_TAGGED) {
        node->flags&=~NODE_TAGGED;
        RH_UPDATE_NODE_ADDRESS(node,4);
        if(node->flags&NODE_OVERLAY)
            CALL_NODE_CALLBACK(node,NODE_UNTAG,
#ifdef TC101
                ((struct HeapOutputNodeView near *)node)->output,0);
#else
                MK_FP((unsigned int)node->next_free,
                      (unsigned int)node->previous_free),0);
#endif
        ACTIVE_HEAP.tagged_size-=node->size;
    }
}
