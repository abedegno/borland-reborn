/* target: TL_HPALLOCH */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: the far allocation entry: allocates a node and a handle item
   pointing at it. */
/* Overview: HEAP_ALLOC_HANDLE, the far allocation entry for blocks that get
   a heap-owned handle (see HPGETITM.C for handle items).  It makes sure
   there are spare descriptors, takes a handle item, allocates a bank-0 node
   of request bytes (HEAP_ALLOC_NODE), points the node's output at the item,
   writes the block's selector into it and flags the node 4000h.  It returns
   the item's far address.  When there is no room the item is given back,
   HEAP_STATUS is set to 1000h, the status hook is called and 0 is
   returned. */
/* TLINKX: TLINK's C (TLINK.EXE's HPALLOCH.C) compiled for protected mode:
   -1 code, and the far output pointer of a used node sits at +12h of BCCX's
   24-byte node.  Unlike BCCX's version there is no selector save/restore
   and the node comes from HEAP_ALLOC_NODE, not ALLOC_BANK0_NODE.  The status
   hook takes no arguments, as in TLINK.EXE (RHHOOK.H). */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "RHHOOK.H"
#include "DATA.H"
#include "HEAPNODE.H"
extern unsigned int far HEAP_PROGRAM_DS;
/* A program-data byte that supplies only its fixed segment (DGROUP) here. */
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
struct HeapItem;
extern struct HeapItem far * near pascal HEAP_ALLOC_ITEM(void);
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);
extern unsigned int near pascal RH_PREPARE_DESCRIPTORS(void);
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
/* A used node keeps its far output pointer at +12h (over the free links). */
struct PmOutputNode {
    unsigned char preceding_fields[0x12];
    unsigned int far *output;
};

unsigned int far * far pascal _loadds HEAP_ALLOC_HANDLE(unsigned int request)
{
    HeapNode near *node;
    struct HeapItem far *item;
    if(RH_PREPARE_DESCRIPTORS())
        goto failed;
    HEAP_STATUS=0;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    item=HEAP_ALLOC_ITEM();
    if(!item)
        goto failed;
    if((node=HEAP_ALLOC_NODE(request))) {
        ((struct PmOutputNode near *)node)->output=(unsigned int far *)item;
        RH_UPDATE_NODE_ADDRESS(node,1);
        node->flags|=NODE_ITEM_HANDLE;
        return (unsigned int far *)item;
    }
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    HEAP_FREE_ITEM(item);
failed:
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    HEAP_STATUS=0x1000;
    HEAP_HOOK_CALLSITE();
    return 0;
}
