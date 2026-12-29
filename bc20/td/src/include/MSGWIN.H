/* MSGWIN.H: messages of Windows: breakpoints on them (MSGBREAK.C, seg046), their window (MSGWIN.C, ovr187) and their names (MSGNAMES.C,
   ovr188) */
#ifndef MSGWIN_H
#define MSGWIN_H

#include "WINDOWS.H"

/* ---- MSGBREAK.C (seg046): breakpoints on messages that Windows sends to a window */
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
extern list *messageBreaks;		/* 9EB6h (ovr187) */
extern list *messageLog;		/* 9EBEh (ovr187) */

int far plantMessageBreak(messageBreak *m);
void far plantMessageBreaks(void);
int far liftMessageBreak(messageBreak *m);
void far liftMessageBreaks(void);
int far messageArrived(void);		/* the program is at a window procedure: 1 to stop, -1 to go on, 0 when it is none
					   of these */
void far messageBreaksMoved(int segment, int number, int back);
int far isMessageBreak(address *at);
int far toggleMessageLog(void);
char * far messageLogText(void);
void far clearMessages(void);			/* the log and the breakpoints */
extern char logsMessages;		/* 74D0h: messages go to the Log window, too */

/* ---- MSGNAMES.C (ovr188) */
#define MC_MOUSE	0		/* the classes of messages: messageChoice.class */
#define MC_WINDOW	1
#define MC_INPUT	2
#define MC_SYSTEM	3
#define MC_START	4		/* "Initialization" */
#define MC_CLIPBOARD	5
#define MC_DDE		6
#define MC_NON_CLIENT	7
#define MC_OTHER	8
int far isOfClass(int message, char class);
int far findNumberNamed(char far *name);
void far messageName(char far *to, int message);

/* ---- MSGWIN.C (ovr187): the window for the breakpoints of MSGBREAK.C */
int far openMessagesWindow(void);
int far pascal openMessagesWindowSized(place *size);	/* 0 when there is no memory. SIZE 0: the usual one */
int far useMessagesLog(window *w, int key);		/* a key for the pane of the log */
void far messageLine(char *to, messageRecord *m);	/* a line of the log */
int far forgetEveryTarget(window *w);			/* no window is watched any more. W: to draw it again, or 0 */

#define LOG_PANE	2

#endif
