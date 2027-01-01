/* target: ovr178_0000 */
/* part: 0000-05F5 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 47 at 0000 */
/* LISTKEY.C: a list with a bar in a window: the keys and the mouse move the bar, and the list scrolls when the bar
   would leave the window.  The first line of the list is 1, its first column 0.
   The segment has one byte more, a 0 after the last function, that no code refers to; its origin is not known. */
#include "SCREEN.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "IDEWIN.H"
#include "LISTKEY.H"

#define DRAG_DELAY	50		/* milliseconds for each line while the mouse is above or below the window */

static unsigned topRow;			/* the row of the window in which the list begins */
static unsigned atColumn;				/* the column at the left of the window */
static int lines;				/* the size of the window */
static unsigned width;
static unsigned farColumn;
static int lineWithBar;				/* the line with the bar */
static int top;					/* the first line in the window */
static int total;

static void near lineUp(void)
{
	if (lineWithBar > 1) --lineWithBar;
	if (top > lineWithBar) --top;
}

static void near lineDown(void)
{
	if (lineWithBar < total) ++lineWithBar;
	if (lineWithBar - top >= lines) ++top;
}

static void near pageUp(void)
{
	if ((top -= lines) < 1) top = 1;
	if ((lineWithBar -= lines) < 1) lineWithBar = 1;
}

static void near pageDown(void)
{
	register int last;

	if (total - lineWithBar < lines) lineWithBar = total;
	else lineWithBar += lines;
	if ((last = total - lines + 1) - top < lines) top = last;
	else top += lines;
	if (top < 1) top = 1;
}

static void near toFirst(void)
{
	top = lineWithBar = 1;
}

static void near toLast(void)
{
	lineWithBar = total;
	if ((top = total - lines + 1) < 1) top = 1;
}

static void near columnLeft(void)
{
	if (atColumn) --atColumn;
}

static void near columnRight(void)
{
	if (++atColumn > farColumn) atColumn = farColumn;
}

static void near pageLeft(void)
{
	if (atColumn >= width) atColumn -= width;
	else atColumn = 0;
}

static void near pageRight(void)
{
	if ((atColumn += width) > farColumn) atColumn = farColumn;
}

static void near toLeftEnd(void)
{
	atColumn = 0;
}

static void near toRightEnd(void)
{
	atColumn = farColumn;
}

/* the user has moved the slider at the right: the bar goes to the line for it, into the middle of the window */
static void near followDownBar(void)
{
	int last;

	lineWithBar = sliderAt(1, total, lastKey->at);
	if (top > lineWithBar || lineWithBar - top >= lines) top = lineWithBar - lines / 2;
	if ((last = total - lines + 1) < top) top = last;
	if (top < 1) top = 1;
}

static void near followAcrossBar(void)
{
	atColumn = sliderAt(0, farColumn, lastKey->at);
}

/* puts the bar on the line under the mouse, or scrolls while the mouse is outside with the button down; 0 when there
   is no line */
static int near followMouse(void)
{
	struct page far *thisPage;
	unsigned mouseColumn;
	int found;
	register unsigned row;
	register int moved;

#ifdef TC101
	usePage(pageOfCursor());
#endif
	thisPage = pageRecord();
	found = 1;
	if (isInWindow(lastKey->at)) {
		if (!allMoves) watchMoves(1);
		row = (unsigned char)(placeInPage(lastKey->at) >> 8) - 1;
		if (total - top >= row - topRow) lineWithBar = top + row - topRow;
		else found = 0;
	} else if (allMoves) {
		row = (unsigned char)(lastKey->at >> 8);
		mouseColumn = (unsigned char)lastKey->at;
		moved = 0;
		if (thisPage->textTop + 1 >= row) {
			lineUp();
			moved = 1;
		}
		if (thisPage->textBottom <= row) {
			lineDown();
			moved = 1;
		}
		if (thisPage->textLeft + 2 >= mouseColumn) {
			columnLeft();
			moved = 1;
		}
		if (thisPage->textRight <= mouseColumn) {
			columnRight();
			moved = 1;
		}
		if (moved) pause(DRAG_DELAY);
	} else found = 0;
	return found;
}

/* Takes a key and moves the bar.  Returns 0 when that was all, or else the key; a double click counts as Enter.
   SLIDERS: draw the sliders in any case */
int listKey(int countOf, int linesOf, int columnsOf, int far *columnAt, int far *currentAt, int far *topAt, int textWidth, int kind, int from, int sliders)
{
	unsigned place;
	register int key, result;

	result = 0;
	total = countOf;
	lines = linesOf;
	width = columnsOf;
	lineWithBar = *currentAt;
	top = *topAt;
	atColumn = *columnAt;
	farColumn = textWidth;
	topRow = from;
	if (peekAnyKey(kind & HELP_AT_ONCE)) {
		if ((key = keyOf(readAnyKey(kind & HELP_AT_ONCE))) == MOUSE_DOWN || key == MOUSE_TWICE) {
			if (pageAt(lastKey->at, &place) != frontPage()) {
				watchMoves(0);
				return PRESSED_OUTSIDE;
			}
		}
		if (countOf) {
			switch (key) {
			case LINE_UP:		lineUp(); break;
			case LINE_DOWN:		lineDown(); break;
			case PAGE_UP:		pageUp(); break;
			case PAGE_DOWN:		pageDown(); break;
			case COLUMN_LEFT:	columnLeft(); break;
			case COLUMN_RIGHT:	columnRight(); break;
			case PAGE_LEFT:		pageLeft(); break;
			case PAGE_RIGHT:	pageRight(); break;
			case FIRST_LINE:	toFirst(); break;
			case LAST_LINE:		toLast(); break;
			case LEFT_END:		toLeftEnd(); break;
			case RIGHT_END:		toRightEnd(); break;
			case DOWN_BAR_DRAGGED:	followDownBar(); break;
			case ACROSS_BAR_DRAGGED: followAcrossBar(); break;
			case MOUSE_DOWN:
			case MOUSE_MOVED:
			case MOUSE_TWICE:
				{
					int found;

					found = followMouse();
					if (key == MOUSE_TWICE) {
						watchMoves(0);
						if (found) result = SK_ENTER;
					}
				}
				break;
			case MOUSE_UP:
				watchMoves(0);
				break;
			default:
				result = key;
				break;
			}
		} else {
			switch (key) {
			case LINE_UP:
			case LINE_DOWN:
			case PAGE_UP:
			case PAGE_DOWN:
			case COLUMN_LEFT:
			case COLUMN_RIGHT:
			case PAGE_LEFT:
			case PAGE_RIGHT:
			case FIRST_LINE:
			case LAST_LINE:
			case LEFT_END:
			case RIGHT_END:
				break;
			case DOWN_BAR_DRAGGED:
			case ACROSS_BAR_DRAGGED:
				changeSliderDown(activeWindow, 0);
				changeAcrossSlider(activeWindow, 0);
				break;
			default:
				result = key;
				break;
			}
		}
	} else if (countOf && allMoves) followMouse();
	else if (lastKey->key == MOUSE_DOWN || lastKey->key == MOUSE_TWICE) lastKey->key = 0;
	if (*currentAt != lineWithBar || *columnAt != atColumn || sliders) {
		if (activeWindow != NO_WINDOW && currentPage() == OF(activeWindow, page)) {
			changeSliderDown(activeWindow, partAt(1, total, lineWithBar));
			changeAcrossSlider(activeWindow, partAt(0, farColumn, atColumn));
		}
	}
	*currentAt = lineWithBar;
	*topAt = top;
	*columnAt = atColumn;
	return result;
}

/* the same for the lists of the dialogs */
int moveInList(int countOf, int linesOf, int columnsOf, int far *columnAt, int far *currentAt, int far *topAt, int from, int sliders)
{
	return listKey(countOf, linesOf, columnsOf, columnAt, currentAt, topAt, 256, HELP_AT_ONCE | 1, from, sliders);
}
