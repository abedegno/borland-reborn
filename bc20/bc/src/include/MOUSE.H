/* MOUSE.H: the mouse (MOUSE.C) and the function that its driver calls (MOUSEINT.ASM) */
#ifndef MOUSE_H
#define MOUSE_H

extern int mouseThere;
extern int allMoves;			/* report movements, too, while the left button is down */
/* handles of saved states of the driver: the user program's, that at the start, the IDE's when the
   program was started, and one kept for a short time */
extern unsigned usersMouse, mouseAtStart, ideMouse, savedMouse;

extern int buttonsSwapped;		/* the user has exchanged the buttons */
extern int doubleClickTime;		/* in ticks */

extern void mouseCall(void);		/* INT 33h with the registers as they are */
extern void saveMouse(unsigned state);
extern void restoreMouse(unsigned state);
extern int mousePlace(void);		/* row in the high byte, column in the low byte, from 1 on; 0 without a mouse */
extern void setMousePlace(int column, int row);
extern void hideMouse(void);
extern void showMouse(void);
extern void watchMoves(int wanted);	/* reports movements, too, or no longer */
extern int initMouse(void);		/* 0 is no memory */
extern void startMouse(void);		/* the pointer and its limits for the IDE's screen */

#ifdef BC30
/* 3.0 runs in protected mode, and the driver in real mode: its state goes by way of a buffer that real mode can reach, too (segment 8) */
extern void cdecl saveMouseState(void far *unused);
extern void cdecl restoreMouseState(void far *unused);
extern char far mouseStateBuffer[];
#endif

extern void mouseEvent(void);	/* the driver calls it with registers */

#endif
