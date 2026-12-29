/* PROGRESS.H: what the window of COMPRUN.H shows while files are compiled and linked (115E) */
#ifndef PROGRESS_H
#define PROGRESS_H

/* what is done, or how it has ended */
#define TO_COMPILE	1		/* one file */
#define TO_MAKE		1		/* files that are out of date, and the program */
#define TO_RUN		2		/* the same, and then the program is started */
#define TO_BUILD	4		/* all files */
#define COMPILED	8
#define INTERRUPTED	0x10		/* by Ctrl-Break */
#define BROKEN_OFF	0x20		/* by an error */
#define TO_LINK		0x40		/* only that */
#define NOTHING_DONE	0x80

extern int progressReady;			/* DS:87C2: its texts for a compile are there */

extern void showHint(char *text);		/* 115E:0000: in the lowest line */
extern void openProgress(int purpose);		/* 115E:004F */
extern void prepareStatusWindow(int purpose);	/* 115E:0118 */
extern void showCheckText(int purpose);		/* 115E:0169 */
extern void showCurrentFile(char *name);		/* 115E:020E */
extern int closeProgress(int state);		/* 115E:02AC: waits for a key when that is needed. The next command, or DONE */
extern void showLinkerTitles(char *program);		/* 115E:03CD */
extern void beginStep(char *title);		/* 115E:044D: another program works on the result */
extern void clearStepLines(void);			/* 115E:047E */
extern void tellNothingToDo(char *program);	/* 115E:04AB */

#endif
