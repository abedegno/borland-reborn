/* _HEAP.H: the ends of the near and the far heap */
#ifndef ___HEAP_H
#define ___HEAP_H

/* the near heap, which lies between the program's data and the stack */
extern unsigned __brklvl;               /* its end */
int near __brk(void *addr);             /* sets its end: 0, or -1 */
void *near __sbrk(long increment);      /* moves its end: where it was, or -1 */

/* the far heap, which is the only one in the compact, large and huge models */
extern void huge *_heapbase;            /* the first byte after the program */
extern void huge *_brklvl;              /* the end of the heap in use */
extern void huge *_heaptop;             /* the end of the program's memory */
int near _brk(void huge *addr);         /* as __brk and __sbrk */
void far *near _sbrk(long increment);

void far *far _ffarmalloc(unsigned long size);          /* farmalloc, far in every model */

#endif
