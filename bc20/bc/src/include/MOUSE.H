/* MOUSE.H: the mouse (056B, MOUSE.C) and the function that its driver calls (0528, MOUSEINT.ASM) */
#ifndef MOUSE_H
#define MOUSE_H

extern int mouseThere;			/* DS:9F36 */
extern int allMoves;			/* DS:9F38: report every movement, and not only while the left button is down */
/* DS:9F3A 9F3C 9F3E 9F40: handles of saved states of the driver: the user program's, that at the start, the IDE's when the
   program was started, and one kept for a short time */
extern unsigned usersMouse, mouseAtStart, ideMouse, savedMouse;

extern int buttonsSwapped;		/* DS:2858: the user has exchanged the buttons */
extern int doubleClickTime;		/* DS:2856: in ticks */

extern void mouseCall(void);		/* 056B:0006: INT 33h with the registers as they are */
extern void saveMouse(unsigned state);		/* 056B:003E */
extern void restoreMouse(unsigned state);	/* 056B:008B */
extern int mousePlace(void);		/* 056B:010A: row in the high byte, column in the low byte, from 1 on; 0 without a mouse */
extern void setMousePlace(int column, int row);	/* 056B:0126 */
extern void hideMouse(void);		/* 056B:015F */
extern void showMouse(void);		/* 056B:0172 */
extern void watchMoves(int wanted);	/* 056B:0185: reports movements, too, or no longer */
extern int initMouse(void);		/* 056B:01D3: 0 is no memory */
extern void startMouse(void);		/* 056B:021C: the pointer and its limits for the IDE's screen */

extern void mouseEvent(void);	/* 0528:00E4: the driver calls it with registers */

#endif
