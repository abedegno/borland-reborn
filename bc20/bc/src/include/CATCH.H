/* CATCH.H: coming back from an error, as setjmp() does: catchDepth counts the places that wait for one */
#ifndef CATCH_H
#define CATCH_H

#ifdef BC30
typedef struct { int words[10]; } catchFrame;	/* DI, ES, SI and DS, too */
#else
typedef struct { int words[7]; } catchFrame;
#endif
#define FRAME_SEGMENT	3		/* words[FRAME_SEGMENT]: -1 when the frame cannot be used */

extern int catchDepth;
extern catchFrame catches[];
extern int noMemoryMode;		/* MEMORY.C: when there is no memory: 0 stop, 1 go back to the last catch, 2 let the caller see it */

/* SET_JUMP is in the heap's sources of the compiler (bcc/src) */
extern int far pascal SET_JUMP(void far *frame);
extern void far LONG_JUMP(void far *frame, int result);
extern unsigned char ERROR_JUMP_BUFFER[];	/* the compiler's own frame, for an error in an expression or in the symbols */
#define CATCH_ERROR()	SET_JUMP(&catches[++catchDepth])	/* 0, and later once more with the error */

#endif
