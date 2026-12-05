/* target: PM_HPALLOCH */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: HEAP_ALLOC_HANDLE allocates a node and a handle item pointing at it. */
/* Overview: protected-mode HEAP_ALLOC_HANDLE (see BCC.EXE HPALLOCH.C). */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "RHHOOK.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
extern unsigned int PM_HEAP_SELECTOR_A;     /* program DS:06D8 */
extern unsigned int PM_HEAP_SELECTOR_B;     /* program DS:06DA */
extern unsigned int HEAP_SEGMENT_6E0;       /* program DS:06E0 */
extern unsigned long PM_SAVED_TOP_KEY;      /* program DS:06D0 */
struct HeapItem;
extern unsigned int near pascal RH_PREPARE_DESCRIPTORS(void);
extern HeapNode near * near pascal RH_FIND_SPACE(unsigned int flags,void far *output,
    unsigned int request,unsigned long reserved);
extern struct HeapItem far * near pascal HEAP_ALLOC_ITEM(void);
extern void near pascal HEAP_FREE_ITEM(struct HeapItem far *item);

/* HEAP_ALLOC_HANDLE for protected mode (see HPALLOCH.C): a block with a heap-owned
   handle item, flagged 4000h. */
static unsigned int far * far pascal _loadds HEAP_ALLOC_HANDLE(unsigned int request)
{
    unsigned int saved=PM_HEAP_SELECTOR_A;
    HeapNode near *node;
    struct HeapItem far *item;
    if(RH_PREPARE_DESCRIPTORS()==0) {
        HEAP_STATUS=0;
        PM_HEAP_SELECTOR_A=HEAP_DESCRIPTOR_SEGMENTS[0];
        _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
        item=HEAP_ALLOC_ITEM();
        if(item) {
            if((node=RH_FIND_SPACE(0x800,item,request,0))) {
                node->flags|=0x4000;
                _DS=ACTIVE_HEAP.program_segment;
                PM_HEAP_SELECTOR_A=saved;
                return (unsigned int far *)item;
            }
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            _DS=HEAP_DESCRIPTOR_SEGMENTS[0];
            HEAP_FREE_ITEM(item);
        }
    }
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    PM_HEAP_SELECTOR_A=saved;
    HEAP_STATUS=0x1000;
    HEAP_HOOK_CALLSITE(1,0x1000);
    return 0;
}
