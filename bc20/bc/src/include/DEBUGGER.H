/* DEBUGGER.H: running a program under the debugger. DEBUGCMD.C, DEBUGRUN.C, RUNDEBUG.ASM */
#ifndef DEBUGGER_H
#define DEBUGGER_H
#include "DEBUGTAB.H"
#include "DIALOG.H"
#include "EDITOR.H"

/* the orders to go on */
#define GO_RUN		(-107)
#define GO_TRACE	(-106)
#define GO_STEP		(-105)
#define GO_TO_CURSOR	(-104)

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
extern void startStepping(void);
extern void leaveProgram(void);
extern sourceLine runToStop(int how);

/* ---- DEBUGRUN.C. Those that go on give the answer of a command of the menu; -1: it was not possible */
extern void reportStart(int result, char near *program);
extern int startOnly(int how);
extern int runFromStart(int how);
extern int continueProgram(int how);
extern void restoreDebugger(void);	/* ends the program and forgets its symbols */
extern void dosShell(void);

/* ---- RUNDEBUG.ASM */
struct trap;
extern sourceLine runUntilStop(int count, struct trap far *traps, int how, int far *where);

/* ---- CALLS.C (1304): the functions that have been called and not left; number 0 is the last one */
extern int numberOfCalls(void);			/* 0000 */
extern char far *describeCall(int number);	/* 003C */
extern sourceLine callLine(int number);		/* 02AC */

extern int programKept;				/* DS:921E: the program runs without the debugger, and the IDE makes room for it */
extern unsigned long programRoom;		/* DS:9E9C: the free memory before the program was loaded */

/* ---- the windows of the debugger */
extern void redrawAllInspectors(void);		/* 123E:25D0 */
extern void closeInvalidInspectors(void);		/* 123E:260F */
extern void redrawRegisters(void);		/* 129E:04AA */

#endif
