/* target: H_HPEVICT */
/* opts: -mm -G -O -Z -p -r- -B -zCCODE2 */
/* Role: far-memory heap: moves a node's contents out to another bank (MOVE_NODE_OUT) or to
   bank 4 (DISCARD_NODE) and frees its place. Entry points:
   MOVE_NODE_OUT, DISCARD_NODE, RING_REMOVE_NODE. */
/* Overview: eviction, the way the heap frees conventional memory (bank 0)
   when an allocation does not fit (see HEAPMAIN.C's overview for banks,
   nodes, handles and flags).  RH_RECLAIM_NODE (HPRCLNOD.C) picks one of the
   two routines here by the node's flags.  A node flagged NODE_MAY_MOVE_OUT is moved: its
   contents are written into another bank (EMS or extended memory
   file) and its descriptor goes with it, flagged NODE_MOVED_OUT.  A node flagged 40h
   is discarded: only its descriptor is kept, in bank 4, flagged 100h, and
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
#define NODE_METADATA(n) MK_FP((unsigned int)(n)->next_free,(unsigned int)(n)->previous_free)

void near pascal RING_REMOVE_NODE(HeapNode near *node);

/* Move a bank-0 node out to another bank: banks 3 down to (flags & 3) + 1
   are tried: allocate a copy of request_size bytes there (operation 0), tell the
   callback (operation 4), write the contents in (operation 2).  Then the
   bank-0 node is freed and the copy takes over the descriptor data and the
   handle (index form).  Returns 0, or 1000h when no bank had room.  DS is
   bank 0 on return. */
unsigned int near pascal MOVE_NODE_OUT(HeapNode near *node)
{
    int bank;
    int low;
    HeapNode near *copy;
    low=(node->flags&NODE_BANK_BITS)+1;
    for(bank=DISCARD_BANK-1;bank>=low;bank--) {
        if((copy=(HeapNode near *)CALL_BANK_HOOK(bank,BANK_NEW_NODE,node->request_size))!=0) {
            if(node->callback_index) {
                CALL_NODE_CALLBACK(node,NODE_MOVE_OUT,NODE_METADATA(node),node->flags&NODE_OVERLAY);
                asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
                _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
            }
            CALL_BANK_HOOK(bank,BANK_WRITE_NODE,copy,node->key);
            break;
        }
    }
    if(bank<low) goto fail;
    RH_COPY_DESCRIPTOR(0,bank,node,copy);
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
    copy->flags|=NODE_MOVED_OUT;
    RH_UPDATE_NODE_ADDRESS(copy,2);
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    return 0;
fail:
    return 0x1000;
}
/* Discard a bank-0 node.  The callback is asked first (operation 1).  If
   it returns 0, the descriptor is moved to a new node in bank 4, the
   discard bank (flag NODE_DISCARDED), and the bank-0 space freed; 1000h is returned
   when bank 4 has no descriptor.  If the callback returns nonzero, the
   block is dropped for good: its handle is freed or cleared and the node
   released.  Returns 0 on success. */
unsigned int near pascal DISCARD_NODE(HeapNode near *node)
{
    HeapNode near *copy;
    unsigned int result;
    result=0;
    if(node->callback_index) result=CALL_NODE_CALLBACK(node,NODE_DISCARD,NODE_METADATA(node),0);
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    if(result==0) {
        if((copy=(HeapNode near *)CALL_BANK_HOOK(DISCARD_BANK,BANK_NEW_NODE,node->request_size))!=0) {
            RH_COPY_DESCRIPTOR(0,4,node,copy);
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[DISCARD_BANK];
            copy->flags|=NODE_DISCARDED;
            copy->bank_bits=ACTIVE_HEAP.bank_number;
            RH_UPDATE_NODE_ADDRESS(copy,2);
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
            if(node->key>=ACTIVE_HEAP.head->key && node->key<ACTIVE_HEAP.end->key) {
                ADD_FREE_NODE(node);
                RH_COALESCE_FREE(node);
            } else
                RH_MARK_FREE_AND_MERGE(node);
            return 0;
        }
        return 0x1000;      /* early-return style: these returns leave the
                               original's dead jumps */
    }
    if(node->flags&NODE_ITEM_HANDLE) HEAP_FREE_ITEM((struct HeapItem far *)NODE_METADATA(node));
    else *(unsigned int far *)NODE_METADATA(node)=0;
    RH_RELEASE_DESCRIPTOR(node);
    return 0;
}
