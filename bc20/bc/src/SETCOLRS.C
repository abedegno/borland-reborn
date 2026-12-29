/* target: seg013 */
/* opts: -mm -p -Y -O -Z -d -y */
/* SETCOLRS.C: takes the table of colours that fits the screen */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "COLOURS.H"
#include "MENUS.H"
#include "VIDEO.H"

extern unsigned char dialogColours[], listBoxColours[];	/* DS:14AC 14E3 */
extern unsigned char statusLineColours[];	/* DS:1470 */
extern unsigned char far *coloursOfStatus;	/* DS:14F2: nothing else in the IDE uses it */

/* the places in dialogColours */
#define DIALOG_TITLE		0
#define DIALOG_FRAME		1
#define DIALOG_TEXT		3
#define INFORMATION_FRAME	0x18

/* menuBarColours is the start of the whole table. SCREEN: videoState.colours */
void setColours(unsigned char screen)
{
	register int size = FP_OFF(colourTables[1]) - FP_OFF(colourTables[0]);

	switch (screen) {
		case NO_COLOURS: RTL_MEMMOVE(menuBarColours, farAddress(colourTables[FOR_MONOCHROME]), size); break;
		case ALL_COLOURS: RTL_MEMMOVE(menuBarColours, farAddress(colourTables[FOR_COLOUR]), size); break;
		case GREY_COLOURS: RTL_MEMMOVE(menuBarColours, farAddress(colourTables[FOR_BLACK_WHITE]), size); break;
	}
	/* the first two are for a window that is not active */
	dialogColours[7] = dialogColours[DIALOG_FRAME];
	dialogColours[6] = dialogColours[DIALOG_TITLE];
	dialogColours[4] = dialogColours[DIALOG_TEXT];
	RTL_MEMMOVE(listBoxColours, dialogColours, 15);
	listBoxColours[2] = dialogColours[INFORMATION_FRAME];
	coloursOfStatus = statusLineColours;
}
