/* HANDLES.H: memory by handle (0AC8, HANDLES.ASM). A handle is a number from 0xF000 up; its block may move or be swapped out, so an address holds
   only until the next call that takes memory. Elsewhere a far pointer often has the handle for its segment: farAddress() turns that into an address */
#ifndef HANDLES_H
#define HANDLES_H

#define NO_HANDLE	0xFFFF		/* there is no memory */
#define RECORD(type, p)	((type far *)farAddress(p))		/* P: a record in an overlay */

extern void initHandles(void (*outOfHandles)(void));		/* 0AC8:0002 */
extern unsigned allocHandle(unsigned size);			/* 0AC8:009E: 0xFFFF when there is no memory */
extern void freeHandle(unsigned handle);			/* 0AC8:00CE */
extern int resizeHandle(unsigned handle, unsigned size);	/* 0AC8:00EC: 0 is good */
extern unsigned blockSize(unsigned handle);			/* 0AC8:0115 */
extern void unlockHandle(unsigned handle);			/* 0AC8:013D: the heap may swap the block out */
extern void allowSwap(unsigned handle);				/* 0AC8:0156: the same */
extern void forbidSwap(unsigned handle);			/* 0AC8:016F */
extern char far *handleAddress(unsigned handle);		/* 0AC8:01E4 */
extern void far *lockHandle(unsigned handle);			/* 0AC8:01F3: the address stays until unfixHandle() */
extern unsigned far *handleWord(unsigned handle);		/* 0AC8:0216: the word that the functions of HEAPPOOL.H take */
extern unsigned handleOfWord(unsigned far *word);		/* 0AC8:0229 */
extern void unfixHandle(unsigned handle);			/* 0AC8:0238 */
extern void far *farAddress(void far *p);			/* 0AC8:0251: also for data in an overlay */
extern unsigned farBlockSize(void far *p);			/* 0AC8:0284 */

/* MALLOC() of RTL.H, bcc/src/rtl/R5ALLOC.C, gives a new block that is locked */

#endif
