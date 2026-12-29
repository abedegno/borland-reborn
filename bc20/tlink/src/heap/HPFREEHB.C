/* target: H_HPFREEHB */
/* opts: -mm -G -O -Z -p -r- -zCCODE2 */
/* Role: far-memory heap: frees a handle's block (FREE_HANDLE_BLOCK). */
/* Overview: far entry that frees the block behind a handle word: the handle
   item is given back (flag NODE_ITEM_HANDLE) or the word cleared, and the node released
   through its bank's release hook (release_node, seen here through the
   HEAP_ENTRY_BANK view).  Returns 0, or 1002h for a bad handle, which also
   goes to the status hook.  Callers free whole pools this way (OOMHAND.C,
   CONFIG.C, RFILEIO.C). */
/* Unbuilt complete proposal for resident0094:1C4F..1CBF (112 bytes).
   Hook declaration is the limited physical CALLER protocol view, not a
   compatible ordinary-returning declaration of the installed CDECL body. */
#include <dos.h>
#include "RHENTRY.H"
#include "RHHOOK.H"
#include "DATA.H"
#include "HEAPNODE.H"
extern unsigned int HEAP_STATUS;
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,
    unsigned int far *node_offset);
struct HeapItem;
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);

unsigned int far pascal _loadds FREE_HANDLE_BLOCK(unsigned int far *handle)
{
    unsigned int node_offset;
    int bank=(int)RESOLVE_HANDLE(*handle,
                                     (unsigned int far *)&node_offset);
    if(bank<BANKS) {
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        if(((HeapNode near *)node_offset)->flags&NODE_ITEM_HANDLE)
            HEAP_FREE_ITEM((struct HeapItem far *)handle);
        else
            *handle=0;
        HEAP_ENTRY_BANK->release_node((HeapNode near *)node_offset);
        return 0;
    } else {
        HEAP_STATUS=0x1002;
        HEAP_HOOK_CALLSITE();
        return 0x1002;
    }
}
