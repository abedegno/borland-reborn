/* target: TL_RHAPI */
/* opts: -mm -G -O -Z -p -r- -1 -B -zCCODE2 */
/* Role: TLINKX.OVY's protected-mode heap: the handle API entries
   SET_NODE_INFO, RH_HANDLE_TRY_FLAG40, RH_HANDLE_TRY_FLAG20,
   GET_HEAP_NODE_FLAGS and CHANGE_HEAP_NODE_MODE, with ALLOC_BANK0_NODE
   and CALL_SELF_FOREVER. */
/* Overview: the far entry points that the rest of TLINK uses on heap
   blocks, and the bank-0 allocation and mode change machinery behind them.
   See HEAPMAIN.C's overview for banks, nodes, handles and node flags.  A
   caller names a block by a far pointer to its handle word; the functions
   resolve it to a bank and node (BCC_POOL_RESOLVE_WORD), select the bank in
   DS, and report through HEAP_STATUS (and, on failure, the status hook
   HEAP_HOOK_CALLSITE, called with no arguments as in TLINK.EXE).
   TLINKX's file has TLINK.EXE's set of functions (five banks, bank 4 the
   discard bank; no ALLOC_BANK5_NODE, C31_*, lock entries, tag-mode,
   ADOPT_EXTERNAL_REGIONS, SPLIT_NODE_TAIL or ring functions, which BCCX.OVY
   has).  The first four entries are TLINK's unchanged.  ALLOC_BANK0_NODE
   and CHANGE_HEAP_NODE_MODE are TLINK's logic built the protected-mode way
   of BCCX.OVY: 186 code (-1), 24-byte nodes with 32-bit key and size, the
   output pointer at node+12h, selector upkeep (PM_FREE_SELECTOR,
   PM_SET_NODE_LIMIT, RH_UPDATE_NODE_ADDRESS mode 4 after a take-over), no
   fixed low/high nodes, and BCCX's 1005h exception in the descriptor
   check.  See each function's comment for what differs.

   Compiled through TASM (-B), as the neighbouring heap modules.  Inline asm
   is used for the CS-relative program-DS loads and for saving DS around
   bank switches.  Segment set-up is written as _DS= assignments; DS goes
   back to DGROUP as _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED).
   Documented exceptions: dummy statements, the (void)0 after the
   take-over's RH_UPDATE_NODE_ADDRESS in ALLOC_BANK0_NODE (a cross-jump
   barrier) and the empty arm in CHANGE_HEAP_NODE_MODE's resize (as in
   TLINK.EXE).  The status hook takes no arguments, as in TLINK.EXE. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "RHHOOK.H"
#include "DATA.H"
struct HeapItem;
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
extern unsigned int near pascal BCC_POOL_RESOLVE_WORD(unsigned int handle,
    unsigned int far *offset);
extern unsigned char near pascal REGISTER_FAR_CALLBACK(void far *info);
extern unsigned int near pascal RH_PREPARE_DESCRIPTORS(void);
extern unsigned int near pascal RH_TRY_FLAG20(HeapNode near *node);
extern unsigned int near pascal RH_TRY_FLAG40(HeapNode near *node);
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
extern unsigned int near pascal RH_DISPATCH_NODE(HeapNode near *node,
    unsigned int operation,void far *metadata,unsigned int option);
extern unsigned long near pascal RH_ROUND_REQUEST(unsigned int request);
extern void near pascal PM_FREE_SELECTOR(unsigned int selector);
extern void near pascal PM_SET_NODE_LIMIT(HeapNode near *node);
extern HeapNode near * near pascal RESIZE_NODE(HeapNode near *node,unsigned int size);
extern void near pascal SHRINK_NODE(HeapNode near *node,unsigned int request);
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);
extern HeapNode near * near pascal RH_COPY_DESCRIPTOR(unsigned int source_bank,
    unsigned int target_bank,HeapNode near *source,HeapNode near *target);

/* Register info as a far callback (REGISTER_FAR_CALLBACK gives a one-byte
   index) and store the index in the node's callback_index; the heap then reports
   moves and evictions of that block through RH_DISPATCH_NODE.  Returns 0,
   or 1002h for a bad handle or when registration fails. */
unsigned int far pascal _loadds SET_NODE_INFO(unsigned int far *handle,void far *info)
{
    unsigned int node_offset;
    int bank;
    bank=BCC_POOL_RESOLVE_WORD(*handle,(unsigned int far *)&node_offset);
    if(bank<5) {
        HEAP_STATUS=0;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        if((((HeapNode near *)node_offset)->callback_index=REGISTER_FAR_CALLBACK(info))!=0)
            return 0;
    }
    HEAP_STATUS=0x1002;
    return 0x1002;
}

/* Discard a bank-0 block to bank 4 (RH_TRY_FLAG40), after making sure there
   are spare descriptors.  Returns 0, or 1000h when the block is not in bank 0
   or no descriptors could be made; RH_TRY_FLAG40's own result is ignored. */
unsigned int far pascal _loadds RH_HANDLE_TRY_FLAG40(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    bank=BCC_POOL_RESOLVE_WORD(*handle,(unsigned int far *)&node_offset);
    if(bank==0 && RH_PREPARE_DESCRIPTORS()==0) {
        HEAP_STATUS=0;
        asm push ds;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        RH_TRY_FLAG40((HeapNode near *)node_offset);
        asm pop ds;
        return 0;
    }
    HEAP_STATUS=0x1000;
    return 0x1000;
}

/* Move a bank-0 block out to another bank (RH_TRY_FLAG20) to free its
   conventional memory; a block with no bytes (request_size 0) counts as done.
   Returns, and stores in HEAP_STATUS, 0 or 1000h. */
unsigned int far pascal _loadds RH_HANDLE_TRY_FLAG20(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank;
    unsigned int result;
    bank=BCC_POOL_RESOLVE_WORD(*handle,(unsigned int far *)&node_offset);
    result=0x1000;
    if(bank==0 && RH_PREPARE_DESCRIPTORS()==0) {
        asm push ds;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        if(((HeapNode near *)node_offset)->request_size)
            result=RH_TRY_FLAG20((HeapNode near *)node_offset);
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
    bank=BCC_POOL_RESOLVE_WORD(*handle,(unsigned int far *)&node_offset);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    return ((HeapNode near *)node_offset)->flags;
}

/* A used node keeps its far output pointer at +12h (it overlays the free
   list links), as in BCCX.OVY; real mode kept it at +0Eh. */
struct PmOutputNode {
    unsigned char preceding_observed_fields[0x12];
    unsigned int far *output;
};

/* Allocate a node in bank 0 for request bytes, with handle word output.
   TLINKX: one allocator (HEAP_ALLOC_NODE), as in BCCX.OVY, but none of
   BCCX's retries: no 400h reserve, no second memory bank and no status-hook
   retry; TLINK's fixed low/high allocation (mode 8, 10h) is gone too, and
   the fixed bits are no longer copied into the flags.  Only 200h and 400h
   of mode reach the node.  When source is given (a node in bank `bank'),
   the new node takes it over: the descriptor data is copied
   (RH_COPY_DESCRIPTOR), the contents are read in through that bank's
   hook_2a, and the source is released in its bank (hook_24), as in TLINK.
   Returns the node, or 0. */
HeapNode near * near pascal ALLOC_BANK0_NODE(unsigned int mode,unsigned int far *output,
    unsigned int request,int bank,HeapNode near *source)
{
    HeapNode near *node;
    unsigned long key;
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    node=HEAP_ALLOC_NODE(request);
    if(node) {
        ((struct PmOutputNode near *)node)->output=output;
        node->flags|=mode&0x600;
        if(source) {
            key=node->key;
            asm push ds;
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
            if(source->request_size>request) source->request_size=request;
            RH_COPY_DESCRIPTOR(bank,0,source,node);
            ACTIVE_HEAP.hook_2a(source,key);
            ACTIVE_HEAP.hook_24(source);
            asm pop ds;
            node->flags&=~0x2000;
            node->bank_bits=0;
            node->flags&=0xfe7f;
            RH_UPDATE_NODE_ADDRESS(node,4);
            /* Documented exception (dummy statement): keeps BCC from
               cross-jumping this call into the else arm's copy; the
               original has two separate calls.  (TLINK.EXE had a statement
               after the if/else here, node->flags|=mode&0x18.) */
            (void)0;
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
   any error is passed to the status hook.  TLINKX: TLINK's logic with
   BCCX.OVY's protected-mode changes: a descriptor shortage of 1005h does
   not stop a change to an existing block; there is no fixing at the low or
   high end (modes 8 and 10h are cleared from mode, and flags 8 and 10h
   simply change with the rest); a freed block releases its handle's
   selector (PM_FREE_SELECTOR); a resized block that keeps its size units
   gets its selector limit set again (PM_SET_NODE_LIMIT); sizes are 32-bit.
   None of BCCX's default heap segment, tracking counts, tag ring or
   other-bank copies. */
unsigned int far pascal _loadds CHANGE_HEAP_NODE_MODE(unsigned int mode,unsigned int mask,
    unsigned int far *handle,unsigned int size)
{
    HeapNode near *node;
    HeapNode near *other;
    int bank;
    unsigned int result;
    result=0;
    HEAP_STATUS=0;
    if((result=RH_PREPARE_DESCRIPTORS())!=0 && (mode&0x7818)
            && (result!=0x1005 || (mode&0x4800))) goto out;
    result=0;
    mode&=0xffe7;
    if(mode&0x4800) {
        bank=0;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        node=0;
        /* Allocation: there is no existing node; ALLOC_BANK0_NODE makes it
           below. */
        mode&=mask;
    } else {
        bank=BCC_POOL_RESOLVE_WORD(*handle,(unsigned int far *)&node);
        if(bank>=5) {
            result=0x1002;
            goto out;
        }
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        /* Existing block: merge mode with its flags (the transient bits
           800h, 1000h, 2000h and 4000h are not carried over). */
        mode=mode&mask|node->flags&~mask&0x87ff;
    }
    /* Free: release the handle's selector, drop the handle (a heap item is
       freed, a plain word cleared) and release the node in its bank. */
    if(mode&4) {
        PM_FREE_SELECTOR(*handle);
        if(node->flags&0x4000) HEAP_FREE_ITEM((struct HeapItem far *)handle);
        else *handle=0;
        ACTIVE_HEAP.hook_24(node);
        goto out;
    }
    if(mode&0x4800) {
        if(!(node=ALLOC_BANK0_NODE(mode,handle,size,0,0))) {
            result=0x1000;
            goto out;
        }
    }
    /* Not in bank 0: bring the block in (at the new size for a resize),
       then tell its callback: operation 2 when it came from bank 4 (it was
       discarded and must be rebuilt), 5 when it came from another bank. */
    if(!(ACTIVE_HEAP.bank_flags&4)) {
        {
            unsigned int request;
            if(mode&0x1000) {
                request=size;
                mode&=0xefff;
            } else request=node->request_size;
            if(!(node=ALLOC_BANK0_NODE(mode,handle,request,bank,node))) {
                result=0x1000;
                goto out;
            }
        }
        if(node->callback_index) {
            if(bank==4) RH_DISPATCH_NODE(node,2,handle,*handle);
            else RH_DISPATCH_NODE(node,5,handle,*handle);
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        }
    }
    if(mode&0x1000) {
        /* Resize: shrink, grow (locked while RESIZE_NODE may move it) or,
           for the same number of units, only record the new byte size and
           reset the selector limit. */
        long delta;
        delta=RH_ROUND_REQUEST(size)-node->size;
        if(delta<0) SHRINK_NODE(node,size);
        else if(delta>0) {
            node->flags|=0x8000;
            /* Documented exception (dummy statement): the empty arm gives
               the original's reload of other before node=other (as in
               TLINK). */
            if(!(other=RESIZE_NODE(node,size))) ;
            else node=other;
            node->flags&=0x7fff;
            if(!other) {
                result=0x1000;
                goto out;
            }
        } else {
            node->request_size=size;
            PM_SET_NODE_LIMIT(node);
        }
    }
    /* mode becomes the set of changing bits and the flags take their new
       values of 1, 2, 8, 10h, 20h, 40h and 200h. */
    mode^=node->flags;
    node->flags^=mode&0x27b;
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
