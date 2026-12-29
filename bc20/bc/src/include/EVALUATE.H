/* EVALUATE.H: the debugger's evaluator */
#ifndef EVALUATE_H
#define EVALUATE_H

extern unsigned char evalDepth;		/* DS:A944 */
extern unsigned INIT_OPTION;		/* DS:C7EE: a number of a heap owner; the name is that of bcc/src */
extern signed char showFlags;		/* DS:A70A: SHOW_ */
#define SHOW_CHARS	1		/* the letters behind an expression, from here on (131A:040D reads them): C */
#define SHOW_DECIMAL	2		/* D */
#define SHOW_MEMORY	4		/* M: the bytes */
#define SHOW_AREA	8		/* P: a pointer with what lies there */
#define SHOW_NAMES	0x10		/* R: members with their names */
#define SHOW_TEXT	0x20		/* S */
#define SHOW_HEX	0x40		/* H or X */

extern void putChar(char c);			/* 1329:0000 */
extern void showDigits(long n, unsigned digits);	/* 1329:1CA2 */

/* ---- EVALUATE.C; what the windows call is in INSPITEM.H */
extern char registerPlaces[];		/* of a symbol in a register, by its number: the register's place in `registers' */
extern unsigned compilerType(unsigned type);		/* the compiler part's type for one of the program */
extern unsigned debugType(unsigned type);		/* and the reverse: its number in the program's symbol table */
extern int isMemberPointer(unsigned type);
extern int isFunctionPointer(unsigned type);

/* ---- EVALEND.C */
extern void endEvaluation(void);

/* ---- SHOWCHAR.C */
extern void literalString(char far *at, int length);
extern void literalChar(char c);
extern void expressionError(char far *arguments, unsigned number);	/* 1329:0AF1 */

#endif
