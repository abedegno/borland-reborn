/* MSGWIN.H: the message window (MSGWIN.C) */
#ifndef MSGWIN_H
#define MSGWIN_H
#include "IDEWIN.H"

extern int tracking;			/* the option "Track": which files the bar takes to an editor window */
#define TRACK_OFF	0
#define TRACK_ALL	1
#define TRACK_CURRENT	2
extern int currentLine;			/* the line with the bar */

/* ---- MSGWIN.C */
extern void listLines(struct window near *w);
extern void drawMessages(void);
extern void showWithoutBar(int line);
extern void drawSelection(void);	/* the line with the bar */
extern int nextMessage(int step);	/* the number of the message STEP lines further, or currentLine */
extern void goToFirstFileMessage(void);
#ifdef BC30
extern char far *fileOfMessage(void);	/* of the line with the bar, when it is a message with a file that can be compiled (inferred); or 0 */
#endif
extern int goSourceLine(void);		/* shows its place in an editor window; 0: not possible */
extern void startMessages(int);
extern int useMessages(void);		/* the window has the keys, until one leaves it */
extern void sendMessages(int where);	/* all of them, as text: TO_EDITOR or TO_PRINTER (USERSCR.H) */

#endif
