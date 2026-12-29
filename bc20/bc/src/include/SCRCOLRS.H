/* SCRCOLRS.H: the colours that are in use, as attributes of the video memory. setColours() fills them. The heading of COLOURS.C says which place in
   the table is for what: menuBarColours[0] has the number 0 */
#ifndef SCRCOLRS_H
#define SCRCOLRS_H

/* these are one table */
extern unsigned char menuBarColours[];
extern unsigned char menuColours[];
extern unsigned char submenuColours[];
extern unsigned char editorColours[];
extern unsigned char outputColours[];
extern unsigned char messageColours[];
extern unsigned char watchColours[];
extern unsigned char helpPaneColours[];	/* of HELP_PANE, the help that F1 opens over a dialog; not of the clipboard, which is an editor */
extern unsigned char helpColours[];
extern unsigned char statusColours[];
extern unsigned char spareColours[];	/* 30 places that nothing reads and BCINST does not name; the status line has statusColours */
extern unsigned char projectColours[];
extern unsigned char inspectorColours[];
extern unsigned char dialogColours[];		/* the places are in DIALOG.H */

extern unsigned char listBoxColours[];		/* the first 15 of dialogColours, for a list in a window */
extern unsigned char far *spareColoursAt;	/* setColours() points it at spareColours; nobody uses it */
extern unsigned char far *listColours;		/* the colours that a window or an input field uses */

#endif
