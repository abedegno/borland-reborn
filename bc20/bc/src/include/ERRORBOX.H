/* ERRORBOX.H: boxes that need no memory and no window, for critical errors (0496, ERRORBOX.C) */
#ifndef ERRORBOX_H
#define ERRORBOX_H

/* the buttons of a box, a list with NO_BUTTON at the end; showBox returns the one chosen */
#define RETRY_BUTTON	0
#define CANCEL_BUTTON	1
#define OK_BUTTON	2
#define NO_BUTTON	3

extern int showBox(int *buttons, char far *text);	/* 0496:036B */
extern void tellMemoryShort(void);			/* 0496:03AE */
extern void installErrorHandler(void);			/* 0496:04EB: INT 24h */
extern void restoreErrorHandler(void);			/* 0496:050D */
extern int askForDisk(int drive);			/* 0496:0523: the low byte, 0 is A:. "Insert diskette"; 1 when it is there, and back to the last catch otherwise */

#endif
