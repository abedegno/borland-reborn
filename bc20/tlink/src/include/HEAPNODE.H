#ifndef HEAPNODE_H
#define HEAPNODE_H
/* The numbers of the far-memory heap (HEAPMAIN.C explains banks, nodes and handles). */

/* The banks: 0 conventional memory, then those that blocks are moved out to, and last the bank
   of the discarded nodes, which has no memory. */
#define DISCARD_BANK        4
#define BANKS               (DISCARD_BANK+1)

/* HeapNode.flags */
#define NODE_BANK_BITS      3       /* moved out only to a bank with a higher number than this */
#define NODE_FREE           4
#define NODE_FIXED_LOW      8       /* stays at the low end of the bank */
#define NODE_FIXED_HIGH     0x10    /* stays at the high end */
#define NODE_FIXED          (NODE_FIXED_LOW|NODE_FIXED_HIGH)
#define NODE_MAY_MOVE_OUT   0x20    /* to another bank, when memory is short */
#define NODE_DISCARDABLE    0x40    /* its callback can make the contents again */
#define NODE_RECLAIMABLE    (NODE_MAY_MOVE_OUT|NODE_DISCARDABLE)
#define NODE_MOVED_OUT      0x80
#define NODE_DISCARDED      0x100
#define NODE_KEEP_COPY      0x200   /* leave the copy in the other bank when the block comes back */
#define NODE_OVERLAY        0x400   /* counted in overlay_size */
#define NODE_TAGGED         0x800   /* on probation (HPTAG.C, or HPRING.C where there is one) */
#define NODE_IN_RING        0x1000  /* in the ring of the last used handles */
#define NODE_HAS_COPY       0x2000  /* a valid copy in bank bank_bits>>3 */
#define NODE_ITEM_HANDLE    0x4000  /* the handle is an item of a page (HPGETITM.C) */
#define NODE_LOCKED         0x8000  /* never moved out, discarded or tagged */

/* CHANGE_HEAP_NODE_MODE: what is asked for besides the flags.  The bits are those of flags that a
   caller cannot set. */
#define MODE_FREE           4
#define MODE_ALLOCATE       0x800
#define MODE_RESIZE         0x1000
#define MODE_BRING_BACK     0x2000  /* only into bank 0 */
#define MODE_ALLOCATE_ITEM  0x4000  /* allocate, with an item as the handle */
#define MODE_REQUESTS       (MODE_ALLOCATE|MODE_RESIZE|MODE_BRING_BACK|MODE_ALLOCATE_ITEM)

/* CALL_BANK_HOOK: which hook of the bank */
#define BANK_NEW_NODE       0
#define BANK_RELEASE_NODE   1
#define BANK_WRITE_NODE     2       /* from conventional memory into the bank */
#define BANK_READ_NODE      3

/* CALL_NODE_CALLBACK: what happens to the block */
#define NODE_DISCARD        1       /* about to be discarded; the callback can refuse to keep the node */
#define NODE_REBUILD        2       /* back in memory without contents */
#define NODE_MOVED          3       /* has a new segment */
#define NODE_MOVE_OUT       4       /* about to go to another bank */
#define NODE_BROUGHT_BACK   5       /* back from another bank */
#define NODE_TAG            6
#define NODE_UNTAG          7
#endif
