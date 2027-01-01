/* target: ovr134 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 14 at 0000 */
/* USERSCR.C: the Output window, which shows a part of the user's screen: text only.  The user's screen is in video
   memory, but the beginning of it is where the IDE's own screen is; that part has been saved in a block. */
#include <dos.h>
#include "VERSION.H"
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "ROOM.H"
#include "FILES.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "HELPNUMS.H"
#include "MOUSE.H"
#include "VIDEO.H"
#include "EDITOR.H"
#include "TEXTLIST.H"
#include "IDEMAIN.H"
#include "IDEWIN.H"
#include "USERSCR.H"
#include "ERRORBOX.H"

#define LONGEST_LINE	80
#define CELL		2		/* bytes in video memory for a character and its colour */
#define FIRST_GRAPHICS	4		/* the BIOS's modes from here on have no text, but for MONO_MODE */
#define FULL_WIDTH	78		/* the columns in a window that is as wide as the screen */

int leftHidden = 0;			/* the column and row of the user's screen that the window begins with */
int topHidden = 0;
unsigned dragFrom;			/* where the mouse was when it last moved the text */

/* how many columns of the user's screen a window of this width cannot show */
static int columnsHidden(REGISTER_20 unsigned width)
{
	return width >= userScreen.columns ? 0 : userScreen.columns - width;
}

/* and how many rows one of this height cannot show */
static int rowsHidden(REGISTER_20 int height)
{
	return userScreen.rows <= height ? 0 : userScreen.rows - height;
}

/* keeps leftHidden between 0 and the last column that leaves the window full */
static void limitColumn(int width)
{
	register int last;

	if (leftHidden < 0) leftHidden = 0;
	else {
		last = columnsHidden(width);
		if (leftHidden > last) leftHidden = last;
	}
}

/* the same for topHidden */
static void limitRow(int height)
{
	register int last;

	if (topHidden < 0) topHidden = 0;
	else {
		last = rowsHidden(height);
		if (topHidden > last) topHidden = last;
	}
}

/* writes the part of the user's screen from leftHidden and topHidden on into window W, whose page is in use, and puts the cursor
   where the program has it, when that is in the window. SLIDERS: moves the sliders of the scroll bars too */
static void drawUserScreen(REGISTER_20 struct window near *w, int sliders)
{
#ifdef TC101
	unsigned line, width;
	register unsigned height;
	unsigned columns, rows, size, first;
#else
	unsigned line, width, height, columns, rows, size, first;
#endif
	char far *saved;
	char cells[LONGEST_LINE * CELL], empty[LONGEST_LINE * CELL];
	register unsigned at;

	width = windowWidth(w);
	limitColumn(width);
	height = windowLines(w);
	limitRow(height);
	_CL = userScreen.mode;
	if (dualMonitor || _CL >= FIRST_GRAPHICS && _CL != MONO_MODE) {	/* another screen, or graphics */
		clearPage();
		return;
	}
	fillWords(empty, ' ' | ((unsigned char far *)farAddress(OF(w, kind)->colours))[TEXT_COLOUR] << 8, LONGEST_LINE);
	at = (userScreen.columns * topHidden + leftHidden) * CELL + userScreen.pageStart;
	_CX = userScreen.columns - leftHidden;
	columns = width > _CX ? _CX : width;
	size = columns * CELL;
	_CX = userScreen.rows - topHidden;
	rows = height > _CX ? _CX : height;
	for (line = 1; line <= rows; ++line) {
		if (at < swapBytes) {
			saved = handleAddress(hiddenCells) + at;
			if (at + size <= swapBytes) RTL_MEMMOVE(cells, saved, size);
			else {
				RTL_MEMMOVE(cells, saved, first = swapBytes - at);
				RTL_MEMMOVE(cells + first, ADDRESS(userScreen.segment, at), size - first);
			}
		} else RTL_MEMMOVE(cells, ADDRESS(userScreen.segment, at), size);
		writeCells(1, line, columns, line, cells, 0);
		if (width > columns) writeCells(columns + 1, line, width, line, empty, 0);
		at += userScreen.columns * CELL;
	}
	for (; line <= height; ++line) writeCells(1, line, width, line, empty, 0);
	_CX = userScreen.cursors[userScreen.page];
	columns = _CL - leftHidden;
	rows = _CH - topHidden;
	if (columns < 0 || rows < 0 || columns >= width || rows >= height) setCursor(cursorShape(CURSOR_HIDDEN));
	else {
		setCursor(userScreen.shape);
		moveCursor(columns + 1, rows + 1);
	}
	if (sliders) {
		changeSliderDown(w, partAt(0, rowsHidden(height), topHidden));
		changeAcrossSlider(w, partAt(0, columnsHidden(width), leftHidden));
	}
}

/* draws the contents of the Output window W when it opens (windowKinds[]) */
void drawOutput(struct window near *w)
{
	drawUserScreen(w, 0);
}

/* the Output window is the active one: draws it and its sliders */
static void redrawOutput(void)
{
	drawUserScreen(activeWindow, 1);
}

/* moves the text in the window; returns the key, or the command that a click outside gives */
static int moveOutput(REGISTER_20 struct window near *w, int key)
{
#ifdef TC101
	register int width, height;
	unsigned at;
#else
	unsigned at;
	int height;
	register int width;
#endif

	width = windowWidth(w);
	height = windowLines(w);
	switch (key) {
	case MOUSE_DOWN:
		if (pageAt(lastKey->at, &dragFrom) == OF(w, page)) {
			dragFrom = lastKey->at;
			watchMoves(1);
		} else key = PRESSED_OUTSIDE;
		goto done;
	case MOUSE_MOVED:
		at = lastKey->at;
		leftHidden += (unsigned char)dragFrom - (unsigned char)at;
		topHidden += (unsigned char)(dragFrom >> 8) - (unsigned char)(at >> 8);
		dragFrom = at;
		break;
	case DOWN_BAR_DRAGGED:
		topHidden = sliderAt(0, rowsHidden(height), lastKey->at);
		break;
	case ACROSS_BAR_DRAGGED:
		leftHidden = sliderAt(0, columnsHidden(width), lastKey->at);
		break;
	case MOUSE_UP:
		watchMoves(0);
		goto done;
	case LEFT_END:
		leftHidden = 0;
		break;
	case RIGHT_END:
		leftHidden = columnsHidden(width);
		break;
	case COLUMN_LEFT:
		--leftHidden;
		break;
	case COLUMN_RIGHT:
		++leftHidden;
		break;
	case PAGE_LEFT:
		leftHidden -= width;
		break;
	case PAGE_RIGHT:
		leftHidden += width;
		break;
	case SCREEN_TOP:
		topHidden = 0;
		leftHidden = 0;
		break;
	case SCREEN_BOTTOM:
		topHidden = rowsHidden(height);
		leftHidden = 0;
		break;
	case PAGE_UP:
		topHidden -= height;
		break;
	case PAGE_DOWN:
		topHidden += height;
		break;
	case LINE_UP:
		--topHidden;
		break;
	case LINE_DOWN:
		++topHidden;
		break;
	default:
		goto done;
	}
	redrawOutput();
done:
	return key;
}

/* the keys while the Output window is active, until one means a command */
int keyInOutput(void)
{
#ifdef TC101
	register int key;
	unsigned place;
#else
	unsigned place;
	register int key;
#endif
	register struct window near *w;

	w = topOfKind(OUTPUT_WINDOW);
	redrawOutput();
	for (;;) {
		helpNumber = HC_OUTPUT_WINDOW;
		statusText = scrollStatus;
		key = keyOf(READ_KEY());
		if (key < -1) break;
		if (userScreen.mode < FIRST_GRAPHICS || userScreen.mode == MONO_MODE) {
			if ((key = moveOutput(w, key)) < -1) break;
		} else if (key == MOUSE_DOWN && pageAt(lastKey->at, &place) != OF(w, page)) {
			key = PRESSED_OUTSIDE;
			break;
		}
	}
	return key;
}

/* Scrolls so that the cursor is in the window. bug (read, not run): the width of the window is not asked. In an Output window
   of 40 columns a cursor in column 60 of the user's screen stays outside of it */
static void showCursor(struct window near *w)
{
	struct { char column, row; } cursor;

	*(unsigned *)&cursor = userScreen.cursors[userScreen.page];
	leftHidden = cursor.column - (FULL_WIDTH - 1);
	if (leftHidden < 0) leftHidden = 0;
	topHidden = cursor.row + 1 - (unsigned char)windowLines(w);
	if (topHidden < 0) topHidden = 0;
}

/* the user's program has written: draws the Output window again when it is open */
void refreshOutput(void)
{
	register struct window near *w;

	w = topOfKind(OUTPUT_WINDOW);
	if (w != NO_WINDOW) {
		usePage(OF(w, page));
		showCursor(w);
		drawUserScreen(w, 0);
	}
}

#ifndef TC101
/* takes the characters out of SIZE bytes of video memory and ends the line */
static void takeCharacters(char far *cells, char far *text, int size)
{
	register int i;

	for (i = 0; i < size; i += CELL, cells += CELL, ++text) *text = *cells;
	*text++ = '\n';
	*text = 0;
}

/* puts the text of the user's screen into the Output editor window, or prints it */
void copyUserScreen(int where)
{
	unsigned line, columns, rows, first, block;
	char far *saved;
	char text[LONGEST_LINE + 2];
	register unsigned at, size;

	_CL = userScreen.mode;
	if (dualMonitor || _CL >= FIRST_GRAPHICS && _CL != MONO_MODE) return;
	if (where == TO_EDITOR) {
		POOL_INIT(&block, sizeof(text));
		if (memoryShort()) {
			tellMemoryShort();
			return;
		}
		movedBlockText = 0;
		appendOutputList(&movedBlockText, &block, 0);
	}
	at = userScreen.pageStart;
	columns = userScreen.columns;
	size = columns * CELL;
	rows = userScreen.rows;
	for (line = 1; line <= rows; ++line) {
		if (at < swapBytes) {
			saved = handleAddress(hiddenCells) + at;
			if (at + size <= swapBytes) takeCharacters(saved, text, size);
			else {
				takeCharacters(saved, text, first = swapBytes - at);
				/* bug (seen by running): FIRST counts the colours too, so the second part comes too far to the right, here even
				   behind the end of TEXT, over the stack: Edit|Copy ends the IDE when the program has left page 1 on the screen */
				takeCharacters(ADDRESS(userScreen.segment, at), text + first, size - first);
			}
		} else takeCharacters(ADDRESS(userScreen.segment, at), text, size);
		if (where == TO_EDITOR) {
			STRING_COPY(handleAddress(block), text);
			appendOutputList(&movedBlockText, &block, columns + 1);
		} else if (where == TO_PRINTER) {
			writeFile(PRINTER, text, columns + 1);
			writeFile(PRINTER, "\r", 1);
		}
		at += size;
	}
	if (where == TO_EDITOR) {
		toEndOfClipboard(0);
		FREE_HANDLE_BLOCK(&block);
	}
}
#endif
