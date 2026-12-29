/* target: TL_HPALLOC */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: HEAP_ALLOC_NODE allocates a node: rounds the request, reclaims or
   extends space, first fit on the free list, then the request bank. Entry points:
   HEAP_ALLOC_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: HEAP_ALLOC_NODE, the general allocator of the active bank: it
   returns a used node of at least request bytes in the movable area, or 0
   (see HEAPMAIN.C's overview for banks and nodes).  It is every bank's
   allocate_node, and is called directly for bank 0 by HEAP_ALLOC_HANDLE,
   POOL_INIT, ALLOC_BANK0_NODE and RESIZE_NODE.  Steps: round the request to
   units; make sure there is enough free space (bank 0, bank_flags & 4: reclaim
   other blocks with RECLAIM_FOR_SPACE; other banks just fail); try the
   free cursor (the largest free node seen), then first fit on the free list
   (remembering the largest node passed as the new cursor), then the bank's
   hook at +2Ah, which compacts free space; cut the node found (RHSLICE),
   record the byte size in request_size and move the roving cursor past it
   (RHSETCUR).
   TLINKX.OVY build: TLINK.EXE's logic (free_size tested directly, no swap
   file growth) with BCCX.OVY's protected-mode types: the sizes are 32-bit
   (free_size, node size and the rounded request), so the free-space tests
   compare long values; the request argument itself stays a 16-bit word.
   BCCX's version asks RH_AVAILABLE_SPACE in bank 0 and grows a swap bank
   by 64K (SWAP_EXTEND_FILE/EXTEND_HEAP); neither is in TLINKX. */
/* Complete zero-build proposal; no codegen/match/admission claim.
   Original native PUBLIC HEAP_ALLOC_NODE = resident0094:110A.
   Selected heap DS, near links and domain-qualified request26 contract. */
#include "RHALLOC.H"
extern unsigned long near pascal RH_ROUND_REQUEST(unsigned int request);
extern unsigned int near pascal RECLAIM_FOR_SPACE(unsigned long needed,
    HeapNode near *first,HeapNode near *restart,HeapNode near *stop);
extern HeapNode near * near pascal RHSLICE(HeapNode near *node,
    unsigned long size,unsigned char mode);
extern void near pascal RHSETCUR(HeapNode near *node);
/* Protected-mode request bank view: the slot at +2Ah (ACTIVE_HEAP.find_free_node,
   the bank's compaction hook in the real-mode sources) is called here with
   the 32-bit request and returns the node. The shared RHALLOC.H view puts
   its allocate slot at +26h with a 16-bit request, so this file keeps a
   local view of the +2Ah slot. */
typedef HeapNode near * (near pascal *HeapAllocateLong)(unsigned long request);
struct HeapAllocateBankView {
    unsigned char preceding_control[0x2a];
    HeapAllocateLong allocate2a;
};
#define HPALLOC_BANK ((struct HeapAllocateBankView near *)&ACTIVE_HEAP)
HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request)
{
    HeapNode near *node=0;
    unsigned long needed=RH_ROUND_REQUEST(request);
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
    if((node=HPALLOC_BANK->allocate2a(needed))) {
        RHSLICE(node,needed,0);
        goto allocated;
    }
    return 0;
allocated:
    node->request_size=request;
    RHSETCUR(node);
    return node;
}
