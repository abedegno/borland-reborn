/* opts: -O1 */
/* library: CWIN */
/* FARHEAP.C: farmalloc() and its relatives: FHEAP.C's functions with the program's flags for GlobalAlloc */
#include <alloc.h>
#include <_winrtl.h>

void far *_farmallocf(unsigned long size, unsigned flags);
void far *_farcallocf(unsigned long count, unsigned long size, unsigned flags);
void _farfreef(void far *block, unsigned flags);
void far *_farreallocf(void far *block, unsigned long size, unsigned flags);

void far *farmalloc(unsigned long size)
{
    return _farmallocf(size, _WinAllocFlag);
}

void far *farcalloc(unsigned long count, unsigned long size)
{
    return _farcallocf(count, size, _WinAllocFlag);
}

void farfree(void far *block)
{
    _farfreef(block, _WinAllocFlag);
}

void far *farrealloc(void far *block, unsigned long size)
{
    return _farreallocf(block, size, _WinAllocFlag);
}
