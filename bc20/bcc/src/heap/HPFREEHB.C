/* target: CODE_2_RH1C4F */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -r- */
/* Role: far-memory heap: frees a handle's block (FREE_HANDLE_BLOCK). Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: far entry that frees the block behind a handle word: the handle
   item is given back (flag NODE_ITEM_HANDLE) or the word cleared, and the node released
   through its bank's release hook (release_node, seen here through the
   HEAP_ENTRY_BANK view).  Returns 0, or 1002h for a bad handle, which also
   goes to the status hook.  Callers free whole pools this way (OOMHAND.C,
   CONFIG.C, RFILEIO.C). */
#include <dos.h>
#include "RHENTRY.H"
#include "RHHOOK.H"
#include "DATA.H"
#include "HEAPNODE.H"
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
extern unsigned int HEAP_STATUS;
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,
    unsigned int far *node_offset);
struct HeapItem;
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);
/* Frees the block behind a handle word; returns 0, or 1002h for a bad handle. */
unsigned int HEAP_ENTRY FREE_HANDLE_BLOCK(unsigned int far *handle)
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
        HEAP_HOOK_CALLSITE(1,0x1002);
        return 0x1002;
    }
}
