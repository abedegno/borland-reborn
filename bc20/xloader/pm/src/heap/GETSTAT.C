/* target: PM_GETSTAT */
/* opts: -mm -G -O -Z -p -1 */
/* Role: far-memory heap: returns HEAP_STATUS, the result of the last heap call. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: far entry that returns HEAP_STATUS, the result of the last heap
   call: 0, or 1000h (no memory), 1001h (no descriptors), 1002h (bad handle
   or argument), 1003h (swap-file error).  BCC_TOTAL_FREE_SPACE (protected
   mode only) follows it. */
#include <dos.h>
#include "RHHEAP.H"
extern unsigned int HEAP_STATUS;
extern unsigned int far HEAP_PROGRAM_DS;   /* the program's DS, kept in the code segment */
extern unsigned int HEAP_SEGMENT_6DE;      /* program DS:06DE: the heap's own segment */
extern unsigned int HEAP_SEGMENT_6E0;      /* program DS:06E0: bank 0's second segment */

static unsigned int far pascal _loadds BCC_READ_STATUS(void)
{
    return HEAP_STATUS;
}

/* Protected mode only (BCC.EXE has no counterpart).  The total of the free space: the
   second heap segment's free_size and tracked_size when it is set up, plus the heap
   segment's free_size and tracked_size, less overlay_reserve.  Returns a 32-bit byte count. */
static unsigned long far pascal _loadds BCC_TOTAL_FREE_SPACE(void)
{
    unsigned long space;
    if(HEAP_SEGMENT_6E0!=0) {
        _DS=HEAP_SEGMENT_6E0;
        space=ACTIVE_HEAP.free_size+ACTIVE_HEAP.tracked_size;
    }
    else
        space=0;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_SEGMENT_6DE;
    return space+ACTIVE_HEAP.free_size+ACTIVE_HEAP.tracked_size-ACTIVE_HEAP.overlay_reserve;
}
