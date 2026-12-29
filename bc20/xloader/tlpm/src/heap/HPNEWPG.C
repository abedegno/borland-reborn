/* target: TL_HPNEWPG */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: NEW_ITEM_PAGE allocates a heap node of the active heap's page size.
   Entry points: NEW_ITEM_PAGE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: makes a new page of handle items (see HPGETITM.C for items and
   pages) and puts it at the front of the page chain
   (ACTIVE_HEAP.page_segment).  The page is a heap block locked (8000h),
   so items never move and a far pointer to an item
   stays valid.  The page's own selector word (+2) is its handle word, so the
   heap's segment updates land in the page itself.  Called by INIT_MAIN_HEAP
   for the first page and by HEAP_ALLOC_ITEM when all pages are full. */
/* NEW_ITEM_PAGE (BCC.EXE CODE_2:02B1..0349): allocate a heap node of ACTIVE_HEAP.page_size
   bytes and format it as a page of 4-byte items (HEAP_ALLOC_ITEM hands them out).
   The page header gets the node's selector at +2, and the node's output
   pointer is aimed there.  The items are 4 bytes from +0Ah; each item's
   first word links to the next item, and the last link is 0.  Returns the
   page selector, or 0.

   TLINKX.OVY (TL_HPNEWPG, 99h bytes at file D153h, image CF0Fh): BCCX.OVY's
   protected-mode source less the low-fixed allocation: TLINKX has no
   ALLOC_FIXED_LOW (TLINK.EXE's HPFIXLO), so the page is an ordinary
   HEAP_ALLOC_NODE block, and BCCX's bank_flags bit 8 set/clear around the
   allocation is gone.  The rest is BCCX's:

   Protected-mode differences (PM_HPNEWPG, as against TLINK.EXE / BCC.EXE):
   - The page word is not node->key (now 32 bit).  It is the selector that
     PM_ALLOC_SELECTOR makes for the node.
   - The output pointer is at +12h (offset) and +14h (selector), HeapNode's
     previous_free and next_free, not at +0Eh.
   - The node is locked with 8000h only; real mode also set 8h.

   Compiled through TASM (-B), as the real-mode original: "jmp short; nop"
   after the null test (CF26 in TLINKX), and the item loop is inline asm
   (stosw with lea), as in TLINK.EXE and BCCX.OVY.
   Documented exception (pseudo-register read): return _ES, the page selector
   that the original leaves in ES. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "HEAPNODE.H"
struct HeapPage { unsigned int next_segment,self_segment,count,free_offset; };
union HeapAddress {
    struct HeapPage far *page;
    struct { unsigned int offset,segment; } words;
};
/* Protected mode: the output pointer is the far pointer at +12h (offset) and +14h
   (selector): HeapNode's previous_free and next_free. */
struct HeapOutputPmView {
    unsigned char preceding_observed_fields[0x12];
    unsigned int far *output;
};
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
/* Protected mode: makes the selector for a node's block.  HPFREETG and HPPUTITM
   give it back with PM_FREE_SELECTOR. */
extern unsigned int near pascal PM_ALLOC_SELECTOR(HeapNode near *node);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned int mode);

unsigned int near pascal NEW_ITEM_PAGE(void)
{
    HeapNode near *node;
    union HeapAddress page;
    node=HEAP_ALLOC_NODE(ACTIVE_HEAP.page_size);
    if(node) {
        page.words.segment=PM_ALLOC_SELECTOR(node);
        node->flags|=NODE_LOCKED;
        node->owner_tag=0;
        page.words.offset=0;
        page.page->self_segment=page.words.segment;
        ((struct HeapOutputPmView near *)node)->output=&page.page->self_segment;
        RH_UPDATE_NODE_ADDRESS(node,0);
        page.page->count=0;
        page.page->next_segment=ACTIVE_HEAP.page_segment;
        ACTIVE_HEAP.page_segment=page.words.segment;
        page.page->free_offset=10;
        /* Chain the items, 4 bytes each from offset 0Ah.  Each round stores
           a 0 at offset o and the link o+6 at o+2 (the item's first word is
           the offset of the next item, o+4 + 2 after the first store), then
           moves on by 4.  The loop stops once the offset reaches page_size,
           and the last link (the word before the end) is set to 0.
           Protected mode: the original is asm (push di; les di,page;
           stosw / lea ax,[di+4] / stosw; cmp di,dx; jb), so its entry
           push di and the stosw bytes do not come out of this C loop. */
        asm push di;
        asm les di,page;
        asm mov dx,word ptr DGROUP:ACTIVE_HEAP.page_size;
        asm add di,8;
        asm cld;
    link:
        asm xor ax,ax;
        asm stosw;
        asm lea ax,[di+4];
        asm stosw;
        asm cmp di,dx;
        asm jb link;
        asm mov word ptr es:[di-2],0;
        asm pop di;
        return _ES;
    }
    return 0;
}
