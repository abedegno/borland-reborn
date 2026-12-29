/* SHOWVAL.H: the debugger works out expressions and shows values and names as text: SHOWVAL.C (1329). The text goes to a place in memory whose segment may
   move, or stops at its end with an error for SET_JUMP */
#ifndef SHOWVAL_H
#define SHOWVAL_H
#include "CATCH.H"
#include "DEBUGTAB.H"
#include "LONGDBL.H"

/* names that give the place in _BSS: see DEBUGTAB.H */
#define outputSegment		outputSegmentSet
#define digitsWanted		ownDigitsWanted
#define resultIsError		ownResultIsError
#define resultText		ideResultText

extern unsigned dsOfIde;			/* DS:A956: DS, for a text in DGROUP */
extern int (far *growOutput)(void);		/* DS:A95A: called when the text is full: gives the number of bytes more, or 0. Or 0 */
extern unsigned far *outputSegment;		/* DS:A95E: where the segment of the text is */
extern char far *endOfOutput;			/* DS:A962: only the offset counts */
extern char near *outputAt;			/* DS:A966: the next character goes here */
extern char valueText[256];			/* DS:B962 */

extern signed char digitsWanted;			/* DS:A94B: from the format behind the expression: 2 to 18, or another number */
extern int resultIsError;				/* DS:A94C: -1 before, 1: resultText is a message */
extern char far *resultText;				/* DS:A94E: where the evaluator writes */
extern unsigned numberOfValues;				/* DS:A954: from the format; 0: one value */

/* ---- SHOWVAL.C */
extern void far *findAddress(unsigned node);
extern void storeValue(void far *to, unsigned node);
extern unsigned valueNode(unsigned node);
extern void expressionError(char far *arguments, unsigned number);
extern void showExpression(unsigned node, char far *to, int far *simple);
extern int showSymbol(symbol far *nearest, unsigned number, unsigned offset);
#ifndef BCX		/* only in protected mode it matters whether AT is in the program or, with INIDE, in the IDE's own memory */
#define showValueAt(type, at, inIde, size)	showValueAt(type, at, size)
#endif
extern int showValueAt(unsigned type, char far *at, int inIde, unsigned size);
extern void putFloat(extended far *value, int digits);
extern void putHex(long n, int kind);
extern void showDigits(long n, unsigned digits);
extern void putUnsigned(unsigned long n);
extern void putDecimal(long n);
extern void putText(char far *text);

#endif
