#ifndef RHHEAP_H
#define RHHEAP_H
/* Observed leading layout views, not complete historical allocation sizes.
   Near links and ACTIVE_HEAP use the caller-selected heap DS. This extern
   neither allocates storage nor identifies it with main-program DS offset0.
   Extended fields describe current-DS heap and shared descriptor-bank views;
   DS selection determines the bank. This is not a historical full-size claim. */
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
    HeapWordHook hook_22;   /* +26h: near pascal one-word hook (RH_HEAP_DISPATCH op 0; no caller seen) */
    HeapNodeHook hook_24;   /* +28h: near pascal hook taking a node (HPFREETG, RHAPI, RH_HEAP_DISPATCH op 1);
                               returns unsigned only because the dispatcher passes AX back, which
                               every caller ignores */
    HeapHook hook_26;   /* +2Ah: near pascal hook; HPDESC calls it with -1 */
    HeapMoveCallback hook_28;   /* +2Ch: near pascal (node, key) hook (RH_HEAP_DISPATCH op 2) */
    HeapMoveCallback hook_2a;   /* +2Eh: near pascal (node, key) hook, as move_node_2c */
    HeapMoveCallback move_node_2c,move_node_2e; /* +30h, +32h */
    unsigned int page_segment;  /* +34h: first handle-item page; swap bank: file handle */
    unsigned int page_size;     /* +36h */
    unsigned long overlay_size;     /* +38h: total of the nodes flagged 400h (overlay code);
                                       swap bank: far path pointer */
    unsigned long overlay_reserve;  /* +3Ch: the part of it kept in reserve (C31_SET_MEMORY_LIMIT);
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
