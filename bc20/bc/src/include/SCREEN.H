/* SCREEN.H: windows of text on the screen (15B6, 15E8) */
#ifndef SCREEN_H
#define SCREEN_H

extern unsigned usePage(unsigned page);		/* 15B6:04B9: returns the one before */
extern void showPage(char on);			/* 15B6:04FC */
extern void raisePage(char toFront);		/* 15D2:00A8 */
extern void writeAt(char column, char line, char far *text);	/* 15E8:033A */
extern void writeInColour(char column, char line, char far *text, char colour);	/* 15E8:014D */
extern int cursorShape(char hidden);		/* 15B6:0405 */
extern void setCursor(int shape);		/* 15B6:04D4 */
extern void paintMark(char a, char b, char far *text, unsigned colour);	/* 15E8:0183 */

#endif
