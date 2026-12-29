/* target: PM_HPDESC */
/* opts: -mm -G -O -Z -p -r- -B -1 */
/* Protected-mode build (BCCX.OVY): nodes are 18h bytes (26-byte descriptors), every
   entry point makes bank 0 the active segment (HEAP_ACTIVE_SEGMENT, restored at
   exit); RH_GROW_DESCRIPTORS flags the bank busy (bank_flags bit 8) while the block
   is resized; RH_PREPARE_DESCRIPTORS first returns 1005h when DGROUP's limit word
   is below 10, takes the tracked-node count from a DGROUP word (HEAP_TRACKED_NODES),
   works the swap-style hook on banks 2 and 3, and pass 3 walks the node chain
   (DISCARD_OVERLAY_NODES_IN_CHAIN).  find_free_node takes a long request. */
/* Role: far-memory heap: the descriptor table: grow it, release flagged entries, prepare it
   for a request. Entry points: RH_GROW_DESCRIPTORS, RH_PREPARE_DESCRIPTORS. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: management of the heap's descriptor table, the array of 22-byte
   node descriptors (HeapNode) that every bank shares; HEAPMAIN.C's overview
   explains banks, nodes and handles.  The table is itself a block in bank 0
   (ACTIVE_HEAP.descriptor_block, entries from offset 1E0h); unused entries
   form a list from ACTIVE_HEAP.descriptor_head through next_free, and
   ACTIVE_HEAP.descriptor_count counts them (despite its name, it is the
   number of free entries: RNEWNODE decrements it, RRETNDES increments it).
   All bookkeeping is in bank 0's record, so these functions run with DS =
   HEAP_DESCRIPTOR_SEGMENTS[0].
   Before any operation that may need new descriptors (an allocation, a mode
   change, a new bank), callers run RH_PREPARE_DESCRIPTORS.  It wants 8 more
   free entries than there are reclaimable (tracked) nodes, probably so that
   every node that may be moved out to another bank can get a descriptor
   there.  It first grows the table, then compacts every bank (merging free
   nodes gives descriptors back), then discards overlay-code nodes. */
/* CODE_2:0017..0233, the heap's descriptor-bank management: growing the
   bank, freeing flagged handles, and RH_PREPARE_DESCRIPTORS, which makes room
   for eight more descriptors before an allocation (called by POOL_INIT in
   POOLINIT and by HPALLOCH).  Returns 0, or 1001h when no room could be made.

   Compiled C with inline asm, through TASM (-B): the original has TASM's
   "jmp short; nop" for a forward jump at 0051, which BCC's own code
   generator never emits.  The asm here is where the original's code is not
   BCC output: the CS-relative DS loads, the indexed bank load into DS, the
   mul/add size computation, the bl handle loop and rep stosb.  Plain segment
   loads are C assignments to _DS/_ES, as in HPALLOCH.

   Documented exceptions (pseudo-register reads):
   - _FLAGS&1 at 0038: the carry test (jae over a near jmp) on the size
     computation, which is asm (mul and add) so that end is stored only
     after the test;
   - _AX at 003D: the end offset that computation leaves in AX;
   - _CX at 00FE: the handle's node offset loaded by the asm loop. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
/* Descriptor-bank entry view: 26 bytes (the grow loop's stride; protected-mode
   nodes are 18h bytes plus the bank handle word); only the free-chain link at +14h, the same place as HeapNode.next_free, is used. */
typedef struct HeapDescriptor HeapDescriptor;
struct HeapDescriptor {
    unsigned char leading_fields[0x14];
    HeapDescriptor near *next_free;
    unsigned char trailing_fields[4];
};
extern unsigned int far HEAP_PROGRAM_DS;
/* Protected mode: DGROUP words used by the heap entry points. */
extern unsigned int HEAP_BANK0_SEGMENT;     /* program DS:06DA */
extern unsigned int HEAP_TRACKED_NODES;     /* DS:06DC */
extern unsigned int PM_FREE_SELECTORS;  /* DS:60C0: below 10, no descriptors can be made */
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
extern unsigned char far SWAP_EXCHANGE_ALLOWED;
/* Program-DS handle table, read through ES = ACTIVE_HEAP.program_segment. */
extern HeapNode near *HANDLE_RING_NODES[];
extern HeapNode near * near pascal RESIZE_NODE(HeapNode near *block,
    unsigned int end);
extern unsigned int near pascal DISCARD_NODE(HeapNode near *node);

/* Grow the descriptor bank by count entries: resize its block, add the new
   entries to the end of the free chain, zero them and link them in order. */
unsigned int near pascal RH_GROW_DESCRIPTORS(unsigned int count)
{
    HeapDescriptor near *old_end;
    HeapDescriptor near *end;
    HeapDescriptor near *entry;
    unsigned int result;
    unsigned int saved;
    result=0;
    /* Protected mode: run in bank 0 by making it the active segment (restored
       at the end) and flag the bank busy (bank_flags bit 8) while the block moves. */
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    saved=HEAP_ACTIVE_SEGMENT;
    HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[0];
    _DS=HEAP_ACTIVE_SEGMENT;
    old_end=(HeapDescriptor near *)ACTIVE_HEAP.descriptor_block->request_size;
    asm mov ax,count;
    asm mov dx,26;  /* sizeof(HeapDescriptor) */
    asm mul dx;
    asm add ax,old_end;
    if(_FLAGS&1) goto fail;
    end=(HeapDescriptor near *)_AX;
    ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags|8;
    if((entry=(HeapDescriptor near *)RESIZE_NODE(ACTIVE_HEAP.descriptor_block,
            (unsigned int)end))!=0) {
        ACTIVE_HEAP.descriptor_block=(HeapNode near *)entry;
        entry=(HeapDescriptor near *)ACTIVE_HEAP.descriptor_head;
        if(entry) {
            while(entry->next_free) entry=entry->next_free;
            entry->next_free=old_end;
        } else ACTIVE_HEAP.descriptor_head=(HeapNode near *)old_end;
        /* Clear the new entries, then chain them into the free list. */
        entry=old_end;
        asm push ds;
        asm pop es;
        asm push di;
        asm mov cx,end;
        asm sub cx,entry;
        asm mov di,old_end;
        asm xor ax,ax;
        asm cld;
        asm rep stosb;
        asm pop di;
        for(;entry<end;entry++) entry->next_free=entry+1;
        entry--;
        entry->next_free=0;
        ACTIVE_HEAP.descriptor_count+=count;
    } else {
fail:
        result=0x1001;
    }
    ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags&0xF7;
    _DS=ACTIVE_HEAP.program_segment;
    HEAP_ACTIVE_SEGMENT=saved;
    asm pop ds;
    return result;
}

/* Walk the program's handle table (byte index in bl), calling DISCARD_NODE
   on each node flagged NODE_OVERLAY until count of them have been tried, then call
   ACTIVE_HEAP.find_free_node(-1).  bl starts at HANDLE_RING_NEWEST, is decremented
   before each slot, wraps through 0 to FFh, and the walk ends when it is
   back at HANDLE_RING_NEWEST, so all 256 slots are visited unless the count
   runs out first; empty slots are skipped.
   The first load reads HEAP_DESCRIPTOR_SEGMENTS[0] through the DS it was
   entered with.  The only caller (RH_PREPARE_DESCRIPTORS, at 0215) has
   already set DS to descriptor bank 0, so this assumes bank 0's copy of
   that offset holds the same value as the program's; DGROUP below only
   names the symbol.  DS is not restored here; the caller does it. */
static void near pascal DISCARD_OVERLAY_NODES(unsigned int count)
{
    HeapNode near *node;
    unsigned int saved;
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    saved=HEAP_ACTIVE_SEGMENT;
    HEAP_ACTIVE_SEGMENT=HEAP_BANK0_SEGMENT;
    _DS=HEAP_ACTIVE_SEGMENT;
    _ES=ACTIVE_HEAP.program_segment;
    asm mov bl,es:[offset DGROUP:HANDLE_RING_NEWEST];
    asm xor bh,bh;
again:
    asm dec bl;
    asm shl bx,1;
    asm mov cx,es:[bx+offset DGROUP:HANDLE_RING_NODES];
    asm shr bx,1;
    asm jcxz skip;
    asm push es;
    asm push bx;
    node=(HeapNode near *)_CX;
    if(node->flags&NODE_OVERLAY) {
        DISCARD_NODE(node);
        if((count=count-1)==0) {
            asm add sp,4;     /* drop the saved es and bx */
            goto out;
        }
    }
    asm pop bx;
    asm pop es;
skip:
    asm cmp bl,es:[offset DGROUP:HANDLE_RING_NEWEST];
    asm jne again;
out:
    ACTIVE_HEAP.find_free_node(-1);
    _DS=ACTIVE_HEAP.program_segment;
    HEAP_ACTIVE_SEGMENT=saved;
    asm pop ds;
}

/* Walk the node chain from chain_head to chain_tail, calling DISCARD_NODE on
   each node flagged NODE_OVERLAY until count of them have been tried, then call
   ACTIVE_HEAP.find_free_node(-1).  After a node that was tried the walk goes down to
   the next node whose previous link is set (the chain is threaded). */
static void near pascal DISCARD_OVERLAY_NODES_IN_CHAIN(unsigned int count)
{
    HeapNode near *node;
    unsigned int saved;
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    saved=HEAP_ACTIVE_SEGMENT;
    HEAP_ACTIVE_SEGMENT=HEAP_DESCRIPTOR_SEGMENTS[0];
    _DS=HEAP_ACTIVE_SEGMENT;
    for(node=ACTIVE_HEAP.chain_head;node!=ACTIVE_HEAP.chain_tail;node=node->next) {
        if(node->flags&NODE_OVERLAY) {
            DISCARD_NODE(node);
            if((count=count-1)==0) break;
            if(node->previous==0) {
                while(node->previous==0) node=node->next;
                node=node->previous;
            }
        }
    }
    ACTIVE_HEAP.find_free_node(-1);
    _DS=ACTIVE_HEAP.program_segment;
    HEAP_ACTIVE_SEGMENT=saved;
    asm pop ds;
}

/* Make room for 8 more descriptors than are tracked: pass 0 grows the bank,
   pass 1 calls find_free_node(-1) in banks 0-4 whose segment is nonzero (bank 5 is
   skipped; banks 1 and 2 run with SWAP_GROW_FILE_ALLOWED/06FC set to 0/1), pass 2 frees
   flagged handles.  Five passes; passes 3 and 4 only recheck.  What the
   hook does with -1 is not known from this module. */
unsigned int near pascal RH_PREPARE_DESCRIPTORS(void)
{
    unsigned char pass;
    int bank;
    unsigned char saved_grow_allowed,saved_exchange_allowed;
    /* find_free_node is each bank's find-free-space hook (CONV_FIND_FREE_NODE,
       SWAP_MAKE_ROOM, EMS_FIND_FREE_NODE, EXT_FIND_FREE_NODE, a no-op in
       bank 5).  Called with -1, i.e. a request of FFFFh units, they compact
       the whole bank, which merges its free nodes and frees their
       descriptors.  Pass 2 discards nodes flagged 400h (probably overlay
       code) to bank 5 through DISCARD_NODE. */
    pass=0;
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    if(PM_FREE_SELECTORS<10) return 0x1005;
    while(pass<5) {
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        _AX=HEAP_TRACKED_NODES;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        if(_AX+8>ACTIVE_HEAP.descriptor_count) {
            if(pass==0) RH_GROW_DESCRIPTORS(20);
            else if(pass==1) {
                for(bank=0;bank<BANKS;bank++) {
                    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
                    asm mov bx,bank;
                    asm shl bx,1;
                    asm mov cx,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS[bx];
                    asm jcxz next;
                    asm mov ds,cx;
                    if(bank==DISCARD_BANK) continue;
                    if(bank==2 || bank==3) {
                        saved_grow_allowed=SWAP_GROW_FILE_ALLOWED;
                        saved_exchange_allowed=SWAP_EXCHANGE_ALLOWED;
                        SWAP_GROW_FILE_ALLOWED=0;
                        SWAP_EXCHANGE_ALLOWED=1;
                        ACTIVE_HEAP.find_free_node(-1);
                        SWAP_GROW_FILE_ALLOWED=saved_grow_allowed;
                        SWAP_EXCHANGE_ALLOWED=saved_exchange_allowed;
                    } else ACTIVE_HEAP.find_free_node(-1);
                next: ;
                }
            } else if(pass==2) DISCARD_OVERLAY_NODES(20);
            else if(pass==3) DISCARD_OVERLAY_NODES_IN_CHAIN(20);
            pass++;
        } else {
            asm pop ds;
            return 0;
        }
    }
    asm pop ds;
    return 0x1001;
}
