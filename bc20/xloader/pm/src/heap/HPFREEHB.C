/* target: PM_HPFREEHB */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: FREE_HANDLE_BLOCK frees the block behind a handle. */
/* Overview: protected-mode FREE_HANDLE_BLOCK (see BCC.EXE HPFREEHB.C); the block's selector is freed first, as in HPPUTITM. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "RHHOOK.H"
#include "DATA.H"
struct HeapItem;
extern unsigned int near pascal BCC_POOL_RESOLVE_WORD(unsigned int handle,unsigned int far *offset);
extern void near pascal FREE_DESCRIPTOR(unsigned int selector);
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);

/* Free the block behind a handle word (see HPFREEHB.C); the block's selector is freed
   first, as in HPPUTITM. */
static unsigned int far pascal _loadds FREE_HANDLE_BLOCK(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank=(int)BCC_POOL_RESOLVE_WORD(*handle,(unsigned int far *)&node_offset);
    if(bank<6) {
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        FREE_DESCRIPTOR(*handle);
        if(((HeapNode near *)node_offset)->flags&0x4000)
            HEAP_FREE_ITEM((struct HeapItem far *)handle);
        else
            *handle=0;
        ACTIVE_HEAP.hook_24((HeapNode near *)node_offset);
        return 0;
    } else {
        HEAP_STATUS=0x1002;
        HEAP_HOOK_CALLSITE(1,0x1002);
        return 0x1002;
    }
}
