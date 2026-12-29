/* opts: -mm */
/* FREE.C: free(). A free block is joined with its free neighbours, so two never lie side by side; at the end of the heap the
   memory goes back to brk() */
#include <alloc.h>
#include <_heap.h>

/* puts a block into the ring of free ones */
void __addFree(block *b)
{
	block *next;

	if (__rover) {
		next = __rover->nextFree;
		__rover->nextFree = b;
		next->prevFree = b;
		b->nextFree = next;
		b->prevFree = __rover;
	} else {
		__rover = b;
		b->prevFree = b;
		b->nextFree = b;
	}
}

/* adds upper, a free block, to lower, the free one before it */
void __joinFree(block *lower, block *upper)
{
	block *next;

	lower->size += upper->size;
	if (__last == upper)
		__last = lower;
	else {
		next = (block *)((char *)upper + upper->size);
		next->below = lower;
	}
	__pull_free_block(upper);
}

/* frees the last block, and the one before it if that is free */
void __freeLast(void)
{
	block *b;

	if (__first == __last) {
		brk(__first);
		__first = __last = 0;
	} else {
		b = __last->below;
		if (!(b->size & IN_USE)) {
			__pull_free_block(b);
			if (b == __first)
				__first = __last = 0;
			else
				__last = b->below;
			brk(b);
		} else {
			brk(__last);
			__last = b;
		}
	}
}

/* frees a block with others behind it */
void __freeInside(block *b)
{
	block *next, *lower;

	--b->size;			/* no longer IN_USE */
	next = (block *)((char *)b + b->size);
	lower = b->below;
	if (!(lower->size & IN_USE) && b != __first) {
		lower->size += b->size;
		next->below = lower;
		b = lower;
	} else
		__addFree(b);
	if (!(next->size & IN_USE))
		__joinFree(b, next);
}

void free(void *p)
{
	if (p == 0)
		return;
	p = (char *)p - HEADER;
	if (p == __last)
		__freeLast();
	else
		__freeInside(p);
}
