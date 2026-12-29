/* BREAKWIN.H: the Breakpoints window (BREAKWIN.C, ovr120 and ovr121) and the dialog for hardware breakpoints (HWDIALOG.C, ovr097) */
#ifndef BREAKWIN_H
#define BREAKWIN_H

#include "WINDOWS.H"
#include "BREAKS.H"

/* ---- BREAKWIN.C (ovr120 and ovr121). The window has a list of the breakpoints, which is its first pane, and beside it a
   description of the selected one */
void far pascal logAction(breakpoint *b);		/* 0000: for a BA_LOG: its place and the value go to the log */
breakpoint * far pascal selectedBreakpoint(window *w);	/* 0089: or 0 */
int far pascal openBreakpointWindow(int n, place *size);	/* 016F: with the N-th one selected. SIZE may be 0; 0 when it
							   cannot be opened */
void far showBreakpointList(void);			/* 0242: the command of the View menu */
int far pascal addressOfCurrentEntry(window *w, address *to);	/* 02B7: 0 when the selected one is global */
int far breakOnMemory(char *text, breakpoint *b);	/* 03BD: "address, count" becomes the condition. 0 when it is wrong; a
							   message was shown then. TEXT is a new block, here and below */
int far setConditionTrue(char *text, breakpoint *b);	/* 04CE: the same with an expression that has to be true */
void far pascal codeAtHere(address *to);		/* 0560: the code that the current window shows at its cursor, or 0:0 */
int far editBreakpointOptions(void);			/* 0B56: of the selected breakpoint */
void far changeBreakpointDialog(int n);			/* 0B93: the same dialog for a new one, which begins like the N-th; or 0 */

/* the panes of the window, in ovr121 */
void far describeBreakpoint(window *w);			/* 0000: draws the second one */
void far pascal drawDetails(window *w);			/* 01F8: the same, and goes back to the first one */
int far breakpointKey(window *w, int key);		/* 0214 */
void far drawBreakpoints(window *w, int what);		/* 0272: PS_ */
int far markSelectedBreakpoint(window *w, int what);	/* 02B3: PM_ */
int far allowBreakpointClicks(window *w, int row, int line);	/* 02F2 */

extern signed char showsDraft;		/* 3A2Ch: the window describes `draft' ... */
#define DRAFT_OFF	(-1)		/* ... if it is not this */
#define DRAFT_ON	1
extern breakpoint draft;		/* 967Ah: what the dialog for hardware breakpoints has made until now */

/* ---- HWDIALOG.C (ovr097) */
void far addHardwareBreakpoint(void);	/* 053E: the command of the Breakpoints menu */
int far setHardwareOptions(void);	/* 04DB: of the selected breakpoint, which must be a global one */
extern char *accessTexts[];		/* 1B80h: by HA_ */
extern char *matchTexts[];		/* 1B8Eh: by HM_ */

#endif
