/* EVALUATE.H: the debugger's evaluator */
#ifndef EVALUATE_H
#define EVALUATE_H

extern unsigned char evalDepth;		/* DS:A944 */
extern unsigned INIT_OPTION;		/* DS:C7EE: a number of a heap owner; the name is that of bcc/src */
extern unsigned char showFlags;		/* DS:A70A */

extern char peekByte(char far *at);		/* 12F5:1B39, of the debugged program */
extern void putChar(char c);			/* 1329:0000 */
extern void putNumber(long n, int digits);	/* 1329:1CA2 */

/* ---- EVALEND.C */
extern void endEvaluation(void);

/* ---- SHOWCHAR.C */
extern void literalString(char far *at, int length);
extern void literalChar(char c);
extern void debuggerError(char far *arguments, unsigned number);	/* 1329:0AF1 */

#endif
