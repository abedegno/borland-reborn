/* target: TL_HPSHRNKN */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: SHRINK_NODE shrinks a node and returns the freed tail to the free
   list. Entry points: SHRINK_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: SHRINK_NODE cuts a node down to request bytes; the tail becomes
   a free node right after it and is put on the free list and coalesced.
   request_size gets the new byte size.  Used by CHANGE_HEAP_NODE_MODE and
   RESIZE_HANDLE_BLOCK; the caller checks that the size really shrinks.
   TLINKX.OVY build: BCCX.OVY's protected-mode body (32-bit key and sizes,
   needed and remainder unsigned long, no key-range test so the tail always
   takes the free-list path, PM_SET_NODE_LIMIT after request_size) without
   BCCX's tracked_size drop, which TLINK.EXE's real-mode SHRINK_NODE does
   not have either (the bytes end at the PM_SET_NODE_LIMIT call). */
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
}
