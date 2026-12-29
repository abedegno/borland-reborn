/* SCREEN.H: windows of text on the screen (15B6, 15E8) */
#ifndef SCREEN_H
#define SCREEN_H

extern unsigned usePage(unsigned page);		/* 15B6:04B9: returns the one before */
extern int cursorShape(char hidden);		/* 15B6:0405 */
extern void setCursor(int shape);		/* 15B6:04D4 */
extern void paintMark(char a, char b, char far *text, unsigned colour);	/* 15E8:0183 */

#endif
