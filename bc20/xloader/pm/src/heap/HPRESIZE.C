/* target: PM_HPRESIZE */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: RESIZE_NODE grows or shrinks a node in place or by moving it, with
   SWAP_WITH_FREE_NODE exchanging a node with a free one. Entry points: RESIZE_NODE. Map of
   all sources: docs/SOURCE-MAP.md. */
/* Overview: growing a bank-0 node to a new byte size (see HEAPMAIN.C's
   overview for nodes and the head/end bounds of the movable area).
   CHANGE_HEAP_NODE_MODE (RHAPI.C, mode 1000h) and RH_GROW_DESCRIPTORS
   (HPDESC.C) call RESIZE_NODE; shrinking is SHRINK_NODE (HPSHRNKN.C).
   RESIZE_NODE tries, in order: reclaim space if too little is free; grow
   into a free node just above; for a fixed node, give up unless it sits just
   below head; swap with a free node just below and grow; move the block into
   a big enough free node elsewhere (exchanging the two nodes' places in the
   chain, so the old place becomes the free one); finally compact free space
   next to the block (GATHER_FREE_AT_LOW_END above it, GATHER_FREE_AT_HIGH_END
   below it).  "outside" means the node lies outside the movable area (fixed
   blocks), where freed space is merged but not put on the free list.
   head is stepped back one node around the moves and forward again after,
   probably so a node at head is treated as inside the area while it
   changes. */
#include "RHHEAP.H"
#include "HEAPNODE.H"
struct HeapLinks { HeapNode near *previous,*next; };
#define LINKS(n) (*(struct HeapLinks near *)&(n)->previous)
extern unsigned long near pascal RH_ROUND_REQUEST(unsigned int request);
extern unsigned long near pascal RH_AVAILABLE_SPACE(void);
/* PM: reallocate a fixed node elsewhere (called when reclaiming fails).  Not
   yet identified; the file that holds it is not recovered. */
extern HeapNode near * near pascal ALLOC_BANK0_NODE(unsigned int flags,void far *output,
    unsigned int size,unsigned int bank,HeapNode near *node);
extern unsigned int near pascal RECLAIM_FOR_SPACE(unsigned long needed,HeapNode near *first,
    HeapNode near *restart,HeapNode near *stop);
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern HeapNode near * near pascal RHSLICE(HeapNode near *node,unsigned long size,
    unsigned char mode);
extern HeapNode near * near pascal GATHER_FREE_AT_LOW_END(unsigned long needed,
    HeapNode near *start,HeapNode near *stop);
extern HeapNode near * near pascal GATHER_FREE_AT_HIGH_END(unsigned long needed,
    HeapNode near *stop,HeapNode near *start);
extern void near pascal RHSWAP(HeapNode near *node);
extern void near pascal RHSETCUR(HeapNode near *node);
/* PM: store the node's new size (request_size) through its far handle pointer; an
   assembler routine in HEAPMAIN's code (name not recovered). */
extern void near pascal PM_SET_NODE_LIMIT(HeapNode near *node);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
extern void near pascal RHUNLINK(HeapNode near *node);
extern void near pascal RH_COALESCE_FREE(HeapNode near *node);
extern void near pascal RH_MARK_FREE_AND_MERGE(HeapNode near *node);
extern void near pascal UNLINK_HEAP_NODE(HeapNode near *node);

/* Exchange a node with the free node just below it: move the block down to
   free's key (move_node_lower), swap their places in the chain (RHSWAP), then
   merge the free node, now above, with its free neighbours (on the free list
   unless outside).  Written in K&R form; the pascal prototype after it gives
   callers the pascal convention. */
void near SWAP_WITH_FREE_NODE(node,free,outside)
HeapNode near *node;
HeapNode near *free;
char outside;
{
    outside=outside;    /* ARGSUSED-style self-assignment: the original
                           narrows the char parameter in place */
    ACTIVE_HEAP.move_node_lower(node,free->key);
    RHSWAP(free);
    RH_COALESCE_FREE(free);     /* PM: no outside nodes, so no RH_MARK_FREE_AND_MERGE case */
    if(ACTIVE_HEAP.head==free) ACTIVE_HEAP.head=node;
}
void near pascal SWAP_WITH_FREE_NODE(HeapNode near *node,HeapNode near *free,
    char outside);

/* Grow node to size bytes (see the overview).  Returns the node, which may
   have moved, or 0 when there is no room.  tracked_size grows with a
   tracked node. */
HeapNode near * near pascal RESIZE_NODE(HeapNode near *node,unsigned int size)
{
    unsigned long rounded;
    unsigned long delta;
    HeapNode near *other;
    unsigned char outside;
    unsigned long key;
    struct HeapLinks links;
    rounded=RH_ROUND_REQUEST(size);
    delta=rounded-node->size;
    outside=0;      /* PM: every node lies inside the movable area */
    if(RH_AVAILABLE_SPACE()<delta) {
        other=node->next;
        if(other==ACTIVE_HEAP.end || RECLAIM_FOR_SPACE(delta,other,other,ACTIVE_HEAP.end)) {
#ifdef BCX      /* the space that this second try frees is used; bug in BCCX: it returns 0 all the same */
            if(RECLAIM_FOR_SPACE(delta,ACTIVE_HEAP.current,ACTIVE_HEAP.head,ACTIVE_HEAP.end)) {
                if(node!=ACTIVE_HEAP.descriptor_block && !(node->flags&NODE_FIXED))
                    return ALLOC_BANK0_NODE(node->flags,*(void far * near *)&node->previous_free,
                        size,ACTIVE_HEAP.bank_number,node);
                return 0;
            }
#else
            if(RECLAIM_FOR_SPACE(delta,ACTIVE_HEAP.current,ACTIVE_HEAP.head,ACTIVE_HEAP.end)
                    && node!=ACTIVE_HEAP.descriptor_block && !(node->flags&NODE_FIXED))
                return ALLOC_BANK0_NODE(node->flags,*(void far * near *)&node->previous_free,
                    size,ACTIVE_HEAP.bank_number,node);
            return 0;
#endif
        }
    }
    other=node->next;
    if((other->flags&NODE_FREE) && other->size>=delta) goto grow;
    other=node->previous;
    if((other->flags&NODE_FREE) && other->size>=delta) {
        SWAP_WITH_FREE_NODE(node,other,outside);
        goto grow;
    }
    /* Move the whole block into a free node of the new size: from the free
       cursor or a search of the free list (protected mode has no
       outside nodes, so no fresh allocation).  The two nodes then trade places in the chain (key,
       size and links), so other becomes the old space and is freed. */
    if(ACTIVE_HEAP.free_size>=rounded) {
    other=ACTIVE_HEAP.free_cursor;
    if(other->size>=rounded) goto found;
    for(other=ACTIVE_HEAP.free_head->next_free;other!=ACTIVE_HEAP.free_head;
            other=other->next_free) {
        if(other->size>=rounded) goto found;
        if(other->size>ACTIVE_HEAP.free_cursor->size)
            ACTIVE_HEAP.free_cursor=other;
    }
    /* PM: no outside nodes, so no HEAP_ALLOC_NODE fallback here. */
    goto in_place;
found:
    RHSLICE(other,rounded,0);
    ACTIVE_HEAP.head=ACTIVE_HEAP.head->previous;
    key=node->key;
    links=LINKS(node);
    ACTIVE_HEAP.move_node_lower(node,other->key);
    other->key=key;
    other->size=node->size;
    node->size=rounded;
    other->next->previous=node;
    node->next->previous=other;
    other->previous->next=node;
    node->previous->next=other;
    LINKS(node)=LINKS(other);
    LINKS(other)=links;
    ADD_FREE_NODE(other);
    RH_COALESCE_FREE(other);
    /* The next three statements repeat the start of done: BCC tail-merges
       them into the original's jmp 17DB and keeps the dead jmp after it. */
    ACTIVE_HEAP.head=ACTIVE_HEAP.head->next;
    node->request_size=size;
    RHSETCUR(node);
    PM_SET_NODE_LIMIT(node);
    goto done;
    } else {
    /* Compact free space next to the block: above it, else below it (then
       swap down into it).  The last resort swaps with the node below. */
in_place:
    other=node->next;
    if(other!=ACTIVE_HEAP.end && (other=GATHER_FREE_AT_LOW_END(delta,other,ACTIVE_HEAP.end))!=0)
        goto grow;
    if(node!=ACTIVE_HEAP.head) {
        if((other=GATHER_FREE_AT_HIGH_END(delta,ACTIVE_HEAP.head,node))!=0) {
            SWAP_WITH_FREE_NODE(node,other,outside);
            goto grow;
        }
    } else return 0;
    other=node->previous;
    SWAP_WITH_FREE_NODE(node,other,outside);
    RH_COALESCE_FREE(other);
    /* other is a free node right above node with at least delta units: take
       delta units from its start (or all of it). */
grow:
    ACTIVE_HEAP.head=ACTIVE_HEAP.head->previous;
    if(other->size==delta) {
        if(other->key>=ACTIVE_HEAP.head->key && other->key<ACTIVE_HEAP.end->key) {
            RHUNLINK(other);
            ACTIVE_HEAP.free_cursor=ACTIVE_HEAP.free_head->next_free;
        }
        UNLINK_HEAP_NODE(other);
    } else {
        other->size-=delta;
        other->key+=delta;
        if(other->key>=ACTIVE_HEAP.head->key && other->key<ACTIVE_HEAP.end->key)
            ACTIVE_HEAP.free_size-=delta;
    }
    node->size=rounded;
    }
    ACTIVE_HEAP.head=ACTIVE_HEAP.head->next;
    node->request_size=size;
    RHSETCUR(node);
    PM_SET_NODE_LIMIT(node);
done:
    if(node->flags&NODE_RECLAIMABLE) ACTIVE_HEAP.tracked_size+=delta;
    return node;
}
