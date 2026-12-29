/* target: TL_HPFREETG */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: FREE_TAG_NODES releases every heap node owned by a given tag.
   Entry points: FREE_TAG_NODES. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: frees, in one call, every heap block that belongs to an owner
   tag (see HPOWNTAG.C for tags); FREE_OWNER_TAG calls it before it clears
   the tag.  It walks the node chain of each bank that is set up and releases
   each used node whose owner_tag is the tag through the bank's release hook
   (release_node), after freeing its handle item (flag NODE_ITEM_HANDLE) or clearing its
   handle word, so the owner sees a zero handle.  A release returns the
   node's descriptor (RRETNDES clears its previous link but keeps next), so
   the walk then steps along next to a live node and continues from there. */
/* TLINKX.OVY (protected mode) TL_HPFREETG, 0CAh bytes at file E5DFh (image
   E39Bh).  BCCX.OVY's protected-mode source (PM_HPFREETG) with TLINK's bank
   count: five banks, as TLINK.EXE's real-mode copy, where BCCX walks six.
   The jump offsets quoted below are BCC.EXE's real-mode copy (CODE_2:1CBF..1D7F).
   FREE_TAG_NODES: release every heap node owned by tag
   (owner, or HEAP_DEFAULT_OWNER_TAG when owner is 0) in all five descriptor banks.
   Each released node's metadata is dropped (HEAP_FREE_ITEM for item-backed nodes,
   else its word is cleared) and it is handed to ACTIVE_HEAP.release_node.

   Protected-mode differences: HeapNode is 18h bytes (flags at +0Eh, owner_tag at
   +10h, the far output pointer at +12h/+14h, where real mode had it at +0Eh), so
   the output pointer is read through previous_free.  Before the flag test the
   block's selector (the word the output pointer addresses) is freed with
   PM_FREE_SELECTOR, as HPPUTITM does.  HeapOutputNodeView (RHOUT.H) is the real-mode
   view and is not used here.

   Compiled through TASM (-B).  The bank switch is inline asm.  The original
   steps around its jcxz (jcxz over a jmp short, 1CED) although a direct
   jcxz would have reached; its continue is a forward jmp TASM shortened ("jmp short; nop" at 1CF1),
   which BCC writes only when asm lies between the jump and its target, here
   the asm DS restore to DGROUP at 1D67.  _loadds gives the push ds / DGROUP
   load / pop ds frame. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#include "HEAPNODE.H"
struct HeapItem;
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);
extern void near pascal PM_FREE_SELECTOR(unsigned int selector);

void far pascal _loadds FREE_TAG_NODES(unsigned char owner)
{
    unsigned char tag;
    int bank;
    HeapNode near *node;
    tag=owner==0?HEAP_DEFAULT_OWNER_TAG:owner;
    for(bank=0;bank<BANKS;bank++) {
        asm mov bx,bank;
        asm shl bx,1;
        asm mov cx,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS[bx];
        asm jcxz empty;     /* stepped around, as the original does */
        asm jmp short load;
    empty:
        continue;
    load:
        asm mov ds,cx;
        for(node=ACTIVE_HEAP.chain_head->next;node!=ACTIVE_HEAP.chain_tail;
                node=node->next) {
            if(!(node->flags&NODE_FREE) && node->owner_tag==tag) {
                /* protected mode: the word the output pointer (+12h) points at
                   is the block's selector; free it first, as HPPUTITM does */
                PM_FREE_SELECTOR(**(unsigned int far * near *)&node->previous_free);
                if(node->flags&NODE_ITEM_HANDLE)
                    HEAP_FREE_ITEM((struct HeapItem far *)*(unsigned int far * near *)&node->previous_free);
                else **(unsigned int far * near *)&node->previous_free=0;
                ACTIVE_HEAP.release_node(node);
                if(!node->previous) {
                    while(!node->previous) node=node->next;
                    node=node->previous;
                }
            }
        }
        asm mov ax,DGROUP;      /* back to the program's DS */
        asm mov ds,ax;
    }
}
