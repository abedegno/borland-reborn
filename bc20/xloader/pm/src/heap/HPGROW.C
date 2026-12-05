/* target: PM_HPGROW */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: GROW_HEAP_TO grows bank 0 back up after SHRINK_HEAP_TO. */
/* Overview: protected-mode GROW_HEAP_TO (see BCC.EXE HPGROW.C): top raised to request paragraphs (as bytes), or to the saved top when request is 0, by EXTEND_HEAP. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int PM_HEAP_SELECTOR_A;     /* program DS:06D8 */
extern unsigned int PM_HEAP_SELECTOR_B;     /* program DS:06DA */
extern unsigned int HEAP_SEGMENT_6E0;       /* program DS:06E0 */
extern unsigned long PM_SAVED_TOP_KEY;      /* program DS:06D0 */
extern HeapNode near * near pascal EXTEND_HEAP(unsigned long amount);

/* Grow bank 0 back up after SHRINK_HEAP_TO (see HPGROW.C). */
static void far pascal _loadds GROW_HEAP_TO(unsigned int request)
{
    unsigned long limit=request;
    unsigned int saved=PM_HEAP_SELECTOR_A;
    if(PM_HEAP_SELECTOR_B==HEAP_SEGMENT_6E0) {
        _AX=0x10;
        asm mul word ptr request;
        *(unsigned int *)&limit=_AX;
        *((unsigned int *)&limit+1)=_DX;
        PM_HEAP_SELECTOR_A=PM_HEAP_SELECTOR_B;
        if(limit==0)
            limit=PM_SAVED_TOP_KEY;
        _DS=PM_HEAP_SELECTOR_A;
        if(ACTIVE_HEAP.chain_tail->key<limit)
            EXTEND_HEAP(limit-ACTIVE_HEAP.chain_tail->key);
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        PM_HEAP_SELECTOR_A=saved;
    }
}
