/* target: seg007 */
/* opts: -mm -O -d -Y -Z */
/* MEMORY.C: the near heap, and blocks of the far heap that the current command uses */
#include <alloc.h>
#include <dos.h>
#include "TD.H"

extern char programRuns;
extern char largeReserve;
extern void far *_heapbase;		/* C0's: where the far heap begins */
extern void far *heapStart;
extern list *farBlocks;			/* segments and offsets in turn */

/* a block of zeros, or 0 */
void * far pascal newZeroed(register unsigned size)
{
	register void *block;

	if ((block = newBlock(size)) != 0)
		memset(block, 0, size);
	return block;
}

/* a block. When memory is out, first the last closed window goes, then a window of kind 10 */
void * far pascal newBlock(register unsigned size)
{
	register void *block;

	block = malloc(size);
	if (block == 0) {
		forgetClosed();
		if (findKind(10) == 0)
			dropHistory();
		block = malloc(size);
	}
	return block;
}

int far pascal dispose(register void *block)
{
	if (block)
		free(block);
	return 1;
}

/* can SIZE bytes, and some to spare, still be had? */
int far pascal enoughMemory(register int size)
{
	register unsigned needed;

	needed = programRuns ? largeReserve ? size * 2 : size * 3 / 2 + 512 : size + 1024;
	if (needed && coreleft() < needed) {
		forgetClosed();
		if (coreleft() < needed)
			return 0;
	}
	return 1;
}

int far haveMemory(void)
{
	if (!enoughMemory(2048)) {
		outOfMemory();
		return 0;
	}
	return 1;
}

void far startFarBlocks(void)
{
	heapStart = _heapbase;
	farBlocks = newList(0);
}

/* a far block that disposeFarBlocks will free */
void far * far newFarBlock(unsigned long size)
{
	void far *block;

	block = farmalloc(size);
	if (block) {
		addItem(farBlocks, (void *)FP_SEG(block));
		addItem(farBlocks, (void *)(FP_OFF(block) + 1));	/* not 0, which is no element */
	}
	return block;
}

void far disposeFarBlocks(void)
{
	int i;

	for (i = 1; listCount(farBlocks) > i; i += 2)
		farfree(MK_FP(listItem(farBlocks, i), (unsigned)listItem(farBlocks, i + 1) - 1));
	disposeList(farBlocks);
	farBlocks = newList(0);
}

/* the size of DOS's largest free block, in paragraphs */
int far largestDosBlock(void)
{
	return allocmem(0xFFFF, 0);
}
