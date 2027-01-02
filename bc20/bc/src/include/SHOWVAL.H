/* SHOWVAL.H: the debugger works out expressions and shows values and names as text: SHOWVAL.C. The text goes to a place in memory whose segment may
   move, or stops at its end with an error for SET_JUMP */
#ifndef SHOWVAL_H
#define SHOWVAL_H
#include "CATCH.H"
#include "DEBUGTAB.H"
#include "EVALTREE.H"
#include "LONGDBL.H"

/* names that give the place in _BSS: see DEBUGTAB.H */
#define outputSegment		outputSegmentSet
#define digitsWanted		ownDigitsWanted
#define resultIsError		ownResultIsError
#define resultText		ideResultText

extern unsigned dsOfIde;			/* DS, for a text in DGROUP */
extern unsigned unusedWord;
extern unsigned far *outputSegment;		/* where the segment of the text is */
extern char near *outputAt;			/* the next character goes here */
extern char far *endOfOutput;			/* only the offset counts */
extern int (far *growOutput)(void);		/* called when the text is full: gives the number of bytes more, or 0. Or 0 */
extern char valueText[256];

extern char far *resultText;				/* where the evaluator writes */
extern int resultIsError;				/* -1 before, 1: resultText is a message */
extern char digitsWanted;			/* from the format behind the expression: 2 to 18, or another number */
extern unsigned numberOfValues;				/* from the format; 0: one value */

/* ---- SHOWVAL.C */
extern void far *findAddress(EXPR node);
extern void storeValue(void far *to, EXPR node);
extern EXPR valueNode(EXPR node);
extern void expressionError(char far *arguments, unsigned number);
extern void showExpression(EXPR node, char far *to, int far *simple);
extern int showSymbol(symbol far *nearest, unsigned number, unsigned offset);
#ifndef REAL_MODE_PROGRAM	/* only in protected mode it matters whether AT is in the program or, with INIDE, in the IDE's own memory */
#define showValueAt(type, at, inIde, size)	showValueAt(type, at, size)
#endif
extern int showValueAt(TYPE type, char far *at, int inIde, unsigned size);
extern void putFloat(extended far *value, int digits);
extern void putHex(long n, int kind);
extern void showDigits(long n, unsigned digits);
extern void putUnsigned(unsigned long n);
extern void putDecimal(long n);
extern void putText(char far *text);

#endif
