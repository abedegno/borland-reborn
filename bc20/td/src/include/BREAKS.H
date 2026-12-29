/* BREAKS.H: breakpoints (BREAKS.C) */
#ifndef BREAKS_H
#define BREAKS_H

#include "SYMBOLS.H"
#include "PROGRAM.H"

/* ---- an expression that was typed, and what keepExpression() has made of it */
typedef struct {
	char *text;
	void *code;			/* 24 bytes for each step */
	char steps;
	void *types;			/* types that it made: 16 bytes for each */
	char typeCount;
} expression;

/* ---- one side of a hardware breakpoint, as the driver TDHDEBUG wants it (../tdh386 has the numbers, too) */
typedef struct {
	char match;			/* HM_ */
	long low, high;			/* linear addresses, or data */
} hardwareMatch;
#define HM_ANY		0
#define HM_EQUAL	1
#define HM_NOT_EQUAL	2
#define HM_ABOVE	3
#define HM_BELOW	4
#define HM_NOT_ABOVE	5
#define HM_NOT_BELOW	6
#define HM_INSIDE	7		/* low to high */
#define HM_OUTSIDE	8

/* ---- breakpoints. They are numbered from 1, by address; the global ones, whose segment is 0, come first */
typedef struct {
	address at;			/* of a global one: its number in "Global_1", and 0 */
	char isGlobal;			/* not at an address: looked at after every instruction or line */
	union {
		sourcePlace place;	/* line 0 when there is none */
		int hardware;		/* of a global one: the driver's number for it; NO_HARDWARE; below that an error */
	} u;
	char nameKind;			/* what symbolicAddress() shows of the address: NAME_ */
	int passCount;			/* it acts at this time, counted from now */
	char savedByte;			/* what the INT3 has replaced in the program */
	char condition;			/* BC_ */
	union {
		expression test;		/* BC_TRUE */
		struct {			/* BC_CHANGED */
			expression what;	/* only its text is used */
			address at;		/* in a register: the offset in the debugger's own data */
			unsigned char size;
			char where;		/* BW_ */
			char *contents;		/* what it was the last time */
		} memory;
		struct {			/* BC_HARDWARE */
			char access;		/* HA_ */
			hardwareMatch data;
			hardwareMatch address;
			char *addressText, *dataText;	/* as they were typed */
		} hardware;
		char room[27];
	} when;
	expression action;		/* for BA_EXECUTE and BA_LOG */
	char *format;			/* BA_LOG: what was typed behind the comma */
	char actionKind;		/* BA_ */
	char disabled;
} breakpoint;
#define NO_HARDWARE	-1

#define BC_ALWAYS	0
#define BC_CHANGED	1		/* when memory has changed */
#define BC_TRUE		2		/* when an expression is true */
#define BC_HARDWARE	3
#define BC_NOT_SET	4		/* just made, with no condition yet */

#define BA_BREAK	0
#define BA_EXECUTE	1
#define BA_LOG		2

#define BW_MEMORY	1		/* or 0 */
#define BW_REGISTER	2		/* and more: a register of a function further up the stack; how far up is this number less 2 */

#define HA_READ		0
#define HA_WRITE	1
#define HA_ACCESS	2
#define HA_INPUT	3		/* ports */
#define HA_OUTPUT	4
#define HA_PORT		5
#define HA_EXECUTE	6

/* ---- BREAKS.C */
void far startBreakpoints(void);
int far pascal breakpointAt(address *at);		/* its number, or 0, as from all that search */
int far pascal isTemporary(address *at);
int far pascal breakpointAtPlace(sourcePlace *place);
int far pascal breakpointOfHardware(int hardware);
void far pascal toggleBreakpoint(address *at);
int far pascal canBreakAt(address *at);			/* or says that it cannot */
int far memoryForBreakpoint(void);
int far pascal setBreakpoint(address *at);		/* its number, or 0 */
int far newGlobalBreakpoint(void);
void far pascal setExpression(expression *e, char *text, void *code, void *types);
int far disposeBreakpoint(breakpoint *b);
void far pascal clearBreakpoint(address *at);
void far showBreakpoints(void);				/* in the Module and CPU windows */
int far clearAllBreakpoints(void);
int far plantBreakpoint(breakpoint *b);
void far plantBreakpoints(void);			/* writes the INT3s before the program runs ... */
int far liftBreakpoint(breakpoint *b);
void far liftTemporary(void);
void far liftBreakpoints(void);				/* ... and takes them away. The temporary one is gone then */
void far pascal setTemporary(address *at);
breakpoint * far temporaryBreakpoint(void);		/* its passCount is 0 when there is none */
list * far breakpointList(void);
breakpoint * far pascal breakpointNumbered(int n);
void far breakpointText(char *to, breakpoint *b);
int far needsStepping(void);				/* a global one that the hardware does not watch: its number */
void far pascal dropHardware(breakpoint *b);
void far pascal useHardware(breakpoint *b);		/* if there is any, and it can do this one */
void far pascal plantTemporaryIn(unsigned segment);
void far pascal plantIn(unsigned segment);		/* a segment has been loaded */
void far pascal liftTemporaryIn(unsigned segment);
void far pascal liftFrom(unsigned segment);		/* a segment goes away */
void far keepContents(breakpoint *b);
int far keepAllContents(void);				/* what is there now has not "changed" */
int far relocate(breakpoint *b, segmentMove *move);
void far breakpointsMoved(int segment, int number, int back);	/* for forEachSegment() */

#define INT3		0xCC

#endif
