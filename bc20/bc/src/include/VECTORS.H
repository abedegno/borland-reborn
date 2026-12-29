/* VECTORS.H: interrupt vectors, and what the IDE hangs into them */
#ifndef VECTORS_H
#define VECTORS_H

#define BREAK_KEY	0x1B		/* the BIOS: Ctrl-Break was pressed */
#define TIMER_TICK	0x1C		/* the BIOS: 18.2 times a second */
#define CTRL_C		0x23		/* DOS has seen Ctrl-C */
#define CRITICAL_ERROR	0x24		/* DOS asks what to do */

/* in the run-time library, whose sources are among the compiler's (bcc/src/rtl/RVECT.C) */
extern void interrupt (far *RTL_GETVECT(int number))();			/* 0D2E:0009 */
extern void RTL_SETVECT(int number, void interrupt (far *handler)());	/* 0D2E:001B */

/* ---- CTRLBRK.C (038B): Ctrl-Break and Ctrl-C stop nothing by themselves; who works for long asks for them */
extern void catchBreak(int switchDos);		/* 038B:006B: with switchDos also switches DOS's test for Ctrl-C off */
extern void releaseBreak(int switchDos);	/* 038B:00D0: undoes it */
extern int breakPressed(void);			/* 038B:0108: 1 once after one of them */
extern int stopSeen;				/* DS:8F04 */
extern int dosAtWork;				/* DS:8EFE: 1 during an INT 21h of DOSVIDEO.ASM */
extern int abortPending, abortError;		/* DS:16DC 16DE: that call failed, and the user does not want to go on; the error */

/* ---- KEYTIMER.C (0BFF): keys are collected from the BIOS at every tick, too */
extern void startKeyTimer(void);		/* 0BFF:0030 */
extern void stopKeyTimer(void);			/* 0BFF:005C */
extern int keyQueueBusy;				/* above 0: the queue of keys is in use, and the timer does not collect keys */

/* ---- HARDERR.C (0D30) */
typedef int (*errorHandler)(int error, int driveOrFlag, unsigned deviceSegment, unsigned deviceOffset);
extern void setErrorHandler(errorHandler newHandler);	/* 0D30:0044 */
extern void answerDos(int action);		/* 0D30:0064: leave the handler; DOS goes on in this way: */
#define FAIL_CALL	3
#define RETRY_CALL	1
extern void failDosCall(int unused);		/* 0D30:0081: leave the handler as if the call of DOS had come back with an error */

#endif
