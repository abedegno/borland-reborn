/* DEBUGGER.H: running a program under the debugger. DEBUGCMD.C (ovr143), DEBUGRUN.C (ovr145), RUNDEBUG.ASM (ovr141) */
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
extern unsigned stoppedSegment;		/* the exit code, when the program has ended */
extern int evaluateChanged;		/* Evaluate has changed a variable */
extern char evalExpression[256];
extern long totalRunTime;		/* since the start, in ticks of STOPWTCH.C, */
extern long lastTime;			/* and since the last stop */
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
extern int heapSize;			/* DS:2014: KB for the program besides its image */

/* ---- RUNDEBUG.ASM */
struct trap;
extern sourceLine runUntilStop(int count, struct trap far *traps, int how, int far *where);

/* ---- parts of dialogs */

/* ---- the windows of the debugger */
extern void redrawWatches(void);		/* 12BF:0293 */
extern void redrawAllInspectors(void);		/* 123E:25D0 */
extern void closeInvalidInspectors(void);		/* 123E:260F */
extern void redrawRegisters(void);		/* 129E:04AA */

/* ---- the bar on the line where the program stands (ovr153, ovr151) */
extern void refreshEditor(windowHandle editor);	/* 11F4:2947 (inferred) */
extern void updateScreen(windowHandle editor);		/* 11F4:2982 (inferred) */
extern void paintBehind(windowHandle editor);		/* 11F4:2A2A */

#endif
