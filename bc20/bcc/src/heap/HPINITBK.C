/* target: CODE_2_RH1893 */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -B */
/* Role: far-memory heap: INIT_BANK builds the descriptor table and free list of a newly
   set-up bank. Entry points: INIT_BANK. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: INIT_BANK sets up a bank's control record (see HEAPMAIN.C's
   overview): its range (leading_fields[0] first key, [1] size in units),
   its number (bank_number), unit (unit_size) and rounding (round_mask), where the shared
   descriptor table appears in its DS (descriptor_base = (6 - bank) * 50h, and
   bank_adjustment), the default allocate and release hooks, and its first
   nodes: the free-list sentinel, the chain_head sentinel, one free node
   covering the whole range (head, current and free_cursor) and the
   chain_tail sentinel at the top (end = chain_tail: nothing fixed high).
   For a bank other than 0 it also sets HEAP_DESCRIPTOR_SEGMENTS[bank] and
   leaves DS at the new bank; callers rely on that to fill in the rest of
   the record.  Called by INIT_MAIN_HEAP, INIT_SWAP_BANK, INIT_EMS_BANK,
   INIT_EXT_BANK and INIT_DISCARD_BANK. */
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
/* Fills in a new bank's control record and its first nodes: sentinels and one free node over the whole range. */
void near pascal INIT_BANK(unsigned int first_key,unsigned int size,
    int bank,unsigned int round_mask,unsigned int unit_size)
{
    HeapNode near *node;
    if(bank) {
        HEAP_DESCRIPTOR_SEGMENTS[bank]=HEAP_DESCRIPTOR_SEGMENTS[0]+bank*5;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    }
    ACTIVE_HEAP.descriptor_base=(6-bank)*0x50;
    ACTIVE_HEAP.bank_adjustment=bank*0x50;
    ACTIVE_HEAP.leading_fields[0]=first_key;
    ACTIVE_HEAP.leading_fields[1]=size;
    ACTIVE_HEAP.bank_number=(unsigned char)bank;
    ACTIVE_HEAP.round_mask=round_mask;
    ACTIVE_HEAP.unit_size=unit_size;
    HEAP_ENTRY_BANK->allocate_node=HEAP_ALLOC_NODE;
    HEAP_ENTRY_BANK->release_node=RH_RELEASE_DESCRIPTOR;
#ifdef TC101
    asm mov word ptr DGROUP:ACTIVE_HEAP.program_segment,DGROUP;
#else
    ACTIVE_HEAP.program_segment=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
#endif

#ifdef TC101
    ACTIVE_HEAP.free_head=node=RNEWNODE();
#else
    node=RNEWNODE();
    ACTIVE_HEAP.free_head=node;
#endif
    node->key=ACTIVE_HEAP.leading_fields[0];
    node->flags=NODE_FREE|NODE_LOCKED;
    node->next=node->previous=node;
    node->next_free=node->previous_free=node;
    node->size=0;

#ifdef TC101
    ACTIVE_HEAP.chain_head=node=RNEWNODE();
#else
    node=RNEWNODE();
    ACTIVE_HEAP.chain_head=node;
#endif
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
