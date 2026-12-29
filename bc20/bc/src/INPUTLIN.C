/* target: ovr176 */
/* opts: -mm -p -Y -O -Z -d -y -rd */
/* INPUTLIN.C: lets the user change a line of text, and reads numbers from input fields.
   The line is alone in a page of the screen library, one row high. A column at each end is for the arrows that show that there is more text */
#include "RTL.H"
#include "HANDLES.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "FILENAME.H"
#include "PARSENUM.H"
#include "EDITOR.H"
#include "NOTICE.H"
#include "DIALOG.H"
#include "INPUTLIN.H"

#define COLUMN_OF(at)	((unsigned char)(at))
#define LONGEST_LINE	256
#define CTRL_P		0x10
#define CTRL_PRESSED	4			/* in lastKey->shifts */
#define CLICK_REPEAT_LEFT 100			/* milliseconds for one character, while the mouse is outside at the left, */
#define CLICK_REPEAT_RIGHT 150			/* or at the right */

extern void pause(int milliseconds);			/* 006C:0049 */
extern char charInEditor(windowHandle window, int offset);	/* 120A:0AD0: the one so many columns behind the cursor; 0: the line ends */
extern char far *listColours;				/* DS:14F6: of the field */
extern int wordFromEditor;				/* DS:95A8: the right arrow takes characters from the editor window */

/* the line at hand; see inputEdit */
static int inputLength;			/* of the text */
static int cursorAt;
static int size;
static int width;
static int leftColumn;			/* the first character that shows */
static int markedFrom;
static int lastSelected;		/* the end of the marked text; 0: nothing is marked */

static void near takeLine(register inputEdit *line)
{
	width = line->width;
	size = line->size;
	cursorAt = line->cursor;
	leftColumn = line->shift;
	markedFrom = line->markedFrom;
	lastSelected = line->markedTo;
}

static void near giveLine(register inputEdit *line)
{
	line->cursor = cursorAt;
	line->shift = leftColumn;
	line->markedFrom = markedFrom;
	line->markedTo = lastSelected;
}

/* writes the line, shifted so that the cursor shows */
static void near drawInput(char far *text)
{
	int length, colour, markedColour, end, last, oldShape;
	char cells[2 * 128];	/* character and colour in turn */
	register char *to;
	register int i;

	end = width + 2;
	if ((length = STRING_LENGTH(text) + 1) >= width && length - width < leftColumn) leftColumn = length - width;
	length--;
	if (cursorAt < 0) cursorAt = 0;
	if (cursorAt < leftColumn) leftColumn = cursorAt;
	if (leftColumn + width - 1 <= cursorAt) leftColumn = cursorAt - width + 1;
	colour = (unsigned char)listColours[TEXT_COLOUR];
	markedColour = (unsigned char)listColours[SELECTED_COLOUR];
	setColour(colour, 0);
	oldShape = cursorNow();
	setCursor(cursorShape(CURSOR_HIDDEN));
	writeAt(1, 1, leftColumn ? "\x11" : " ");
	last = width + (i = leftColumn);
	text += i;
	to = cells;
	while (*text && i < last) {
		*to++ = *text++;
		*to++ = markedFrom != lastSelected && markedFrom <= i && i < lastSelected ? markedColour : colour;
		i++;
	}
	while (i < last) {
		*to++ = ' ';
		*to++ = colour;
		i++;
	}
	writeCells(2, 1, end - 1, 1, cells, 0);
	writeAt(end, 1, length > last ? "\x10" : " ");
	moveCursor(cursorAt + 2 - leftColumn, 1);
	setCursor(oldShape);
}

void far displayInput(register inputEdit *line)
{
	takeLine(line);
	drawInput(line->text);
	giveLine(line);
}

/* The mouse was pressed in the line: the cursor goes there, and what the mouse passes until it is let go is marked.
   Gives KEY, or MOUSE_DOWN when the line had to be shifted */
static int near markWithMouse(char far *text, int key)
{
	struct page far *page;
	unsigned left, right;			/* columns of the screen */
	int wait, moved, anchor, typed, meaning;
	unsigned where;
	register unsigned column, before;

	watchMoves(1);
	moved = wait = before = 0;
	column = COLUMN_OF(lastKey->at);
	page = pageRecord();
	left = page->textLeft + 2;
	right = page->textRight;
	if (column < left) {
		if (leftColumn && cursorAt) {
			leftColumn--;
			if (leftColumn + width - 1 <= cursorAt) cursorAt--;
		}
	} else if (column > right) {
		if (inputLength > width) leftColumn++;
	} else cursorAt = column - left + leftColumn;
	for (;;) {
		if (before != column) {
			if (cursorAt > inputLength) cursorAt = inputLength;
			else if (cursorAt < 0) cursorAt = 0;
			if (!moved) anchor = cursorAt;
			if (anchor < cursorAt) {
				markedFrom = anchor;
				lastSelected = cursorAt;
			} else if (anchor > cursorAt) {
				markedFrom = cursorAt;
				lastSelected = anchor;
			} else lastSelected = markedFrom = cursorAt;
			drawInput(text);
			if (wait) {
				key = MOUSE_DOWN;
				pause(wait);
			}
			before = column;
			wait = 0;
		}
		if ((typed = PEEK_KEY()) != 0) {
			if ((meaning = keyOf(typed)) == MOUSE_UP) {
				watchMoves(0);
				return key;
			}
			READ_KEY();
			if (meaning != MOUSE_MOVED) continue;
			column = COLUMN_OF(lastKey->at);
		}
		if (left <= column && column < right) {
			if (before == column) continue;
			moved = 1;
			if (inputLength < width) {
				if ((where = column - left) <= inputLength) cursorAt = where;
				continue;
			}
			if (left > before) before = left;
			else if (right < before) before = right;
			if (inputLength < width && cursorAt >= inputLength && column > before) before = column = left + inputLength;
			cursorAt = cursorAt + (column - before);
		} else if (inputLength >= width) {
			if (column < left) {
				if (!leftColumn && !cursorAt) continue;
				if (COLUMN_OF(mousePlace()) >= left) continue;
				if (leftColumn && leftColumn < cursorAt) cursorAt = --leftColumn;
				else if (cursorAt) leftColumn = --cursorAt;
				column = (before = left) - 1;
				wait = CLICK_REPEAT_LEFT;
			} else if (column > right) {
				if (width >= inputLength) continue;
				if (cursorAt >= inputLength) continue;
				if (COLUMN_OF(mousePlace()) <= right) continue;
				leftColumn++;
				cursorAt = leftColumn + width;
				column = (before = right) + 1;
				wait = CLICK_REPEAT_RIGHT;
			}
		} else {
			if (lastSelected == markedFrom) continue;
			if (column < left) cursorAt = 0;
			else if (column >= right) cursorAt = inputLength;
		}
	}
}

/* Shift and an arrow, until another key comes. With Ctrl, too, the text that was marked stays the anchor */
static void near markWithKeys(register int key, char far *text)
{
	int typed;

	if (lastKey->shifts & CTRL_PRESSED) markedFrom = lastSelected;
	else markedFrom = lastSelected = cursorAt;
	for (;;) {
		switch (key) {
			case MARK_LEFT:
				if (!cursorAt) break;
				if (cursorAt-- == markedFrom) markedFrom = cursorAt;
				else lastSelected = cursorAt;
				break;
			case MARK_RIGHT:
				if (cursorAt < inputLength && size - 1 > cursorAt) {
					if (cursorAt++ == lastSelected) lastSelected = cursorAt;
					else markedFrom = cursorAt;
				}
				break;
		}
		drawInput(text);
		while ((typed = PEEK_KEY()) == 0);
		switch (key = keyOf(typed)) {
			case MARK_UP:
			case MARK_DOWN:
			case MARK_LEFT:
			case MARK_RIGHT:
				READ_KEY();
				break;
			default:
				return;
		}
	}
}

/* Lets the user change the text; gives the key that ended it. A copy of the text for Esc is on the stack below the variables */
int far editInput(inputEdit *line)
{
	unsigned oldStack;
	int done;
	unsigned typed;
	unsigned c, at;
	char far *p;
	char far *text;
	char *before;
	int insert;
	int literal;			/* the next key is a character, whatever it means */
	int high;
	register int key, flags;

	takeLine(line);
	flags = line->flags;
	text = line->text;
	oldStack = _SP;
	_SP -= (inputLength = STRING_LENGTH(text)) + 2 & 0xFFFE;
	before = (char *)_SP;
	STRING_COPY(before, text);
	if (markedFrom != lastSelected) cursorAt = inputLength == LONGEST_LINE ? inputLength - 1 : inputLength;
	insert = 1;
	setCursor(cursorShape(CURSOR_LINE));
	done = 0;
	literal = 0;
	do {
		drawInput(text);
		typed = nextInput();
		if ((key = keyOf(typed)) < SK_NONE) break;	/* a command */
		if (letterKnownHere(altCharacter(typed))) break;
		if (key == COLUMN_RIGHT && !literal) {
			if (cursorAt < inputLength && size - 1 > cursorAt) cursorAt++;
			else if (wordFromEditor) {
				for (;;) {
					if ((typed = charInEditor(EDITED_WINDOW, cursorAt)) == ' ' && !(flags & IF_BLANKS) && cursorAt && text[cursorAt - 1] == ' ') cursorAt++;
					else break;
				}
				if (typed) {
					key = SK_NONE;
					lastSelected = 0;
				}
			}
		}
		if ((c = typed & 0xFF) == 0xFF) {			/* the mouse's events are no characters */
			if ((high = (unsigned char)(typed >> 8)) != 0 && high <= 15) c = 0;
		}
		if (c == CTRL_P && flags & IF_LITERAL && !literal) {
			literal = 1;
			continue;
		}
		if (!(flags & IF_READ_ONLY) && (c >= ' ' || literal)) {
			if (lastSelected) {			/* it replaces the marked text */
				STRING_COPY(text + markedFrom, text + lastSelected);
				inputLength = STRING_LENGTH(text);
				cursorAt = markedFrom;
				if (!markedFrom) leftColumn = 0;
			}
			p = text + cursorAt;
			if (insert || cursorAt == inputLength) {
				if (size - 1 <= inputLength) continue;
				RTL_MEMMOVE(p + 1, p, ++inputLength - cursorAt++);
			} else cursorAt++;
			*p = c;
			key = SK_NONE;
		}
		literal = 0;
		/* match: each case takes the mark away itself, so that the others can keep it */
		switch (key) {
			case MARK_LEFT:
			case MARK_RIGHT:
				markWithKeys(key, text);
				break;
			case LEFT_END:
				cursorAt = 0;
				lastSelected = 0;
				break;
			case RIGHT_END:
				if ((cursorAt = size - 1) > inputLength) cursorAt = inputLength;
				lastSelected = 0;
				break;
			case COLUMN_LEFT:
				if (cursorAt) cursorAt--;
				lastSelected = 0;
				break;
			case SK_DEL:
				if (!(flags & IF_READ_ONLY)) {
					if (lastSelected) {
						STRING_COPY(text + markedFrom, text + lastSelected);
						inputLength = STRING_LENGTH(text);
						cursorAt = markedFrom;
						if (markedFrom < leftColumn && leftColumn <= lastSelected) leftColumn = markedFrom;
					} else if (cursorAt < inputLength) {
						p = text + cursorAt;
						STRING_COPY(p, p + 1);
						inputLength--;
					}
				}
				lastSelected = 0;
				break;
			case BACKSPACE:
				if (!(flags & IF_READ_ONLY) && cursorAt) {
					cursorAt--;
					p = text + cursorAt;
					STRING_COPY(p, p + 1);
					inputLength--;
				}
				lastSelected = 0;
				break;
			case CTRL_Y:
				if (!(flags & IF_READ_ONLY)) {
					*text = 0;
					inputLength = 0;
					leftColumn = cursorAt = 0;
				}
				lastSelected = 0;
				break;
			case SK_INS:
				insert = !insert;
				setCursor(cursorShape(insert ? CURSOR_LINE : CURSOR_BLOCK));
				break;
			case MOUSE_DOWN:
			case MOUSE_TWICE:
				if (pageAt(lastKey->at, &at) == currentPage()) {
					if (isInWindow(lastKey->at)) {
						key = markWithMouse(text, key);
						if (key == MOUSE_DOWN) break;
						key = ENTER;
						done = 1;
						lastSelected = 0;
						break;
					}
					lastSelected = 0;
					break;
				}
				if (!isHistoryOpen) {
					key = PRESSED_OUTSIDE;
					done = 1;
					lastSelected = 0;
					break;
				}
				done = 1;
				lastSelected = 0;
				break;
			case MOUSE_UP:
				break;
			case PAGE_UP:
				if (isHistoryOpen) done = 1;
				STRING_COPY(text, before);
				inputLength = STRING_LENGTH(text);
				leftColumn = cursorAt = 0;
				lastSelected = 0;
				break;
			case LINE_UP:
			case PAGE_DOWN:
			case FIRST_LINE:
			case LAST_LINE:
				if (!isHistoryOpen) break;
			case LINE_DOWN:
				if (!(flags & IF_HISTORY)) break;
			case ESCAPE:
				done = 1;
				STRING_COPY(text, before);
				inputLength = STRING_LENGTH(text);
				leftColumn = cursorAt = 0;
				lastSelected = 0;
				break;
			case TAB_KEY:
			case BACK_TAB:
				if (isHistoryOpen) break;
			case ENTER:
				done = 1;
			default:
				lastSelected = 0;
		}
	} while (!done);
	refreshStatus(-1);
	if (!(flags & IF_BLANKS)) {
		for (p = text; *p == ' '; p++);
		if (p != text) STRING_COPY(text, p);
		p = text + STRING_LENGTH(text) - 1;
		while (p >= text && *p == ' ') *p-- = 0;
	}
	wordFromEditor = 0;
	_SP = oldStack;
	giveLine(line);
	return key;
}

/* ---- numbers. The variable keeps its value when the text is wrong, and the text shows it again */

static long near numberOrMessage(unsigned old, register char *text, unsigned least, unsigned most)
{
	int ok;
	char message[80];
	register unsigned number;

	if ((number = parseWord(text, &ok)) < least || number > most || !ok) {
		formatInto(message, farAddress(notInRange), least, most);
		showNoticeBox(NK_ERROR | NK_CANCEL, (char far *)message, 0L);
		number = old;
		ok = 0;
	}
	formatInto(text, "%u", number);
	return ok ? (long)number : -1L;
}

int far checkByteInField(register unsigned char *variable, char *text, unsigned least, unsigned most)
{
	long number;

	if ((number = numberOrMessage(*variable, text, least, most)) != -1) {
		*variable = number;
		return 1;
	}
	return 0;
}

int far checkWordInField(register unsigned *variable, char *text, unsigned least, unsigned most)
{
	long number;

	if ((number = numberOrMessage(*variable, text, least, most)) != -1) {
		*variable = number;
		return 1;
	}
	return 0;
}
