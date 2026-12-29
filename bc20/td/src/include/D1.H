/* D1.H: package D1: the Breakpoints window (BREAKWIN.C), the dialog for hardware breakpoints (HWDIALOG.C), and "Get info",
   "About" and "Change dir" (GETINFO.C). Include it after B4.H or B3.H, E1.H and C2.H */
#ifndef D1_H
#define D1_H

/* these dialogs have a bit more than the type dialog of B4.H. Nothing was found that looks at it */
typedef struct {
	place at;
	place size;
	unsigned atCursor : 1;
	unsigned open : 1;
	unsigned unknown2 : 1;
	char first;
	char far *title;
	dialogItem *items;
} markedDialog;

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

/* ---- GETINFO.C (ovr163) */
int far getInfo(void);			/* 049C: the command of the File menu */
void far showAbout(void);		/* 0517: also when the debugger starts, unless a box shows */
int far askForDir(void);		/* 05EE: "Change dir" */

/* ---- numbers of messages in errors */
#define BAD_PASS_COUNT		21	/* "Invalid passcount entered" */
#define NO_SUCH_PATH		38	/* "Path not found" */
#define NOT_IN_MEMORY		44	/* "Operand must be memory location" */
#define NO_HARDWARE_DEBUGGING	81	/* "No hardware debugging available" */
#define NO_MORE_HARDWARE	82	/* "Can't set any more hardware breakpoints" */
#define NOT_IN_HARDWARE		83	/* "Can't set that sort of hardware breakpoint" */
#define NOT_A_GLOBAL_ONE	84	/* "Can't set hardware condition on this breakpoint" */
extern message far errors[];		/* seg303 */

/* flags of dialogItem that go together */
#define BOX		(DF_HIDDEN | DF_STOP | DF_GROUP)	/* a DI_TEXT round a group */
#define INFO_LINE	(DF_HIDDEN | DF_STOP | DF_GROUP)	/* a DI_LINE */

/* ---- other packages */
int far pascal instructionAddress(window *w, address *to);	/* the code at the cursor of a CPU window */
int far pascal codeAtCursor(window *w, address *to);	/* the same of a Module window; 0 when there is none */
int far pascal placeOfCall(window *w, address *to);	/* the function that is selected in a Stack window */
int far pascal showCode(address *at, char inside);	/* shows the code at AT, in a Module or CPU window (inferred) */
char * far pascal symbolNameInModule(window *w);		/* a new block with the place of the cursor of a Module window; or 0 */
void far pascal toStubAddress(address *at);		/* OVERLAYS.C */
extern char hasHardware;			/* 86FAh: there is a driver for hardware breakpoints */
extern char okText[], cancelText[], noText[];
#endif
