/* target: ovr161 */
/* opts: -mm -p -Y -O -Z -d -y -B */
/* in 3.0: 31 at 0000 */
/* HELPPAGE.C: the text of a page of help: its lines on the screen, links, the marked block, examples, and new line ends for
   another width of the window.

   A line ends with 0.  A link has LINK_CODE before and behind it, an example EXAMPLE_CODE, and an example may go over
   several lines.  So the line that was looked at last is kept, with the number of links before it and whether it begins in an
   example, and other lines are counted from there. */
#include "HELPPAGE.H"
#include "TEXTLIST.H"
#include "FILENAME.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "CATCH.H"
#include "ROOM.H"
#include "EDITOR.H"
#include "COMPILER.H"
#include "VIDEO.H"
#include "IDETEXT.H"

extern int STRING_LENGTH(char far *text);
extern void RTL_MEMMOVE(void far *to, void far *from, unsigned size);
extern int RTL_TOUPPER(int c);

#define LINK_COLOUR	0
#define PLAIN_TEXT_COLOUR	1
#define HOT_COLOUR	2
#define EXAMPLE_COLOUR	3
#define BLANK		(' ' | PLAIN_TEXT_COLOUR << 8)
#define MARKED_BLANK	(' ' | (HELP_COLOURS + PLAIN_TEXT_COLOUR) << 8)

#define LONGEST_LINE	128
#define HIGHEST		0x7FFF

#define TEXT_OF(page)	((char far *)handleAddress((page)->text))
#define BEFORE(line1, column1, line2, column2)	((line1) < (line2) || (line1) == (line2) && (column1) < (column2))

/* where the first letter of an old line is in the new lines */
struct linePlace {
	int line;
	unsigned char column;
};
#define NOT_WRAPPED	0xFF	/* a column: the line was kept as it is */

int selectedLink;			/* page->link */
unsigned wrapLimit;		/* the new width of the lines */
unsigned copiedEnd;		/* length of the line in lineBlock */
int exampleOn, linkOn;		/* whether nextLetter() is in an example, in a link */
char near *wordAddress;		/* the word that nextWord() found */
/* ---- the line that was looked at last */
int thisLine;
unsigned whereLine;		/* its place in the text */
int linksUpTo;			/* the links before it */
int exampleOpen;		/* it begins in an example */

int wholeWidth;			/* of the word with the blanks behind it */
int thisColour;			/* of the letter that nextLetter() gave: LINK_COLOUR and so on */
unsigned lineBlock;		/* segment of a line that is copied */
char *lineOut, *oldLineBuffer;	/* a line that is being made, and the old one */
char *newNext;			/* where the next word goes in lineOut */
char near *lineRest;			/* what is left of the old line */
char far *textRest;		/* for nextLetter() */
unsigned lineTable;		/* a handle: a struct linePlace for each old line */
unsigned placesLength;		/* of lineTable, so far */
int newColumn;			/* of newNext */
int lettersSeen;		/* the letters of the word that the screen shows, not the codes */
int lineStarted;		/* no word of the old line is in a new one yet */
unsigned textWritten, newTextEnd;	/* a handle: the new lines, and their size */
unsigned original, sourceAt;	/* the old text, and its next line */
int linesWritten;
unsigned newAllocated;		/* size of textWritten's block */
int lineColumns;		/* width of lineOut without the blanks at its end */
unsigned readTextEnd;		/* size of the old text */
int linksShown;			/* the number of the next link, for nextLetter() */

/* the column of a code, which is the TIMES-th of its kind in the line; *PLACE: how many bytes are before it */
static int columnOfCode(struct helpPage near *page, char far *line, char code, int times, int *place)
{
	int start = (int)line;
	int column;

	column = page->margin;
	while (times) {
		unsigned char letter = *line++;

		if (letter < PRINTABLE) {
			if (letter == code) times--;
		} else
			column++;
	}
	*place = (int)line - start - 1;
	return column;
}

/* the same for the codes around examples */
static int columnOfExample(struct helpPage near *page, char far *line, int times)
{
	return columnOfCode(page, line, EXAMPLE_CODE, times, &times);
}

void backToFirst(void)
{
	thisLine = whereLine = linksUpTo = exampleOpen = 0;
}

/* how often CODE is in a line */
static unsigned countCodes(char far *line, char code, int length)
{
	asm les	di, line
	asm mov	cx, length
	asm mov	al, code
	asm mov	bx, -1
	asm cld
next:
	asm inc	bx
	asm jcxz end
	asm repne scasb
	asm je	next
end:
	asm xchg ax, bx
}	/* returns AX */

static void toNextLine(struct helpPage near *page)
{
	char far *line;
	int length;

	if (page->textSize == whereLine) return;
	line = TEXT_OF(page) + whereLine;
	length = STRING_LENGTH(line);
	linksUpTo = linksUpTo + countCodes(line, LINK_CODE, length) / 2;
	if (countCodes(line, EXAMPLE_CODE, length) & 1) exampleOpen = !exampleOpen;
	whereLine += length + 1;
	thisLine++;
}

/* the length of the line whose last letter is at LAST */
static int lengthBack(char far *last)
{
	asm les	di, last
	asm mov	cx, -1
	asm sub	ax, ax
	asm std
	asm repne scasb
	asm xchg ax, cx
	asm not	ax
	asm dec	ax
	asm cld
}	/* returns AX */

static void toLineBefore(struct helpPage near *page)
{
	char far *line;
	int length;

	if (thisLine <= 1) backToFirst();
	else {
		line = TEXT_OF(page) + whereLine - 2;
		line -= (length = lengthBack(line)) - 1;
		linksUpTo = linksUpTo - countCodes(line, LINK_CODE, length) / 2;
		if (countCodes(line, EXAMPLE_CODE, length) & 1) exampleOpen = !exampleOpen;
		whereLine = (unsigned)line;		/* a handle's block begins at offset 0 */
		thisLine--;
	}
}

static void toLine(struct helpPage near *page, int line)
{
	int away;

	away = line - thisLine;
	if (away < 0) {
		if (thisLine >> 1 > line) {		/* the way from the first line is shorter */
			backToFirst();
			away = line;
		} else {
			while (away++) toLineBefore(page);
			return;
		}
	}
	while (away--) toNextLine(page);
}

/* the next letter of the line at TEXTREST and its colour, or 0 at the end */
static char nextLetter(void)
{
	for (;;) {
		unsigned char letter;

		if ((letter = *textRest++) >= PRINTABLE) return letter;
		switch (letter) {
		case END_OF_LINE:
			textRest--;
			return 0;
		case LINK_CODE:
			thisColour = (linkOn = !linkOn) != 0 ? linksShown++ == selectedLink ? HOT_COLOUR : LINK_COLOUR : PLAIN_TEXT_COLOUR;
			break;
		case EXAMPLE_CODE:
			thisColour = (exampleOn = !exampleOn) != 0 ? EXAMPLE_COLOUR : PLAIN_TEXT_COLOUR;
			break;
		}
	}
}

void paintCells(struct helpPage near *page, char *cells, int line, int column, int width)
{
	int skip, left = width;
	char letter;
	int from, to;
	unsigned char *cell;

	if (page->markTop > line || page->markBottom < line)
		fillWords((int far *)cells, BLANK, width);
	else if (page->markTop < line && page->markBottom > line)
		fillWords((int far *)cells, MARKED_BLANK, width);
	else {
		from = page->markTop == line ? page->markLeft - column : 0;
		to = page->markBottom == line ? page->markRight - column : width;
		if (from < 0) from = 0;
		else if (from > width) from = width;
		if (to < 0) to = 0;
		else if (to > width) to = width;
		fillWords((int far *)cells, BLANK, from);
		fillWords((int far *)(cells + from * 2), MARKED_BLANK, to - from);
		fillWords((int far *)(cells + to * 2), BLANK, width - to);
	}
	if (page->lineCount > line) {
		cell = cells;
		toLine(page, line);
		textRest = TEXT_OF(page) + whereLine;
		thisColour = (exampleOn = exampleOpen) != 0 ? EXAMPLE_COLOUR : PLAIN_TEXT_COLOUR;
		linkOn = 0;
		linksShown = linksUpTo;
		selectedLink = page->link;
		if ((skip = page->margin - column) >= 0) {
			cell += skip * 2;
			if ((left -= skip) < 0) left = 0;
		} else
			while (skip++ && nextLetter())
				;
		while (left-- && (letter = nextLetter()) != 0) {
			*cell++ = letter;
			*cell = thisColour + *cell - PLAIN_TEXT_COLOUR;
			cell++;
		}
	}
	cell = cells + 1;
	left = width;
	while (left--) {
		*cell = page->colours[*cell];
		cell += 2;
	}
}

/* the code before a link */
static char far *findLink(struct helpPage near *page, int link, int *line, int *column)
{
	char far *text;
	int place, times;

	while (linksUpTo <= link) toNextLine(page);
	while (linksUpTo > link) toLineBefore(page);
	text = TEXT_OF(page) + whereLine;
	times = (link - linksUpTo) * 2 + 1;
	*column = columnOfCode(page, text, LINK_CODE, times, &place);
	*line = thisLine;
	return text + place;
}

void whereIsLink(struct helpPage near *page, int link, int *line, int *column, int *width)
{
	char far *text;

	text = findLink(page, link, line, column);
	*width = 0;
	while (*++text != LINK_CODE) ++*width;
}

int linkOfLetters(struct helpPage near *page, int *length)
{
#ifdef TC101
	char far *line;
	int link;
#else
	int link;
	char far *line;
#endif
	int size, links;
	char far *text;
	int blanks, n;

	line = TEXT_OF(page);
	link = 0;
	while (page->textSize > (unsigned)line) {
		size = STRING_LENGTH(line);
		links = countCodes(line, LINK_CODE, size);
		text = line;
		links >>= 1;
		while (links--) {
			blanks = 0;
			n = 0;
			text = RTL_STRCHR(text, LINK_CODE);
			while (*++text == ' ') blanks++;
			while (page->searchLength > n)
				if (RTL_TOUPPER(*(unsigned char far *)text++) != page->search[n++]) goto another;
			*length = blanks + n;
			goto done;
another:
			link++;
			text = RTL_STRCHR(text - 1, LINK_CODE) + 1;
		}
		line += size + 1;
	}
	link = -1;
done:
	backToFirst();
	return link;
}

int linkUnderCursor(struct helpPage near *page, int line, int column)
{
	int codes;
	char far *text;

	toLine(page, line);
	text = TEXT_OF(page) + whereLine;
	column -= page->margin;
	codes = 0;
	while (column >= 0) {
		unsigned char letter = *text++;

		if (letter < PRINTABLE) {
			if (letter == LINK_CODE) codes++;
			else if (letter == END_OF_LINE) break;
		} else
			column--;
	}
	return codes & 1 ? linksUpTo + (codes >> 1) : NO_LINK;
}

/* the first link behind the cursor's place, or behind the link that the cursor is in; the first of the page after the last */
int nextLink(struct helpPage near *page)
{
#ifdef TC101
	int codes;
	unsigned char far *text;
	int left;
#else
	unsigned char far *text;
	int codes, left;
#endif

	if (page->linkCount == 0) return NO_LINK;
	toLine(page, page->at.line);
	text = TEXT_OF(page) + whereLine;
	left = page->at.column - page->margin;
	codes = 0;
	if (left >= 0)
		do {
			while (*text && *text < PRINTABLE) {
				if (*text == LINK_CODE) codes++;
				text++;
			}
		} while (*text++ && left--);
	return (linksUpTo + (codes + 1 >> 1)) % page->linkCount;
}

int endMark(struct helpPage near *page)
{
	int marked;

	marked = page->markTop != page->markBottom || page->markLeft != page->markRight;
	page->markTop = page->markBottom = page->at.line;
	page->markLeft = page->markRight = page->at.column;
	page->upperMoves = 0;
	return marked;
}

void moveMark(struct helpPage near *page)
{
	if (page->upperMoves ? BEFORE(page->at.line, page->at.column, page->markBottom, page->markRight)
		: BEFORE(page->at.line, page->at.column, page->markTop, page->markLeft)) {
		if (!page->upperMoves) {
			page->markBottom = page->markTop;
			page->markRight = page->markLeft;
			page->upperMoves = 1;
		}
		page->markTop = page->at.line;
		page->markLeft = page->at.column;
	} else {
		if (page->upperMoves) {
			page->markTop = page->markBottom;
			page->markLeft = page->markRight;
			page->upperMoves = 0;
		}
		page->markBottom = page->at.line;
		page->markRight = page->at.column;
	}
}

/* the block grows to the cursor: its upper end goes there when the cursor is before the block, else its lower end */
void moveNearer(struct helpPage near *page)
{
	if ((page->upperMoves = BEFORE(page->at.line, page->at.column, page->markTop, page->markLeft)) != 0) {
		page->markTop = page->at.line;
		page->markLeft = page->at.column;
	} else {
		page->markBottom = page->at.line;
		page->markRight = page->at.column;
	}
}

/* An example without an end is none */
void seekExample(struct helpPage near *page)
{
	char far *text;
	int length, codes;
	int line;

	line = 0;
	text = TEXT_OF(page);
	page->hasExample = 0;
	while (page->textSize > (unsigned)text) {
		length = STRING_LENGTH(text);
		codes = countCodes(text, EXAMPLE_CODE, length);
		if (codes != 0) {
			if (!page->hasExample) {
				page->hasExample = 1;
				page->exampleTop = line;
				page->exampleLeft = columnOfExample(page, text, 1);
				if (codes > 1) {
					page->exampleBottom = line;
					page->exampleRight = columnOfExample(page, text, 2);
					goto done;
				}
			} else {
				page->exampleBottom = line;
				page->exampleRight = columnOfExample(page, text, 1);
				goto done;
			}
		}
		line++;
		text += length + 1;
	}
	page->hasExample = 0;
done:
	backToFirst();
}

static void dropBlanks(void)
{
	while (copiedEnd && ((char far *)ADDRESS(lineBlock, copiedEnd))[-1] == ' ') copiedEnd--;
}

/* the blanks at the beginning of a line; HIGHEST when it has nothing else */
static int blanksBefore(struct helpPage near *page, int line)
{
	unsigned char far *text;
	int blanks;

	toLine(page, line);
	text = TEXT_OF(page) + whereLine;
	blanks = 0;
	while (*text)
		if (*text < PRINTABLE) text++;
		else if (*text == ' ') {
			blanks++;
			text++;
		} else
			break;
	if (*text == 0) blanks = HIGHEST;
	return blanks;
}

/* the lines of which the block has the beginning */
#define FROM_COLUMN_0(line)	(line != top && line != bottom || line == top && line < bottom && left == 0 \
		|| line == bottom && line > top && lastCounts)

/* The blanks that all these lines have in common are left out */
void copyHelp(struct helpPage near *page, int top, int left, int bottom, int right)
{
	int common, lastCounts;
	int line;

	POOL_INIT(&lineBlock, 157);
	if (memoryShort()) GIVE_UP();
	if (CATCH_ERROR()) {
		catchDepth--;
		FREE_HANDLE_BLOCK(&lineBlock);
		GIVE_UP();
	}
	movedBlockText = 0;
	appendOutputList(&movedBlockText, (unsigned far *)&lineBlock, 0);
	if ((left -= page->margin) < 0) left = 0;
	if ((right -= page->margin) < 0) right = 0;
	common = HIGHEST;
	lastCounts = right != 0 && blanksBefore(page, bottom) <= right;
	for (line = top; line <= bottom; line++)
		if (FROM_COLUMN_0(line)) {
			int blanks;

			blanks = blanksBefore(page, line);
			if (blanks < common) common = blanks;
		}
	if (common == HIGHEST) common = 0;
	for (line = top; line <= bottom; line++) {
		unsigned char far *text;
		unsigned char letter;
		unsigned at;
		int skip, most;

		toLine(page, line);
		at = whereLine;
		skip = FROM_COLUMN_0(line) ? common : 0;
		if (line == top && left > skip) skip = left;
		most = HIGHEST;
		if (line == bottom && (most = right - skip) < 0) most = 0;
		text = TEXT_OF(page) + at;
		while (*text && skip)
			if (*text++ >= PRINTABLE) skip--;
		copiedEnd = 0;
		at = (unsigned)text;
		while ((letter = *(TEXT_OF(page) + at)) != 0 && most) {
			if (letter >= PRINTABLE) {
				*(char far *)ADDRESS(lineBlock, copiedEnd) = letter;
				copiedEnd++;
				most--;
			}
			at++;
		}
		dropBlanks();
		if (line != bottom) {
			*(char far *)ADDRESS(lineBlock, copiedEnd) = '\r';
			copiedEnd++;
			*(char far *)ADDRESS(lineBlock, copiedEnd) = '\n';
			copiedEnd++;
		}
		appendOutputList(&movedBlockText, (unsigned far *)&lineBlock, (unsigned)ADDRESS(lineBlock, copiedEnd));
	}
	toEndOfClipboard(0L);
	FREE_HANDLE_BLOCK(&lineBlock);
	catchDepth--;
}

/* ---- new line ends.  A line that begins with a blank stays as it is; the words of the others flow from line to line */
static void notePlace(int asItIs)
{
	struct linePlace far *at;

	at = (struct linePlace far *)((char far *)handleAddress(lineTable) + placesLength);
	placesLength += sizeof(struct linePlace);
	at->line = linesWritten;
	at->column = asItIs ? NOT_WRAPPED : newColumn;
}

static struct linePlace placeOf(int line)
{
	return ((struct linePlace far *)handleAddress(lineTable))[line];
}

/* where a letter is now */
static void moveToNew(struct helpPage near *page, int *line, int *column)
{
	struct linePlace next;

	next = placeOf(*line);
	if (next.column == NOT_WRAPPED) *line = next.line;
	else {
		int now, left;
		char far *text;
		int n, new;

		now = next.line;
		new = next.column;
		left = *column - page->margin;
		if (left > 0) {
			text = handleAddress(textWritten);
			n = now;
			while (n--) text += STRING_LENGTH(text) + 1;
			n = new;
			while (n)
				if (*(unsigned char far *)text++ >= PRINTABLE) n--;
			if (*line >= page->lineCount - 1) next.line = -1;
			else {
				next = placeOf(*line + 1);
				text = (char far *)handleAddress(textWritten) + (unsigned)text;
			}
			while (left) {
				unsigned char letter = *text++;

				if (newTextEnd - 1 <= (unsigned)text) goto done;
				if (now == next.line && next.column <= new) goto done;
				if (letter >= PRINTABLE) {
					left--;
					new++;
				} else if (letter == END_OF_LINE) {
					if (++now == next.line && next.column == NOT_WRAPPED) {
						now--;
						if (new) new--;
						goto done;
					}
					new = 0;
				}
			}
			if (*text == 0) {
				now++;
				new = 0;
			}
done:
			*column = new + page->margin;
			(void)0;	/* match: without a statement here the compiler joins this with the same line below */
		} else if (new)
			*column = new + page->margin;
		*line = now;
	}
}

static void moveTop(struct helpPage near *page)
{
	page->at.top = placeOf(page->at.top).line;
}

static void moveCursorToNew(struct helpPage near *page)
{
	moveToNew(page, &page->at.line, &page->at.column);
}

static void moveMarkedBlock(struct helpPage near *page)
{
	moveToNew(page, &page->markTop, &page->markLeft);
	moveToNew(page, &page->markBottom, &page->markRight);
}

static void beginLine(void)
{
	newNext = lineOut;
	newColumn = lineColumns = 0;
}

/* takes the next line of the old text into oldLineBuffer; 0 when there is none */
static int readOldLine(void)
{
	char far *text;
	int length;

	lineStarted = 1;
	if (sourceAt >= readTextEnd) return 0;
	text = (char far *)handleAddress(original) + sourceAt;
	length = STRING_LENGTH(text) + 1;
	RTL_MEMMOVE(lineRest = oldLineBuffer, text, length);
	sourceAt += length;
	return 1;
}

static void writeLine(char *line)
{
	char far *text;
	unsigned length;

	length = STRING_LENGTH(line) + 1;
	while (newAllocated - newTextEnd < length)
		if (resizeHandle(textWritten, newAllocated += 0x80)) GIVE_UP();
	text = (char far *)handleAddress(textWritten) + newTextEnd;
	RTL_MEMMOVE(text, line, length);
	newTextEnd += length;
	linesWritten++;
}

static void endLine(void)
{
	*newNext = 0;
	writeLine(lineOut);
	beginLine();
}

/* the next word of the old line and the blanks behind it, from WORDADDRESS to LINEREST; 0: there is none.  A blank in a link does not
   end a word */
static int nextWord(void)
{
	asm cld
	asm mov	si, lineRest
	asm mov	wordAddress, si
	asm sub	cx, cx			/* CL counts the codes */
	asm sub	bl, bl			/* and BL those of links */
letter:
	asm lodsb
	asm or	al, al
	asm je	end
	asm cmp	al, PRINTABLE
	asm adc	cl, ch
	asm cmp	al, LINK_CODE
	asm jne	notLink
	asm inc	bx
	asm jmp	letter
notLink:
	asm test bl, 1
	asm jne	letter
	asm cmp	al, ' '
	asm jne	letter
end:
	asm dec	si
	asm mov	ax, si
	asm sub	ax, wordAddress
	asm sub	ax, cx
	asm mov	lettersSeen, ax
blank:
	asm lodsb
	asm cmp	al, ' '
	asm je	blank
	asm dec	si
	asm mov	lineRest, si
	asm sub	si, wordAddress
	asm mov	ax, si
	asm sub	si, cx
	asm mov	wholeWidth, si
}	/* returns AX */

static void takeWord(void)
{
	int length;

	if (lineStarted) {
		lineStarted = 0;
		notePlace(0);
	}
	RTL_MEMMOVE(newNext, wordAddress, length = lineRest - wordAddress);
	newNext += length;
	lineColumns = newColumn + lettersSeen;
	newColumn += wholeWidth;
	if (newNext[-1] != ' ') {
		*newNext++ = ' ';
		newColumn++;
	}
}

static void wrapLines(void)
{
	char lineOfNew[LONGEST_LINE], lineOfOld[LONGEST_LINE];

	lineOut = lineOfNew;
	oldLineBuffer = lineOfOld;
	linesWritten = 0;
	beginLine();
	while (readOldLine()) {
		if (*lineRest == 0 || *lineRest == ' ') {
			if (newNext > lineOut) endLine();
			notePlace(1);
			writeLine(oldLineBuffer);
		} else
			while (nextWord()) {
				if (newNext > lineOut) {
					if (newColumn + lettersSeen > wrapLimit) endLine();
					else takeWord();
				}
				if (newNext == lineOut) {
					takeWord();
					if (lineColumns > wrapLimit) endLine();
				}
			}
	}
	if (newNext > lineOut) endLine();
}

void wrapPage(struct helpPage near *page, int moving)
{
	if (page->flags & HP_WRAPS) {
		if (moving == 1) {
			if ((wrapLimit = page->width - page->margin * 2) == page->wrapped) goto done;
		} else
			wrapLimit = page->at.width;
		if ((textWritten = allocHandle(0)) == NO_HANDLE) GIVE_UP();
		if (CATCH_ERROR()) {
			catchDepth--;
			freeHandle(textWritten);
			GIVE_UP();
		}
		unlockHandle(textWritten);
		newTextEnd = 0;
		newAllocated = 0;
		original = page->text;
		sourceAt = 0;
		readTextEnd = page->textSize;
		if ((lineTable = allocHandle(page->lineCount * sizeof(struct linePlace))) == NO_HANDLE) GIVE_UP();
		if (CATCH_ERROR()) {
			catchDepth--;
			freeHandle(lineTable);
			GIVE_UP();
		}
		placesLength = 0;
		wrapLines();
		if (moving == 1) {
			moveTop(page);
			moveCursorToNew(page);
			moveMarkedBlock(page);
		}
		page->wrapped = wrapLimit;
		page->text = textWritten;
		page->lineCount = linesWritten;
		page->textSize = newTextEnd;
		if (page->hasExample) seekExample(page);
		freeHandle(original);
		freeHandle(lineTable);
		catchDepth--;
		catchDepth--;
	}
done:
	backToFirst();
}

/* ---- words */
static int isWordLetter(char letter)
{
	return findCharacter(helpWordLetters, RTL_TOUPPER(letter)) != 0;
}

/* moves *AT back to the first letter of its word, over not more than MOST letters */
static void toWordStart(char far **at, int most)
{
	if (isWordLetter(**at))
		while (most-- && isWordLetter((*at)[-1])) --*at;
}

/* the address of a letter, or 0; *BEFORE: how many bytes of the line are before it */
static char far *addressOf(struct helpPage near *page, int line, int column, int *before)
{
	char far *text;

	toLine(page, line);
	text = 0;
	if ((column -= page->margin) >= 0) {
		text = TEXT_OF(page) + whereLine;
		*before = (int)text;
		{
			unsigned char letter;

			do
				while ((letter = *text++) < PRINTABLE)
					if (letter == END_OF_LINE) break;
			while (letter && column--);
		}
		text--;
		*before = (int)text - *before;
	}
	return text;
}

char letterAt(struct helpPage near *page, int line, int column)
{
	int before;
	char far *text;

	text = addressOf(page, line, column, &before);
	return text ? *text : ' ';
}

int insideWord(struct helpPage near *page, int line, int column)
{
	char letter;

	letter = letterAt(page, line, column);
	return letter ? isWordLetter(letter) : -1;
}

void pickWord(struct helpPage near *page, char far *word, int size)
{
	char far *text;
	int before;

	text = addressOf(page, page->at.line, page->at.column, &before);
	if (text && *text) {
		toWordStart(&text, before);
		while (size-- && isWordLetter(*text)) *word++ = *text++;
	}
	*word = 0;
}
