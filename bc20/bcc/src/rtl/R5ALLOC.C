/* target: CODE_5_R5ALLOC */
/* opts: -mm -G -O -Z -p -B */
/* Role: run-time library: MALLOC allocates a word-rounded block from the malloc pool and
   returns a far pointer to it. Entry points: MALLOC. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: BCC's malloc.  MALLOC rounds the size up to an even number of
   bytes, takes the block from the pool whose segment is MALLOC_POOL_SEG
   (POOL_ALLOC in heap/POOLS.C returns the offset inside that segment) and
   builds the far pointer from the two.  Callers are the driver and option
   code (CONFIG, OPTIONS, DRVLINK) and the precompiled-header code (PCH).
   There is no matching free here. */
#include <dos.h>
#ifdef IDE
/* The IDE has no malloc pool.  Each block is one of the memory manager's handles, 0F000h and
   up, and MALLOC gives a pointer to it; the handle itself is lost, so nothing frees the block.
   ROOM_IN_WORD and ROOM_LEFT are only in the IDE's version. */
extern unsigned int far pascal ALLOCATE_HANDLE(unsigned int size);  /* 0AC8:009E */
extern void far * far pascal HANDLE_POINTER(unsigned int handle);   /* 0AC8:01F3 */
extern long far pascal HEAP_SPACE_BELOW_LIMIT(void);

void far * far pascal MALLOC(unsigned int size)
{
    return HANDLE_POINTER(ALLOCATE_HANDLE(size));
}

/* The bytes the heap still has, 65535 at most. */
unsigned int far ROOM_IN_WORD(void)
{
    long room;
    return (room=HEAP_SPACE_BELOW_LIMIT())<0xFFFFL ? room : 0xFFFF;
}

/* The bytes the heap still has. */
long far ROOM_LEFT(void)
{
    return HEAP_SPACE_BELOW_LIMIT();
}
#else
#include "DATA.H"
#include "OVL.H"
void far * far pascal MALLOC(register unsigned int size)   /* Allocates size bytes, rounded up to even, from the malloc pool. */
{
    ++size;
    size&=~1;
    return MK_FP(MALLOC_POOL_SEG,POOL_ALLOC(&MALLOC_POOL_SEG,size));
}
#endif
