/* EVALUATE.H: the debugger's evaluator */
#ifndef EVALUATE_H
#define EVALUATE_H
#include "EVALTREE.H"

/* names that give the place in _BSS: see DEBUGTAB.H */
#define evalDepth		evalDepthItem
#define showFlags		ourShowFlagsVar

/* EXPR_OP of a node: those of the compiler's that the debugger looks at */
#ifndef EOP_SYMBOL
#define EOP_SYMBOL	1		/* SYMBOL_OF and DISTANCE_OF */
#endif
#define EOP_REAL	3		/* a constant of 80 bits */
#ifdef BC30
#define EOP_5		6		/* EOP_PARAM and EOP_AUTO, symbols on the stack */
#define EOP_6		7
#define EOP_BOTH	EOP_POST_UPDATE
#define EOP_BITS	EOP_BITFIELD
#else
#define EOP_5		5		/* not known; SHOWVAL.C does not look for these two */
#define EOP_6		6
#define EOP_BOTH	0x29		/* works out both and has the value of the left one */
#define EOP_BITS	0x33		/* a bit field; LEFT_OF is the word */
#define EOP_CAST	0x35
#define EOP_MEMBER	0x39		/* LEFT_OF is the place in the object */
#endif

extern unsigned char evalDepth;
extern unsigned SESSION_OWNER_TAG;		/* a number of a heap owner; the name is that of bcc/src */
extern char showFlags;			/* SHOW_ */
#define SHOW_CHARS	1		/* the letters behind an expression, from here on: C */
#define SHOW_DECIMAL	2		/* D */
#define SHOW_MEMORY	4		/* M: the bytes */
#define SHOW_AREA	8		/* P: a pointer with what lies there */
#define SHOW_NAMES	0x10		/* R: members with their names */
#define SHOW_TEXT	0x20		/* S */
#define SHOW_HEX	0x40		/* H or X */

extern void putChar(char c);

/* ---- EVALUATE.C; what the windows call is in INSPITEM.H */
extern char registerPlaces[];		/* of a symbol in a register, by its number: the register's place in `registers' */
extern TYPE compilerType(unsigned type);		/* the compiler part's type for one of the program */
extern unsigned debugType(TYPE type);		/* and the reverse: its number in the program's symbol table */
extern int isMemberPointer(TYPE type);
extern int isFunctionPointer(TYPE type);

/* ---- EVALEND.C */
extern void endEvaluation(void);

/* ---- SHOWCHAR.C */
extern void literalString(char far *at, int length);
extern void literalChar(char c);

#endif
