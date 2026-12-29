/* target: PM_HPSHRNKN */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: SHRINK_NODE shrinks a node and returns the freed tail to the free
   list. Entry points: SHRINK_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: SHRINK_NODE cuts a node down to request bytes; the tail becomes
   a free node right after it and is put on the free list and coalesced.
   request_size gets the new byte size and tracked_size drops for a tracked node.
   Used by CHANGE_HEAP_NODE_MODE and RESIZE_HANDLE_BLOCK; the caller checks
   that the size really shrinks.
   Protected mode: the BCC.EXE key-range test (which chose between
   ADD_FREE_NODE + RH_COALESCE_FREE and RH_MARK_FREE_AND_MERGE) is not in the
   BCCX.OVY bytes, so the tail always takes the free-list path here.  After
   request_size the node is passed to PM_SET_NODE_LIMIT (name not known; the
   callee touches the far output block of a used node).  key, size and the
   byte counts are 32-bit, so needed and remainder are unsigned long; the
   request stays a word. */
/* Complete zero-build proposal for original resident0094:1399..1441.
   Current selected heap DS, observed node/control prefixes, no owned DATA. */
#include "RHHEAP.H"
#include "HEAPNODE.H"
extern unsigned long near pascal RH_ROUND_REQUEST(unsigned int request);
extern HeapNode near * near pascal RNEWNODE(void);
extern void near pascal RHLINK(HeapNode near *after,HeapNode near *node);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
extern void near pascal RH_COALESCE_FREE(HeapNode near *node);
extern void near pascal PM_SET_NODE_LIMIT(HeapNode near *node);

void near pascal SHRINK_NODE(HeapNode near *node,unsigned int request)
{
    unsigned long needed=RH_ROUND_REQUEST(request);
    unsigned long remainder=node->size-needed;
    HeapNode near *tail=RNEWNODE();
    tail->size=remainder;
    node->size=needed;
    tail->key=node->key+needed;
    RHLINK(node,tail);
    tail->flags=NODE_FREE;
    if(tail->next==ACTIVE_HEAP.head)
        ACTIVE_HEAP.head=tail;
    ADD_FREE_NODE(tail);
    RH_COALESCE_FREE(tail);
    node->request_size=request;
    PM_SET_NODE_LIMIT(node);
    if(node->flags&NODE_RECLAIMABLE)
        ACTIVE_HEAP.tracked_size-=remainder;
}
