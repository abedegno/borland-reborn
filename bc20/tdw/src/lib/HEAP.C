/* opts: -W -O -Z -B */
/* HEAP.C: malloc() and its relatives for Windows, in the oldest form that we know. The near ones use the program's local heap;
   the far ones ask Windows for a block of its own each time, one that does not move. WREMOTE.EXE's (../../../wrsetup/rtl/HEAP.C)
   also deal with a missing block and with the size 0; the released ones look at __WinAllocFlag as well.
   The debugger uses only the far ones: its malloc() is NEARHEAP's, which the linker meets first */
#include <windows.h>
#include <dos.h>

#define FIXED		LMEM_NODISCARD
#define CLEARED		(LMEM_NODISCARD | LMEM_ZEROINIT)

void *malloc(unsigned size)
{
	return (void *)LocalAlloc(FIXED, size);
}

void *realloc(void *block, unsigned size)
{
	return (void *)LocalReAlloc((HANDLE)block, size, FIXED);
}

/* bug (read, not run): when the product is 64 KB or more, the block is too small */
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
