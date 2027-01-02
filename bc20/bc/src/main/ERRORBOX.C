/* target: seg035 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 35 at 0000 */
/* ERRORBOX.C: boxes for critical errors.  They need no memory and no window: a box is built in a buffer, exchanged with what is on
   the screen, and written back at the end.  It is always of this size:

	+----------- System Message ------------+
	|  text                                 |
	|                    Retry   Cancel     |
	+---------------------------------------+
*/
#include "KEYS.H"
#include "MOUSE.H"
#include "SCREEN.H"
#include "DIALOG.H"
#include "CATCH.H"
#include "ROOM.H"
#include "RTL.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "VIDEO.H"
#include "IDETEXT.H"
#include "VECTORS.H"
#include "ERRORBOX.H"

/* the colours of a box, from those of the dialogs */
#define BOX_COLOUR	dialogColours[3]
#define FRAME_COLOUR	dialogColours[7]	/* 0 in the table for a colour screen: black on black (read, not seen) */
#define CHOSEN_BUTTON	dialogColours[28]
#define BUTTON_COLOUR	dialogColours[32]

#define COLUMNS		42
#define LINES		4
#define CELL		2			/* bytes: character, colour */
#define LEFT		20			/* on the screen */
#define TOP		11
#define RIGHT		(LEFT + COLUMNS - 1)
#define BOTTOM		(TOP + LINES - 1)
#define BUTTON_LINE	(TOP + 2)

static char boxTitle[] = " System Message ";
static char retry[] = " Retry ", cancel[] = " Cancel ", ok[] = "   Ok   ";
static struct {
	char *text;
	int column;				/* in the box, from 1 */
} buttons[] = { { retry }, { cancel }, { ok } };

static int okOnly[] = { OK_BUTTON, NO_BUTTON };

/* by the number that DOS gives in DI.  @ stands for the letter of the drive, $ for the name of the device */
static char *errorTexts[] = {
	writeProtected, unknownUnit, notReady, diskError, dataError, diskError, seekError, unknownMedia, sectorNotFound, noPaper,
	writeFault, readFault, hardwareFailure,
	diskError, badFat, deviceError
};
#define LAST_ERROR	12
#define OTHER_ERROR	13
#define BAD_FAT		14
#define DEVICE_ERROR	15
#define FIRST_ABORT	100			/* abortError: these numbers from here on */

static int errorButtons[] = { RETRY_BUTTON, CANCEL_BUTTON, NO_BUTTON };
static int diskButtons[] = { RETRY_BUTTON, CANCEL_BUTTON, NO_BUTTON };

static char boxCells[LINES][COLUMNS * CELL];
void interrupt (far *oldErrorHandler)();

/* LINE and COLUMN from 1 */
static void near putText(int line, int column, char far *text, char colour)
{
	int n;
	char *cell;

	n = STRING_LENGTH(text);
	if (COLUMNS - column < n) n = COLUMNS - column;
	cell = &boxCells[line - 1][(column - 1) * CELL];
	while (n--) {
		*cell = *text++;
		cell[1] = colour;
		cell += CELL;
	}
}

static void near drawBox(char far *text)
{
	register char *top, *bottom;
	int n;

	top = boxCells[0];
	bottom = boxCells[LINES - 1];
	{	/* match: a block of its own, whose variables get CX and DX */
		char *cell;
		int lines, columns;

		cell = &boxCells[0][1];
		n = LINES * COLUMNS;
		while (n--) {
			*cell = FRAME_COLOUR;
			cell += CELL;
		}
		cell = &boxCells[1][CELL];
		lines = LINES - 2;
		while (lines--) {
			columns = COLUMNS - 2;
			while (columns--) {
				*cell = ' ';
				cell[1] = BOX_COLOUR;
				cell += CELL;
			}
			cell += 2 * CELL;
		}
	}
	*top = '\xC9';
	top += CELL;
	*bottom = '\xC8';
	bottom += CELL;
	n = COLUMNS - 2;
	while (n--) {
		*top = *bottom = '\xCD';
		bottom += CELL;
		top += CELL;
	}
	*top = '\xBB';
	top += CELL;
	*bottom = '\xBC';
	n = LINES - 2;
	while (n--) {
		*top = top[(COLUMNS - 1) * CELL] = '\xBA';
		top += COLUMNS * CELL;
	}
	putText(1, (COLUMNS - STRING_LENGTH(boxTitle)) / 2 + 1, boxTitle, FRAME_COLOUR);
	putText(2, 3, text, BOX_COLOUR);
	exchangeScreen(LEFT, TOP, RIGHT, BOTTOM, boxCells, 0);
}

/* the number of columns a button needs, and its text with colours into CELLS, if that is not 0 */
static int near makeButton(int button, int chosen, char *cells)
{
	char *text;
	int width;

	text = buttons[button].text;
	width = STRING_LENGTH(text) + 2;
	if (cells) {
		*cells = chosen ? '\xAF' : ' ';
		cells[(width - 1) * CELL] = chosen ? '\xAE' : ' ';
		cells[1] = (cells + (width - 1) * CELL)[1] = BOX_COLOUR;
		while (*text) {
			cells += CELL;
			*cells = *text++;
			cells[1] = chosen ? CHOSEN_BUTTON : BUTTON_COLOUR;
		}
	}
	return width;
}

/* gives the buttons of a list their columns, at the right side of the box, and returns how many there are */
static int near placeButtons(int *list)
{
	int column, i, count;

	i = 0;
	column = COLUMNS - 1;
	while (list[i] != NO_BUTTON) i++;
	count = i;
	while (--i >= 0)
		column = buttons[list[i]].column = column - makeButton(list[i], 0, 0);
	return count;
}

static void near drawButtons(int *list, int chosen)
{
	int width, column, i;
	char cells[16 * CELL];

	for (i = 0; list[i] != NO_BUTTON; i++) {
		width = makeButton(list[i], chosen == i, cells);
		column = buttons[list[i]].column + LEFT - 1;
		writeScreen(column, BUTTON_LINE, column + width - 1, BUTTON_LINE, cells, 0);
	}
}

/* lets the user choose one: Enter or space takes it, Esc is Cancel */
static int near chooseButton(int *list)
{
	int count, chosen;

	count = placeButtons(list);
	chosen = 0;
	dropKeys();
	for (;;) {
		unsigned key;
		int i;

		drawButtons(list, chosen);
		switch (keyOf(key = nextEvent())) {
		case TAB_KEY:
			chosen = (chosen + 1) % count;
			break;
		case BACK_TAB:
			if (--chosen < 0) chosen = count - 1;
			break;
		case SK_ENTER:
			return list[chosen];
		case SK_ESC:
			for (i = 0; i < count; i++)
				if (list[i] == CANCEL_BUTTON) {
					drawButtons(list, i);
					return CANCEL_BUTTON;
				}
			break;
		default:
			if ((unsigned char)(key >> 8) && (char)key == ' ') return list[chosen];
		}
	}
}

/* shows the box until the user has chosen a button of LIST, and returns that */
int showBox(int *list, char far *text)
{
	int button;

	hideMouse();
	drawBox(text);
	button = chooseButton(list);
	writeScreen(LEFT, TOP, RIGHT, BOTTOM, boxCells, 0);
	showMouse();
	return button;
}

void tellMemoryShort(void)
{
	showBox(okOnly, notEnoughMemory);
}

/* INT 24h, by HARDERR.C.  1 lets DOS try again.  After Cancel the call of DOS has failed; DOSVIDEO.ASM sees abortPending when it comes
   back and goes on at the last catch. */
int HANDLER deviceTrouble(int error, int driveOrFlag, unsigned deviceSegment, unsigned deviceOffset)
{
	char name[10], *next, *from, *to;
	int abort;
	char far *device;
	char text[80];

	to = text;
	name[0] = ' ';
	if (driveOrFlag & 0x8000) {		/* not a drive: the header of the driver tells what */
#ifdef TC101
		device = ADDRESS((int)deviceSegment, deviceOffset);
#else
		device = ADDRESS(selectorOf(deviceSegment, 0xFFFF), deviceOffset);
#endif
		if (device[5] & 0x80) {		/* a device with characters: its name */
			int n = 8;		/* match: declared here, for DX */

			next = name;
			device += 10;
			while (n--)
				if ((*next++ = *device++) == ' ') break;
			*next = ' ';
			error = DEVICE_ERROR;
		} else
			error = BAD_FAT;
#ifndef TC101
		freeSelector((unsigned)((unsigned long)device >> 16));
#endif
	} else if (error < 0 || error > LAST_ERROR)
		error = OTHER_ERROR;
	for (from = errorTexts[error]; *from; from++)
		switch (*from) {
		case '@':
			*to++ = driveOrFlag + 'A';
			break;
		case '$':
			for (next = name; *next != ' '; ) *to++ = *next++;
			break;
		default:
			*to++ = *from;
		}
	*to = 0;
	abort = error + FIRST_ABORT;
	if (showBox(errorButtons, text) == RETRY_BUTTON) return RETRY_CALL;
	if (dosAtWork) abortPending++;
	abortError = abort;
#ifdef TC101
	failDosCall(abort);
#else
	if (haveExtended) answerDos(FAIL_CALL);
	else failDosCall(0);
#endif
}

void installErrorHandler(void)
{
	oldErrorHandler = RTL_GETVECT(CRITICAL_ERROR);
	setErrorHandler(deviceTrouble);
#ifdef BC30
	catchRealError();
#endif
}

void restoreErrorHandler(void)
{
#ifdef BC30
	releaseRealError();
#endif
	RTL_SETVECT(CRITICAL_ERROR, oldErrorHandler);
}

int askForDisk(int drive)
{
	char text[40];

	formatInto(text, insertDisk, (drive & 0xFF) + 'A');
	dropKeys();
	if (showBox(diskButtons, text) == CANCEL_BUTTON) {
		if (catchDepth == -1 || catches[catchDepth].words[FRAME_SEGMENT] != -1)
			LONG_JUMP(&catches[catchDepth], 1);
		return 0;
	}
	return 1;
}
