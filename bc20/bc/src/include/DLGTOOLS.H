/* DLGTOOLS.H: functions of the dialogs' runner (11D6, ovr149) for controls that are drawn by functions of their own */
#ifndef DLGTOOLS_H
#define DLGTOOLS_H
#include "DIALOG.H"

/* the functions of each kind of control, by CK_ */
#define CONTROL_KINDS	14
extern int (far *controlHits[CONTROL_KINDS])(void far *record, int column, int row);	/* DS:2058 */
extern int (far *controlLetters[CONTROL_KINDS])(void far *record, char key);		/* DS:2090 */
extern void (far *controlDraws[CONTROL_KINDS])(void far *record, int event);		/* DS:2100 */

/* event for the function that checks an input field: the user leaves the field */
#define FIELD_LEFT	0x400
/* events for the function that draws */
#define DRAW_IDLE	1		/* another control is current */
#define DRAW_CURRENT	4

extern int runDialog(dialog far *which);		/* 11D6:4CB7: 1 for OK, -1 for Cancel */
extern void redrawDialog(void);				/* 11D6:48BC */
extern int currentControl(void far *record);		/* 11D6:016C: makes it so */
extern int drawListLine(void far *list, char far *text, int line, int event);	/* 11D6:3539 */
extern void drawControl(void far *record, int event);	/* 11D6:186F */
extern void drawCaption(caption far *text, int event);	/* 11D6:062B */
extern void watchLetter(int letter);			/* 11D6:025D: with Alt, too, it goes to the control that is drawn (inferred) */
extern void showControlHint(int help, char far *hint);	/* 11D6:0000 */
extern int wasPressed(void);				/* 11D6:00D3: the last event was a button of the mouse */
extern void openPane(void far *list, char colour, char barColour, int event);	/* 11D6:307C: a list as a window of its own */
extern void closePane(void far *list, int event);	/* 11D6:309D */

#endif
