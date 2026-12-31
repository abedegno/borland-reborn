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

#ifdef BC30
/* ---- breakpoints. They are numbered from 1, by address; the global ones, whose segment is 0, come first. A breakpoint has a list of
   rules: when all conditions of a rule hold, for the passCount-th time, all its actions are done. A breakpoint without a rule, and a rule
   without a condition or an action, are allowed: it breaks always */
typedef struct {
	char kind;			/* BC_ */
	int hardware;			/* the driver's number for it; NO_HARDWARE; below that an error */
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
	} when;
} breakCondition;

typedef struct {
	char kind;			/* BA_ */
	int group;			/* BA_ENABLE and BA_DISABLE */
	expression what;		/* BA_EXECUTE and BA_LOG */
	char *format;			/* BA_LOG: what was typed behind the comma */
} breakAction;

typedef struct {
	int passCount;			/* it acts at this time, counted from now */
	list *conditions;		/* breakCondition; or 0 */
	list *actions;			/* breakAction; or 0 */
} breakRule;

typedef struct {
	address at;			/* of a global one: its number in "Global_1", and 0 */
	int group;			/* its number, from 1 on. Of the temporary breakpoint: 0 when there is none */
	char isGlobal;			/* not at an address: looked at after every instruction or line */
	union {
		sourcePlace place;	/* line 0 when there is none */
		int hardware;		/* of a global one: always NO_HARDWARE, for the conditions have the numbers now */
	} u;
	char nameKind;			/* what symbolicAddress() shows of the address: NAME_ */
	char savedByte;			/* what the INT3 has replaced in the program */
	char disabled;
	list *rules;			/* breakRule; or 0 */
} breakpoint;

/* a group of breakpoints, in the list that groupsOfBreakpoints() makes */
typedef struct {
	int number;
	list *members;			/* the numbers of its breakpoints, instead of pointers */
} breakGroup;
#else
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
#endif
/* the field of the temporary breakpoint that is not 0 while it waits */
#ifdef BC30
#define ISWAITING	group
#else
#define ISWAITING	passCount
#endif
#define NO_HARDWARE	-1

#define BC_ALWAYS	0
#define BC_CHANGED	1		/* when memory has changed */
#define BC_TRUE		2		/* when an expression is true */
#define BC_HARDWARE	3
#define BC_NOT_SET	4		/* just made, with no condition yet */

#define BA_BREAK	0
#define BA_EXECUTE	1
#define BA_LOG		2
#ifdef BC30
#define BA_ENABLE	3		/* a group of breakpoints */
#define BA_DISABLE	4
#endif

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
#ifdef BC30
int far pascal breakpointOrDisabledAt(address *at);	/* breakpointAt() finds only those that are not disabled */
#endif
int far pascal breakpointAt(address *at);		/* its number, or 0, as from all that search */
int far pascal isTemporary(address *at);
#ifdef BC30
int far pascal setBreakpoint(address *at, int group);	/* its number, or 0. GROUP: 0 for a new one */
#else
int far pascal setBreakpoint(address *at);		/* its number, or 0 */
#endif
void far pascal setTemporary(address *at);
void far pascal clearBreakpoint(address *at);
void far pascal toggleBreakpoint(address *at);
int far clearAllBreakpoints(void);
void far plantBreakpoints(void);			/* writes the INT3s before the program runs ... */
void far liftBreakpoints(void);				/* ... and takes them away. The temporary one is gone then */
list * far breakpointList(void);
void far startBreakpoints(void);
breakpoint * far temporaryBreakpoint(void);		/* its passCount is 0 when there is none */
void far breakpointText(char *to, breakpoint *b);
void far pascal setExpression(expression *e, char *text, void *code, void *types);
void far showBreakpoints(void);				/* in the Module and CPU windows */
breakpoint * far pascal breakpointNumbered(int n);
#ifdef BC30
void far pascal dropHardwareOf(breakpoint *b, breakCondition *c);	/* if it has any */
void far pascal useHardwareFor(breakpoint *b, breakCondition *c, int passCount);	/* if there is any, and it can do this one */
#else
void far pascal dropHardware(breakpoint *b);
void far pascal useHardware(breakpoint *b);		/* if there is any, and it can do this one */
int far memoryForBreakpoint(void);
void far pascal liftTemporaryIn(unsigned segment);
#endif
void far pascal plantIn(unsigned segment);		/* a segment has been loaded */
void far pascal liftFrom(unsigned segment);		/* a segment goes away */
int far newGlobalBreakpoint(void);
int far pascal breakpointAtPlace(sourcePlace *place);
int far needsStepping(void);				/* a global one that the hardware does not watch: its number */
int far pascal breakpointOfHardware(int hardware);
int far pascal canBreakAt(address *at);			/* or says that it cannot */
int far keepAllContents(void);				/* what is there now has not "changed" */
#ifdef BC30
void far keepContents(breakCondition *c);
#else
void far keepContents(breakpoint *b);
#endif
void far liftTemporary(void);
void far pascal plantTemporaryIn(unsigned segment);
#ifdef TD286
void far breakpointsMoved(unsigned from, unsigned to);
#else
void far breakpointsMoved(int segment, int number, int back);	/* for forEachSegment() */
#endif
#ifdef BC30
int far disposeCondition(breakCondition *c);
int far disposeAction(breakAction *a);
void far addRule(breakpoint *b);			/* a new one with the pass count 1 */
void far disposeRule(breakRule *r);
int far disposeBreakpoint(breakpoint *b);		/* its rules; the record itself is left */

/* groups. Each breakpoint belongs to one */
void far clearGroup(int group);
void far enableGroup(int group);
void far disableGroup(int group);
list * far groupsOfBreakpoints(void);			/* breakGroup, by number */
void far disposeGroups(list *groups);
int far disposeGroup(breakGroup *g);
int far freeGroup(void);				/* the first number that none has */

int far isInHardware(breakpoint *b);			/* a global one, and the hardware watches one of its conditions */
void far switchHardware(breakpoint *b, int off);	/* for all conditions of a global one */
#endif

#define INT3		0xCC

#endif
