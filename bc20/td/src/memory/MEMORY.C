/* target: seg007 */
/* tprof: seg032 */
/* td286: seg093 */
/* td286 bc30: seg097 */
/* tdw: seg026_147A */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg037 */
/* tdw bc30: seg034_1766 */
/* tprofw bc30: seg029_1766 */
/* td bc30: seg007 */
/* MEMORY.C: the near heap, and blocks of the far heap that the current command uses */
#include <alloc.h>
#include <dos.h>
#include "MENUS.H"
#include "STACKWIN.H"
#ifdef TDW
#include "WINSELF.H"
#endif

/* variables that the headers declare */
void far *startOfHeap;

static list *farBlocks;			/* segments and offsets in turn */

/* a block of zeros, or 0 */
void * far pascal newZeroed(unsigned size)
{
	void *block;

	block = newBlock(size);
	if (block)
		memset(block, 0, size);
	return block;
}

/* a block. When memory is out, first the last closed window goes, then, when no Stack window shows it, the
   list of the active functions */
void * far pascal newBlock(unsigned size)
{
	void *block;

	if ((block = malloc(size)) == 0) {
		forgetClosed();
#if !defined(PROFILER) && !defined(INSTALLER)
		if (findKind(W_STACK) == 0)
			dropHistory();
#endif
		block = malloc(size);
	}
	return block;
}

int far pascal dispose(void *block)
{
	if (block)
		free(block);
	return 1;
}

/* can SIZE bytes, and some to spare, still be had? */
int far pascal enoughMemory(int size)
{
	unsigned needed;

	needed = menusOpen ? boxShows ? size * 2 : size * 3 / 2 + 512 : size + 1024;
	if (needed && freeMemory() < needed) {
		forgetClosed();
		if (freeMemory() < needed)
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

#ifdef TDW
/* Windows gives the far blocks, each with a selector of its own */
void far * far farmalloc(unsigned long size)
{
#ifdef BC30
	if (size > 0x10000L)
#else
	size += 2;
	if (size > 0xFFFF)
#endif
		fatal("Attempted far allocate of > 64K");
	return windowsBlock(size);
}

void far freeFarBlock(void far *block)
{
	if (block == 0)
		fatal("Null far free");
	farfree(block);
}
#endif

#ifdef TD286
/* DOS gives the far blocks, each with a selector of its own */
void far * far farmalloc(unsigned long size)
{
	unsigned segment;

#ifdef BC30
	if (size > 0x10000L)
#else
	size += 2;
	if (size > 0xFFFF)
#endif
		fatal("Attempted far allocate of > 64K");
	segment = 0;
#ifdef BC30
	if (size == 0)
		size++;
#endif
	allocmem(((unsigned)size + 15) >> 4, &segment);
	return MK_FP(segment, 0);
}

void far farfree(void far *block)
{
	if (block == 0)
		fatal("Null far free");
	if (FP_OFF(block) != 0)
		fatal("Bad far free");
	freemem(FP_SEG(block));
}
#endif

void far startFarBlocks(void)
{
#ifndef TDW
	startOfHeap = _brklvl;
#endif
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
		freeFarBlock(MK_FP(listItem(farBlocks, i), (unsigned)listItem(farBlocks, i + 1) - 1));
	disposeList(farBlocks);
	farBlocks = newList(0);
}

#if !defined(TD286) && !defined(TDW)
/* the size of DOS's largest free block, in paragraphs */
int far largestDosBlock(void)
{
	return allocmem(0xFFFF, 0);
}
#endif
