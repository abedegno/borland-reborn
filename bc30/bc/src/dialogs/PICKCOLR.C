/* in 3.0: 48 at 0000 */
/* PICKCOLR.C: the dialog of Options|Environment|Colors. The user picks a part of the IDE in the left list, one of its colours in the right list, and
   then the foreground and the background from two small palettes. What he changes is a copy of the colours in use; with OK it
   goes back to them, and into the table for this kind of screen, which the configuration file keeps */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "IDEMAIN.H"
#include "KEYS.H"
#include "SCREEN.H"
#include "VIDEO.H"
#include "SCRCOLRS.H"
#include "COLOURS.H"
#include "DIALOG.H"
#include "MENUCMDS.H"
#include "PICKCOLR.H"

#define PALETTE_COLUMNS	4
#define SQUARE_WIDTH	3
#define DARK		0x70		/* on black, the mark of the chosen colour 0 would not show */
#define MOST_ITEMS	16

static int groupLine = 1;		/* the bars in the two lists. Nothing reads this one */
static int itemLine = 1;
static char foreground = 1, background = 1;	/* of the colour under the bar */
static int itemNames[MOST_ITEMS] = { -1 };	/* of the lines in the right list; in colourNames */
static int itemCount = 0;

/* match: the compiler places these by a hash of their names; tempColours and finalColour (not lastColour) come out in 3.0's places */
static unsigned char far *tempColours;		/* the copy in changeColours() */
static int firstColour, finalColour;		/* of the group */
static int itemColours[MOST_ITEMS];		/* numbers of the colours in the right list */

/* takes the colour under the bar apart, and shows two lines of text in it */
static void near showSample(void)
{
	unsigned char colour;
	char column, row;
	int number;
	caption far *title;
	char text[20];

	number = itemColours[itemLine - 1];
	colour = tempColours[number];
	STRING_COPY(text, OVR_ENSURE_IMAGE_LOADED(sampleText));
	title = farAddress(&itemColourTitle);
	column = title->column;
	row = title->row + 1;
	foreground = colour & 0xF;
	background = (colour & 0xF0) >> 4;
	writeInColour(column, row, text, colour);
	writeInColour(column, row + 1, text, colour);
}

/* the right list for another group, with the bar on its first line */
static void near listItems(void far *list)
{
	char *to;
	int i;
	char column, row, height, width;
	char left;
	char colour;
	listPane far *pane;
	char far * far *names;
	int far *numbers;
	int name;
	char text[26];

	pane = farAddress(list);
	column = pane->window.place.left + 1;
	row = pane->window.place.top + 1;
	height = pane->window.height;
	width = pane->window.width - 2;
	pane->current = pane->top;
	itemLine = 1;
	itemCount = 0;
	numbers = OVR_ENSURE_IMAGE_LOADED(nameOfColour);
	for (i = firstColour; i <= finalColour; i++) {
		if (numbers[i]) {
			itemNames[itemCount] = numbers[i];
			itemColours[itemCount] = i;
			itemCount++;
		}
	}
	pane = farAddress(list);
	pane->count = itemCount;
	for (i = 0; height > i; i++) {
		colour = i == 0 ? dialogColours[DC_LIST_SECOND] : dialogColours[DC_LIST];
		if (i < itemCount) {
			name = itemNames[i];
			names = OVR_ENSURE_IMAGE_LOADED(colourNames);
			STRING_COPY(text, OVR_ENSURE_IMAGE_LOADED(names[name]));
		} else *text = 0;
		to = text + (left = STRING_LENGTH(text));
		left = width - left;
		while (left) {
			*to++ = ' ';
			left--;
		}
		*to = 0;
		writeInColour(column, row + i, text, colour);
	}
}

static void near drawPalette(void far *control, char column, char row);

/* the function of the left list. When the bar moves, the rest of the dialog follows */
void showColourGroup(void far *list, register int line, register int event)
{
	char far * far *names;
	struct colourGroup far *groups;
	int page;
	ownControl far *palette;
	listPane far *pane;
	char text[256];

	groups = farAddress(colourGroups);
	names = OVR_ENSURE_IMAGE_LOADED(colourNames);
	STRING_COPY(text, OVR_ENSURE_IMAGE_LOADED(names[groups[line - 1].name]));
	displayListText(list, text, line, event);
	if (event & CD_ACTIVE) {
		groupLine = line;
		firstColour = groups[line - 1].first;
		finalColour = groups[line - 1].last;
		page = usePage(OF(RECORD(dialog, theDialog)->record, page));
		listItems(&colourItemList);
		showSample();
		palette = farAddress(&backgroundPalette);
		pane = farAddress(palette->data);
		drawPalette(palette, pane->window.place.left, pane->window.place.top + 1);
		palette = farAddress(&foregroundPalette);
		pane = farAddress(palette->data);
		drawPalette(palette, pane->window.place.left, pane->window.place.top + 1);
		usePage(page);
	}
}

/* ... and of the right one */
void showColourItem(void far *list, register int line, register int event)
{
	char far * far *names;
	int name;
	int page;
	ownControl far *palette;
	char text[26];

	name = 0;
	if (itemNames[0] != -1) {
		name = itemNames[line - 1];
		names = OVR_ENSURE_IMAGE_LOADED(colourNames);
		STRING_COPY(text, OVR_ENSURE_IMAGE_LOADED(names[name]));
		displayListText(list, text, line, event);
		if (event & CD_ACTIVE) {
			itemLine = line;
			page = usePage(OF(RECORD(dialog, theDialog)->record, page));
			showSample();
			palette = farAddress(&backgroundPalette);
			list = farAddress(palette->data);
			drawPalette(palette, ((listPane far *)list)->window.place.left, ((listPane far *)list)->window.place.top + 1);
			palette = farAddress(&foregroundPalette);
			list = farAddress(palette->data);
			drawPalette(palette, ((listPane far *)list)->window.place.left, ((listPane far *)list)->window.place.top + 1);
			usePage(page);
		}
	}
}

int showColourDialog(void)
{
	listPane far *pane;

	itemLine = 1;
	groupLine = 1;
	pane = farAddress(&colourGroupList);
	pane->count = COLOUR_GROUPS;
	pane->current = 1;
	pane->top = 1;
	pane = farAddress(&colourItemList);
	pane->count = 0;
	pane->top = 1;
	pane->current = 1;
	return showDialog(&colourDialog);
}

int changeColours(void)
{
	unsigned char copy[256];
	register int size;

	tempColours = copy;
	size = FP_OFF(colourTables[1]) - FP_OFF(colourTables[0]);
	RTL_MEMMOVE(tempColours, farAddress(menuBarColours), size);
	if (showColourDialog() == ANSWER_OK) {
		RTL_MEMMOVE(farAddress(menuBarColours), tempColours, size);
		switch (ideScreen.colours) {
			case NO_COLOURS: RTL_MEMMOVE(farAddress(colourTables[FOR_MONOCHROME]), menuBarColours, size); break;
			case ALL_COLOURS: RTL_MEMMOVE(farAddress(colourTables[FOR_COLOUR]), menuBarColours, size); break;
			case GREY_COLOURS: RTL_MEMMOVE(farAddress(colourTables[FOR_BLACK_WHITE]), menuBarColours, size); break;
		}
		dialogColours[ACTIVE_BORDER] = dialogColours[BORDER_COLOUR];	/* as in setColours() */
		dialogColours[ACTIVE_TITLE] = dialogColours[TITLE_COLOUR];
		dialogColours[4] = dialogColours[TEXT_COLOUR];
		return repaintWholeScreenCommand();
	}
	return DONE;
}

/* ---- the palettes, controls of our own. The record behind each is like that of a list */
int hitsPalette(void far *control, int column, int row)
{
	return (*controlHits[CK_LIST])(RECORD(ownControl, control)->data, column, row);
}

int letterPalette(void far *control, char key)
{
	return (*controlLetters[CK_LIST])(RECORD(ownControl, control)->data, key);
}

/* the chosen foreground and background become the colour under the bar */
static void near takeColour(void)
{
	int number;
	int page;

	number = itemColours[itemLine - 1];
	tempColours[number] = (background << 4) + foreground;
	page = usePage(OF(RECORD(dialog, theDialog)->record, page));
	showSample();
	usePage(page);
}

int runPalette(void far *control)
{
	listPane far *pane;
	int done;
	char column, row;
	char count;
	char far *value;
	register int key;
	register int ignoring;		/* until the button of the mouse goes up */

	ignoring = done = 0;
	openWindowForList(RECORD(ownControl, control)->data, dialogColours[DC_TEXT], dialogColours[DC_LIST], CD_ACTIVE);
	displayTitle(RECORD(listPane, RECORD(ownControl, control)->data)->title, CD_ACTIVE);
	pane = farAddress(RECORD(ownControl, control)->data);
	count = pane->window.count * 8;
	if (count == 16) value = &foreground;
	else value = &background;
	useHelpAndHint(pane->help, pane->hint);
	for (;;) {
		if (done) break;
		key = keyOf(nextInput());
		if (ignoring) {
			if (key == MOUSE_UP) ignoring = 0;
			continue;
		}
		switch (key) {
		case MOUSE_DOWN:
		case MOUSE_TWICE:
			if (!isInWindow(lastKey->at)) {
				done = 1;
				break;
			}
			row = placeInPage(lastKey->at) >> 8;
			column = placeInPage(lastKey->at) & 0xF;
			*value = ((row - 1) * (PALETTE_COLUMNS * SQUARE_WIDTH) + column - 1) / SQUARE_WIDTH;
			drawPalette(control, 1, 1);
			takeColour();
			ignoring = 1;
			break;
		case COLUMN_LEFT:
			--*value;
			if (*value < 0) *value = count - 1;
			drawPalette(control, 1, 1);
			takeColour();
			break;
		case COLUMN_RIGHT:
			++*value;
			if (*value >= count) *value = 0;
			drawPalette(control, 1, 1);
			takeColour();
			break;
		case LINE_UP:
			*value -= PALETTE_COLUMNS;
			if (*value < 0) *value += count;
			drawPalette(control, 1, 1);
			takeColour();
			break;
		case LINE_DOWN:
			*value += PALETTE_COLUMNS;
			if (*value >= count) *value -= count;
			drawPalette(control, 1, 1);
			takeColour();
			break;
		default:
			done = 1;
		}
	}
	displayTitle(RECORD(listPane, RECORD(ownControl, control)->data)->title, CD_NORMAL);
	endListPane(RECORD(ownControl, control)->data, 0);
	return key;
}

/* draws all its colours, with its upper left corner at COLUMN and ROW of the page in use */
static void near drawPalette(void far *control, char column, char row)
{
	char i;
	char x, y;
	char count;
	char chosen;
	char square[5], mark[4];
	char behind;

	behind = 0;
	count = RECORD(listPane, RECORD(ownControl, control)->data)->window.count;
	count = count * 8;
	STRING_COPY(square, OVR_ENSURE_IMAGE_LOADED(colourSquare));
	STRING_COPY(mark, OVR_ENSURE_IMAGE_LOADED(chosenSquare));
	for (i = 0; i < count; i++) {
		x = i % PALETTE_COLUMNS * SQUARE_WIDTH + column;
		y = i / PALETTE_COLUMNS + row;
		if (count == 16) chosen = foreground;
		else chosen = background;
		if (chosen == i) {
			if (i == 0) behind = DARK;
			writeInColour(x, y, mark, i + behind);
		} else writeInColour(x, y, square, i);
	}
}

void paintPalette(void far *control, int event)
{
	openWindowForList(RECORD(ownControl, control)->data, dialogColours[DC_TEXT], dialogColours[DC_LIST], event);
	displayTitle(RECORD(listPane, RECORD(ownControl, control)->data)->title, CD_NORMAL);
	drawPalette(control, 1, 1);
	endListPane(RECORD(ownControl, control)->data, 0);
}
