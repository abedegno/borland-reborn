/* COMPRUN.H: the window that shows how far a compile or a link is (1173) */
#ifndef COMPRUN_H
#define COMPRUN_H

extern int linking;			/* DS:87C4: 1 when the linker is at work, 0 for the compiler */
extern int linkPass;			/* DS:87C8 */
extern int diagnosticsShown;		/* DS:87C6: DIAGNOSTIC_COUNT when the window got its numbers last */
/* the sums of the files before this one */
extern long linesDone;			/* DS:8BF0 */
extern unsigned diagnosticsDone;	/* DS:8C86: warnings and errors */
extern unsigned errorsDone;		/* DS:8C88 */
extern int notStopped;			/* DS:8A48: 0 after Ctrl-Break */

/* ---- COMPRUN.C */
extern void showStatusWindow(void);
extern void showRoom(void);
extern void updateStatusWindow(int pass, int withMessages);
extern void STOP_COMPILING(int pass);

#endif
