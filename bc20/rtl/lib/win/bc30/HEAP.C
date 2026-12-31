/* opts: -O1 */
/* library: CWIN */
/* HEAP.C: malloc() and its relatives. Where data pointers are near they use the program's local heap; where they are
   far, FHEAP.C's functions. */
#include <windows.h>
#include <alloc.h>
#include <_asm.h>
#include <_winrtl.h>

#if LDATA

void far *_farcallocf(unsigned long count, unsigned long size, unsigned flags);
void _farfreef(void far *block, unsigned flags);
void far *_farmallocf(unsigned long size, unsigned flags);
void far *_farreallocf(void far *block, unsigned long size, unsigned flags);

void *malloc(size_t size)
{
    return _farmallocf(size, _WinAllocFlag);
}

void *realloc(void *block, size_t size)
{
    return _farreallocf(block, size, _WinAllocFlag);
}

void *calloc(size_t count, size_t size)
{
    return _farcallocf(count, size, _WinAllocFlag);
}

void free(void *block)
{
    _farfreef(block, _WinAllocFlag);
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
void *calloc(size_t count, size_t size)
{
    return (void *) LocalAlloc(LMEM_ZEROINIT, size * count);
}

void free(void *block)
{
    LocalFree((HANDLE) block);
}

#endif
