/* td286: seg117 */
/* td286 bc30: seg124 */
/* MALLOC.C: malloc() of the near heap. This is the module of Turbo C 2.0's library, with the two changes that TD.EXE has in its
   own, too (NEARHEAP.ASM there): malloc() takes the free block that fits best and not the first that is large enough, and
   there is a function more, freeMemory(). free() is the library's, and calls __pull_free_block() here.

   The heap is one run of blocks between __first and __last, grown with __sbrk(). A block's size is a multiple of 8, so bit 0
   of it marks a block in use. Free blocks are in a ring; __rover is the one to look at first.
   TD286L, the real-mode part of TD286.EXE, has the library's module without these changes.
   Inferred: the source itself, written after the code of the library's module (Turbo C 2.01's MALLOC has the same
   functions in the same order, compiled without -O and -Z); the names of the static functions and of the fields */
#include <stddef.h>
#include <dos.h>

/* a block. The library's FREE has the same; the names are those of its source here */
typedef struct block {
	unsigned size;			/* bytes, with this header; odd: in use */
	struct block *below;		/* the one before it in memory */
	struct block *prevFree, *nextFree;	/* in a free block: the ring. In the others the user's bytes begin here */
} block;
#define IN_USE		1
#define HEADER		4		/* bytes before the memory that malloc() gives */
#define ROUND		8
#ifdef TD286L
#define WORTH_CUTTING	40		/* bytes more than are wanted, from which on a part is cut off */
#define LARGEST		0xFFF4		/* bytes that malloc() can be asked for */
#else
#define WORTH_CUTTING	9
#define MARGIN		0x200		/* of the stack, which freeMemory() does not count */
#endif

extern unsigned __brklvl;		/* where the heap ends now */
void *__sbrk(long by);

block *__first, *__last, *__rover;

#ifndef TD286L
/* the bytes that malloc() can still give: what is between the heap and the stack, and the free blocks */
unsigned far freeMemory(void)
{
	unsigned n;
	block *p;

	n = _SP - __brklvl - MARGIN;
	p = __rover;
	if (p)
		do {
			n += p->size;
			p = p->nextFree;
		} while (p != __rover);
	return n;
}
#endif

/* takes a block out of the ring of free ones */
void __pull_free_block(block *p)
{
	block *previous;

	if ((__rover = p->nextFree) == p)
		__rover = NULL;
	else {
		previous = p->prevFree;
		__rover->prevFree = previous;
		previous->nextFree = __rover;
	}
}

/* cuts a block in use off the end of a free one */
static void *partOf(block *p, unsigned size)
{
	block *part;

	p->size -= size;
	part = (block *)((char *)p + p->size);
	part->size = size + IN_USE;
	part->below = p;
	if (__last == p)
		__last = part;
	else {
		p = (block *)((char *)part + size);
		p->below = part;
	}
	return (char *)part + HEADER;
}

/* a new last block */
static void *moreHeap(unsigned size)
{
	block *p;

	p = __sbrk((long)size & 0xFFFF);
	if ((int)p == -1)
		return NULL;
	p->below = __last;
	p->size = size + IN_USE;
	__last = p;
#ifdef TD286L
	return (char *)__last + HEADER;
#else
	return (char *)p + HEADER;
#endif
}

/* the first block */
static void *newHeap(unsigned size)
{
	block *p;

	p = __sbrk((long)size & 0xFFFF);
	if ((int)p == -1)
		return NULL;
	__first = p;
	__last = p;
	p->size = size + IN_USE;
	return (char *)p + HEADER;
}

#ifdef TD286L
/* the first free block of the ring that is large enough */
void *malloc(size_t size)
{
	block *p;

	if (size == 0 || size > LARGEST)
		return NULL;
	size = (size + HEADER + ROUND - 1) & ~(ROUND - 1);
	if (__first == NULL)
		return newHeap(size);
	if ((p = __rover) != NULL)
		do {
			if (p->size >= size + WORTH_CUTTING)
				return partOf(p, size);
			if (p->size >= size) {
				__pull_free_block(p);
				p->size++;
				return (char *)p + HEADER;
			}
			p = p->nextFree;
		} while (p != __rover);
	return moreHeap(size);
}
#else
void *malloc(size_t size)
{
	block *best;
	block *p;

	best = NULL;
	if (size == 0)
		return NULL;
	size = (size + HEADER + ROUND - 1) & ~(ROUND - 1);
	if (__first == NULL)
		return newHeap(size);
	if ((p = __rover) != NULL) {
		do
			if (p->size >= size && (best == NULL || p->size < best->size))
				best = p;
		while ((p = p->nextFree) != __rover);
		if (best != NULL) {
			if (best->size >= size + WORTH_CUTTING)
				return partOf(best, size);
			__pull_free_block(best);
			best->size++;
			return (char *)best + HEADER;
		}
	}
	return moreHeap(size);
}
#endif
