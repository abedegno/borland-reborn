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
extern sourceLine RUNDEBUGGER(int count, struct trap far *traps, int how, int far *where);

/* ---- the evaluator (ovr198) */
typedef struct { int file, line, column; } textPosition;
extern unsigned char evaluateText(char far *expression, char far *result, int far *canStore, int commands, textPosition from, int unused);	/* 131A:019B: 0, or the column of the error, from 1 on */
extern unsigned char storeText(char far *value, char far *result);	/* 131A:0D9F: so, too */

/* ---- parts of dialogs */
extern int drawListLine(void far *list, char far *text, int line, int event);	/* 11D6:3539 */
extern int numberInRange(int *to, char *text, int least, int most);	/* 129A:0B98: 0 after a message */

/* ---- the windows of the debugger */
extern void redrawWatches(void);		/* 12BF:0293 */
extern void redrawInspectors(void);		/* 123E:25D0 */
extern void closeOldInspectors(void);		/* 123E:260F */
extern void redrawRegisters(void);		/* 129E:04AA */

/* ---- the bar on the line where the program stands (ovr153, ovr151) */
extern int openAtLine(char far *name, int line);	/* 120A:07B5 */
extern void showStopBar(void);			/* 120A:09D1 */
extern void removeStopBar(void);		/* 120A:0A9D */
extern void askForChangedFiles(void);		/* 120A:1174: files that the program has written */
extern void showCursorLine(windowHandle editor);	/* 11F4:2947 (inferred) */
extern void redrawEditor(windowHandle editor);		/* 11F4:2982 (inferred) */
extern void paintEditor(windowHandle editor);		/* 11F4:2A2A */

#endif
