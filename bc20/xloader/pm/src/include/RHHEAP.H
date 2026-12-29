#ifndef RHHEAP_H
#define RHHEAP_H
/* The records of the far-memory heap; HEAPMAIN.C explains banks, nodes and handles, HEAPNODE.H has the flags.
   Each bank has its own segment, and ACTIVE_HEAP is the record at its start: which bank it is depends on DS.
   The near pointers are offsets in that segment. */
typedef struct HeapNode HeapNode;
/* Protected-mode layout (BCCX.OVY): key and size are 32-bit byte counts, so
   every later field sits 4 bytes higher than in BCC.EXE's 20-byte node.
   Field names are those of BCC.EXE's node. */
struct HeapNode {
    unsigned long key,size;                 /* +00h, +04h */
    HeapNode near *previous,*next;          /* +08h, +0Ah: address chain */
    unsigned int request_size,flags;        /* +0Ch: bytes last asked for; +0Eh */
    unsigned char owner_tag,ring_slot;      /* +10h: owner tag; +11h: handle-ring slot */
    HeapNode near *previous_free,*next_free;/* +12h, +14h: free list; for a used
                                               node the far output pointer */
    unsigned char callback_index,bank_bits; /* +16h: far-callback index; +17h: bank in
                                               bits 0-2, bank holding a copy in bits 3-7 */
};
/* Protected mode: the request and key arguments are 32-bit (BANK5 no-op
   hooks return with ret 4 / ret 6). */
typedef void (near pascal *HeapHook)(long request);
typedef unsigned int (near pascal *HeapNodeHook)(HeapNode near *node);
typedef unsigned int (near pascal *HeapWordHook)(unsigned int value);
typedef void (near pascal *HeapMoveCallback)(HeapNode near *node,unsigned long new_key);
/* Protected-mode layout (BCCX.OVY).  Offsets in comments; they differ from
   BCC.EXE's record where the region base/size, free_size, overlay_size/overlay_reserve and
   tagged_size became 32-bit. */
struct HeapControl {
    unsigned long leading_fields[2];    /* +00h, +04h: region base and size */
    unsigned char bank_number,bank_flags;   /* +08h, +09h: bank number, bank flags */
    unsigned int round_mask;            /* +0Ah: allocation granule - 1; RH_ROUND_REQUEST
                                           rounds a request up with it (real mode had
                                           round_mask and unit_size here).  Every member
                                           name here must differ from HeapNode's: inline
                                           asm finds a member by name in any struct (a
                                           HeapControl.field8 once got HeapNode's +0Ch) */
    unsigned int program_segment;       /* +0Ch */
    HeapNode near *current;             /* +0Eh: roving cursor */
    HeapNode near *chain_head,*chain_tail;  /* +10h/+12h: node chain sentinels */
    HeapNode near *free_head,*head,*end;    /* +14h, +16h, +18h */
    unsigned int free_nodes;            /* +1Ah */
    unsigned long free_size;            /* +1Ch */
    HeapNode near *free_cursor;         /* +20h */
    unsigned int descriptor_base,bank_adjustment;   /* +22h: descriptor table's offset in this
                                                       bank's DS (node index 0); +24h */
    /* The bank's own routines (CALL_BANK_HOOK calls allocate, release, write and read): */
    HeapWordHook allocate_node;     /* +26h: a node for so many bytes, or 0 */
    HeapNodeHook release_node;      /* +28h: its result is not used; CALL_BANK_HOOK passes AX on */
    HeapHook find_free_node;        /* +2Ah: make room for so many units; -1 compacts the whole bank */
    HeapMoveCallback write_node;    /* +2Ch: from a segment into the bank */
    HeapMoveCallback read_node;     /* +2Eh: from the bank to a segment */
    HeapMoveCallback move_node_lower,move_node_higher;  /* +30h, +32h: within the bank */
    unsigned int page_segment;  /* +34h: first handle-item page; swap bank: file handle */
    unsigned int page_size;     /* +36h */
    unsigned long overlay_size;     /* +38h: total of the nodes flagged NODE_OVERLAY (overlay code);
                                       swap bank: far path pointer */
    unsigned long overlay_reserve;  /* +3Ch: the part of it kept in reserve (SET_MEMORY_LIMIT);
                                       assumed 32-bit (fills the gap to tagged_size) */
    unsigned long tagged_size;  /* +40h */
    HeapNode near *descriptor_block,*descriptor_head;   /* +44h, +46h */
    unsigned int descriptor_count;  /* +48h */
    unsigned long tracked_size;     /* +4Ah..4Dh: 32-bit (real mode had tracked_nodes at +4Ah and
                                       tracked_size at +4Ch).  The tracked-node count is not in the
                                       heap record in protected mode but a word at DS:06DC of the
                                       program's data segment, reached through ES. */
};
extern struct HeapControl ACTIVE_HEAP;
/* Word at +18h beyond the common 24-byte protected-mode node: the node's
   handle in another bank (HPRELND, RHAPI); HPCOPYD copies +0Eh..+19h. */
struct HeapReleaseNode { HeapNode prefix; unsigned int bank_handle; };
#endif
