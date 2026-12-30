/* target: CODE_2_RG2A6 */
/* opts: -mm -G -O -Z -p -r- -B */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -B */
/* Role: far-memory heap: moves a node's contents out to another bank (MOVE_NODE_OUT) or to
   bank 5 (DISCARD_NODE) and frees its place; clears ring entries. Entry points:
   MOVE_NODE_OUT, DISCARD_NODE, RING_REMOVE_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: eviction, the way the heap frees conventional memory (bank 0)
   when an allocation does not fit (see HEAPMAIN.C's overview for banks,
   nodes, handles and flags).  RH_RECLAIM_NODE (HPRCLNOD.C) picks one of the
   two routines here by the node's flags.  A node flagged NODE_MAY_MOVE_OUT is moved: its
   contents are written into another bank (EMS, extended memory or a swap
   file) and its descriptor goes with it, flagged NODE_MOVED_OUT.  A node flagged 40h
   is discarded: only its descriptor is kept, in bank 5, flagged 100h, and
   its callback (callback_index, through CALL_NODE_CALLBACK) is told so it can rebuild
   the contents later.  Either way the bank-0 space becomes free and the
   owner's handle is switched to the descriptor-index form; a later
   CHANGE_HEAP_NODE_MODE on the block brings it back into bank 0.
   Both keep the tracked totals (tracked_nodes, tracked_size: reclaimable
   nodes) and the tagged total (tagged_size) in step: when less than a
   quarter of the tracked size is tagged, RING_ADVANCE_CURSOR tags one more
   ring entry.  NODE_METADATA rebuilds a node's output pointer from its two
   words at +0Eh. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
struct HeapItem;
extern unsigned int far HEAP_PROGRAM_DS;
extern HeapNode near *HANDLE_RING_NODES[];
extern unsigned int near cdecl CALL_BANK_HOOK(unsigned int bank,unsigned int operation,...);
extern unsigned int near pascal CALL_NODE_CALLBACK(HeapNode near *node,
    unsigned int operation,void far *metadata,unsigned int option);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
extern HeapNode near * near pascal RH_COPY_DESCRIPTOR(unsigned int source_bank,
    unsigned int target_bank,HeapNode near *source,HeapNode near *target);
extern void near pascal RING_ADVANCE_CURSOR(void);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
extern void near pascal RH_COALESCE_FREE(HeapNode near *node);
extern void near pascal RH_MARK_FREE_AND_MERGE(HeapNode near *node);
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);
extern unsigned int near pascal RH_RELEASE_DESCRIPTOR(HeapNode near *node);
extern unsigned int near pascal OVR_IMAGE_SIZE(void far *metadata);
#ifdef TC101
#include "RHOUT.H"
#define NODE_METADATA(n) (((struct HeapOutputNodeView near *)(n))->output)
/* 1.01 was compiled with only the declared register variables in SI and DI, which Turbo C 2.0 has
   no switch for.  Taking a variable's address gives no code and keeps it on the stack. */
#define ON_STACK(v) (void)&v
#else
#define ON_STACK(v)
#define NODE_METADATA(n) MK_FP((unsigned int)(n)->next_free,(unsigned int)(n)->previous_free)
#endif

void near pascal RING_REMOVE_NODE(HeapNode near *node);

/* Move a bank-0 node out to another bank.  When the node already has a
   valid copy there (flag NODE_HAS_COPY) that copy is reused and only the callback
   is told (operation 4).  Otherwise banks 4 down to (flags & 3) + 1 are
   tried: allocate a copy of request_size bytes there (operation 0), tell the
   callback, write the contents in (operation 2).  Then the bank-0 node is
   freed and the copy takes over the descriptor data and the handle (index
   form).  Returns 0, or 1000h when no bank had room.  DS is bank 0 on
   return. */
unsigned int near pascal MOVE_NODE_OUT(HeapNode near *node)
{
    int bank;
    int low;
    HeapNode near *copy;
    ON_STACK(bank);
    ON_STACK(low);
    if(node->flags&NODE_HAS_COPY) {
        low=0;
        bank=node->bank_bits>>3;
        copy=(HeapNode near *)((struct HeapReleaseNode near *)node)->bank_handle;
        CALL_NODE_CALLBACK(node,NODE_MOVE_OUT,NODE_METADATA(node),node->flags&NODE_OVERLAY);
    } else {
        low=(node->flags&NODE_BANK_BITS)+1;
        for(bank=DISCARD_BANK-1;bank>=low;bank--) {
            if((copy=(HeapNode near *)CALL_BANK_HOOK(bank,BANK_NEW_NODE,node->request_size))!=0) {
                if(node->callback_index) {
                    RH_UPDATE_NODE_ADDRESS(node,4);
                    CALL_NODE_CALLBACK(node,NODE_MOVE_OUT,NODE_METADATA(node),node->flags&NODE_OVERLAY);
                    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
                    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
                }
                CALL_BANK_HOOK(bank,BANK_WRITE_NODE,copy,node->key);
                break;
            }
        }
        if(bank<low) goto fail;
    }
    if(node->flags&NODE_RECLAIMABLE) {
        --ACTIVE_HEAP.tracked_nodes;
        ACTIVE_HEAP.tracked_size-=node->size;
    }
    if((ACTIVE_HEAP.tracked_size>>2)>ACTIVE_HEAP.tagged_size) RING_ADVANCE_CURSOR();
    if(node->flags&NODE_IN_RING) RING_REMOVE_NODE(node);
    RH_COPY_DESCRIPTOR(0,bank,node,copy);
    if(node->flags&NODE_OVERLAY) ACTIVE_HEAP.overlay_size-=node->size;
    if(node->key>=ACTIVE_HEAP.head->key && node->key<ACTIVE_HEAP.end->key) {
        ADD_FREE_NODE(node);
        RH_COALESCE_FREE(node);
    } else
        RH_MARK_FREE_AND_MERGE(node);
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    asm mov bx,bank;
    asm shl bx,1;
    asm mov ds,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS[bx];
    copy->bank_bits=ACTIVE_HEAP.bank_number;
    copy->flags&=~NODE_HAS_COPY;
    copy->flags|=NODE_MOVED_OUT;
    RH_UPDATE_NODE_ADDRESS(copy,2);
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    return 0;
fail:
    return 0x1000;
}

/* Discard a bank-0 node.  Any copy in another bank is released and the
   callback is asked first (operation 1).  If it returns 0, the descriptor is
   moved to a new bank-5 node (flag NODE_DISCARDED; for a NODE_OVERLAY node request_size becomes the
   overlay image size, OVR_IMAGE_SIZE) and the bank-0 space freed; 1000h is
   returned when bank 5 has no descriptor.  If the callback returns nonzero,
   the block is dropped for good: its handle is freed or cleared and the
   node released.  Returns 0 on success. */
unsigned int near pascal DISCARD_NODE(HeapNode near *node)
{
    HeapNode near *copy;
    unsigned int result;
    ON_STACK(result);
    result=0;
    RH_UPDATE_NODE_ADDRESS(node,4);
    if(node->flags&NODE_HAS_COPY) {
        CALL_BANK_HOOK(node->bank_bits>>3,BANK_RELEASE_NODE,
            ((struct HeapReleaseNode near *)node)->bank_handle);
        node->flags&=~NODE_HAS_COPY;
    }
    if((ACTIVE_HEAP.tracked_size>>2)>ACTIVE_HEAP.tagged_size) RING_ADVANCE_CURSOR();
    if(node->callback_index) result=CALL_NODE_CALLBACK(node,NODE_DISCARD,NODE_METADATA(node),0);
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    if(result==0) {
        if((copy=(HeapNode near *)CALL_BANK_HOOK(DISCARD_BANK,BANK_NEW_NODE,node->request_size))!=0) {
            if(node->flags&NODE_IN_RING) RING_REMOVE_NODE(node);
            RH_COPY_DESCRIPTOR(0,5,node,copy);
            if(node->flags&NODE_OVERLAY) ACTIVE_HEAP.overlay_size-=node->size;
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[DISCARD_BANK];
            copy->flags|=NODE_DISCARDED;
            copy->bank_bits=ACTIVE_HEAP.bank_number;
            if(copy->flags&NODE_OVERLAY) copy->request_size=OVR_IMAGE_SIZE(NODE_METADATA(copy));
            RH_UPDATE_NODE_ADDRESS(copy,2);
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
            if(node->flags&NODE_RECLAIMABLE) {
                --ACTIVE_HEAP.tracked_nodes;
                ACTIVE_HEAP.tracked_size-=node->size;
            }
            if(node->key>=ACTIVE_HEAP.head->key && node->key<ACTIVE_HEAP.end->key) {
                ADD_FREE_NODE(node);
                RH_COALESCE_FREE(node);
            } else
                RH_MARK_FREE_AND_MERGE(node);
            return 0;
        }
        return 0x1000;      /* early-return style: these returns leave the
                               original's two dead jumps at 0BD4/0BD6 */
    }
    if(node->flags&NODE_ITEM_HANDLE) HEAP_FREE_ITEM((struct HeapItem far *)NODE_METADATA(node));
    else *(unsigned int far *)NODE_METADATA(node)=0;
    RH_RELEASE_DESCRIPTOR(node);
    return 0;
}

/* Take a node out of the handle ring: clear its slot (ring_slot) in
   HANDLE_RING_NODES, take it out of tagged_size when tagged, and clear
   flags 800h and 1000h.  The ring lives in the program's DS, reached
   through ES = ACTIVE_HEAP.program_segment. */
void near pascal RING_REMOVE_NODE(HeapNode near *node)
{
    _ES=ACTIVE_HEAP.program_segment;
#ifdef TC101
    _BL=node->ring_slot;
#else
    asm mov bx,node;
    asm mov bl,[bx+0Dh];
#endif
    asm xor bh,bh;
    asm shl bx,1;
    asm mov word ptr es:[bx+offset DGROUP:HANDLE_RING_NODES],0;
    if(node->flags&NODE_TAGGED) ACTIVE_HEAP.tagged_size-=node->size;
    node->flags&=~(NODE_TAGGED|NODE_IN_RING);
}
