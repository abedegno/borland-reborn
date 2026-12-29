/* data: DS:09DC */
/* opts: -mm -O -d -Y -Z */
/* WINCHARS.C: the characters of frames and lines, and how lines are joined where they meet */
#include "WINDOWS.H"

unsigned char lineArrow = 0x10;		/* marks the line where the program stands */
unsigned char verticalLine = 0xB3;
unsigned char horizontalLine = 0xC4;
unsigned char topLeftCorner = 0xDA, bottomLeftCorner = 0xC0, topRightCorner = 0xBF, bottomRightCorner = 0xD9;
unsigned char doubleTopLeft = 0xC9;
unsigned char unknown9E4 = 4;		/* nothing was found that uses it */
char arrowCharacter = 0xF9;		/* marks a text that was cut */

/* the frames, from WB_BLANK on: each has its cells in the order of a boxCells */
unsigned char borders[][8] = {
	{ ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ' },
	{ 0xDA, 0xC4, 0xBF, 0xB3, 0xD9, 0xC4, 0xC0, 0xB3 },
	{ 0xC9, 0xCD, 0xBB, 0xBA, 0xBC, 0xCD, 0xC8, 0xBA }
};

/* from FIRST_LINE (B3h) on: a double line for a single one, and the other way round; 0 where there is none */
unsigned char otherLines[40] = {
	0xBA, 0xB6, 0, 0xB4, 0, 0, 0, 0xB3,
	0xBF, 0xD9, 0, 0, 0xBB, 0xC8, 0xCF, 0xD1,
	0xC7, 0xCD, 0, 0, 0xC3, 0xC0, 0xDA, 0,
	0, 0, 0xC4, 0, 0xC1, 0, 0xC2, 0,
	0, 0, 0, 0, 0, 0, 0xBC, 0xC9
};

/* the single line that goes the ways of the number: GOES_UP and so on, added */
unsigned char lineOfWays[16] = {
	0, 0, 0, 0, 0, 0, 0, 0xC3,
	0, 0, 0, 0xC1, 0, 0xB4, 0xC2, 0xC5
};

/* from FIRST_LINE on: the ways of a line; 0 for a double one */

/* from FIRST_LINE on: the ways of a line; 0 for a double one and for a corner */
unsigned char lineWays[19] = {
	GOES_UP | GOES_DOWN, GOES_UP | GOES_DOWN | GOES_LEFT, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, GOES_UP | GOES_RIGHT | GOES_LEFT, GOES_RIGHT | GOES_DOWN | GOES_LEFT,
	GOES_UP | GOES_RIGHT | GOES_DOWN, GOES_RIGHT | GOES_LEFT, GOES_UP | GOES_RIGHT | GOES_DOWN | GOES_LEFT
};
