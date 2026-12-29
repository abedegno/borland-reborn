/* target: H_HPALLOC */
/* opts: -mm -G -O -Z -p -r- -zCCODE2 */
/* Role: far-memory heap: HEAP_ALLOC_NODE allocates a node: rounds the request, reclaims or
   extends space, first fit on the free list, then the request bank. Entry points:
   HEAP_ALLOC_NODE. */
/* Overview: HEAP_ALLOC_NODE, the general allocator of the active bank: it
   returns a used node of at least request bytes in the movable area, or 0
   (see HEAPMAIN.C's overview for banks and nodes).  It is every bank's
   allocate_node, and is called directly for bank 0 by HEAP_ALLOC_HANDLE,
   POOL_INIT, ALLOC_BANK0_NODE and RESIZE_NODE.  Steps: round the request to
   units; make sure there is enough free space (bank 0, bank_flags & 4: reclaim
   other blocks with RECLAIM_FOR_SPACE (BCC's version also grows a swap file here; TLINK's has none); grow the
   file by 64K when SWAP_GROW_FILE_ALLOWED; other banks just fail); try the
   free cursor (the largest free node seen), then first fit on the free list
   (remembering the largest node passed as the new cursor), then the bank's
   find_free_node, which compacts free space; cut the node found (RHSLICE), record
   the byte size in request_size and move the roving cursor past it (RHSETCUR). */
/* Complete zero-build proposal; no codegen/match/admission claim.
   Original native PUBLIC HEAP_ALLOC_NODE = resident0094:110A.
   Selected heap DS, near links and domain-qualified request26 contract. */
#include "RHALLOC.H"
extern unsigned int near pascal RH_ROUND_REQUEST(unsigned int request);
extern unsigned int near pascal RECLAIM_FOR_SPACE(unsigned int needed,
    HeapNode near *first,HeapNode near *restart,HeapNode near *stop);
extern HeapNode near * near pascal RHSLICE(HeapNode near *node,
    unsigned int size,unsigned char mode);
extern void near pascal RHSETCUR(HeapNode near *node);
/* Main-program DGROUP byte, independent of selected heap DS.
   Neutral new identity; original MZ SEGMENT16 field proves paragraph0DEF. */
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request)
{
    HeapNode near *node=0;
    unsigned int needed=RH_ROUND_REQUEST(request);
    if(ACTIVE_HEAP.bank_flags&4) {
        if(ACTIVE_HEAP.free_size<needed &&
           RECLAIM_FOR_SPACE(needed,ACTIVE_HEAP.current,ACTIVE_HEAP.head,
                  ACTIVE_HEAP.end))
            return 0;
    } else if(ACTIVE_HEAP.free_size<needed)
        return 0;
    node=ACTIVE_HEAP.free_cursor;
    if(node->size>=needed) {
        RHSLICE(node,needed,0);
        goto allocated;
    }
    for(node=ACTIVE_HEAP.free_head->next_free;
        node!=ACTIVE_HEAP.free_head;node=node->next_free) {
        if(node->size>=needed) {
            RHSLICE(node,needed,0);
            goto allocated;
        }
        if(node->size>ACTIVE_HEAP.free_cursor->size)
            ACTIVE_HEAP.free_cursor=node;
    }
    if((node=HEAP_REQUEST_BANK->request26.allocate(needed))) {
        RHSLICE(node,needed,0);
        goto allocated;
    }
    return 0;
allocated:
    node->request_size=request;
    RHSETCUR(node);
    return node;
}
