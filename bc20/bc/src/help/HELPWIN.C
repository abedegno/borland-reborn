/* target: ovr157 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 30 at 0000 */
/* HELPWIN.C: a page of help on the screen, and its keys and mouse.  The same functions serve the help window and the help in a dialog.
   The text has COLUMNS columns; the window shows a part of it, and the cursor may be outside of that part */
#include "HELPPAGE.H"
#include "RTL.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "IDEWIN.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "HELPFILE.H"
#include "HANDLES.H"
#include "VERSION.H"

#define COLUMNS		155
#define SCROLL_DELAY	50		/* while the mouse is held outside of the text */

/* what scroll() gives, one bit each */
#define MOVED_ACROSS	1
#define MOVED_DOWN	2
#define ALL_DRAWN	4

#ifdef BC30
int cdecl __abs__(int value);		/* the compiler makes code for it */
#define absolute(value)	__abs__(value)
#else
extern int absolute(int value);
#endif

/* what the marked block does when the cursor moves */
#define BLOCK_ENDS	0
#define BLOCK_GROWS	1		/* the end that moves goes with the cursor */
#define NEARER_END	2		/* the upper end goes to a cursor before the block, else the lower end: moveNearer() */
int markFollows;
int isInDialog;				/* no block here, and other keys leave */
struct helpPage near *page;

static int lastLine(void)
{
	int last;

	last = page->lineCount - 1;
	return last < 0 ? 0 : last;
}

static void placeCursor(void)
{
	moveCursor(page->at.column - page->at.left + 1, page->at.line - page->at.top + 1);
}

static void showCursor(void)
{
	setCursor(cursorShape(page->at.column >= page->at.left && page->at.left + page->width > page->at.column
		&& page->at.line >= page->at.top && page->at.top + page->height > page->at.line
		? (placeCursor(), CURSOR_LINE) : CURSOR_HIDDEN));
}

static void drawDownSlider(void)
{
	changeSliderDown(page->window, partAt(0, lastLine(), page->at.top));
}

static void drawAcrossSlider(void)
{
	changeAcrossSlider(page->window, partAt(0, COLUMNS - page->width, page->at.left));
}

static void drawSliders(void)
{
	drawDownSlider();
	drawAcrossSlider();
}

/* those of the lines that the window shows; FROM may be the lower one */
static void drawLines(int from, int to)
{
	int first;
	char cells[256];

	if (from <= to) first = from;
	else {
		first = to;
		to = from;
	}
	if (page->at.top > first) first = page->at.top;
	if ((from = page->at.top + page->height - 1) < to) to = from;
	startLineDrawing(first - page->at.top + 1, 1);
	while (first <= to) {
		paintCells(page, cells, first++, page->at.left, page->width);
		drawLine(page->width, cells);
	}
	stopLineDrawing();
}

static void drawText(void)
{
	drawLines(page->at.top, page->at.top + page->height - 1);
}

static void drawTextAndCursor(void)
{
	drawText();
	showCursor();
}

static void drawAll(void)
{
	drawTextAndCursor();
	drawSliders();
}

/* moves the part that shows */
static int scroll(int down, int across)
{
	int moved, last;
	int top, left;

	top = page->at.top + down;
	left = page->at.left + across;
	if (top < 0) top = 0;
	else if (lastLine() < top) top = lastLine();
	if (left < 0) left = 0;
	else if (COLUMNS - page->width < left) left = COLUMNS - page->width;
	if ((moved = (page->at.top != top) << 1 | (page->at.left != left)) != 0) {
		down = top - page->at.top;
		page->at.top = top;
		page->at.left = left;
		if (!(moved & MOVED_ACROSS) && absolute(down) == 1) {
			if (down < 0) {
				rollPart(0, 0, 1);
				drawLines(page->at.top, page->at.top + 1);
			} else {
				last = page->at.top + page->height - 1;
				rollPart(0, 0, 0);
				drawLines(last, last - 1);
			}
			showCursor();
			drawDownSlider();
		} else {
			drawAll();
			moved |= ALL_DRAWN;
		}
	}
	return moved;
}

/* scrolls until WIDTH columns from this place on can be seen.  CENTRE: brings the line to the middle if it has to scroll */
static int scrollTo(int line, int column, int width, int centre)
{
	int across, down;

	column -= page->at.left;
	line -= page->at.top;
	if ((across = column) > 0) {
		across += width - page->width;
		if (across < 0) across = 0;
		else if (column < across) across = column;
	}
	if ((down = line) > 0) {
		if ((down = line - page->height + 1) < 0) down = 0;
	}
	if (centre && down) {
		int half = page->height >> 1;

		down += down < 0 ? -half : half;
	}
	if (down | across) return scroll(down, across);
	return 0;
}

/* brings the cursor into the window; not 0 when it had to scroll */
static int scrollToCursor(void)
{
	int moved;

	if ((moved = scrollTo(page->at.line, page->at.column, 1, 0)) == 0) showCursor();
	return moved;
}

/* moves the cursor.  CHOOSE: a link under it becomes the chosen one */
static int moveBy(int down, int across, int choose)
{
	int scrolled, redraw, moved, oldLine;
	int line, column;

	line = page->at.line + down;
	column = page->at.column + across;
	oldLine = page->at.line;
	if (line < 0) line = 0;
	else if (page->lineCount <= line) line = page->lineCount - 1;
	if (column < 0) column = 0;
	else if (column >= COLUMNS) column = COLUMNS - 1;
	if ((moved = page->at.line != line || page->at.column != column) != 0) {
		page->at.line = line;
		page->at.column = column;
	}
	if (isInDialog) markFollows = BLOCK_ENDS;
	if (markFollows == BLOCK_GROWS) {
		if ((redraw = moved) != 0) moveMark(page);
	} else if (markFollows == NEARER_END) {
		moveNearer(page);
		redraw = 1;
	} else
		redraw = endMark(page);
	scrolled = scrollToCursor();
	if (choose) chooseHere();
	if (!(scrolled & ALL_DRAWN) && redraw) {
		if (markFollows == BLOCK_GROWS && absolute(oldLine - line) < page->height >> 1) drawLines(oldLine, line);
		else drawText();
	}
	return scrolled;
}

static int moveAndChoose(int down, int across)
{
	return moveBy(down, across, 1);
}

/* the same, and what was typed to choose a link is forgotten */
static int moveAway(int down, int across)
{
	page->searchLength = 0;
	return moveAndChoose(down, across);
}

/* the same for a key: with Shift the marked block grows, else it ends */
static int moveByKey(int down, int across)
{
	markFollows = lastKey->shifts & EITHER_SHIFT ? BLOCK_GROWS : BLOCK_ENDS;
	return moveAway(down, across);
}

static int lengthOf(int line)
{
	int column;

	for (column = 0; insideWord(page, line, column) >= 0; column++) ;
	return column;
}

static void moveToEnd(void)
{
	int column;

	column = lengthOf(page->at.line);
	while (column && letterAt(page, page->at.line, column - 1) == ' ') column--;
	moveByKey(0, column - page->at.column);
}

/* one letter back, from the start of a line to the end of the one before; 0 at the start of the text */
static int stepBack(int *line, int *column)
{
	if (!(*line | *column)) return 0;
	if (--*column < 0) {
		--*line;
		*column = lengthOf(*line);
	}
	return 1;
}

static void moveByWord(int direction)
{
	int line, column;

	line = page->at.line;
	column = page->at.column;
	if (direction > 0) {
		int inside;

		while (insideWord(page, line, column) > 0) column++;
		while ((inside = insideWord(page, line, column)) <= 0) {
			if (inside < 0) {
				if (page->lineCount - 1 == line) break;
				column = 0;
				line++;
			} else
				column++;
		}
	} else {
		int found;

		while ((found = stepBack(&line, &column)) != 0 && insideWord(page, line, column) <= 0) ;
		if (found) {
			while (column > 0 && insideWord(page, line, column) > 0) column--;
			column++;
		}
	}
	moveByKey(line - page->at.line, column - page->at.column);
}

/* brings the chosen link into the window.  The cursor goes there, too, if WITHCURSOR, behind the first LETTERS letters */
static void showLink(int withCursor, int letters, int centre)
{
	int line, column, width;

	whereIsLink(page, page->link, &line, &column, &width);
	scrollTo(line, column, width, centre);
	if (withCursor) {
		line -= page->at.line;
		column -= page->at.column;
		if (letters) moveBy(line, column + letters, 0);
		else moveAway(line, column);
	}
}

static void chooseLink(int link, int withCursor, int letters, int centre)
{
	int old, line, column, width;

	if (page->linkCount > 0) {
		old = page->link;
		page->link = link;
		if (old != NO_LINK) {
			whereIsLink(page, old, &line, &column, &width);
			drawLines(line, line);
		}
		if (link != NO_LINK && withCursor) showLink(withCursor, letters, centre);
		if (link != NO_LINK) {
			whereIsLink(page, link, &line, &column, &width);
			drawLines(line, line);
		}
	}
}

static void stepLink(int direction)
{
	int link;

	if (page->linkCount > 0) {
		if (page->link == NO_LINK) {
			link = nextLink(page);
			if (direction < 0) link--;
		} else
			link = page->link + direction;
		if (page->linkCount <= link) link = 0;
		else if (link < 0) link = page->linkCount - 1;
		chooseLink(link, 1, 0, 1);
	}
}

int chooseHere(void)
{
	int link;

	link = linkUnderCursor(page, page->at.line, page->at.column);
	chooseLink(link, 0, 0, 0);
	return link != NO_LINK;
}

/* the letters that were typed choose a link; 0 when none begins with them */
static int chooseByLetters(void)
{
	int letters, link;

	if ((link = linkOfLetters(page, &letters)) > -1) {
		chooseLink(link, 1, letters, 1);
		return 1;
	}
	return 0;
}

static void dropLetter(void)
{
	if (page->searchLength > 0) page->searchLength--;
	chooseByLetters();
}

static void searchFor(unsigned char letter)
{
	if (page->searchLength < SEARCH_LENGTH) {
		page->search[page->searchLength++] = RTL_TOUPPER(letter);
		if (!chooseByLetters()) dropLetter();
	}
}

/* the next functions get lastKey->at */
static int isOverPage(unsigned at)
{
	unsigned place;

	return pageAt(at, &place) == frontPage();
}

static int isOverText(unsigned at)
{
	struct page far *p;
	int row, column;

	row = ROW_OF(at) - 1;
	column = COLUMN_OF(at) - 1;
	p = pageRecord();
	return isOverPage(at) && p->textTop <= row && p->textBottom >= row && p->textLeft <= column && p->textRight >= column;
}

/* AT itself, or the next place outside when it is not between FIRST and LAST */
static int limit(int first, int last, int at)
{
	return at < first ? first - 1 : at <= last ? at : last + 1;
}

static void moveToMouse(unsigned at)
{
	int row, column;
	struct page far *p;

	row = ROW_OF(at) - 1;
	column = COLUMN_OF(at) - 1;
	p = pageRecord();
	if (moveAway(limit(p->textTop, p->textBottom, row) - (page->at.line - page->at.top + p->textTop),
		limit(p->textLeft, p->textRight, column) - (page->at.column - page->at.left + p->textLeft))) pause(SCROLL_DELAY);
}

/* the mouse is down here: moves the cursor there. 1: it is on a link */
static int pressAt(unsigned at)
{
	int onLink;

	if (lastKey->shifts & EITHER_SHIFT) markFollows = NEARER_END;
	moveToMouse(at);
	onLink = chooseHere();
	markFollows = BLOCK_GROWS;
	return onLink;
}

/* until the button is up */
static void markWithMouse(unsigned at)
{
	REGISTER_101 int event;

	watchMoves(1);
	for (;;) {
		while (!PEEK_KEY())
			if (!isOverText(at)) moveToMouse(at);
		switch (event = keyOf(nextEvent())) {
		case MOUSE_MOVED:
			moveToMouse(at = lastKey->at);
			break;
		case MOUSE_UP:
			markFollows = BLOCK_ENDS;
			watchMoves(0);
			return;
		}
	}
}

static void takePage(struct helpPage near *p, int dialogToo)
{
	unsigned oldPage;

	wrapPage(p, 1);
	page = p;
	if (dialogToo) {
		oldPage = usePage(OF(RECORD(dialog, theDialog)->record, page));
		if (page->linkCount > 0) {
			RECORD(button, &helpWindowCrossRef)->head.state &= ~CS_GREY;
			setButtonForEnter(&helpWindowCrossRef);
		} else {
			RECORD(button, &helpWindowCrossRef)->head.state |= CS_GREY;
			setButtonForEnter(&helpWindowContents);
			controlDraws[CK_BUTTON](&helpWindowCrossRef, CD_NORMAL);
		}
		usePage(oldPage);
	}
	markFollows = BLOCK_ENDS;
}

static void showNewPage(struct helpPage near *p, int dialogToo)
{
	takePage(p, dialogToo);
	drawAll();
}

int useHelp(struct helpPage near *p, unsigned history, int dialogToo, int firstKey, int typeWord)
{
	REGISTER_101 unsigned key;
	int given;
	char near *word;
	int meaning;

	meaning = -1;
	word = helpWord;
	isInDialog = dialogToo;
newPage:
	showNewPage(p, isInDialog);
	for (;;) {
		markFollows = BLOCK_ENDS;
		if ((given = firstKey != -1) != 0) {
			meaning = firstKey;
			firstKey = -1;
		} else if (typeWord) {
			meaning = -1;
			typeWord = key = *word++;
		} else
			meaning = keyOf(key = READ_KEY());
		switch (meaning) {
		case COLUMN_LEFT:
		case MARK_LEFT:
			if (key != KEY_MEANING) moveByKey(0, -1);
			else scroll(0, -1);
			break;
		case COLUMN_RIGHT:
		case MARK_RIGHT:
			if (key != KEY_MEANING) moveByKey(0, 1);
			else scroll(0, 1);
			break;
		case LINE_UP:
		case MARK_UP:
			if (key != KEY_MEANING) moveByKey(-1, 0);
			else scroll(-1, 0);
			break;
		case LINE_DOWN:
		case MARK_DOWN:
			if (key != KEY_MEANING) moveByKey(1, 0);
			else scroll(1, 0);
			break;
		case PAGE_UP:
		case PAGE_UP + 1:
			if (key != KEY_MEANING) {
				if (page->at.line >= page->at.top && page->at.top + page->height > page->at.line)
					scroll(-page->height, 0);
				moveByKey(-page->height, 0);
			} else
				scroll(-page->height, 0);
			break;
		case PAGE_DOWN:
		case PAGE_DOWN + 1:
			if (key != KEY_MEANING) {
				int line;

				if (page->lineCount > page->at.line) {
					line = page->at.line + page->height;
					if (page->lineCount <= line) line = page->lineCount - 1;
					if (page->at.top > line || page->at.top + page->height <= line) scroll(page->height, 0);
					moveByKey(page->height, 0);
					(void)0;	/* match: this end is not joined with that of LAST_LINE */
				} else {
					line = page->lineCount - page->height - page->at.top;
					if (line > 0) scroll(line, 0);
					moveByKey(0, 0);
				}
			} else
				scroll(page->height, 0);
			break;
		case PAGE_LEFT:
			scroll(0, -page->width);
			break;
		case PAGE_RIGHT:
			scroll(0, page->width);
			break;
		case WORD_LEFT:
		case WORD_RIGHT:
			moveByWord(meaning == WORD_LEFT ? -1 : 1);
			break;
		case FIRST_LINE:
			moveByKey(-page->at.line, -page->at.column);
			break;
		case LAST_LINE:
			moveByKey(page->lineCount - 1 - page->at.line, 0);
			moveToEnd();
			break;
		case SCREEN_TOP:
			moveByKey(page->at.top - page->at.line, 0);
			break;
		case SCREEN_BOTTOM:
			moveByKey(page->at.top + page->height - 1 - page->at.line, 0);
			break;
		case LEFT_END:
		case LEFT_END + 1:
			moveByKey(0, -page->at.column);
			break;
		case RIGHT_END:
		case RIGHT_END + 1:
			moveToEnd();
			break;
		case TAB_KEY:
		case BACK_TAB:
			if (isInDialog) return meaning;
			stepLink(meaning == TAB_KEY ? 1 : -1);
			break;
		case MOUSE_DOWN:
			if (isOverText(lastKey->at)) {
				pressAt(lastKey->at);
				markWithMouse(lastKey->at);
				break;
			}
			return PRESSED_OUTSIDE;
		case MOUSE_TWICE:
		case SK_HELP_RIGHT_BUTTON:
			if (isOverText(lastKey->at)) {
				if (pressAt(lastKey->at)) {
					goToLink(p, history);
					goto newPage;
				}
				firstKey = SK_HELP_ON_WORD;
				break;
			}
			if (isOverPage(lastKey->at) && meaning == SK_HELP_RIGHT_BUTTON) {
				firstKey = SK_HELP_INDEX;
				break;
			}
			return meaning == MOUSE_TWICE ? PRESSED_OUTSIDE : meaning;
		case DOWN_BAR_DRAGGED:
			if (scroll(sliderAt(0, page->lineCount - 1, lastKey->at) - page->at.top, 0)) drawDownSlider();
			break;
		case ACROSS_BAR_DRAGGED:
			if (scroll(0, sliderAt(0, COLUMNS - page->width, lastKey->at) - page->at.left)) drawAcrossSlider();
			break;
		case SK_PREVIOUS_TOPIC:
			previousTopic(p, history);
			goto newPage;
		case SK_HELP:
			goToTopic(p, history, HELP_ON_HELP);
			goto newPage;
		case SK_HELP_CONTENTS:
			goToTopic(p, history, CONTENTS_TOPIC);
			goto newPage;
		case SK_HELP_INDEX:
			goToTopic(p, history, INDEX_TOPIC);
			goto newPage;
		case SK_HELP_ON_WORD: {
			unsigned topic;

			if (chooseHere()) {
				goToLink(p, history);
				goto newPage;
			}
			pickWord(p, helpWord, sizeof(helpWord) - 1);
			if ((topic = findInIndex(helpWord)) != 0) {
				goToTopic(p, history, topic);
				goto newPage;
			}
			goToTopic(p, history, INDEX_TOPIC);
			showNewPage(p, isInDialog);
			word = helpWord;
			typeWord = 1;
			break;
		}
		case ALT_KEY:
			if (isInDialog) return ALT_KEY;
			break;
		case ENTER:
			if (isInDialog && !given) return ENTER;
			if (page->linkCount > 0 && page->link != NO_LINK) {
				goToLink(p, history);
				showNewPage(p, isInDialog);
			}
			break;
		case BACKSPACE:
			dropLetter();
			break;
		case ESCAPE:
			return isInDialog ? ESCAPE : SK_CLOSE;
		case MOUSE_MOVED:
		case MOUSE_UP:
			break;
		default: {
			int letter;

			letter = (unsigned char)key;
			if (letter >= '!' && letter <= '~' || letter == ' ' && p->searchLength) {
				searchFor(letter);
				break;
			}
			if (isInDialog && letterKnownHere(altCharacter(key))) return -1;
			if (meaning < -1) return meaning;
		}
		}
	}
}

void drawHelpText(struct helpPage near *p)
{
	takePage(p, 0);
	drawTextAndCursor();
}

void copyMarkedText(struct helpPage near *p)
{
	takePage(p, 0);
	copyHelp(page, page->markTop, page->markLeft, page->markBottom, page->markRight);
}

void copyExample(struct helpPage near *p)
{
	takePage(p, 0);
	copyHelp(page, page->exampleTop, page->exampleLeft, page->exampleBottom, page->exampleRight);
}
