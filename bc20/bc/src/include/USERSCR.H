/* USERSCR.H: the screen of the user's program */
#ifndef USERSCR_H
#define USERSCR_H

/* the IDE's own screen is at the beginning of video memory; what the user's screen had there is in a block */
extern unsigned swapBytes;		/* DS:A39A */
extern unsigned hiddenCells;		/* DS:2AA6: its handle */

/* ---- USERSCR.C: the Output window shows it */
extern int keyInOutput(void);
extern void refreshOutput(void);
extern void copyUserScreen(int where);
#define TO_EDITOR	0
#define TO_PRINTER	1

#endif
