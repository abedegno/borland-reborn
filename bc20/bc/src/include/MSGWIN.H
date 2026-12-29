/* MSGWIN.H: the message window (MSGWIN.C) */
#ifndef MSGWIN_H
#define MSGWIN_H
#include "IDEWIN.H"

extern int tracking;			/* DS:06A4: the option "Track": which files the bar takes to an editor window */
#define TRACK_OFF	0
#define TRACK_ALL	1
#define TRACK_CURRENT	2
extern int currentLine;			/* DS:0A9E: the line with the bar */

/* ---- MSGWIN.C (117C) */
extern void listLines(struct window near *w);	/* 0080 */
extern void drawMessages(void);		/* 00B0 */
extern void showWithoutBar(int line);	/* 00D9 */
extern void drawSelection(void);	/* 00F0: the line with the bar */
extern int nextMessage(int step);	/* 0139: the number of the message STEP lines further, or currentLine */
extern void goToFirstFileMessage(void);	/* 017A */
extern int goSourceLine(void);		/* 01E3: shows its place in an editor window; 0: not possible */
extern void startMessages(int);		/* 050A */
extern int useMessages(void);		/* 05DD: the window has the keys, until one leaves it */
extern void sendMessages(int where);	/* 093B: all of them, as text: TO_EDITOR or TO_PRINTER (USERSCR.H) */

#endif
