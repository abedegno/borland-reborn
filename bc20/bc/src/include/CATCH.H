/* CATCH.H: coming back from an error, as setjmp() does: catchDepth counts the places that wait for one */
#ifndef CATCH_H
#define CATCH_H

typedef struct { int words[7]; } catchFrame;

extern int catchDepth;			/* DS:2358 */
extern catchFrame catches[];		/* DS:9DF4 */
extern int noMemoryMode;		/* MEMORY.C: when there is no memory: 0 stop, 1 go back to the last catch, 2 let the caller see it */

/* C45_SETJUMP is in the heap's sources of the compiler (bcc/src) */
extern int far pascal C45_SETJUMP(void far *frame);
#define CATCH_ERROR()	C45_SETJUMP(&catches[++catchDepth])	/* 0, and later once more with the error */

#endif
