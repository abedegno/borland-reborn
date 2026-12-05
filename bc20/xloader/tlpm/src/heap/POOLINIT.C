/* target: TL_POOLINIT */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: POOL_INIT allocates a pool's bank-0 block and keeps its selector in
   the pool's handle word. */
/* Overview: far entry that allocates a bank-0 block of request bytes for a
   pool whose handle word is *output: the block's selector is written there
   and kept up to date by the heap when the block moves.  It first makes sure
   there are spare descriptors.  When there is no room HEAP_STATUS is set to
   1000h, the status hook called and 1000h returned.  Returns 0 on success. */
/* TLINKX: TLINK's C (TLINK.EXE's POOLINIT.C; BCCX's heap has no POOL_INIT)
   compiled for protected mode: -1 code, and the far output pointer of a used
   node sits at +12h of BCCX's 24-byte node.  The status hook takes no
   arguments, as in TLINK.EXE (RHHOOK.H). */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "RHHOOK.H"
#include "DATA.H"
/* A program-data byte that supplies only its fixed segment (DGROUP) here. */
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
extern unsigned int near pascal RH_PREPARE_DESCRIPTORS(void);
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
/* A used node keeps its far output pointer at +12h (over the free links). */
struct PmOutputNode {
    unsigned char preceding_fields[0x12];
    unsigned int far *output;
};

unsigned int far pascal _loadds POOL_INIT(unsigned int far *output,
    unsigned int request)
{
    HeapNode near *node;
    if(RH_PREPARE_DESCRIPTORS())
        goto failed;
    HEAP_STATUS=0;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
    if((node=HEAP_ALLOC_NODE(request))) {
        ((struct PmOutputNode near *)node)->output=output;
        RH_UPDATE_NODE_ADDRESS(node,1);
        return 0;
    }
failed:
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    HEAP_STATUS=0x1000;
    HEAP_HOOK_CALLSITE();
    return 0x1000;
}
