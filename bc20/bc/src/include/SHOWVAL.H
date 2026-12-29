/* SHOWVAL.H: the debugger shows values, types and names as text: SHOWVAL.C (1329). The text goes to a place in memory whose segment may
   move, or stops at its end with an error for C45_SETJUMP */
#ifndef SHOWVAL_H
#define SHOWVAL_H

extern unsigned nearSegment;			/* DS:A956: DS, for a text in DGROUP */
extern int (far *moreRoom)(void);		/* DS:A95A: called when the text is full: gives the number of bytes more, or 0. Or 0 */
extern unsigned far *outputSegment;		/* DS:A95E: where the segment of the text is */
extern char far *outputEnd;			/* DS:A962: only the offset counts */
extern char near *outputAt;			/* DS:A966: the next character goes here */
extern char valueText[256];			/* DS:B962 */

extern unsigned char ERROR_JUMP_BUFFER[];
extern int far pascal C45_SETJUMP(void far *frame);

extern void showValue(unsigned type, void far *at, int depth);			/* 1329:1211 */
extern int showAddress(symbol far *nearest, unsigned number, unsigned offset);	/* 1329:0E97 */
extern void putText(char far *text);						/* 1329:1D63 */
extern unsigned compilerType(unsigned type);					/* 131A:117A */

#endif
