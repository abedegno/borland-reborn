/* HANDLES.H: memory by handle (0AC8). A handle is a number from 0xF000 up; its block may move or be swapped out, so an address holds only until the next call that takes memory. Elsewhere a far pointer often has the handle for its segment: farAddress() turns that into an address */
#ifndef HANDLES_H
#define HANDLES_H

extern unsigned allocHandle(unsigned size);			/* 0AC8:009E */
extern void freeHandle(unsigned handle);			/* 0AC8:00CE */
extern int resizeHandle(unsigned handle, unsigned size);	/* 0AC8:00EC */
extern void unlockHandle(unsigned handle);			/* 0AC8:013D */
extern char far *handleAddress(unsigned handle);		/* 0AC8:01E4 */
extern void far *lockHandle(unsigned handle);			/* 0AC8:01F3 */
extern void far *farAddress(void far *p);			/* 0AC8:0251 */

/* MALLOC() of RTL.H, bcc/src/rtl/R5ALLOC.C, gives a new block that is locked */
/* puts SIZE bytes of a pool at the end of a list of texts */
extern void appendOutput(int *output, unsigned far *pool, int size);	/* 12BA:0047 */

#endif
