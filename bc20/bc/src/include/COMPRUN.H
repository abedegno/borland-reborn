/* COMPRUN.H: the window that shows how far a compile or a link is (COMPRUN.C) */
#ifndef COMPRUN_H
#define COMPRUN_H

extern int linking;			/* 1 when the linker is at work, 0 for the compiler */
extern int linkPass;
extern int lastTold;		/* DIAGNOSTIC_COUNT when the window got its numbers last */
/* the sums of the files before this one */
extern long linesDone;
extern unsigned messagesMade;	/* warnings and errors */
extern unsigned mistakesMade;
extern int mayLink;			/* 0 after an error or Ctrl-Break: the make does not go on */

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

/* ---- COMPRUN.C */
extern void showStatusWindow(void);
extern void showRoom(void);
extern void updateStatusWindow(int pass, int withMessages);
extern void STOP_COMPILING(int pass);

#endif
