/* target: PM_RHAPI */
/* opts: -mm -G -O -Z -p -r- -B -1 */
/* Role: CODE_2 far-memory heap: nodes, banks (conventional, EMS, extended, swap file),
   overlay support. Entry points: SET_NODE_INFO, DISCARD_HANDLE, ALLOC_DISCARDED_NODE,
   SET_MEMORY_LIMIT, GET_MEMORY_LIMIT, SET_NODE_REQUEST_SIZE, LOCK_HEAP_NODE,
   UNLOCK_HEAP_NODE (+9 more). Map of all sources: docs/SOURCE-MAP.md. */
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
     allocates the node in bank 5.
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
   - protected mode (BCCX.OVY): ADOPT_EXTERNAL_REGIONS has no free-before-assignment
     bug (free starts as the free size), and the paragraph shifts are gone. */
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
extern HeapNode near * near pascal NEW_DISCARDED_NODE(unsigned int request);
extern HeapNode near * near pascal ALLOC_FIXED_LOW(unsigned int request);
extern HeapNode near * near pascal ALLOC_FIXED_HIGH(unsigned int request);
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern unsigned int near pascal RECLAIM_FOR_SPACE(unsigned long needed,HeapNode near *first,
    HeapNode near *restart,HeapNode near *stop);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
extern unsigned int near cdecl CALL_BANK_HOOK(unsigned int bank,unsigned int operation,...);
extern unsigned int near pascal CALL_NODE_CALLBACK(HeapNode near *node,
    unsigned int operation,void far *metadata,unsigned int option);
extern unsigned long near pascal RH_ROUND_REQUEST(unsigned int request);
extern HeapNode near * near pascal RESIZE_NODE(HeapNode near *node,unsigned int size);
extern void near pascal PM_FREE_SELECTOR(unsigned int selector);
extern void near pascal PM_SET_NODE_LIMIT(HeapNode near *node);
extern void near pascal SHRINK_NODE(HeapNode near *node,unsigned int request);
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);
extern void near pascal UNTAG_NODE(HeapNode near *node);
extern void near pascal RING_REMOVE_NODE(HeapNode near *node);
extern void near pascal RING_PUSH_NODE(HeapNode near *node,unsigned char force);
extern unsigned int near pascal UNFIX_LOW_NODE(HeapNode near *node);
extern unsigned int near pascal UNFIX_HIGH_NODE(HeapNode near *node);
extern void near pascal RHSWAP(HeapNode near *node);
extern void near pascal RH_COALESCE_FREE(HeapNode near *node);
extern HeapNode near * near pascal RNEWNODE(void);
extern void near pascal RHLINK(HeapNode near *after,HeapNode near *node);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
extern HeapNode near * near pascal RHSLICE(HeapNode near *node,unsigned long size,
    unsigned char mode);
extern unsigned int near pascal RH_GROW_DESCRIPTORS(unsigned int count);
extern HeapNode near * near pascal GATHER_FREE_AT_HIGH_END(unsigned long needed,
    HeapNode near *stop,HeapNode near *start);
extern unsigned int near pascal OVR_READ_AT_OFFSET(unsigned int target,
    unsigned long key,unsigned long size);
extern void near cdecl _OvrPrepare(void);    /* takes the region segment in ES */
extern HeapNode near * near pascal RH_COPY_DESCRIPTOR(unsigned int source_bank,
    unsigned int target_bank,HeapNode near *source,HeapNode near *target);

/* Protected mode: the heap segments live in the extender's data (DS:06DE on),
   and two words choose which one the heap code addresses by default. */
extern unsigned int HEAP_ACTIVE_SEGMENT;    /* DS:06D8 */
extern unsigned int HEAP_BANK0_SEGMENT;     /* DS:06DA */
/* A used node keeps its far output pointer at +12h (it overlays the free
   list links); real mode kept it at +0Eh. */
struct PmOutputNode {
    unsigned char preceding_observed_fields[0x12];
    unsigned int far *output;
};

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

/* Discard a block of bank 0 or 1 to bank 5 (DISCARD_NODE), after making
   sure there are spare descriptors.  Returns 0, or 1000h when the block is
   in another bank or no descriptors could be made; DISCARD_NODE's own
   result is ignored.  Protected mode: bank 1 is accepted too, and the
   default heap segment is switched to the block's bank for the call. */
unsigned int far pascal _loadds DISCARD_HANDLE(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    unsigned int saved;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    if((bank==0 || bank==1) && RH_PREPARE_DESCRIPTORS()==0) {
        saved=HEAP_ACTIVE_SEGMENT;
        HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[bank];
        HEAP_STATUS=0;
        asm push ds;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        DISCARD_NODE((HeapNode near *)node_offset);
        asm pop ds;
        HEAP_ACTIVE_SEGMENT=saved;
        return 0;
    }
    HEAP_STATUS=0x1000;
    return 0x1000;
}

/* Create a block of request bytes that has no memory yet: a node in bank 5
   with flags 761h (discardable, reclaimable, 400h, bank-5 copy), output as
   its handle word and info registered as its callback.  The handle gets the
   node's descriptor index.  Probably used for overlay code that the callback
   loads on first use.  Returns 0, or 1002h (no info or no descriptors). */
unsigned int far pascal _loadds ALLOC_DISCARDED_NODE(unsigned int far *output,
    unsigned int request,void far *info)
{
    HeapNode near *node;
    if(info && RH_PREPARE_DESCRIPTORS()==0) {
        HEAP_STATUS=0;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[DISCARD_BANK];
        node=NEW_DISCARDED_NODE(request);
        node->request_size=request;
        node->flags=1|NODE_RECLAIMABLE|NODE_DISCARDED|NODE_KEEP_COPY|NODE_OVERLAY;
        ((struct PmOutputNode near *)node)->output=output;
        node->callback_index=REGISTER_FAR_CALLBACK(info);
        RH_UPDATE_NODE_ADDRESS(node,3);
        return 0;
    }
    HEAP_STATUS=0x1002;
    return 0x1002;
}

/* Set the memory limit, in bytes: overlay_reserve of banks 0 and 1 (the reserve
   kept for nodes flagged 400h, see RH_AVAILABLE_SPACE) becomes limit, or the
   most that is available (overlay_size plus the free space of both banks) if that
   is less.  When the limit exceeds what is available, blocks are reclaimed
   once (from bank 0, then bank 1) first.  Returns the new limit.  PIN_SEGMENT
   raises it briefly.  Protected mode: the sizes are bytes, so there is no
   paragraph rounding or shifting, and bank 1 takes part. */
unsigned long far pascal _loadds SET_MEMORY_LIMIT(unsigned long limit)
{
    unsigned long available;
    unsigned long wanted;
    unsigned long result;
    unsigned char reclaimed;
    unsigned int saved;
    reclaimed=0;
    saved=HEAP_ACTIVE_SEGMENT;
    wanted=limit;
again:
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    available=ACTIVE_HEAP.overlay_size+ACTIVE_HEAP.free_size;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    asm mov cx,word ptr HEAP_DESCRIPTOR_SEGMENTS[2];
    asm jcxz no_bank1;
    asm mov ds,cx;
    available+=ACTIVE_HEAP.overlay_size+ACTIVE_HEAP.free_size;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
no_bank1:
    if(available<wanted && reclaimed==0) {
        HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[0];
        _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        if(RECLAIM_FOR_SPACE(wanted-ACTIVE_HEAP.overlay_size,ACTIVE_HEAP.current,ACTIVE_HEAP.head,
                ACTIVE_HEAP.end)) {
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            asm mov cx,word ptr HEAP_DESCRIPTOR_SEGMENTS[2];
            asm jcxz no_reclaim1;
            HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[1];
            asm mov ds,cx;
            RECLAIM_FOR_SPACE(wanted-ACTIVE_HEAP.overlay_size,ACTIVE_HEAP.current,ACTIVE_HEAP.head,
                ACTIVE_HEAP.end);
        }
no_reclaim1:
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        reclaimed=1;
        goto again;
    }
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    available=ACTIVE_HEAP.overlay_reserve=wanted<available?wanted:available;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    HEAP_ACTIVE_SEGMENT=saved;
    asm mov cx,word ptr HEAP_DESCRIPTOR_SEGMENTS[2];
    asm jcxz no_set1;
    asm mov ds,cx;
    ACTIVE_HEAP.overlay_reserve=available;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
no_set1:
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    result=ACTIVE_HEAP.overlay_reserve;
    return result;
}

/* Return overlay_reserve of the bank-0 heap, the limit set by SET_MEMORY_LIMIT,
   in bytes. */
unsigned long far pascal _loadds GET_MEMORY_LIMIT(void)
{
    unsigned long result;
    _DS=HEAP_BANK0_SEGMENT;
    result=ACTIVE_HEAP.overlay_reserve;
    return result;
}

/* Set the byte size (request_size) of a block that is in bank 5 (not loaded).
   Returns 0, or 1002h when the block is elsewhere. */
unsigned int far pascal _loadds SET_NODE_REQUEST_SIZE(unsigned int far *handle,unsigned int request)
{
    unsigned int node_offset;
    int bank;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    if(bank==DISCARD_BANK) {
        HEAP_STATUS=0;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[DISCARD_BANK];
        ((HeapNode near *)node_offset)->request_size=request;
        return 0;
    }
    HEAP_STATUS=0x1002;
    return 0x1002;
}

/* Lock a block (flag NODE_LOCKED): it is then never tagged or reclaimed (moved
   out of bank 0), though compaction may still move it within the bank.
   UNLOCK_HEAP_NODE clears the flag. */
void far pascal _loadds LOCK_HEAP_NODE(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    ((HeapNode near *)node_offset)->flags|=NODE_LOCKED;
}

void far pascal _loadds UNLOCK_HEAP_NODE(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    ((HeapNode near *)node_offset)->flags&=~NODE_LOCKED;
}

/* Move a bank-0 block out to another bank (MOVE_NODE_OUT) to free its
   conventional memory; a block with no bytes (request_size 0) counts as done.
   Returns, and stores in HEAP_STATUS, 0 or 1000h. */
unsigned int far pascal _loadds MOVE_HANDLE_OUT(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    unsigned int result;
    unsigned int saved;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    result=0x1000;
    if((bank==0 || bank==1) && RH_PREPARE_DESCRIPTORS()==0) {
        saved=HEAP_ACTIVE_SEGMENT;
        HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[bank];
        asm push ds;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        if(((HeapNode near *)node_offset)->request_size)
            result=MOVE_NODE_OUT((HeapNode near *)node_offset);
        else result=0;
        asm pop ds;
        HEAP_ACTIVE_SEGMENT=saved;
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

/* Protected mode: the count of tracked (reclaimable) nodes is a word in the
   program's data segment (DS:06DC), reached through program_segment, and
   tracked_size sits at +4Ah of the heap record (see RHHEAP.H, which has a
   tracked_nodes word there). */
extern unsigned int near TRACKED_NODES;    /* DS:06DC, read through ES */
struct PmHeapTail {
    unsigned char leading[0x4a];
    unsigned long tracked_size;     /* +4Ah */
};
#define TRACKED_SIZE (((struct PmHeapTail near *)&ACTIVE_HEAP)->tracked_size)

/* Allocate a node in bank 0 for request bytes, with handle word output.
   Protected mode: there is one allocator (HEAP_ALLOC_NODE), no fixed low or
   high allocation.  When mode has bits 4000h, 200h, 400h or 20h the default
   heap segment is reset to bank 0 first.  Mode 400h lets the allocation use
   the 400h reserve (bank_flags & 1 while allocating).  When no space is found
   the allocation is tried once more in the other memory bank (bank 1 when
   the heap is bank 1, else, unless mode has 4000h, bank 0 or 1); when that
   fails too the status hook is called with (1, 100h), and if it sets
   HEAP_STATUS back to 0 (it freed something) the allocation starts again.
   When source is given (a node in bank `bank'), the new node takes it over:
   the descriptor data is copied (RH_COPY_DESCRIPTOR, passing this heap's
   bank number), the contents are read in through that bank's read_node, and
   the source is either kept as a valid copy (source flagged 200h, banks 2 to
   4: flag 2000h, bank_bits = bank<<3, word +18h = source) or released in its
   bank (release_node).  Returns the node, or 0. */
HeapNode near * near pascal ALLOC_BANK0_NODE(unsigned int mode,unsigned int far *output,
    unsigned int request,int bank,HeapNode near *source)
{
    HeapNode near *node;
    unsigned char tried;
    unsigned long key;
    unsigned int heap_bank;
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
retry:
    if(mode&(NODE_MAY_MOVE_OUT|NODE_KEEP_COPY|NODE_OVERLAY|MODE_ALLOCATE_ITEM)) HEAP_ACTIVE_SEGMENT=HEAP_BANK0_SEGMENT;
    tried=0;
again:
    _DS=HEAP_ACTIVE_SEGMENT;
    if(mode&NODE_OVERLAY) ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags|1;
    node=HEAP_ALLOC_NODE(request);
    ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags&~1;
    if(!node && !tried) {
        tried=1;
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        if(HEAP_ACTIVE_SEGMENT==HEAP_DESCRIPTOR_SEGMENTS[1]) {
            if(!(mode&MODE_ALLOCATE_ITEM)) {
                HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[0];
                goto again;
            }
        } else if(HEAP_DESCRIPTOR_SEGMENTS[1]) {
            HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[1];
            goto again;
        }
    }
    if(!node) {
#ifdef BCX      /* here DS is the bank's again after a hook that freed nothing: the code below reads node */
        asm push ds;
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        HEAP_HOOK_CALLSITE(1,0x100);
        if(HEAP_STATUS==0) {
            asm pop ds;
            goto retry;
        }
        asm pop ds;
#else
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        HEAP_HOOK_CALLSITE(1,0x100);
        if(HEAP_STATUS==0) goto retry;     /* shape goto: the hook freed memory */
#endif
    }
    if(node) {
        ((struct PmOutputNode near *)node)->output=output;
        node->flags|=mode&(NODE_KEEP_COPY|NODE_OVERLAY);
        if(source) {
            key=node->key;
            heap_bank=ACTIVE_HEAP.bank_number;
            asm push ds;
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
            if(source->request_size>request) source->request_size=request;
            RH_COPY_DESCRIPTOR(bank,heap_bank,source,node);
            ACTIVE_HEAP.read_node(source,key);
            if((source->flags&NODE_KEEP_COPY) && bank>=2 && bank<DISCARD_BANK) {
                asm pop ds;
                node->flags|=NODE_HAS_COPY;
                asm mov al,byte ptr bank;
                asm mov cl,3;
                asm shl al,cl;
                asm or al,byte ptr DGROUP:ACTIVE_HEAP.bank_number;
                node->bank_bits=_AL;
                ((struct HeapReleaseNode near *)node)->bank_handle=(unsigned int)source;
            } else {
                ACTIVE_HEAP.release_node(source);
                asm pop ds;
                node->flags&=~NODE_HAS_COPY;
                node->bank_bits=ACTIVE_HEAP.bank_number;
            }
            if(node->flags&NODE_OVERLAY) ACTIVE_HEAP.overlay_size+=node->size;
            node->flags&=~(NODE_MOVED_OUT|NODE_DISCARDED);
            RH_UPDATE_NODE_ADDRESS(node,4);
            if(node->flags&NODE_RECLAIMABLE) {
                _ES=ACTIVE_HEAP.program_segment;
                asm inc word ptr es:TRACKED_NODES;
                TRACKED_SIZE+=node->size;
            }
        } else RH_UPDATE_NODE_ADDRESS(node,1);
    }
    return node;
}

/* Change the mode of the block behind handle: the bits of mode selected by
   mask become its new flags, other bits are kept.  See the overview for the
   mode bits.  size is the new byte size for 1000h and for an allocation.
   The block is first brought back into bank 0 when it is elsewhere.  After
   "mode^=node->flags" mode holds the bits that change.  Returns 0, 1000h (no
   memory), 1001h (no descriptors) or 1002h (bad handle), also in HEAP_STATUS;
   any error is passed to the status hook.  Protected mode: the default heap
   segment is saved and restored around the call; there is no fixing at the
   low or high end (modes 8 and 10h, which are cleared from mode), so the
   code for them is gone and flags 8 and 10h simply change with the rest; a
   freed block also releases its handle's selector (PM_FREE_SELECTOR) and a
   resized block that keeps its size units gets its selector limit set again
   (PM_SET_NODE_LIMIT). */
unsigned int far pascal _loadds CHANGE_HEAP_NODE_MODE(unsigned int mode,unsigned int mask,
    unsigned int far *handle,unsigned int size)
{
    HeapNode near *node;
    HeapNode near *other;
    int bank;
    unsigned int result;
    unsigned int saved;
    result=0;
    saved=HEAP_ACTIVE_SEGMENT;
    HEAP_STATUS=0;
    HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[0];
    if((result=RH_PREPARE_DESCRIPTORS())!=0 && (mode&(MODE_REQUESTS|NODE_FIXED))
            && (result!=0x1005 || (mode&(MODE_ALLOCATE|MODE_ALLOCATE_ITEM)))) {
        if(mode!=MODE_BRING_BACK) goto out;
        bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node);
        asm push ds;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        if(node->flags&NODE_OVERLAY) {
            asm pop ds;
        } else {
            asm pop ds;
            goto out;
        }
    }
    result=0;
    mode&=~NODE_FIXED;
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
        if(bank==0 || bank==1) HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[bank];
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        /* Existing block: merge mode with its flags (the transient bits
           800h, 1000h, 2000h and 4000h are not carried over).  A tagged
           block is touched: untagged and put in the newest ring slot. */
        mode=mode&mask|node->flags&~mask&~MODE_REQUESTS;
        if(node->flags&NODE_TAGGED) {
            UNTAG_NODE(node);
            RING_REMOVE_NODE(node);
            RING_PUSH_NODE(node,0);
        }
    }
    /* Free: release the handle's selector, drop the handle (a heap item is
       freed, a plain word cleared) and release the node in its bank. */
    if(mode&MODE_FREE) {
        PM_FREE_SELECTOR(*handle);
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
       then tell its callback: operation 2 when it came from bank 5 (it was
       discarded and must be rebuilt), 5 when it came from another bank. */
    if(!(ACTIVE_HEAP.bank_flags&4)) {
        {
            unsigned int request;
            if(mode&MODE_RESIZE) {
                request=size;
                mode&=~MODE_RESIZE;
            } else request=node->request_size;
            if(node->flags&NODE_OVERLAY) mode|=NODE_OVERLAY;
            if(!(node=ALLOC_BANK0_NODE(mode,handle,request,bank,node))) {
                result=0x1000;
                goto out;
            }
        }
        if(node->callback_index) {
            if(bank==DISCARD_BANK) CALL_NODE_CALLBACK(node,NODE_REBUILD,handle,*handle);
            else CALL_NODE_CALLBACK(node,NODE_BROUGHT_BACK,handle,*handle);
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_ACTIVE_SEGMENT;
        }
    }
    if(mode&MODE_RESIZE) {
        /* Resize: a copy in another bank is now stale and is released;
           then shrink, grow (locked while RESIZE_NODE may move it) or, for
           the same number of units, only record the new byte size. */
        long delta;
        delta=RH_ROUND_REQUEST(size)-node->size;
        if(node->flags&NODE_HAS_COPY) {
            CALL_BANK_HOOK(node->bank_bits>>3,BANK_RELEASE_NODE,
                ((struct HeapReleaseNode near *)node)->bank_handle);
            node->flags&=~NODE_HAS_COPY;
        }
        if(delta<0) SHRINK_NODE(node,size);
        else if(delta>0) {
            node->flags|=NODE_LOCKED;
            /* A failed resize reloads the heap segment of the block's bank
               (the block may have been moved out of it). */
            if(!(other=RESIZE_NODE(node,size))) {
                asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
                HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[bank];
                _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
            } else node=other;
            node->flags&=~NODE_LOCKED;
            if(!other) {
                result=0x1000;
                goto out;
            }
        } else {
            node->request_size=size;
            PM_SET_NODE_LIMIT(node);
        }
    }
    if(node->flags&NODE_RECLAIMABLE) {
        if(!(mode&NODE_RECLAIMABLE)) {
            _ES=ACTIVE_HEAP.program_segment;
            asm dec word ptr es:TRACKED_NODES;
            TRACKED_SIZE-=node->size;
        }
    } else if(mode&NODE_RECLAIMABLE) {
        _ES=ACTIVE_HEAP.program_segment;
        asm inc word ptr es:TRACKED_NODES;
        TRACKED_SIZE+=node->size;
    }
    /* Above: count the block into or out of the tracked (reclaimable)
       totals.  Now mode becomes the set of changing bits and the flags take
       their new values of 1, 2, 8, 10h, 20h, 40h and 200h; when 200h is
       cleared, the copy kept in another bank is released. */
    mode^=node->flags;
    node->flags^=mode&(NODE_BANK_BITS|NODE_FIXED|NODE_RECLAIMABLE|NODE_KEEP_COPY);
    if((mode&NODE_KEEP_COPY) && !(node->flags&NODE_KEEP_COPY) && (node->flags&NODE_HAS_COPY)) {
        CALL_BANK_HOOK(node->bank_bits>>3,BANK_RELEASE_NODE,
            ((struct HeapReleaseNode near *)node)->bank_handle);
        node->flags&=~NODE_HAS_COPY;
    }
    /* Keep the handle ring in step: a block no longer reclaimable leaves its
       slot; a reclaimable, unfixed block is pushed in as the newest. */
    if((node->flags&(NODE_RECLAIMABLE|NODE_IN_RING))==NODE_IN_RING) RING_REMOVE_NODE(node);
    if((node->flags&NODE_RECLAIMABLE) && !(node->flags&(NODE_FIXED|NODE_IN_RING)) && (ACTIVE_HEAP.bank_flags&2))
        RING_PUSH_NODE(node,1);
out:
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    HEAP_ACTIVE_SEGMENT=saved;
    HEAP_STATUS=result;
    if(result) HEAP_HOOK_CALLSITE(1,result);
    return result;
}

/* Apply CHANGE_HEAP_NODE_MODE(mode, mask) to every used node, in every bank
   that is set up, whose owner tag (owner_tag) is tag, or the default owner
   tag when tag is 0.  Stops at and returns the first error, else 0. */
unsigned int far pascal _loadds CHANGE_TAG_NODES_MODE(unsigned int mode,unsigned int mask,
    unsigned int tag)
{
    HeapNode near *node;
    int bank;
    unsigned int result;
    if(tag==0) tag=HEAP_DEFAULT_OWNER_TAG;
    for(bank=0;bank<BANKS;bank++) {
        asm mov bx,bank;
        asm shl bx,1;
        asm mov cx,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS[bx];
        asm jcxz next;
        asm mov ds,cx;
        for(node=ACTIVE_HEAP.chain_head->next;node!=ACTIVE_HEAP.chain_tail;) {
            if(!(node->flags&NODE_FREE) && node->owner_tag==tag) {
                if((result=CHANGE_HEAP_NODE_MODE(mode,mask,
                        ((struct PmOutputNode near *)node)->output,0))!=0)
                    return result;
            }
            /* A node released by the call has previous 0 (RRETNDES clears
               it) but keeps its next link: follow next to a live node. */
            if(!node->previous) {
                while(!node->previous) node=node->next;
            } else node=node->next;
        }
        asm mov ax,DGROUP;
        asm mov ds,ax;
    next: ;
    }
    return 0;
}

/* Cut a free node to size units and put the rest in a new free node right
   after it, which also becomes the free cursor.  free_size is lowered by the
   tail first because ADD_FREE_NODE adds the tail back; the caller then takes
   node off the free list (RHSLICE).  Returns the tail.  Used by
   ADOPT_EXTERNAL_REGIONS. */
HeapNode near * near pascal SPLIT_NODE_TAIL(HeapNode near *node,unsigned long size)
{
    HeapNode near *rest;
    rest=RNEWNODE();
    rest->size=node->size-size;
    node->size=size;
    ACTIVE_HEAP.free_size-=rest->size;
    rest->key=node->key+size;
    RHLINK(node,rest);
    rest->flags=NODE_FREE;
    ADD_FREE_NODE(rest);
    ACTIVE_HEAP.free_cursor=rest;
    return rest;
}

/* The unread_* bytes are not touched by this code.  handle (+0Eh), chain
   (+12h) and next (+1Ch) sit where OVRMGR.ASM's overlay header keeps
   OVH_HANDLE, OVH_NEXT and OVH_CHAIN. */
struct RegionHeader {
    unsigned char leading_fields[4];
    unsigned long size;
    unsigned int request;
    unsigned char unread_0a[4];
    unsigned int handle;
    unsigned char unread_10[2];
    unsigned int chain;         /* +12h: read only by the asm walk (es:[12h]) */
    unsigned char unread_14[8];
    unsigned int next;
};
union RegionAddress {
    struct RegionHeader far *header;
    struct { unsigned int offset,segment; } words;
};

/* Bring a chain of external regions into the heap as bank-0 nodes; called
   once at start-up with the segments of INIT_REGION_START_MARK and
   INIT_END_C_START_MARK.  Each region starts with a RegionHeader: byte size
   at +4, request at +8, its heap handle at +0Eh, links at +12h and +1Ch.
   The fields' meaning is known only from this code; the regions are
   probably overlay code already in memory.  Steps: work out how much of
   target's chain fits (below source's size and the free space), get
   descriptors, gather that much free space at the high end, fill it
   (OVR_READ_AT_OFFSET), then walk the regions: each one that does not
   already live in bank 0 or 1 gets a node carved from the gathered space,
   takes over its old descriptor (kept as a copy in banks 2 to 4, else
   released), joins the handle ring, and is prepared by the overlay manager
   (_OvrPrepare with ES = the region).  Protected mode: sizes are bytes
   (no paragraph shifts), free starts as the free size, and the default heap
   segment is saved and restored (not on the early returns). */
void far pascal _loadds ADOPT_EXTERNAL_REGIONS(unsigned int target,unsigned int source)
{
    union RegionAddress block;
    unsigned long free;
    unsigned long limit;
    unsigned long key;
    int count;
    HeapNode near *node;
    HeapNode near *rest;
    unsigned int node_offset;
    int bank;
    unsigned int saved;
    limit=0xFFFFFFFFUL;
    count=0;
    saved=HEAP_ACTIVE_SEGMENT;
    HEAP_ACTIVE_SEGMENT=HEAP_BANK0_SEGMENT;
    _DS=HEAP_ACTIVE_SEGMENT;
    block.words.offset=0;
    if(source) {
        block.words.segment=source;
        limit=block.header->size;
    }
    /* Protected mode: target is a selector; flipping bit 3 gives the
       selector of its alias (the table bit), used from here on. */
    block.words.segment=target=target^8;
    free=ACTIVE_HEAP.free_size;
    if(free+block.header->size<limit) limit=free+block.header->size;
    /* Count the leading regions of target's chain until the first whose size
       is not below limit (signed test, jns). */
    asm mov cx,target;
    asm mov es,cx;
walk:
    asm mov cx,es:[12h];
    asm jcxz walked;
    asm mov es,cx;
    asm mov ax,es:[4];
    asm mov dx,es:[6];
    asm sub ax,word ptr limit;
    asm sbb dx,word ptr limit+2;
    asm jns walked;
    count++;
    asm jmp short walk;
walked:
    if(_ES==target) return;     /* pseudo-register read: the walk's last segment */
    if(RH_GROW_DESCRIPTORS(count*3)) return;
    limit-=block.header->size;
    if(limit>ACTIVE_HEAP.free_size) limit=ACTIVE_HEAP.free_size;
    if(!(node=GATHER_FREE_AT_HIGH_END(limit,ACTIVE_HEAP.head,ACTIVE_HEAP.end))) goto done;
    if(OVR_READ_AT_OFFSET(target,node->key,limit)) return;
    free=block.header->size;
    key=node->key;
    while(block.words.segment) {
        asm push ds;
        _DS=ACTIVE_HEAP.program_segment;
        bank=RESOLVE_HANDLE(block.header->handle,(unsigned int far *)&node_offset);
        asm pop ds;
        /* Already in bank 0 or 1.  The test reads node (the gathered space),
           not the resolved node_offset; probably an oversight in the
           original, kept as the bytes have it. */
        if(bank==0 || bank==1) {
            if(node->flags&NODE_TAGGED) {
                UNTAG_NODE(node);
                RING_REMOVE_NODE(node);
                RING_PUSH_NODE(node,0);
            }
        } else {
            unsigned int heap_bank;
            limit=block.header->size-free;
            limit+=key;
            if(limit-node->key>0) node=SPLIT_NODE_TAIL(node,limit-node->key);
            rest=RHSLICE(node,RH_ROUND_REQUEST(block.header->request),0);
            node->request_size=block.header->request;
            heap_bank=ACTIVE_HEAP.bank_number;
            asm push ds;
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
            RH_COPY_DESCRIPTOR(bank,heap_bank,(HeapNode near *)node_offset,node);
            if(bank>=2 && bank<DISCARD_BANK) {
                asm pop ds;
                node->flags|=NODE_HAS_COPY;
                asm mov al,byte ptr bank;
                asm mov cl,3;
                asm shl al,cl;
                asm or al,byte ptr DGROUP:ACTIVE_HEAP.bank_number;
                node->bank_bits=_AL;
                ((struct HeapReleaseNode near *)node)->bank_handle=node_offset;
            } else {
                ACTIVE_HEAP.release_node((HeapNode near *)node_offset);
                asm pop ds;
                node->bank_bits=ACTIVE_HEAP.bank_number;
            }
            ACTIVE_HEAP.overlay_size+=node->size;
            node->flags&=~(NODE_MOVED_OUT|NODE_DISCARDED);
            RH_UPDATE_NODE_ADDRESS(node,4);
            if(node->flags&NODE_RECLAIMABLE) {
                _ES=ACTIVE_HEAP.program_segment;
                asm inc word ptr es:TRACKED_NODES;
                TRACKED_SIZE+=node->size;
            }
            if(!(node->flags&NODE_IN_RING)) RING_PUSH_NODE(node,1);
            _ES=block.words.segment;
            _OvrPrepare();
            node=rest;
        }
        block.words.segment=block.header->next;
    }
done:
    _DS=ACTIVE_HEAP.program_segment;
    HEAP_ACTIVE_SEGMENT=saved;
}

/* Mark the block behind handle as just used: untag it, clear its old ring
   slot and store it in the newest slot (RING_PUSH_NODE without force).
   Keeps the caller's DS; protected mode also saves and restores the default
   heap segment. */
void near pascal MOVE_NODE_TO_RING_HEAD(unsigned int handle)
{
    unsigned int saved;
    unsigned int node_offset;
    int bank;
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    bank=RESOLVE_HANDLE(handle,(unsigned int far *)&node_offset);
    saved=HEAP_ACTIVE_SEGMENT;
    HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[bank];
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    UNTAG_NODE((HeapNode near *)node_offset);
    RING_REMOVE_NODE((HeapNode near *)node_offset);
    RING_PUSH_NODE((HeapNode near *)node_offset,0);
    _DS=ACTIVE_HEAP.program_segment;
    HEAP_ACTIVE_SEGMENT=saved;
    asm pop ds;
}

/* Calls itself until the stack overflows.  No other near call in CODE_2
   reaches it. */
void near pascal CALL_SELF_FOREVER(void)
{
    CALL_SELF_FOREVER();
}
