/* target: PM_HPALLOCB */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: ALLOC_BLOCK_AT allocates a block for a caller-owned output word. */
/* Overview: protected-mode only.  Allocates request bytes in bank 0 with the output pointer given (no handle item); returns 0, or 1000h with the status hook called when there is no room. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "RHHOOK.H"
#include "DATA.H"
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
extern unsigned int PM_HEAP_SELECTOR_A;     /* program DS:06D8 */
extern unsigned int PM_HEAP_SELECTOR_B;     /* program DS:06DA */
extern unsigned int HEAP_SEGMENT_6E0;       /* program DS:06E0 */
extern unsigned long PM_SAVED_TOP_KEY;      /* program DS:06D0 */
extern unsigned int near pascal RH_PREPARE_DESCRIPTORS(void);
extern HeapNode near * near pascal RH_FIND_SPACE(unsigned int flags,void far *output,
    unsigned int request,unsigned long reserved);

/* Allocate a block of request bytes for a caller-owned output word (the allocation
   behind a fixed handle); returns 0, or 1000h when there is no room. */
static unsigned int far pascal _loadds ALLOC_BLOCK_AT(unsigned int far *output,
    unsigned int request)
{
    unsigned int saved=PM_HEAP_SELECTOR_A;
    HeapNode near *node;
    if(RH_PREPARE_DESCRIPTORS()==0) {
        HEAP_STATUS=0;
        PM_HEAP_SELECTOR_A=HEAP_DESCRIPTOR_SEGMENTS[0];
        _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        node=RH_FIND_SPACE(0x800,output,request,0);
        _DS=ACTIVE_HEAP.program_segment;
        PM_HEAP_SELECTOR_A=saved;
        if(node)
            return 0;
    }
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    HEAP_STATUS=0x1000;
    HEAP_HOOK_CALLSITE(1,0x1000);
    return 0x1000;
}
