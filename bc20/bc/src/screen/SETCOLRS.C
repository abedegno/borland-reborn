/* target: seg013 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 12 at 006E */
/* SETCOLRS.C: takes the table of colours that fits the screen */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "COLOURS.H"
#include "SCRCOLRS.H"
#include "VIDEO.H"
#include "DIALOG.H"

/* menuBarColours is the start of the whole table. SCREEN: videoState.colours */
void setColours(unsigned char screen)
{
	register int size = FP_OFF(colourTables[1]) - FP_OFF(colourTables[0]);

	switch (screen) {
		case NO_COLOURS: RTL_MEMMOVE(menuBarColours, farAddress(colourTables[FOR_MONOCHROME]), size); break;
		case ALL_COLOURS: RTL_MEMMOVE(menuBarColours, farAddress(colourTables[FOR_COLOUR]), size); break;
		case GREY_COLOURS: RTL_MEMMOVE(menuBarColours, farAddress(colourTables[FOR_BLACK_WHITE]), size); break;
	}
	/* a dialog's title and border are the same when it is active as when it is not; place 4 has no name */
	dialogColours[ACTIVE_BORDER] = dialogColours[BORDER_COLOUR];
	dialogColours[ACTIVE_TITLE] = dialogColours[TITLE_COLOUR];
	dialogColours[4] = dialogColours[TEXT_COLOUR];
	RTL_MEMMOVE(listBoxColours, dialogColours, 15);
	listBoxColours[SELECTED_COLOUR] = dialogColours[DC_INFORMATION];
	spareColoursAt = spareColours;
}
