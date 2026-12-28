/* opts: -W -O -Z */
/* HEAP.C: malloc() and its relatives for Windows, as they were before Borland C++ 2.0. The near ones use
   the program's local heap; the far ones ask Windows for a block of its own each time, one that does
   not move. The released ones also look at __WinAllocFlag, and lock what they get. */
#include <windows.h>
#include <dos.h>

#define FIXED		LMEM_NODISCARD
#define CLEARED		(LMEM_NODISCARD | LMEM_ZEROINIT)

void farfree(void far *block);
void far *farmalloc(unsigned long size);

void *malloc(unsigned size)
{
	return (void *)LocalAlloc(FIXED, size);
}

void free(void *block);

void *realloc(void *block, unsigned size)
{
	if (block == NULL)
		return malloc(size);
	if (size == 0) {
		free(block);
		return NULL;
	}
	return (void *)LocalReAlloc((HANDLE)block, size, FIXED);
}

/* bug: the product can be more than 64 KB, and then the block is too small */
void *calloc(unsigned n, unsigned size)
{
	return (void *)LocalAlloc(CLEARED, size * n);
}

void free(void *block)
{
	LocalFree((HANDLE)block);
}

void farfree(void far *block)
{
	GlobalFree(FP_SEG(block));
}

void far *farrealloc(void far *block, unsigned long size)
{
	if (block == NULL)
		return farmalloc(size);
	if (size == 0) {
		farfree(block);
		return NULL;
	}
	return MK_FP(GlobalReAlloc(FP_SEG(block), size, FIXED), 0);
}

void far *farmalloc(unsigned long size)
{
	return MK_FP(GlobalAlloc(FIXED, size), 0);
}

void far *farcalloc(unsigned long n, unsigned long size)
{
	return MK_FP(GlobalAlloc(CLEARED, size * n), 0);
}
