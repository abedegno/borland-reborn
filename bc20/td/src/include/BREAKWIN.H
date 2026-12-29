/* BREAKWIN.H: the Breakpoints window (BREAKWIN.C) and the dialog for hardware breakpoints (HWDIALOG.C) */
#ifndef BREAKWIN_H
#define BREAKWIN_H

#include "WINDOWS.H"
#include "BREAKS.H"

/* ---- BREAKWIN.C. The window has a list of the breakpoints, which is its first pane, and beside it a
   description of the selected one */
void far pascal logAction(breakpoint *b);		/* for a BA_LOG: its place and the value go to the log */
breakpoint * far pascal selectedBreakpoint(window *w);	/* or 0 */
int far pascal openBreakpointWindow(int n, place *size);	/* with the N-th one selected. SIZE may be 0; 0 when it
							   cannot be opened */
void far showBreakpointList(void);			/* the command of the View menu */
int far pascal addressOfCurrentEntry(window *w, address *to);	/* 0 when the selected one is global */
int far breakOnMemory(char *text, breakpoint *b);	/* "address, count" becomes the condition. 0 when it is wrong; a
							   message was shown then. TEXT is a new block, here and below */
int far setConditionTrue(char *text, breakpoint *b);	/* the same with an expression that has to be true */
void far pascal codeAtHere(address *to);		/* the code that the current window shows at its cursor, or 0:0 */
int far editBreakpointOptions(void);			/* of the selected breakpoint */
void far changeBreakpointDialog(int n);			/* the same dialog for a new one, which begins like the N-th; or 0 */

/* the panes of the window */
void far describeBreakpoint(window *w);			/* draws the second one */
void far pascal drawDetails(window *w);			/* the same, and goes back to the first one */
int far breakpointKey(window *w, int key);
void far drawBreakpoints(window *w, int what);		/* PS_ */
int far markSelectedBreakpoint(window *w, int what);	/* PM_ */
int far allowBreakpointClicks(window *w, int row, int line);

extern signed char showsDraft;		/* the window describes `draft' ... */
#define DRAFT_OFF	(-1)		/* ... if it is not this */
#define DRAFT_ON	1
extern breakpoint draft;		/* what the dialog for hardware breakpoints has made until now */

/* ---- HWDIALOG.C */
void far addHardwareBreakpoint(void);	/* the command of the Breakpoints menu */
int far setHardwareOptions(void);	/* of the selected breakpoint, which must be a global one */
extern char *accessTexts[];		/* by HA_ */
extern char *matchTexts[];		/* by HM_ */

#endif
