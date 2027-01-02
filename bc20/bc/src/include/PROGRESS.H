/* PROGRESS.H: what the window of COMPRUN.H shows while files are compiled and linked (PROGRESS.C) */
#ifndef PROGRESS_H
#define PROGRESS_H

/* what is done, or how it has ended: the purpose of openProgress() and the state of closeProgress() */
#ifdef TC101
#define TO_COMPILE	0
#define TO_MAKE		0
#define TO_RUN		1
#define TO_BUILD	2
#define COMPILED	3
#define INTERRUPTED	4
#define BROKEN_OFF	5
#define TO_LINK		6
#define NOTHING_DONE	7
#define CAN_RUN		2		/* closeProgress() */
#else
#define TO_COMPILE	1		/* one file */
#define TO_MAKE		1		/* files that are out of date, and the program */
#define TO_RUN		2		/* the same, and then the program is started */
#define TO_BUILD	4		/* all files */
#define COMPILED	8
#define INTERRUPTED	0x10		/* by Ctrl-Break */
#define BROKEN_OFF	0x20		/* by an error */
#define TO_LINK		0x40		/* only that */
#define NOTHING_DONE	0x80
#define CAN_RUN		TO_RUN		/* closeProgress() */
#endif

extern int progressReady;			/* its texts for a compile are there */

extern void showHint(char *text);		/* in the lowest line */
extern void openProgress(int purpose);
extern void prepareStatusWindow(int purpose);
extern void showCheckText(int purpose);
extern void showCurrentFile(char *name);
extern int closeProgress(int state);		/* waits for a key when that is needed. The next command, DONE, CAN_RUN when the program can be
						   started, or ORDER_QUIT in batch mode */
#ifdef BC30
extern void showLinkerTitles(char *program, int next);	/* NEXT: afterCompiling (OPTIONS.H) */
#else
extern void showLinkerTitles(char *program);
#endif
extern void beginStep(char *title);		/* another program works on the result */
extern void clearStepLines(void);
extern void tellNothingToDo(char *program);

#endif
