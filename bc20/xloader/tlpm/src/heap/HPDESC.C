/* target: TL_HPDESC */
/* opts: -mm -G -O -Z -p -r- -B -1 */
/* Protected-mode build (TLINKX.OVY): TLINK's descriptor logic with BCCX's
   protected-mode idioms.  Nodes and descriptors are 18h bytes (24-byte stride,
   free link at +14h).  Unlike BCCX's, RH_GROW_DESCRIPTORS runs in the DS it
   is given (no HEAP_ACTIVE_SEGMENT switch, no bank_flags busy flag), and
   RH_PREPARE_DESCRIPTORS has no flagged-handle passes (no DISCARD_OVERLAY_NODES,
   no DISCARD_OVERLAY_NODES_IN_CHAIN) and no swap-bank special case: pass 1 calls
   find_free_node(-1) in banks 0-3 (bank 4, the discard bank, is skipped), as in
   TLINK.  As in BCCX it first returns 1005h when DGROUP's limit word is below
   10 (with the pushed DS left on the stack, as the original does: leave
   discards it), the tracked-node count is a word at bank 0's +3Eh, and
   find_free_node takes a long request.  The bank segment load is C (_CX=...), as
   in TLINK: BCCX's all-asm load counts as more inline-asm bytes and makes
   BCC write the limit test's forward jump as jb/jmp (TASM's jmp short; nop)
   where TLINKX has a short jae. */
/* Role: far-memory heap: the descriptor table: grow it, prepare it for a request.
   Entry points: RH_GROW_DESCRIPTORS, RH_PREPARE_DESCRIPTORS. */
/* Overview: management of the heap's descriptor table, the array of 24-byte
   node descriptors (HeapNode) that every bank shares; HEAPMAIN.C's overview
   explains banks, nodes and handles.  The table is itself a block in bank 0
   (ACTIVE_HEAP.descriptor_block); unused entries form a list from
   ACTIVE_HEAP.descriptor_head through next_free, and
   ACTIVE_HEAP.descriptor_count counts them (despite its name, it is the
   number of free entries: RNEWNODE decrements it, RRETNDES increments it).
   All bookkeeping is in bank 0's record, so these functions run with DS =
   HEAP_DESCRIPTOR_SEGMENTS[0].
   Before any operation that may need new descriptors, callers run
   RH_PREPARE_DESCRIPTORS.  It wants 8 more free entries than there are
   tracked nodes.  It first grows the table, then compacts every bank
   (merging free nodes gives descriptors back).  Returns 0, 1001h when no
   room could be made, or 1005h when the limit word is below 10.

   Compiled C with inline asm, through TASM (-B), as BCCX's and TLINK's.
   Documented exceptions (pseudo-register reads):
   - _FLAGS&1: the carry test (jae over a near jmp) on the size computation,
     which is asm (mul and add) so that end is stored only after the test;
   - _AX: the end offset that computation leaves in AX. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
/* Descriptor-bank entry view: 24 bytes (the grow loop's stride, the
   protected-mode node size); only the free-chain link at +14h, the same place
   as HeapNode.next_free, is used. */
typedef struct HeapDescriptor HeapDescriptor;
struct HeapDescriptor {
    unsigned char leading_fields[0x14];
    HeapDescriptor near *next_free;
    unsigned char trailing_fields[2];
};
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int PM_FREE_SELECTORS;      /* program DS:05EA: free LDT selectors (HEAPMAIN.C); below 10, no descriptors can be made */
extern HeapNode near * near pascal RESIZE_NODE(HeapNode near *block,
    unsigned int end);

/* Grow the descriptor bank by count entries: resize its block, add the new
   entries to the end of the free chain, zero them and link them in order. */
unsigned int near pascal RH_GROW_DESCRIPTORS(unsigned int count)
{
    HeapDescriptor near *old_end;
    HeapDescriptor near *end;
    HeapDescriptor near *entry;
    unsigned int result;
    result=0;
    old_end=(HeapDescriptor near *)ACTIVE_HEAP.descriptor_block->request_size;
    asm mov ax,count;
    asm mov dx,24;  /* sizeof(HeapDescriptor) */
    asm mul dx;
    asm add ax,old_end;
    if(_FLAGS&1) goto fail;
    end=(HeapDescriptor near *)_AX;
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
    return result;
}

/* Make room for 8 more descriptors than are tracked: pass 0 grows the table by 20,
   pass 1 calls find_free_node(-1) in banks 0-3 whose segment is nonzero (bank 4, the
   discard bank, is skipped).  Five passes; passes 2 to 4 only recheck.  TLINK's
   version of the heap has no swap file and no flagged-handle pass. */
unsigned int near pascal RH_PREPARE_DESCRIPTORS(void)
{
    unsigned char pass;
    int bank;
    pass=0;
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    if(PM_FREE_SELECTORS<10) return 0x1005;
    while(pass<5) {
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        /* the tracked-node count */
        if(ACTIVE_HEAP.tracked_nodes+8>ACTIVE_HEAP.descriptor_count) {
            if(pass==0) RH_GROW_DESCRIPTORS(20);
            else if(pass==1) {
                for(bank=0;bank<BANKS;bank++) {
                    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
                    _CX=HEAP_DESCRIPTOR_SEGMENTS[bank];
                    asm jcxz next;
                    _DS=_CX;
                    if(bank==DISCARD_BANK) continue;
                    ACTIVE_HEAP.find_free_node(-1);
                next: ;
                }
            }
            pass++;
        } else {
            asm pop ds;
            return 0;
        }
    }
    asm pop ds;
    return 0x1001;
}
