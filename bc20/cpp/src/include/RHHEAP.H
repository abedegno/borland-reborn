#ifndef RHHEAP_H
#define RHHEAP_H
/* The records of the far-memory heap; HEAPMAIN.C explains banks, nodes and handles, HEAPNODE.H has the flags.
   Each bank has its own segment, and ACTIVE_HEAP is the record at its start: which bank it is depends on DS.
   The near pointers are offsets in that segment. */
typedef struct HeapNode HeapNode;
struct HeapNode {
    unsigned int key,size;
    HeapNode near *previous,*next;
    unsigned int request_size,flags;    /* +08h: bytes last asked for; +0Ah: flags */
    unsigned char owner_tag,ring_slot;  /* +0Ch: owner tag (HPOWNTAG.C); +0Dh: handle-ring slot */
    HeapNode near *previous_free,*next_free;
    unsigned char callback_index,bank_bits; /* +12h: far-callback table index (0: none);
                                               +13h: bank in bits 0-2, bank holding a copy in bits 3-7 */
};
typedef void (near pascal *HeapHook)(int request);
typedef unsigned int (near pascal *HeapNodeHook)(HeapNode near *node);
typedef unsigned int (near pascal *HeapWordHook)(unsigned int value);
typedef void (near pascal *HeapMoveCallback)(HeapNode near *node,unsigned int new_key);
struct HeapControl {
    unsigned int leading_fields[2];
    unsigned char bank_number,bank_flags;   /* +04h: bank number; +05h flags: 1 allocating for a NODE_OVERLAY node;
                                               2 set with 4, no reader; 4 bank 0; 40h overlay reserve short;
                                               80h swap bank */
    unsigned int round_mask,unit_size,program_segment;  /* +06h: unit_size - 1; +08h: bytes per unit
                                                           (keys and sizes count units) */
    HeapNode near *current;
    HeapNode near *chain_head,*chain_tail;  /* +0Eh/+10h: node chain sentinels */
    HeapNode near *free_head,*head,*end;
    unsigned int free_nodes,free_size;
    HeapNode near *free_cursor;
    unsigned int descriptor_base,bank_adjustment;   /* +1Eh: the descriptor table's offset in
                                                       this bank's DS (node index 0) */
    /* The bank's own routines (CALL_BANK_HOOK calls allocate, release, write and read): */
    HeapWordHook allocate_node;     /* +22h: a node for so many bytes, or 0 */
    HeapNodeHook release_node;      /* +24h: its result is not used; CALL_BANK_HOOK passes AX on */
    HeapHook find_free_node;        /* +26h: make room for so many units; -1 compacts the whole bank */
    HeapMoveCallback write_node;    /* +28h: from a segment into the bank */
    HeapMoveCallback read_node;     /* +2Ah: from the bank to a segment */
    HeapMoveCallback move_node_lower,move_node_higher;  /* +2Ch, +2Eh: within the bank */
    unsigned int page_segment;
    unsigned int page_size;
    unsigned int overlay_size,overlay_reserve,tagged_size;  /* +34h: size of the nodes flagged NODE_OVERLAY
                                                               (overlay code); +36h: the part of it
                                                               kept in reserve (SET_MEMORY_LIMIT) */
    HeapNode near *descriptor_block,*descriptor_head;
    unsigned int descriptor_count;
    unsigned int tracked_nodes,tracked_size;
};
extern struct HeapControl ACTIVE_HEAP;
/* A node with a copy in another bank: +14h has the copy's node (HPRELND.C, RHAPI.C). */
struct HeapReleaseNode { HeapNode prefix; unsigned int bank_handle; };
#endif
