/* PICKCOLR.H: the dialog of Options|Environment|Colors (PICKCOLR.C), which is new in 3.0. Before, only BCINST changed the colours */
#ifndef PICKCOLR_H
#define PICKCOLR_H
#include "DIALOG.H"
#include "COLOURS.H"

/* ---- its texts, in an overlay */
struct colourGroup {
	unsigned char name;		/* in colourNames */
	unsigned char first, last;	/* numbers of colours: COLOURS.C has a list */
};
#define COLOUR_GROUPS	20
extern char far * far colourNames[];	/* of the groups and of the colours in them */
extern struct colourGroup far colourGroups[COLOUR_GROUPS];
extern int far nameOfColour[COLOURS];	/* a number in colourNames, or 0: nobody can change it */
extern char far colourSquare[];		/* three blocks: a place of the palette */
extern char far chosenSquare[];		/* the same with holes, for the chosen colour */
extern char far sampleText[];

/* ---- the dialog and its parts */
extern dialog far colourDialog;
extern listBox far colourGroupList;
extern listBox far colourItemList;
extern caption far itemColourTitle;	/* the sample stands below it */
extern ownControl far foregroundPalette;	/* data: a listPane. Its window.count is the number of colours / 8 */
extern ownControl far backgroundPalette;

/* the shape of a palette: no frame of its own, and ROWS times 8 colours */
#define PALETTE_SHAPE(column, row, width, height, rows) \
	{ dialogColours, 0, -1, rows, width, height, { column, row, 0, 0 }, WF_LIST, 1, 1, WRITE_CUT, 0 }

/* ---- their functions */
extern void showColourGroup(void far *list, int line, int event);
extern void showColourItem(void far *list, int line, int event);
extern int hitsPalette(void far *control, int column, int row);
extern int letterPalette(void far *control, char key);
extern int runPalette(void far *control);
extern void paintPalette(void far *control, int event);

/* the command */
extern int changeColours(void);

#endif
