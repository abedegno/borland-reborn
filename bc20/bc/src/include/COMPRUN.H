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

#ifdef BC30
/* the compiler keeps the name of its file as a far pointer now. CURRENT_FILE_POOL still leads to the word with the segment */
#define CURRENT_FILE_NAME	MESSAGE_FILE
#define CURRENT_FILE_POOL	MESSAGE_FILE_SEGMENT
#define LINES_COMPILED		LINES_DONE
extern char far *MESSAGE_FILE;
extern unsigned far *MESSAGE_FILE_SEGMENT;
extern unsigned LINES_DONE;
#endif

/* ---- COMPRUN.C */
extern void showStatusWindow(void);
extern void showRoom(void);
extern void updateStatusWindow(int pass, int withMessages);
#ifdef BC30
extern void showToolProgress(char far *file);	/* FILE may be 0 */
#endif
extern void STOP_COMPILING(int pass);

#endif
