/* target: PM_HPSLICE */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: RHSLICE splits a free node to a requested size; RH_COALESCE_FREE
   merges free neighbours. Entry points: RHSLICE, RH_COALESCE_FREE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: cutting and merging nodes within the active bank (see
   HEAPMAIN.C's overview for nodes, the address-ordered chain and the free
   list).  Every allocator ends in RHSLICE: it takes a free node, cuts it to
   the size wanted and makes it a used node owned by the default owner tag
   (HEAP_DEFAULT_OWNER_TAG, see HPOWNTAG.C) in this bank.  mode 0 means the
   node is on the free list and the leftover goes back on it; the fixed
   allocators pass 18h for free nodes outside the movable area, which are
   not on the free list.  Releasing goes the other way: RH_COALESCE_FREE
   merges a free node on the free list with free neighbours (keeping
   free_size, current and free_cursor right), and RH_MARK_FREE_AND_MERGE does
   the same for space outside the movable area, which is not on the list.
   Merged-away nodes give their descriptors back (RRETNDES, which callers
   name UNLINK_HEAP_NODE). */
/* CODE_2:05D5..077F: splitting and merging heap nodes.
   RHSLICE cuts a node to size bytes, putting the rest in a new free node,
   and returns that node (or the original node when nothing was left over);
   RH_COALESCE_FREE and RH_MARK_FREE_AND_MERGE merge a node with free
   (flag NODE_FREE) neighbours.

   Compiled with -B (the protected-mode build used it; -B alone changes the
   free_cursor stores in RHSLICE).  Protected mode: key and size are 32-bit,
   so RHSLICE's size argument and remaining are unsigned long; the -1 switch
   gives the 186 "leave" and push-immediate forms.
   The owner tag is read from the program segment with two inline asm
   lines (mov es / mov al,es:tag): inline asm makes BCC forget its cached BX,
   so node is reloaded before the store, as in the target.  Pure C (_es cast,
   peekb, _AL) keeps BX and comes out 3 bytes short.
   RH_MARK_FREE_AND_MERGE (BCC.EXE only) is not in the BCCX.OVY bytes, so it
   is not here; its callers were dropped in the PM build (see HPSHRNKN.C).
   Documented exceptions:
   - In RH_COALESCE_FREE, "else (void)0;" (dummy statement) keeps the
     then-arm's jmp ahead of the goto's own jmp.
   - Shape gotos: the loop test is written as statements after a label
     (goto test / goto merge) because the original stores next and reloads
     it before the test.  A while condition gives "mov bx,ax"; the comma
     form while(next=node->next,next->flags&4) gives and/or instead of test. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
extern HeapNode near * near pascal RNEWNODE(void);
extern void near pascal UNLINK_HEAP_NODE(HeapNode near *node);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
extern void near pascal RHUNLINK(HeapNode near *node);
extern void near pascal RHLINK(HeapNode near *after,HeapNode near *node);

/* Cut node to size units.  Returns the new free node holding the rest, or
   node itself when nothing is left over (the fixed allocators compare the
   two).  The used node gets flags 0, the default owner tag, this bank in
   bank_bits and no callback. */
HeapNode near * near pascal RHSLICE(HeapNode near *node,unsigned long size,
    unsigned char mode)
{
    unsigned long remaining;
    HeapNode near *rest;
    remaining=node->size-size;
    rest=node;              /* returned as is when nothing is split off */
    if(!mode) RHUNLINK(node);
    if(remaining>0) {
        rest=RNEWNODE();
        rest->size=remaining;
        node->size=size;
        rest->key=node->key+size;
        RHLINK(node,rest);
        rest->flags=NODE_FREE;
        if(!mode) {
            ADD_FREE_NODE(rest);
            ACTIVE_HEAP.free_cursor=rest;
        }
    } else if(!mode)
        ACTIVE_HEAP.free_cursor=ACTIVE_HEAP.free_head->next_free;
    node->flags=0;
    /* owner tag lives in the program segment: asm read, as the PM code did */
    asm mov es,word ptr ACTIVE_HEAP.program_segment;
    asm mov al,byte ptr es:HEAP_DEFAULT_OWNER_TAG;
    node->owner_tag=_AL;
    node->bank_bits=ACTIVE_HEAP.bank_number;
    node->callback_index=0;
    return rest;
}

/* Merge a free node (on the free list) with the free node before it and all
   free nodes after it; the merged ones leave the free list and the chain
   and their descriptors are returned. */
void near pascal RH_COALESCE_FREE(HeapNode near *node)
{
    HeapNode near *next;
    if(node->previous->flags&NODE_FREE) node=node->previous;
    else (void)0;
    goto test;              /* shape goto: test at the bottom, see header */
merge:
    RHUNLINK(next);
    node->next=next->next;
    next->next->previous=node;
    node->size+=next->size;
    ACTIVE_HEAP.free_size+=next->size;
    if(next==ACTIVE_HEAP.current) ACTIVE_HEAP.current=node;
    if(next==ACTIVE_HEAP.free_cursor) ACTIVE_HEAP.free_cursor=node;
    UNLINK_HEAP_NODE(next);
test:
    next=node->next;
    if(next->flags&NODE_FREE) goto merge;
}
