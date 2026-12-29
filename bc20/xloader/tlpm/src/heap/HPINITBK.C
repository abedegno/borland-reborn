/* target: TL_HPINITBK */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: INIT_BANK builds the descriptor table and free list of a newly
   set-up bank. Entry points: INIT_BANK. */
/* Overview: INIT_BANK sets up a bank's control record (see HEAPMAIN.C's
   overview): its range (leading_fields[0] first key, [1] size, both 32-bit byte
   counts in protected mode), its number (bank_number) and round_mask (one word at +0Ah,
   in place of the real-mode round_mask and unit_size), where the shared descriptor table appears in
   its DS (descriptor_base = (5 - bank) * 40h, and bank_adjustment = bank * 40h), the default allocate
   and release hooks, and its first nodes: the free-list sentinel, the chain_head
   sentinel, one free node covering the whole range (head, current and
   free_cursor) and the chain_tail sentinel at the top (end = chain_tail: nothing
   fixed high). For a bank other than 0 it also sets HEAP_DESCRIPTOR_SEGMENTS[bank]
   and leaves DS at the new bank; callers rely on that to fill in the rest of the
   record.  Called by INIT_MAIN_HEAP, INIT_SWAP_BANK, INIT_EMS_BANK, INIT_EXT_BANK
   and INIT_DISCARD_BANK.
   Protected-mode notes: the bank's descriptor segment is a selector, one GDT
   entry (8 bytes) per bank, so the step is bank * 8 where real mode used bank * 5
   paragraphs. The two hooks are stored at ACTIVE_HEAP +26h and +28h (allocate_node and
   release_node); the real-mode HEAP_ENTRY_BANK view put them at +22h and +24h.
   TLINKX against its references: BCCX.OVY's code (32-bit range, bank * 8
   selector step, one round_mask word at +0Ah, hooks at +26h/+28h, -1), with
   TLINK.EXE's five-bank descriptor layout: descriptor_base = (5 - bank) * 40h and
   bank_adjustment = bank * 40h (shl 6), where BCCX's six banks have
   (6 - bank) * 50h and bank * 50h. */
/* Unbuilt complete proposal for original resident0094:1893..19BD.
   One genuine DS-domain selection; all initialization remains typed C. */
#include <dos.h>
#include "RHENTRY.H"
#include "DATA.H"
#include "HEAPNODE.H"
/* Existing real far program byte supplies only its fixed DGROUP segment.
   Its value/offset play no algorithmic role in this initializer. */
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern unsigned int near pascal RH_RELEASE_DESCRIPTOR(HeapNode near *node);
extern HeapNode near * near pascal RNEWNODE(void);
extern void near pascal RHLINK(HeapNode near *after,HeapNode near *node);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);

void near pascal INIT_BANK(unsigned long first_key,unsigned long size,
    int bank,unsigned int round_mask)
{
    HeapNode near *node;
    if(bank) {
        HEAP_DESCRIPTOR_SEGMENTS[bank]=HEAP_DESCRIPTOR_SEGMENTS[0]+bank*8;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    }
    ACTIVE_HEAP.descriptor_base=(5-bank)*0x40;
    ACTIVE_HEAP.bank_adjustment=bank*0x40;
    ACTIVE_HEAP.leading_fields[0]=first_key;
    ACTIVE_HEAP.leading_fields[1]=size;
    ACTIVE_HEAP.bank_number=(unsigned char)bank;
    ACTIVE_HEAP.round_mask=round_mask;
    ACTIVE_HEAP.allocate_node=HEAP_ALLOC_NODE;
    ACTIVE_HEAP.release_node=RH_RELEASE_DESCRIPTOR;
    ACTIVE_HEAP.program_segment=FP_SEG(&SWAP_GROW_FILE_ALLOWED);

    node=RNEWNODE();
    ACTIVE_HEAP.free_head=node;
    node->key=ACTIVE_HEAP.leading_fields[0];
    node->flags=NODE_FREE|NODE_LOCKED;
    node->next=node->previous=node;
    node->next_free=node->previous_free=node;
    node->size=0;

    node=RNEWNODE();
    ACTIVE_HEAP.chain_head=node;
    node->key=ACTIVE_HEAP.leading_fields[0];
    node->flags=NODE_LOCKED;
    node->next=node->previous=node;
    node->size=0;

    node=RNEWNODE();
    ACTIVE_HEAP.head=ACTIVE_HEAP.current=node;
    node->key=ACTIVE_HEAP.leading_fields[0];
    node->size=ACTIVE_HEAP.leading_fields[1];
    RHLINK(ACTIVE_HEAP.chain_head,node);
    ADD_FREE_NODE(node);
    ACTIVE_HEAP.free_cursor=node;
    RHLINK(node,RNEWNODE());
    node=node->next;
    ACTIVE_HEAP.end=ACTIVE_HEAP.chain_tail=node;
    node->key=ACTIVE_HEAP.leading_fields[0]+ACTIVE_HEAP.leading_fields[1];
    node->size=0;
    node->flags=NODE_LOCKED;
}
