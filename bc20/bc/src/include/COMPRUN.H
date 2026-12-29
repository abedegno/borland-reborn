/* COMPRUN.H: the window that shows how far a compile or a link is (1173) */
#ifndef COMPRUN_H
#define COMPRUN_H

extern int linking;			/* DS:87C4: 1 when the linker is at work, 0 for the compiler */
extern int linkPass;			/* DS:87C8 */
extern int lastTold;		/* DS:87C6: DIAGNOSTIC_COUNT when the window got its numbers last */
/* the sums of the files before this one */
extern long linesDone;			/* DS:8BF0 */
extern unsigned messagesMade;	/* DS:8C86: warnings and errors */
extern unsigned mistakesMade;		/* DS:8C88 */
extern int mayLink;			/* DS:8A48: 0 after Ctrl-Break */

/* where things stand in the window */
#define FILE_COLUMN	13
#define FILE_LINE	3
#define SUM_COLUMN	21		/* all files */
#define THIS_COLUMN	30		/* this file, or the pass of the linker */
#define LINES_LINE	6
#define WARNINGS_LINE	7
#define ERRORS_LINE	8
#define ROOM_LINE	10

#define FILE_WIDTH	26
#define BLINKING	0x80

#define NO_PAGE		(-1)		/* the window is closed: struct box, IDEWIN.H */

/* ---- COMPRUN.C */
extern void showStatusWindow(void);
extern void showRoom(void);
extern void updateStatusWindow(int pass, int withMessages);
extern void STOP_COMPILING(int pass);

#endif
