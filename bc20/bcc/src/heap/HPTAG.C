/* target: CODE_2_RH0C40 */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: TAG_NODE marks a node as tagged, adds its size to the tagged total
   and tells its bank. Entry points: TAG_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: TAG_NODE puts a block on probation in the handle ring (see
   HPRING.C), called from RING_PUSH_NODE and RING_ADVANCE_CURSOR.  Locked
   nodes (8000h) are skipped.  A 400h node (probably overlay code) is first
   reported to its callback (operation 6).  The node is flagged 800h, its
   size added to tagged_size, and its handle switched to the descriptor-index
   form (RH_UPDATE_NODE_ADDRESS mode 2), probably so that the next use of
   the block goes through the heap.  UNTAG_NODE (HPUNTAG.C) undoes it. */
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
void near pascal TAG_NODE(HeapNode near *node)   /* Puts node on probation: flags it 800h, adds it to tagged_size and switches its handle form. */
{
    if(node->flags&NODE_LOCKED)
        return;
    if(node->flags&NODE_OVERLAY)
        CALL_NODE_CALLBACK(node,NODE_TAG,
#ifdef TC101
            ((struct HeapOutputNodeView near *)node)->output,0);
#else
            MK_FP((unsigned int)node->next_free,
                  (unsigned int)node->previous_free),0);
#endif
    ACTIVE_HEAP.tagged_size+=node->size;
    node->flags|=NODE_TAGGED;
    RH_UPDATE_NODE_ADDRESS(node,2);
}
