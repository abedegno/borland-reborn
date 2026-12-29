/* HANDLES.H: memory by handle (HANDLES.ASM). A handle is a number from 0xF000 up; its block may move or be swapped out, so an address holds
   only until the next call that takes memory. Elsewhere a far pointer often has the handle for its segment: farAddress() turns that into an address */
#ifndef HANDLES_H
#define HANDLES_H

#define NO_HANDLE	0xFFFF		/* there is no memory */
#define RECORD(type, p)	((type far *)farAddress(p))		/* P: a record in an overlay */

extern void initHandles(void (*outOfHandles)(void));
extern unsigned allocHandle(unsigned size);			/* 0xFFFF when there is no memory */
extern void freeHandle(unsigned handle);
extern int resizeHandle(unsigned handle, unsigned size);	/* 0 is good */
extern unsigned blockSize(unsigned handle);
extern void unlockHandle(unsigned handle);			/* the heap may swap the block out */
extern void allowSwap(unsigned handle);				/* the same */
extern void forbidSwap(unsigned handle);
extern char far *handleAddress(unsigned handle);
extern void far *fixHandle(unsigned handle);			/* the address stays until unfixHandle() */
extern unsigned far *handleWord(unsigned handle);		/* the word that the functions of HEAPPOOL.H take */
extern unsigned handleOfWord(unsigned far *word);
extern void unfixHandle(unsigned handle);
extern void far *farAddress(void far *p);			/* also for data in an overlay */
extern unsigned farBlockSize(void far *p);

/* MALLOC() of RTL.H, bcc/src/rtl/R5ALLOC.C, gives a new block that is locked */

#endif
