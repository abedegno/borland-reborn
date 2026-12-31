/* BREAKWIN.H: the Breakpoints window (BREAKWIN.C) and the dialog for hardware breakpoints (HWDIALOG.C) */
#ifndef BREAKWIN_H
#define BREAKWIN_H

#include "WINDOWS.H"
#include "BREAKS.H"

/* ---- BREAKWIN.C. The window has a list of the breakpoints, which is its first pane, and beside it a
   description of the selected one */
#ifdef BC30
#ifndef TD286				/* match: the order of the entries */
int far pascal openBreakpointWindow(int n, place *size);
int far pascal addressOfCurrentEntry(window *w, address *to);
void far pascal codeAtHere(address *to);
#endif
void far pascal logAction(breakpoint *b, breakAction *a);	/* for a BA_LOG: the place and the value go to the log */
#ifndef TD286
void far changeBreakpointDialog(int n);
int far removeThisBreak(window *w);
int far removeAllBreakpoints(window *w);
int far inspectBreakpoint(window *w);
void far addBreakpointDialog(void);
int far editBreakpointOptions(void);
breakpoint * far pascal selectedBreakpoint(window *w);
void far breaksClosed(window *w);
void far splitBreakpointPane(window *w);
void far actionLine(breakAction *a, char *to);
#endif
#else
void far pascal logAction(breakpoint *b);		/* for a BA_LOG: its place and the value go to the log */
#endif
breakpoint * far pascal selectedBreakpoint(window *w);	/* or 0 */
int far pascal openBreakpointWindow(int n, place *size);	/* with the N-th one selected. SIZE may be 0; 0 when it
							   cannot be opened */
void far showBreakpointList(void);			/* the command of the View menu */
int far pascal addressOfCurrentEntry(window *w, address *to);	/* 0 when the selected one is global */
#ifdef BC30
typedef struct {				/* the rule that is made or changed */
	breakpoint *b;
	breakRule *rule;
} rulePlace;
/* N: the number of the condition that is changed, or 0 for a new one */
int far breakOnMemory(char *text, rulePlace *p, int n);
int far setConditionTrue(char *text, rulePlace *p, int n);
#else
int far breakOnMemory(char *text, breakpoint *b);	/* "address, count" becomes the condition. 0 when it is wrong; a
							   message was shown then. TEXT is a new block, here and below */
int far setConditionTrue(char *text, breakpoint *b);	/* the same with an expression that has to be true */
#endif
void far pascal codeAtHere(address *to);		/* the code that the current window shows at its cursor, or 0:0 */
int far editBreakpointOptions(void);			/* of the selected breakpoint */
void far changeBreakpointDialog(int n);			/* the same dialog for a new one, which begins like the N-th; or 0 */

/* the panes of the window */
void far describeBreakpoint(window *w);			/* draws the second one */
void far pascal drawDetails(window *w);			/* the same, and goes back to the first one */
int far breakpointKey(window *w, int key);
void far drawBreakpoints(window *w, int what);		/* PS_ */
int far markSelectedBreakpoint(window *w, int what);	/* PM_ */
int far allowBreakpointClicks(void);

extern signed char showsDraft;		/* the window describes `draft' ... */
#define DRAFT_OFF	(-1)		/* ... if it is not this */
#define DRAFT_ON	1
#ifdef BC30
#ifndef TD286
extern breakpoint draftOwner;
#endif
extern breakCondition draft;
#else
extern breakpoint draft;		/* what the dialog for hardware breakpoints has made until now */
#endif

/* ---- HWDIALOG.C */
void far addHardwareBreakpoint(void);	/* the command of the Breakpoints menu */
#ifdef BC30				/* and setHardwareOptions() is in BRKGROUP.H */
void far askGroups(void);		/* GROUPDLG.C: "Group" of the Breakpoints window */
#else
int far setHardwareOptions(void);	/* of the selected breakpoint, which must be a global one */
#endif
extern char *accessTexts[];		/* by HA_ */
extern char *matchTexts[];		/* by HM_ */

#endif
