/* VECTORS.H: interrupt vectors, and what the IDE hangs into them */
#ifndef VECTORS_H
#define VECTORS_H

#define BREAK_KEY	0x1B		/* the BIOS: Ctrl-Break was pressed */
#define TIMER_TICK	0x1C		/* the BIOS: 18.2 times a second */
#define CTRL_C		0x23		/* DOS has seen Ctrl-C */
#define CRITICAL_ERROR	0x24		/* DOS asks what to do */

/* in the run-time library, whose sources are among the compiler's (bcc/src/rtl/RVECT.C) */
extern void interrupt (far *RTL_GETVECT(int number))();
extern void RTL_SETVECT(int number, void interrupt (far *handler)());

/* ---- CTRLBRK.C: Ctrl-Break and Ctrl-C stop nothing by themselves; who works for long asks for them */
extern void catchBreak(int switchDos);		/* with switchDos also switches DOS's test for Ctrl-C off */
extern void releaseBreak(int switchDos);	/* undoes it */
extern int breakPressed(void);			/* 1 once after one of them */
#ifdef BC30
extern int far stopSeen;			/* in a segment that does not move, with the handler: BREAKINT.ASM, which also has: */
extern void cdecl catchBreakKey(void far *unused);
extern void cdecl releaseBreakKey(void far *unused);
#else
extern int stopSeen;
#endif
extern int dosAtWork;				/* 1 during an INT 21h of DOSVIDEO.ASM */
extern int abortPending, abortError;		/* that call failed, and the user does not want to go on; the error */

/* ---- KEYTIMER.C: keys are collected from the BIOS at every tick, too */
extern void startKeyTimer(void);
extern void stopKeyTimer(void);
extern int keyQueueBusy;				/* above 0: the queue of keys is in use, and the timer does not collect keys */

/* ---- HARDERR.C */
#ifdef BC30
#define HANDLER	cdecl
/* ---- CRITERR.ASM: an error in real mode goes to the handler of protected mode, too */
extern void catchRealError(void);
extern void releaseRealError(void);
#else
#define HANDLER
#endif
typedef int HANDLER (*errorHandler)(int error, int driveOrFlag, unsigned deviceSegment, unsigned deviceOffset);
extern void setErrorHandler(errorHandler newHandler);
extern void answerDos(int action);		/* leave the handler; DOS goes on in this way: */
#define FAIL_CALL	3
#define RETRY_CALL	1
extern void failDosCall(int unused);		/* leave the handler as if the call of DOS had come back with an error */

#endif
