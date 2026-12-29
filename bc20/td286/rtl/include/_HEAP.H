/* _HEAP.H: the near heap. Its blocks lie one behind the other; the free ones are also in a ring */
#ifndef ___HEAP_H
#define ___HEAP_H

typedef struct block {
	unsigned size;			/* bytes, with this header; odd: in use */
	struct block *below;		/* the one before it in memory */
	struct block *prevFree, *nextFree;	/* in a free block: the ring */
} block;
#define IN_USE	1
#define HEADER	4			/* bytes before the memory that malloc() gives */

extern block *__first, *__last;		/* in memory; 0: no heap yet */
extern block *__rover;			/* the ring of free blocks; 0: none is free */

void __pull_free_block(block *b);		/* takes a block out of the ring (MALLOC.C) */

#endif
