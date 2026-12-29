/* target: TL_HPFREEHB */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: FREE_HANDLE_BLOCK frees the block behind a handle. */
/* Overview: far entry that frees the block behind a handle word: the
   block's selector is freed first (as in HPPUTITM), then the handle item is
   given back (flag NODE_ITEM_HANDLE) or the word cleared, and the node released through
   its bank's release hook (release_node).  Returns 0, or 1002h for a bad handle,
   which also goes to the status hook. */
/* TLINKX.OVY (protected mode) TL_HPFREEHB, 6Fh bytes at file E570h (image
   E32Ch).  BCCX.OVY's protected-mode source (PM_HPFREEHB: PM_FREE_SELECTOR,
   release_node through ACTIVE_HEAP) with TLINK.EXE's variant logic: five banks
   (bank<5; BCCX tests 6) and TLINK's status hook, which is called with no
   arguments (BCCX pushes 1 and 1002h).  No direct call to it is seen in the
   image; kept static as in BCCX's source. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "DATA.H"
struct HeapItem;
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,unsigned int far *offset);
extern void near pascal PM_FREE_SELECTOR(unsigned int selector);
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);
#include "RHHOOK.H"
#include "HEAPNODE.H"

static unsigned int far pascal _loadds FREE_HANDLE_BLOCK(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank=(int)RESOLVE_HANDLE(*handle,(unsigned int far *)&node_offset);
    if(bank<BANKS) {
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        PM_FREE_SELECTOR(*handle);
        if(((HeapNode near *)node_offset)->flags&NODE_ITEM_HANDLE)
            HEAP_FREE_ITEM((struct HeapItem far *)handle);
        else
            *handle=0;
        ACTIVE_HEAP.release_node((HeapNode near *)node_offset);
        return 0;
    } else {
        HEAP_STATUS=0x1002;
        HEAP_HOOK_CALLSITE();
        return 0x1002;
    }
}
