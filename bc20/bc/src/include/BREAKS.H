/* BREAKS.H: breakpoints (BREAKTAB.C) */
#ifndef BREAKS_H
#define BREAKS_H
#include "DEBUGTAB.H"
#include "EDITOR.H"
#include "FILENAME.H"

/* The table has a handle, so these pointers want farAddress(). Its first record is for "Go to cursor"; breakpointCount records for the
   breakpoints of the user follow, and then a word of -1 */
#define ADDRESSES	42		/* of one line, which can be in several functions made from a template (3.0) */
struct breakpoint {
#ifdef BC30
	unsigned addressCount;		/* 0: the program is not loaded, or its line has no code */
#else
	void far *address;		/* 0: the program is not loaded, or its line has no code */
#endif
	int savedLine;			/* the line when the file was last as on the disk */
	sourceLine at;			/* .line 0: a free record */
	struct textPlace place;		/* its first character in the editor's text; column -1: not known yet */
	int unused;			/* nothing reads or sets it */
	unsigned char run;		/* its number in the editor's list of coloured runs, from 1 on, or 0 */
	char fileName[PATH_SIZE];
#ifdef BC30
	void far *addresses[ADDRESSES];
#endif
	char condition[256];		/* an expression, or empty */
	int passCount;			/* stop only every so many times; 0 is always */
	int passesLeft;
};
extern struct breakpoint far *breakArray;
extern int breakpointCount;
#define LOCKED(b)	((struct breakpoint far *)farAddress(b))	/* with HANDLES.H */

/* what the debugger puts into the program for a breakpoint: INT 3 */
struct trap {
	void far *address;
	char oldByte;
	char state;			/* TS_: see RUNDEBUG.ASM */
};
#ifdef BC30
#define MAX_TRAPS	(125 * ADDRESSES)	/* 125 breakpoints, with all their addresses. collectTraps() does not check it */
#endif

#define NO_TRAPS	0xBAD0		/* the user does not want to go on, after a message about a breakpoint */

extern void makeBreakpoints(void);
extern void deleteAllBreaks(void);
extern int setOneBreak(struct breakpoint far *b);	/* finds the address; 0: there is none */
extern void giveFileName(int file, char *name);		/* the user has said where the source file is */
extern void loseBreaksWithoutFile(int file);		/* nowhere */
extern int checkBreakpointLines(int quiet);		/* 1, or NO_TRAPS */
extern void clearAllAddresses(void);
extern int standsAtOneBreakpoint(void);			/* the program does */
extern void tellConditionalStop(sourceLine at);
extern int mustBreakHere(void far *address);		/* by the condition and the pass count */
extern int collectTraps(struct trap *to);		/* how many, or NO_TRAPS */
extern void numberLinesOfWindow(windowHandle window);	/* from now on its lines are those of the file */
extern void numberAllEditors(void);
extern void restoreBreakpointLines(windowHandle window);	/* its changes are given up */
extern void showLinesOfBreaks(windowHandle window);	/* gives the editor the places that it shows in colour, */
extern void readBreaksBack(windowHandle window);	/* and takes them again after a change of the text */

#endif
