/* target: PM_HPALLOC */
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
   other blocks with RECLAIM_FOR_SPACE; a swap bank, bank_flags & 80h: grow the
   file by 64K when SWAP_GROW_FILE_ALLOWED; other banks just fail); try the
   free cursor (the largest free node seen), then first fit on the free list
   (remembering the largest node passed as the new cursor), then the bank's
   find_free_node, which compacts free space; cut the node found (RHSLICE), record
   the byte size in request_size and move the roving cursor past it (RHSETCUR).
   Protected mode: the sizes are 32-bit (free_size, node size and the
   rounded request), so the free-space tests compare long values; the
   request argument itself stays a 16-bit word. */
/* Complete zero-build proposal; no codegen/match/admission claim.
   Original native PUBLIC HEAP_ALLOC_NODE = resident0094:110A.
   Selected heap DS, near links and domain-qualified request26 contract. */
#include "RHALLOC.H"
extern unsigned long near pascal RH_ROUND_REQUEST(unsigned int request);
extern unsigned long near pascal RH_AVAILABLE_SPACE(void);
extern unsigned int near pascal RECLAIM_FOR_SPACE(unsigned long needed,
    HeapNode near *first,HeapNode near *restart,HeapNode near *stop);
extern unsigned int near pascal SWAP_EXTEND_FILE(unsigned long amount);
#ifdef BCX
extern unsigned int near pascal SWAP_PREPARE_FILE(void);
#endif
extern HeapNode near * near pascal EXTEND_HEAP(unsigned long amount);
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
/* Main-program DGROUP byte, independent of selected heap DS.
   Neutral new identity; original MZ SEGMENT16 field proves paragraph0DEF. */
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request)
{
    HeapNode near *node=0;
    unsigned long needed=RH_ROUND_REQUEST(request);
#ifdef BCX
    /* The IDE's swap file is made here, before a swap bank's first block; BCCX's
       swap routines each see to it themselves (HEAPMAIN.C). */
    if((ACTIVE_HEAP.bank_flags&0x80) && SWAP_PREPARE_FILE()) return 0;
#endif
    if(ACTIVE_HEAP.bank_flags&4) {
        if(RH_AVAILABLE_SPACE()<needed &&
           RECLAIM_FOR_SPACE(needed,ACTIVE_HEAP.current,ACTIVE_HEAP.head,
                  ACTIVE_HEAP.end))
            return 0;
    } else if(ACTIVE_HEAP.free_size<needed) {
        if((ACTIVE_HEAP.bank_flags&0x80) && SWAP_GROW_FILE_ALLOWED) {
            if(!SWAP_EXTEND_FILE(0x10000UL))
                EXTEND_HEAP(0x10000UL);
            else
                return 0;
        } else
            return 0;
    }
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
