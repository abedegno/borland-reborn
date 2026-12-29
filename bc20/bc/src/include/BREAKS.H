/* BREAKS.H: breakpoints. BREAKTAB.C, 1197 */
#ifndef BREAKS_H
#define BREAKS_H
#include "DEBUGTAB.H"
#include "EDITOR.H"
#include "FILENAME.H"

/* The table has a handle, so these pointers want farAddress(). Its first record is for "Go to cursor"; breakpointCount records for the
   breakpoints of the user follow, and then a word of -1 */
struct breakpoint {
	void far *address;		/* 0: the program is not loaded, or its line has no code */
	int savedLine;			/* the line when the file was last as on the disk */
	sourceLine at;			/* .line 0: a free record */
	struct textPlace place;		/* its first character in the editor's text; column -1: not known yet */
	int unknown;
	unsigned char run;		/* its number in the editor's list of coloured runs, from 1 on, or 0 */
	char fileName[PATH_SIZE];
	char condition[256];		/* an expression, or empty */
	int passCount;			/* stop only every so many times; 0 is always */
	int passesLeft;
};
extern struct breakpoint far *breakpoints;	/* DS:8D70 */
extern int breakpointCount;			/* DS:8D78 */
#define LOCKED(b)	((struct breakpoint far *)farAddress(b))	/* with HANDLES.H */

/* what the debugger puts into the program for a breakpoint: INT 3 */
struct trap {
	void far *address;
	char oldByte;
	char state;			/* TS_: see RUNDEBUG.ASM */
};

#define NO_TRAPS	0xBAD0		/* the user does not want to go on, after a message about a breakpoint */

extern void makeBreakpoints(void);			/* 0000 */
extern void deleteAllBreaks(void);			/* 0165 */
extern int setOneBreak(struct breakpoint far *b);	/* 0246: finds the address; 0: there is none */
extern void giveFileName(int file, char *name);		/* 0317: the user has said where the source file is */
extern void loseBreaksWithoutFile(int file);		/* 038B: nowhere */
extern int checkBreakpointLines(int quiet);		/* 05C5: 1, or NO_TRAPS */
extern void clearAllAddresses(void);			/* 06F2 */
extern int standsAtOneBreakpoint(void);			/* 074B: the program does */
extern void tellConditionalStop(sourceLine at);		/* 082F */
extern int mustBreakHere(void far *address);		/* 08E3: by the condition and the pass count */
extern int collectTraps(struct trap *to);		/* 0BBB: how many, or NO_TRAPS */
extern void numberLinesOfWindow(windowHandle window);	/* 0CC6: from now on its lines are those of the file */
extern void numberAllEditors(void);			/* 0CE7 */
extern void restoreBreakpointLines(windowHandle window);	/* 0D2E: its changes are given up */
extern void showLinesOfBreaks(windowHandle window);	/* 0DDE: gives the editor the places that it shows in colour, */
extern void readBreaksBack(windowHandle window);	/* 1126: and takes them again after a change of the text */

#endif
