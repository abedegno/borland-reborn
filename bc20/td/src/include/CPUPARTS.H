/* CPUPARTS.H: what the parts of the CPU window have in common: CPUWIN.C, and since Turbo Debugger 3.0 CPUPANES.C, which has the panes */
#ifndef CPUPARTS_H
#define CPUPARTS_H

#include "CPUWIN.H"

/* the numbers of the panes of a CPU window. In the other windows the registers, flags and data have others */
#define CODE_PANE	1
#define REGISTERS_PANE	2
#define FLAGS_PANE	3
#define STACK_PANE	4
#define DATA_PANE	5
#if defined(BC30) && !defined(TD286)
#define SELECTORS_PANE	6		/* of a Windows program only */
#endif

#define CPU_386		3		/* cpuType */

/* columns of a line of memory */
#define TEXT_COLUMN	10		/* what follows the address begins here */
#define ARROW_PLACE	9		/* of a line of code: the arrow at the program's place */
#define HEX_COLUMNS	15		/* the bytes of an instruction, when there is room for them */
#define WIDE_CODE	40		/* a pane wider than this has it */
#define WIDE_DATA	70		/* and one wider than this shows twice as many data in a line */
#define LINE_ROOM	80

/* what the data are shown as: cpuData.display */
#define DA_BYTES	0
#define DA_WORDS	1
#define DA_LONGS	2
#define DA_COMP		3
#define DA_FLOAT	4
#define DA_REAL		5
#define DA_DOUBLE	6
#define DA_EXTENDED	7

/* the fixed numbers of two more types */
#define TYPE_EXTENDED	0x10
#define TYPE_REAL48	0x11

/* the lines of the registers pane */
typedef struct {
	char *name;
#ifdef BC30
	int place;			/* in regsOfDebuggee, or in registersWere */
#else
	unsigned *value;
#endif
} registerEntry;
#define LONG_ONES	8		/* the first of registers386[] have 32 bits */
#ifdef BC30
#define REGISTER_WORD(r)	(*(unsigned *)((char *)&regsOfDebuggee + (r)->place))
#define REGISTER_LONG(r)	(*(long *)((char *)&regsOfDebuggee + (r)->place))
#define OLD_REGISTER_WORD(r)	(*(unsigned *)((char *)&registersWere + (r)->place))
#define OLD_REGISTER_LONG(r)	(*(long *)((char *)&registersWere + (r)->place))

#define OLD_FLAGS16		(*(unsigned *)&registersWere.flags)

/* ---- CPUPANES.C */
extern registerEntry registers86[], registers386[];
extern char itemTypes[], lineBytes[];		/* by DA_: the type of a value, and the bytes in a line, or in half of a wide one */
extern int flagMasks[];				/* by the line of the flags pane */
int far countBytesBefore(window *w, int n);	/* how far line N of the code pane is from the first one */
void far dropCodeLines(cpuData *d);		/* make the lines of the code pane again */
#ifdef TD286
void far redrawLinesOfMemory(window *w, memoryPane *p, int what);
int far obeyMemoryPaneKey(window *w, memoryPane *p, unsigned key);
int far trackMemoryBars(window *w, memoryPane *p, int what);
#endif
int far pascal selectedData(address *to, window *w);	/* what the cursor of the data pane is on; the answer is that of byteAtColumn() for
							   CHARACTER */
void far clipOfCpuRegisters(window *w, int what);		/* paneType.clip */
void far clipOfCode(window *w, int what);
void far clipOfData(window *w, int what);
void far clipOfStack(window *w, int what);
void far clipOfFlags(window *w, int what);
/* memoryPane.scroll, .text and .colour of the panes with memory */
void far stepStackPaneBy(window *w, int *lines);
void far prepareStackWord(char *to, int line, window *w);
int far colourOfStackLine(window *w, int line);
void far codeLine(char *to, unsigned line, window *w);
void far scrollCodePaneBy(window *w, int *lines);
int far findColourOfLine(window *w, int line);
void far scrollThroughDump(window *w, int *lines);
void far prepareDumpLineText(char *to, int line, window *w);
/* the lists of registers and flags: N counts from 1 */
int far countRegisters(window *w);
int far colourOfRegister(int n, window *w);
char * far formatRegister(int n, window *w);
int far countFlagsShown(void);
int far colourOfFlag(int n, window *w);
/* ---- CPUWIN.C */
void far pascal selectedWord(address *to, cpuData *d);	/* the address of the selected line of the stack pane */
void far showLineOfProgram(window *w);			/* the arrow goes to the line with the program's place */
#ifndef TD286
/* the pane with the selectors: CPUPANES.C ... */
void far showSelectors(window *w, int what);
int far selectorsTakeKey(window *w, int key);
void far clipOfSelectors(window *w, int what);
int far trackSelectors(window *w, int what);
int far colourOfSelector(window *w, int line);
/* ... and CPUWIN.C */
void far chooseSelector(window *w);
void far examineSelector(window *w);
void far scrollSelectors(window *w, int *lines);
void far selectorLine(char *to, int line, window *w);
#endif
#endif

#endif
