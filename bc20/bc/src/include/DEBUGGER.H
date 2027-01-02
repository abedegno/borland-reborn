/* DEBUGGER.H: running a program under the debugger. DEBUGCMD.C, DEBUGRUN.C, RUNDEBUG.ASM */
#ifndef DEBUGGER_H
#define DEBUGGER_H
#include "DEBUGTAB.H"
#include "DIALOG.H"
#include "EDITOR.H"
#include "STATLINE.H"

/* the orders to go on */
#define GO_RUN		(-107 + NEW_ORDERS)
#define GO_TRACE	(-106 + NEW_ORDERS)
#define GO_STEP		(-105 + NEW_ORDERS)
#define GO_TO_CURSOR	(-104 + NEW_ORDERS)

/* ---- DEBUGCMD.C */
#define NOT_ENDED	0xFFFF
extern unsigned exitCode;		/* the exit code, when the program has ended; before that NOT_ENDED */
extern int evaluateChanged;		/* Evaluate has changed a variable */
extern char evalExpression[256];
extern unsigned long totalRunTime;		/* since the start, in microseconds (STOPWTCH.C), */
extern unsigned long lastTime;			/* and since the last stop */
extern sourceLine stoppedHere;		/* .file is 0: the program ended or was not started */
extern void repairStandardHandles(void);
extern int showLineOfFile(sourceLine at);	/* -1: the user has no such file */
extern int showCallList(sourceLine *to);
extern sourceLine noLine(void);
extern int isPlaceOfSource(void);
extern int evaluateEvaluateDialog(int withWord);
extern void endDebuggedProgram(void);
extern int announceTheStop(sourceLine stop);
extern void startStepping(void);		/* the program is about to draw: shows its screen, when screens are swapped */
extern void leaveProgram(void);			/* the IDE's screen again, when the program's shows */
extern sourceLine runToStop(int how);

/* ---- DEBUGRUN.C. Those that go on give the answer of a command of the menu; -1: it was not possible */
extern void reportStart(int result, char *program);
extern int startOnly(int how);
extern int runFromStart(int how);
extern int continueProgram(int how);
extern void programReset(void);		/* Run|Program reset: ends the program and forgets its symbols */
extern void dosShell(void);

/* ---- RUNDEBUG.ASM */
struct trap;
/* the ways to go on, for runUntilStop() */
#define HOW_TRACE	0		/* one line, into functions that have lines */
#define HOW_STEP	1		/* one line, over functions */
#define HOW_RUN		2
/* *TRAPNUMBER gets the number of the trap that stopped the program, from 1, or 0 for a step */
extern sourceLine runUntilStop(int count, struct trap far *traps, int how, int far *trapNumber);

/* ---- CALLS.C: the functions that have been called and not left; number 1 is the innermost one */
extern int numberOfCalls(void);			/* at least 1 */
extern char far *describeCall(unsigned number);	/* "name(arguments)" */
extern sourceLine callLine(unsigned number);	/* where it stands; .file 0: there is no such call */

extern int programKept;				/* the program runs without the debugger, and the IDE makes room for it */
extern unsigned long programRoom;		/* the free memory before the program was loaded */

/* ---- the windows of the debugger */
extern void redrawAllInspectors(void);
extern void closeInvalidInspectors(void);
extern void redrawRegisters(void);

#endif
