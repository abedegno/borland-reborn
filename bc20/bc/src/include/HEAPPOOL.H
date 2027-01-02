/* HEAPPOOL.H: pools and handles of the heap, and overlays that hold data; all in the sources of the compiler (bcc/src), which has no header for them */
#ifndef HEAPPOOL_H
#define HEAPPOOL_H

#ifdef BC30
/* the same functions have these names there */
#define RESIZE_POOL_BLOCK	SETBLOCKSIZE
#define FREE_HANDLE_BLOCK	DISPOSEBLOCK
#ifndef CPP_H				/* the pools of the compiler of 3.0 are others, with these names */
#define POOL_INIT		NEWBLOCK
#define POOL_ALLOC		TABLE_EXTEND
#endif
#endif

#ifndef CPP_H
extern unsigned POOL_INIT(unsigned far *pool, unsigned size);
extern unsigned POOL_ALLOC(unsigned far *pool, unsigned size);
#endif
extern int RESIZE_POOL_BLOCK(unsigned far *pool, unsigned size);
extern void FREE_HANDLE_BLOCK(unsigned far *pool);
extern unsigned HEAPBLOCKSIZE(unsigned far *block);
extern void HEAP_MODE_SET_BIT13(unsigned far *block);
#define SWAPPED_OUT	0x1000		/* the word of a block is its segment; not above this, the block is swapped out (HANDLES.ASM) */
#ifdef BC30
extern int isPresent(unsigned selector);			/* 62:020C: the descriptor says that the segment is in memory */
#define NEED(block)	if (!isPresent(*(block))) HEAP_MODE_SET_BIT13(block)	/* brings it into memory when it is not there */
#else
#define NEED(block)	if (*(block) <= SWAPPED_OUT) HEAP_MODE_SET_BIT13(block)
#endif

/* an address in a block. MK_FP() makes other code: it pushes the two words from where they are */
#ifdef BC30
#define ADDRESS(segment, offset)	((void _seg *)(segment) + (void near *)(offset))	/* MK_FP() */
#else
#define ADDRESS(segment, offset)	((void far *)((unsigned long)(segment) << 16 | (offset)))
#endif

/* brings the overlay of a far datum into memory and gives the address where it is now; that holds until the next overlay is loaded */
extern void far *OVR_ENSURE_IMAGE_LOADED(void far *image);

extern unsigned imageSize(void far *image);			/* bytes of an overlay that holds data */

#endif
