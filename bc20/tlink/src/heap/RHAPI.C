/* target: H_RHAPI */
/* opts: -mm -G -O -Z -p -r- -B -zCCODE2 */
/* Role: CODE_2 far-memory heap: nodes, banks (conventional, EMS, extended),
   overlay support. Entry points: SET_NODE_INFO, DISCARD_HANDLE, ALLOC_DISCARDED_NODE,
   SET_MEMORY_LIMIT, GET_MEMORY_LIMIT, SET_NODE_REQUEST_SIZE, LOCK_HEAP_NODE,
   UNLOCK_HEAP_NODE (+9 more). */
/* Overview: the far entry points that the rest of BCC (pools, overlay
   manager, start-up) uses on heap blocks, and the bank-0 allocation and mode
   change machinery behind them.  See HEAPMAIN.C's overview for banks, nodes,
   handles and node flags.  A caller names a block by a far pointer to its
   handle word; the functions resolve it to a bank and node, select the bank
   in DS, and report through HEAP_STATUS (and, on failure, the status hook
   HEAP_HOOK_CALLSITE, which is BCC's OUT_OF_MEMORY_HANDLER).
   The central routine is CHANGE_HEAP_NODE_MODE: it allocates (mode 800h or
   4000h), frees (mode 4), brings a block back from another bank into bank 0,
   resizes it (mode 1000h, new size in size), changes its reclaim bits (20h,
   40h, 200h, 1, 2) and fixes or unfixes it at the low (8) or high (10h) end.
   It uses ALLOC_BANK0_NODE, which allocates in bank 0 (retrying while the
   status hook frees memory) and can take over a node from another bank,
   copying its contents in.  Other entries set node fields (callback index
   callback_index, request_size, lock flag NODE_LOCKED), read and set the paragraph
   reserve overlay_reserve (C31_*), and evict a block (MOVE_HANDLE_OUT/40).
   ADOPT_EXTERNAL_REGIONS runs once at start-up (INIT_MEMORY_MANAGER in
   MEMINIT.C).  Bank 0's record is told from the others by bank_flags & 4. */
/* CODE_2:1D7F..2BB0, the heap's handle API (no listing; the old linkgroup
   gap LG002).  Most entries are far pascal _loadds functions taking a
   handle pointer: they resolve the handle to a bank and node offset
   (RESOLVE_HANDLE), switch DS to that bank, act on the node, and
   report status in HEAP_STATUS (0, 1000h, 1002h).
   - SET_NODE_INFO/276D set a node's callback_index from an info record; 276D also
     allocates the node in bank 4.
   - DISCARD_HANDLE/295E try to reclaim a node (DISCARD_NODE/MOVE_NODE_OUT).
   - SET_NODE_REQUEST_SIZE sets request_size; 28F4/2929 set and clear flag NODE_LOCKED; 29C1
     returns the flags.
   - SET_MEMORY_LIMIT/GET_MEMORY_LIMIT set and read the paragraph limit
     (overlay_reserve), reclaiming space first when needed.
   - ALLOC_BANK0_NODE allocates a node in bank 0 (retrying through the heap
     hook), optionally taking over a node from another bank.
   - CHANGE_HEAP_NODE_MODE changes a node's mode bits (size, tracking, fixed at the
     low or high end, release), moving the node when needed; CHANGE_TAG_NODES_MODE
     applies it to every node owned by a tag.
   - ADOPT_EXTERNAL_REGIONS brings a chain of external regions into the heap.
   - SPLIT_NODE_TAIL splits the tail off a node; MOVE_NODE_TO_RING_HEAD re-files a node
     as the newest entry of the handle ring (UNTAG_NODE, RING_REMOVE_NODE,
     RING_PUSH_NODE); CALL_SELF_FOREVER calls itself forever.

   Compiled through TASM (-B), as the neighbouring heap modules.  Inline asm
   is used for the CS-relative program-DS loads, saving DS around bank
   switches, the bank loops' segment loads, long shifts without the runtime
   helper (C31_* and 2883's free_size<<4), the byte shift by CL for bank_bits
   (the C form (unsigned char)(bank<<3) was tried: BCC shifts by 1 three
   times), and 2883's region walk.
   Segment set-up is written as _DS=/_ES= assignments, as in HPALLOCH; DS goes
   back to DGROUP either as _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED) (as HPALLOCH) or, where
   the original's DGROUP load is asm, as asm.
   Documented exceptions:
   - pseudo-register reads: _AL after the bank_bits asm (21B4, 2AE9); _ES after
     2883's walk (2937).
   - register argument: __OvrPrepare (cdecl _OvrPrepare) takes the region segment in ES
     (_ES=block.words.segment, 2B43).
   - dummy statement: the empty arm in CHANGE_HEAP_NODE_MODE at 2461.
   - ADOPT_EXTERNAL_REGIONS adds free, a long local read before its first
     assignment (29D5), to size (28E2): the original's own bug.  The asm just before it computes
     free_size<<4 in DX:AX and leaves it unused; a missing store of DX:AX
     into free was probably intended.  It is kept as the bytes have it. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "RHHOOK.H"
#include "DATA.H"
#include "HEAPNODE.H"
struct HeapItem;
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,
    unsigned int far *offset);
extern unsigned char near pascal REGISTER_FAR_CALLBACK(void far *info);
extern unsigned int near pascal RH_PREPARE_DESCRIPTORS(void);
extern unsigned int near pascal MOVE_NODE_OUT(HeapNode near *node);
extern unsigned int near pascal DISCARD_NODE(HeapNode near *node);
extern HeapNode near * near pascal ALLOC_FIXED_LOW(unsigned int request);
extern HeapNode near * near pascal ALLOC_FIXED_HIGH(unsigned int request);
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
extern unsigned int near pascal CALL_NODE_CALLBACK(HeapNode near *node,
    unsigned int operation,void far *metadata,unsigned int option);
extern unsigned int near pascal RH_ROUND_REQUEST(unsigned int request);
extern HeapNode near * near pascal RESIZE_NODE(HeapNode near *node,unsigned int size);
extern void near pascal SHRINK_NODE(HeapNode near *node,unsigned int request);
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);
extern void near pascal UNTAG_NODE(HeapNode near *node);
extern void near pascal RING_REMOVE_NODE(HeapNode near *node);
extern void near pascal RING_PUSH_NODE(HeapNode near *node,unsigned char force);
extern unsigned int near pascal UNFIX_LOW_NODE(HeapNode near *node);
extern unsigned int near pascal UNFIX_HIGH_NODE(HeapNode near *node);
extern void near pascal RHSWAP(HeapNode near *node);
extern void near pascal RH_COALESCE_FREE(HeapNode near *node);
extern void near cdecl _OvrPrepare(void);    /* takes the region segment in ES */
extern HeapNode near * near pascal RH_COPY_DESCRIPTOR(unsigned int source_bank,
    unsigned int target_bank,HeapNode near *source,HeapNode near *target);

/* Register info as a far callback (REGISTER_FAR_CALLBACK gives a one-byte
   index) and store the index in the node's callback_index; the heap then reports
   moves and evictions of that block through CALL_NODE_CALLBACK.  Returns 0,
   or 1002h for a bad handle or when registration fails. */
unsigned int far pascal _loadds SET_NODE_INFO(unsigned int far *handle,void far *info)
{
    unsigned int node_offset;
    int bank;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    if(bank<BANKS) {
        HEAP_STATUS=0;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        if((((HeapNode near *)node_offset)->callback_index=REGISTER_FAR_CALLBACK(info))!=0)
            return 0;
    }
    HEAP_STATUS=0x1002;
    return 0x1002;
}

/* Discard a bank-0 block to bank 4 (DISCARD_NODE), after making sure there
   are spare descriptors.  Returns 0, or 1000h when the block is not in bank 0
   or no descriptors could be made; DISCARD_NODE's own result is ignored. */
unsigned int far pascal _loadds DISCARD_HANDLE(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    if(bank==0 && RH_PREPARE_DESCRIPTORS()==0) {
        HEAP_STATUS=0;
        asm push ds;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        DISCARD_NODE((HeapNode near *)node_offset);
        asm pop ds;
        return 0;
    }
    HEAP_STATUS=0x1000;
    return 0x1000;
}

/* Move a bank-0 block out to another bank (MOVE_NODE_OUT) to free its
   conventional memory; a block with no bytes (request_size 0) counts as done.
   Returns, and stores in HEAP_STATUS, 0 or 1000h. */
unsigned int far pascal _loadds MOVE_HANDLE_OUT(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    unsigned int result;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    result=0x1000;
    if(bank==0 && RH_PREPARE_DESCRIPTORS()==0) {
        asm push ds;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        if(((HeapNode near *)node_offset)->request_size)
            result=MOVE_NODE_OUT((HeapNode near *)node_offset);
        else result=0;
        asm pop ds;
    }
    HEAP_STATUS=result;
    return result;
}

unsigned int far pascal _loadds GET_HEAP_NODE_FLAGS(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    return ((HeapNode near *)node_offset)->flags;
}

/* Allocate a node in bank 0 for request bytes, with handle word output.
   mode 8 fixes it at the low end, 10h at the high end, otherwise it goes in
   the movable area; mode 400h lets the allocation use the 400h reserve
   (bank_flags & 1 while allocating).  When no space is found the status hook
   is called with (1, 100h); if it sets HEAP_STATUS back to 0 (it freed
   something) the allocation is retried.  When source is given (a node in
   bank `bank'), the new node takes it over: the descriptor data is copied
   (RH_COPY_DESCRIPTOR), the contents are read in through that bank's
   read_node, and the source is either kept as a valid copy (source flagged
   200h, banks 1 to 4: flag 2000h, bank_bits = bank<<3, word +14h = source) or
   released in its bank (release_node).  Returns the node, or 0. */
HeapNode near * near pascal ALLOC_BANK0_NODE(unsigned int mode,unsigned int far *output,
    unsigned int request,int bank,HeapNode near *source)
{
    HeapNode near *node;
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    if(mode&NODE_FIXED_LOW) node=ALLOC_FIXED_LOW(request);
    else if(mode&NODE_FIXED_HIGH) node=ALLOC_FIXED_HIGH(request);
    else node=HEAP_ALLOC_NODE(request);
    if(node) {
        ((struct HeapOutputNodeView near *)node)->output=output;
        node->flags|=mode&(NODE_KEEP_COPY|NODE_OVERLAY);
        if(source) {
            unsigned int key=node->key;
            asm push ds;
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
            if(source->request_size>request) source->request_size=request;
            RH_COPY_DESCRIPTOR(bank,0,source,node);
            ACTIVE_HEAP.read_node(source,key);
            ACTIVE_HEAP.release_node(source);
            asm pop ds;
            node->flags&=~NODE_HAS_COPY;
            node->bank_bits=0;
            node->flags&=~(NODE_MOVED_OUT|NODE_DISCARDED);
            RH_UPDATE_NODE_ADDRESS(node,1);
        } else RH_UPDATE_NODE_ADDRESS(node,1);
        node->flags|=mode&NODE_FIXED;
    }
    return node;
}

/* Change the mode of the block behind handle: the bits of mode selected by
   mask become its new flags, other bits are kept.  See the overview for the
   mode bits.  size is the new byte size for 1000h and for an allocation.
   The block is first brought back into bank 0 when it is elsewhere.  After
   "mode^=node->flags" mode holds the bits that change, so the tests of 8 and
   10h below toggle the fixed state.  Returns 0, 1000h (no memory), 1001h (no
   descriptors) or 1002h (bad handle), also in HEAP_STATUS; any error is
   passed to the status hook. */
unsigned int far pascal _loadds CHANGE_HEAP_NODE_MODE(unsigned int mode,unsigned int mask,
    unsigned int far *handle,unsigned int size)
{
    HeapNode near *node;
    HeapNode near *other;
    int bank;
    unsigned int result;
    int delta;
    result=0;
    HEAP_STATUS=0;
    if((result=RH_PREPARE_DESCRIPTORS())!=0 && (mode&(MODE_REQUESTS|NODE_FIXED))) goto out;
    result=0;
    if(mode&(MODE_ALLOCATE|MODE_ALLOCATE_ITEM)) {
        bank=0;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        node=0;
        /* Allocation: there is no existing node; ALLOC_BANK0_NODE makes it
           below. */
        mode&=mask;
    } else {
        bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node);
        if(bank>=BANKS) {
            result=0x1002;
            goto out;
        }
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        /* Existing block: merge mode with its flags (the transient bits
           800h, 1000h, 2000h and 4000h are not carried over). */
        mode=mode&mask|node->flags&~mask&~MODE_REQUESTS;
    }
    /* Free: drop the handle (a heap item is freed, a plain word cleared)
       and release the node in its bank. */
    if(mode&MODE_FREE) {
        if(node->flags&NODE_ITEM_HANDLE) HEAP_FREE_ITEM((struct HeapItem far *)handle);
        else *handle=0;
        ACTIVE_HEAP.release_node(node);
        goto out;
    }
    if(mode&(MODE_ALLOCATE|MODE_ALLOCATE_ITEM)) {
        if(!(node=ALLOC_BANK0_NODE(mode,handle,size,0,0))) {
            result=0x1000;
            goto out;
        }
    }
    /* Not in bank 0: bring the block in (at the new size for a resize),
       then tell its callback: operation 2 when it came from bank 4 (it was
       discarded and must be rebuilt), 5 when it came from another bank. */
    if(!(ACTIVE_HEAP.bank_flags&4)) {
        if(mode&MODE_RESIZE) {
            delta=size;
            mode&=~MODE_RESIZE;
        } else delta=node->request_size;
        if(!(node=ALLOC_BANK0_NODE(mode,handle,delta,bank,node))) {
            result=0x1000;
            goto out;
        }
        if(node->callback_index) {
            if(bank==DISCARD_BANK) CALL_NODE_CALLBACK(node,NODE_REBUILD,handle,*handle);
            else CALL_NODE_CALLBACK(node,NODE_BROUGHT_BACK,handle,*handle);
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        }
    }
    if(mode&MODE_RESIZE) {
        /* Resize: shrink, grow (locked while RESIZE_NODE may move it) or,
           for the same number of units, only record the new byte size. */
        delta=RH_ROUND_REQUEST(size)-node->size;
        if(delta<0) SHRINK_NODE(node,size);
        else if(delta>0) {
            node->flags|=NODE_LOCKED;
            /* Documented exception (dummy statement): the empty arm gives
               the original's reload of other before node=other. */
            if(!(other=RESIZE_NODE(node,size))) ;
            else node=other;
            node->flags&=~NODE_LOCKED;
            if(!other) {
                result=0x1000;
                goto out;
            }
        } else node->request_size=size;
    }
    /* mode becomes the set of changing bits and the flags take their new
       values of 1, 2, 20h, 40h and 200h. */
    mode^=node->flags;
    node->flags^=mode&(NODE_BANK_BITS|NODE_RECLAIMABLE|NODE_KEEP_COPY);
    /* Fixed-low state changes.  To fix: when the free node just below is
       the first movable one (head), slide the block down into it.  If the
       block is still above head it is copied into a new fixed-low node; if
       that fails the block is moved out to another bank and the call made
       again, which brings it back fixed.  A block at head only gets flag 8,
       and head and current move past it. */
    if(mode&NODE_FIXED_LOW) {
        if(node->flags&NODE_FIXED_LOW) UNFIX_LOW_NODE(node);
        else {
            other=node->previous;
            if((other->flags&NODE_FREE) && other==ACTIVE_HEAP.head) {
                ACTIVE_HEAP.move_node_lower(node,other->key);
                RHSWAP(other);
                RH_COALESCE_FREE(other);
            }
            if(node->key>ACTIVE_HEAP.head->key) {
                other=node;
                node->flags|=NODE_LOCKED;
                if(!(node=ALLOC_BANK0_NODE(node->flags|NODE_FIXED_LOW,handle,node->request_size,bank,node))) {
                    other->flags&=~NODE_LOCKED;
                    if(!MOVE_NODE_OUT(other)) {
                        result=CHANGE_HEAP_NODE_MODE(NODE_FIXED_LOW,NODE_FIXED_LOW,handle,0);
                        goto out;
                    }
                    result=0x1000;
                    goto out;
                }
                node->flags&=~NODE_LOCKED;
            } else {
                node->flags|=NODE_FIXED_LOW;
                if(ACTIVE_HEAP.head==node) ACTIVE_HEAP.head=node->next;
                if(ACTIVE_HEAP.current==node) ACTIVE_HEAP.current=node->next;
            }
        }
    }
    /* Fixed-high state: the same at the high end, with end and
       move_node_higher. */
    if(mode&NODE_FIXED_HIGH) {
        if(node->flags&NODE_FIXED_HIGH) UNFIX_HIGH_NODE(node);
        else {
            other=node->next;
            if((other->flags&NODE_FREE) && other->next==ACTIVE_HEAP.end) {
                delta=node->key;
                ACTIVE_HEAP.move_node_higher(node,node->key+other->size);
                node->key=delta;
                RHSWAP(node);
                if(ACTIVE_HEAP.head==node) ACTIVE_HEAP.head=other;
                else RH_COALESCE_FREE(other);
            }
            if(node->key+node->size<ACTIVE_HEAP.end->key) {
                other=node;
                node->flags|=NODE_LOCKED;
                if(!(node=ALLOC_BANK0_NODE(node->flags|NODE_FIXED_HIGH,handle,node->request_size,bank,node))) {
                    other->flags&=~NODE_LOCKED;
                    if(!MOVE_NODE_OUT(other)) {
                        result=CHANGE_HEAP_NODE_MODE(NODE_FIXED_HIGH,NODE_FIXED_HIGH,handle,0);
                        goto out;
                    }
                    result=0x1000;
                    goto out;
                }
                node->flags&=~NODE_LOCKED;
            } else {
                node->flags|=NODE_FIXED_HIGH;
                if(node->next==ACTIVE_HEAP.end) ACTIVE_HEAP.end=node;
                if(ACTIVE_HEAP.current==node) ACTIVE_HEAP.current=node->previous;
            }
        }
    }
out:
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    HEAP_STATUS=result;
    if(result) HEAP_HOOK_CALLSITE();
    return result;
}

/* Calls itself until the stack overflows.  No other near call in CODE_2
   reaches it. */
void near pascal CALL_SELF_FOREVER(void)
{
    CALL_SELF_FOREVER();
}
