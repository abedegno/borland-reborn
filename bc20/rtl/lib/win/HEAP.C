/* opts: -WE -O -Z */
/* library: CWIN */
/* HEAP.C: malloc() and its relatives, on Windows' own heaps. The far ones take a block of its own from the
   global heap each time, and keep it locked. The near ones use the program's local heap, or, where data
   pointers are far, are the far ones. */
#include <windows.h>
#include <alloc.h>
#include <dos.h>
#include <_asm.h>
#include <_winrtl.h>

#if LDATA

void *malloc(size_t size)
{
    return farmalloc(size);
}

void *realloc(void *block, size_t size)
{
    return farrealloc(block, size);
}

void *calloc(size_t n, size_t size)
{
    return farcalloc(n, size);
}

void free(void *block)
{
    farfree(block);
}

#else

void *malloc(size_t size)
{
    return (void *) LocalAlloc(LMEM_FIXED, size);
}

void *realloc(void *block, size_t size)
{
    if (block == NULL)
        return malloc(size);
    if (size == 0) {
        free(block);
        return NULL;
    }
    return (void *) LocalReAlloc((HANDLE) block, size, LMEM_MOVEABLE);
}

/* bug: the product can be more than 64 KB, and then the block is too small */
void *calloc(size_t n, size_t size)
{
    return (void *) LocalAlloc(LMEM_ZEROINIT, size * n);
}

void free(void *block)
{
    LocalFree((HANDLE) block);
}

#endif

void farfree(void far *block)
{
    HANDLE handle;

    if ((handle = (HANDLE) GlobalHandle(FP_SEG(block))) != 0) {
        GlobalUnlock(handle);
        GlobalFree(handle);
    }
}

void far *farrealloc(void far *block, unsigned long size)
{
    HANDLE handle;

    if (block == NULL)
        return farmalloc(size);
    if (size == 0)
        farfree(block);
    else if ((handle = (HANDLE) GlobalHandle(FP_SEG(block))) != 0) {
        GlobalUnlock(handle);
        /* bug: when this fails, the old block stays, but unlocked */
        if ((handle = GlobalReAlloc(handle, size, GMEM_MOVEABLE | _WinAllocFlag)) != 0)
            return GlobalLock(handle);
    }
    return NULL;
}

void far *farmalloc(unsigned long size)
{
    HANDLE handle;

    if ((handle = GlobalAlloc(GMEM_MOVEABLE | _WinAllocFlag, size)) != 0)
        return GlobalLock(handle);
    return NULL;
}

void far *farcalloc(unsigned long n, unsigned long size)
{
    HANDLE handle;

    if ((handle = GlobalAlloc(GMEM_MOVEABLE | GMEM_ZEROINIT | _WinAllocFlag, size * n)) != 0)
        return GlobalLock(handle);
    return NULL;
}
