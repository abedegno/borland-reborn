/* SCRCOLRS.H: the colours that are in use, as attributes of the video memory. setColours() fills them. The heading of COLOURS.C says which place in
   the table is for what: menuBarColours[0] has the number 0 */
#ifndef SCRCOLRS_H
#define SCRCOLRS_H

/* these are one table */
extern unsigned char menuBarColours[];		/* DS:13F2 */
extern unsigned char menuColours[];		/* DS:13F9 */
extern unsigned char submenuColours[];		/* DS:1400 */
extern unsigned char editorColours[];		/* DS:1407 */
extern unsigned char outputColours[];		/* DS:1416 */
extern unsigned char messageColours[];		/* DS:1425 */
extern unsigned char watchColours[];		/* DS:1434 */
extern unsigned char clipboardColours[];	/* DS:1443 */
extern unsigned char helpColours[];		/* DS:1451 */
extern unsigned char statusColours[];		/* DS:1461 */
extern unsigned char statusLineColours[];	/* DS:1470 */
extern unsigned char projectColours[];		/* DS:148E */
extern unsigned char inspectorColours[];	/* DS:149D */
extern unsigned char dialogColours[];		/* DS:14AC; the places are in DIALOG.H */

extern unsigned char listBoxColours[];		/* DS:14E3: the first 15 of dialogColours, for a list in a window */
extern unsigned char far *coloursOfStatus;	/* DS:14F2: nobody uses it */
extern unsigned char far *listColours;		/* DS:14F6: the colours that a window or an input field uses */

#endif
