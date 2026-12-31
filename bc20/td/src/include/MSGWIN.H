/* MSGWIN.H: messages of Windows: breakpoints on them and their window (MSGWIN.C), and their names (MSGNAMES.C) */
#ifndef MSGWIN_H
#define MSGWIN_H

#include "WINDOWS.H"

/* ---- breakpoints on messages that Windows sends to a window (MSGWIN.C) */
typedef struct {
	unsigned breaks : 1;	/* otherwise it is only logged */
	unsigned byClass : 1;
	unsigned all : 1;
	unsigned class : 4;	/* a group of messages, for isOfClass() */
	int message;
} messageChoice;
typedef struct {
	address at;			/* the window procedure */
	int window;			/* the handle, or 0 for any window */
	list *choices;			/* messageChoice; an empty list stands for all messages */
	char savedByte;
} messageBreak;
typedef struct {			/* a line of the log */
	int message;
	int wParam;
	long lParam;
	int window;
} messageRecord;
#define MOST_MESSAGES	200

void far plantMessageBreaks(void);
void far liftMessageBreaks(void);
int far messageArrived(void);		/* the program is at a window procedure: 1 to stop, -1 to go on, 0 when it is none
					   of these */
void far messageBreaksMoved(int segment, int number, int back);
int far isMessageBreak(address *at);
int far toggleMessageLog(void);
char * far messageLogText(void);
void far clearMessages(void);			/* the log and the breakpoints */
#if defined(BC30) && !defined(TD286)
void far watchOwlDispatch(void);		/* has the dispatcher of the ObjectWindows Library report the messages, once for a program */
#ifdef TDW
void far leaveOwlDispatch(void);	/* the program ends: takes that back */
#endif
#endif
extern char logsMessages;		/* messages go to the Log window, too */

/* ---- MSGNAMES.C */
#define MC_MOUSE	0		/* the classes of messages: messageChoice.class */
#define MC_WINDOW	1
#define MC_INPUT	2
#define MC_SYSTEM	3
#define MC_START	4		/* "Initialization" */
#define MC_CLIPBOARD	5
#define MC_DDE		6
#define MC_NON_CLIENT	7
#define MC_OTHER	8
void far messageName(char far *to, int message);
int far findNumberNamed(char far *name);
int far isOfClass(int message, char class);
#if defined(PROFILER) && defined(BC30)
int far messageInTable(int n);		/* a number of the table of all names, N from 0 on; -1 behind the end */
#endif

/* ---- the window for the breakpoints (MSGWIN.C) */
int far pascal openMessagesWindowSized(place *size);	/* 0 when there is no memory. SIZE 0: the usual one */
#if !defined(BC30) || defined(TDW)			/* match: MSGWIN.C declares them itself for 3.0, in another order */
int far forgetEveryTarget(window *w);			/* no window is watched any more. W: to draw it again, or 0 */
int far useMessagesLog(window *w, int key);		/* a key for the pane of the log */
int far openMessagesWindow(void);
#endif

#define LOG_PANE	2

#endif
