/* target: PM_HPSHRINK */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: SHRINK_HEAP_TO lowers the top of bank 0. */
/* Overview: protected-mode SHRINK_HEAP_TO (see BCC.EXE HPSHRINK.C): the limit is in paragraphs, converted to bytes (32-bit); the new top is returned in paragraphs.  Only done when bank 0 is the current heap and nothing is fixed at its high end. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
extern unsigned int PM_HEAP_SELECTOR_A;     /* program DS:06D8 */
extern unsigned int PM_HEAP_SELECTOR_B;     /* program DS:06DA */
extern unsigned int HEAP_SEGMENT_6E0;       /* program DS:06E0 */
extern unsigned int PM_SAVED_TOP_KEY[2];    /* program DS:06D0: the saved top (a long), by words */
extern unsigned long near pascal RH_BANK_FREE_SPACE(void);
extern unsigned int near pascal RECLAIM_FOR_SPACE(unsigned long needed,HeapNode near *first,
    HeapNode near *restart,HeapNode near *stop);
extern HeapNode near * near pascal GATHER_FREE_AT_HIGH_END(unsigned long needed,
    HeapNode near *stop,HeapNode near *start);

/* Lower the top of bank 0 by up to limit paragraphs (see HPSHRINK.C); sizes are bytes
   here, so the paragraphs are multiplied by 16 and the new top is converted back. */
static unsigned int far pascal _loadds SHRINK_HEAP_TO(unsigned int limit)
{
    HeapNode near *node;
    unsigned int saved=PM_HEAP_SELECTOR_A;
    unsigned long amount;
    _AX=limit;
    _DX=0x10;
    asm mul dx;
    *(unsigned int *)&amount=_AX;
    *((unsigned int *)&amount+1)=_DX;
    if(PM_HEAP_SELECTOR_B!=HEAP_SEGMENT_6E0)
        return 0xFFFF;
    PM_HEAP_SELECTOR_A=PM_HEAP_SELECTOR_B;
    _DS=PM_HEAP_SELECTOR_A;
    _ES=ACTIVE_HEAP.program_segment;
    *(unsigned int _es *)(unsigned int)&PM_SAVED_TOP_KEY[0]=((unsigned int near *)ACTIVE_HEAP.chain_tail)[0];
    *(unsigned int _es *)(unsigned int)&PM_SAVED_TOP_KEY[1]=((unsigned int near *)ACTIVE_HEAP.chain_tail)[1];
    if(ACTIVE_HEAP.end==ACTIVE_HEAP.chain_tail) {
        ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags|8;
        if(RH_BANK_FREE_SPACE()<amount &&
           RECLAIM_FOR_SPACE(amount,ACTIVE_HEAP.current,ACTIVE_HEAP.head,ACTIVE_HEAP.end))
            amount=RH_BANK_FREE_SPACE();
        GATHER_FREE_AT_HIGH_END(amount,ACTIVE_HEAP.head,ACTIVE_HEAP.end);
        node=ACTIVE_HEAP.chain_tail->previous;
        if(node->flags&4) {
            if(node->size<=amount)
                amount=node->size-0x10;
            ACTIVE_HEAP.free_size-=amount;
            node->size-=amount;
            ACTIVE_HEAP.chain_tail->key=node->key+node->size;
            ACTIVE_HEAP.leading_fields[1]=ACTIVE_HEAP.chain_tail->key-
                ACTIVE_HEAP.leading_fields[0];
        }
        ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags&0xF7;
    }
    _ES=ACTIVE_HEAP.program_segment;
    *(unsigned int _es *)(unsigned int)&PM_HEAP_SELECTOR_A=saved;
    /* new top in paragraphs: (base+size+15)>>4, a 32-bit sum shifted in AX:DX */
    _AX=((unsigned int *)ACTIVE_HEAP.leading_fields)[0];
    _DX=((unsigned int *)ACTIVE_HEAP.leading_fields)[1];
    asm add ax,word ptr DGROUP:ACTIVE_HEAP+4;
    asm adc dx,word ptr DGROUP:ACTIVE_HEAP+6;
    asm add ax,0Fh;
    asm adc dx,0;
    asm shr dx,1; asm rcr ax,1;
    asm shr dx,1; asm rcr ax,1;
    asm shr dx,1; asm rcr ax,1;
    asm shr dx,1; asm rcr ax,1;
    return _AX;
}
