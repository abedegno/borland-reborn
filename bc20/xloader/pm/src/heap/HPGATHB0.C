/* target: PM_HPGATHB0 */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: GATHER_BANK0_HIGH gathers all free space at the high end of bank 0. */
/* Overview: protected-mode only (no real-mode source).  Switches the current-bank selector to bank 0, gathers every free node toward the end (a request of FFFFFFFFh), and restores the caller's selector. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
extern unsigned int PM_HEAP_SELECTOR_A;     /* program DS:06D8 */
extern unsigned int PM_HEAP_SELECTOR_B;     /* program DS:06DA */
extern HeapNode near * near pascal GATHER_FREE_AT_HIGH_END(unsigned long needed,
    HeapNode near *stop,HeapNode near *start);

/* Gather all free space at the high end of bank 0. */
static void far pascal _loadds GATHER_BANK0_HIGH(void)
{
    unsigned int saved=PM_HEAP_SELECTOR_A;
    PM_HEAP_SELECTOR_A=PM_HEAP_SELECTOR_B;
    _DS=PM_HEAP_SELECTOR_A;
    GATHER_FREE_AT_HIGH_END(0xFFFFFFFFUL,ACTIVE_HEAP.head,ACTIVE_HEAP.end);
    _DS=ACTIVE_HEAP.program_segment;
    PM_HEAP_SELECTOR_A=saved;
}
