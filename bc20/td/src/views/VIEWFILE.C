/* target: seg004 */
/* tprof: seg024 ovr108 */
/* tdw: seg022_0000 */
/* td286: seg075 */
/* td286 bc30: seg079 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr073 */
/* tprof bc30: seg029 ovr116 */
/* tdw bc30: seg027_0000 */
/* tprofw bc30: seg022_0000 */
/* td bc30: seg004 ovr074 */
/* VIEWFILE.C: a pane that shows a file as text or as bytes: for the File window (FILEWIN.C), the Module window (MODWIN.C), and
   to get a line of the source (the CPU window). The commands that ask for something are in an overlay of their own.

   A file of text has no table of its lines. A view knows at which line its readFile stands (atLine), and goes on from there,
   forwards or backwards, or begins again at the start.

   Turbo Profiler shows only text. Files of bytes are left out there, but the tests for them in the common functions are not */
#include <fcntl.h>
#include <io.h>
#include "ASK.H"
#include "MODWIN.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef TDW
#include "WINSELF.H"
#endif
#ifdef PROFILER
#include "AREALIST.H"
#include "AREAS.H"
#include "PRINT.H"
#include "ROUTINES.H"
#endif

#define abs(x)		__abs__(x)

/* `register' depends on what is left of a function */
#ifdef PROFILER
#define ONLY_TEXT	register
#else
#define ONLY_TEXT
#endif

#define END_OF_DOS_TEXT	0x1A		/* Ctrl-Z */
#define MOST		(LINE_SIZE - 1)	/* characters of a line */
#define LONGEST_MARK	80
#define PLAIN(w)	((w)->colours->sourceText | (w)->colours->background)
#define MARKED(w)	((w)->colours->selectedText | (w)->colours->background2)

/* a line of bytes: "00000: 00 00 00 00 00 00 00 00  ........" */
#define FIRST_BYTE	7		/* columns */
#define FIRST_CHARACTER	32

static char squeeze = 0;		/* expandTabs() makes one blank of tabs and of several blanks */

/* sourceLine() keeps the last file open: fileKept and viewKept, with viewModule. 0: none */
#if defined(BC30) && !defined(TD286)	/* match: the order of the variables */
static char oneLine[LINE_SIZE];
static int textAtColumn;			/* from textAtCursor(): where the text begins in its line. -1: there was none */
static int viewModule;
static int fileKept;
static fileView *viewKept;
#else
static int fileKept;
static fileView *viewKept;
static int viewModule;

static char oneLine[LINE_SIZE];
static int textAtColumn;
#endif

static long far pascal seekLine(fileView *v, long line);
static long far pascal countLines(fileView *v);
static int far pascal readLines(fileView *v, list **to, long first, int n);

fileView * far pascal newFileView(viewColourer colour)
{
	fileView *v;

	v = newZeroed(sizeof(fileView));
	if (v)
		v->colour = colour;
	return v;
}

int far pascal openView(fileView *v, char *name, int access)
{
	readFile *f;

	closeView(v);
	f = openBufferedFile(name, access);
	if (v && f) {
		v->count = UNKNOWN_COUNT;
		v->known = v->atLine = f->line;
		v->top = v->column = v->row = 0;
		v->knownAt = seekPosition(f, 0L, SEEK_CUR);
		return v->handle = f->handle;
	}
	return 0;
}

/* when another view has moved the file, move it back to the line that this one left it at */
void far pascal followFile(fileView *v)
{
	readFile *f;

	if (v) {
		f = fileOfHandle(&v->handle);
		if (f && v->atLine != f->line && v->kind != FV_BYTES) {
			long line = v->atLine;

			v->atLine = f->line;
			if (v->known < v->atLine) {
				v->known = v->atLine;
				v->knownAt = seekPosition(f, 0L, SEEK_CUR);
			}
			seekLine(v, line);
		}
	}
}

void far pascal closeView(fileView *v)
{
	if (v) {
		if (v->handle) {
			releaseFileHandle(v->handle);
			v->handle = 0;
		}
		forgetLines(v);
	}
}

void far pascal disposeView(fileView *v)
{
	if (v) {
		releaseFileHandle(v->handle);
		disposeListAndItems(v->lines);
		dispose(v->wanted);
		dispose(v);
		hideCursor();
	}
}

/* in the frame, behind the title */
static void near pascal showLineNumber(window *w, fileView *v, long line)
{
	char text[10];

	sprintf(text, "%ld", line);
	setTitleNote(w, text);
	if (!v->lines)
		readLines(v, &v->lines, v->top, insideHeight(w));
}

static void near pascal showCursorPlace(window *w, fileView *v)
{
	place at;

	WHOLE(at) = FIRST(&w->inside);
	WHOLE(at) += *(int *)&v->column;
	if (v->kind & FV_ARROWS) {
		at.column += ARROW_COLUMNS;
		showLineNumber(w, v, cursorLine(v));
	}
	if (w == frontWindow) {
		if (menusOpen <= 1)
			showCursor();
		placeCursor(&at);
	}
}

long far pascal cursorLine(fileView *v)
{
	return v->top + v->row + 1;
}

/* colour the marked text.
   bug (read, not run): a mark of more than 80 characters does not show. The part next to where it was begun should, but the wrong one of the
   two ends is moved */
static void near pascal showMark(window *w, fileView *v, int height)
{
	rectangle area = w->inside;
	int from = v->markFrom - v->shift + ARROW_COLUMNS - 1;
	int line = v->markLine - (int)v->top - 1;
	int n;
	int width = insideWidth(w);
	int to = v->markTo - v->shift + ARROW_COLUMNS - 1;

	if (line >= 0 && line < height && (from > 0 && from < width || to > 0 && to < width)) {
		colourLine(w, line, v->colour ? v->colour(w, (int)v->top + v->row) : PLAIN(w));
		area.top += line;
		LAST(&area) = FIRST(&area);
		if (from <= to) {
			int other = from;

			from = to;
			to = other;
		}
		if (from - to > LONGEST_MARK)
			from = to - (LONGEST_MARK + 2);
#if defined(BC30) && !defined(TD286)
		if ((n = smaller(smaller(from, width - 1), to + LONGEST_MARK)) > 0) {
#else
		n = smaller(smaller(from, width - 1), to + LONGEST_MARK);
		if (n > 0) {
#endif
			area.left += larger(to, ARROW_COLUMNS);
			area.right += n;
			colourPart(areaAt(w->image), &w->frame, &area, MARKED(w));
		}
		showLine(w, line);
	}
}

static void near pascal unmark(window *w, fileView *v)
{
	v->markFrom = 0;
	showView(w, v, PS_DRAW);
}

/* columns for text */
int far pascal viewWidth(window *w, fileView *v)
{
	int width;

	width = insideWidth(w);
	if (v->kind & FV_ARROWS)
		width -= ARROW_COLUMNS;
	return width;
}

void far pascal showView(window *w, fileView *v, int what)
{
	int height;
	int beyond;
	place at;

	height = insideHeight(w);
	if (v) {
		if (what == PS_DRAW && menusOpen > 1) {
			showCursorPlace(w, v);
			changeOfKind(w, W_EVERY);
			return;
		}
		followFile(v);
		if (v->row >= height)
			v->row = height - 1;
		switch (what) {
		case PS_DRAW:
			if (!v->lines)
				readLines(v, &v->lines, v->top, height);
			v->arrowLine = 0;
			for (WHOLE(at) = 0; at.row < height; at.row++) {
				char *text;

				text = listItem(v->lines, at.row + 1);
				w->attribute = v->colour ? v->colour(w, (int)v->top + at.row) : PLAIN(w);
				fillLine(w, at.row, ' ');
				if (text) {
					at.column = 0;
					if (v->kind & FV_ARROWS) {
						char arrow[4];

#ifdef PROFILER
						arrow[0] = areaCharacter;		/* COLOUR has set these two */
						arrow[1] = startMark;
						arrow[2] = v->top + at.row + 1 == v->arrowLine ? lineArrow : ' ';
						arrow[3] = 0;
#else
						arrow[0] = v->top + at.row + 1 == v->arrowLine ? lineArrow : ' ';
						arrow[1] = 0;
#endif
						putText(w, &at, arrow);
						at.column = ARROW_COLUMNS;
					}
					if (strlen(text) > v->shift)
						putText(w, &at, text + v->shift);
				}
			}
			if (v->markFrom)
				showMark(w, v, height);
			showCursorPlace(w, v);
			showLines(w);
			if (w == frontWindow)
				markLine(w, PM_SHOW);
			break;
		case PS_ENTER:
			if ((beyond = v->column - viewWidth(w, v) + 1) > 0)
				v->column -= beyond;
			showCursorPlace(w, v);
			break;
		}
	}
}

/* the cursor's column is counted from SHIFT and may be out of the pane. Changes both so that it is inside; the new shift */
int far pascal shiftInto(fileView *v, int shift, int width)
{
	int n;
	int most = LINE_SIZE - width;

	if (v->column < 0) {
		n = smaller(v->column, -tabSize);
		shift += n;
		v->column -= n;
		if (shift < 0)
			v->column = 0;
	} else if ((n = v->column - width + 1) > 0) {
		if (shift != most) {
			n = larger(n, tabSize);
			shift += n;
		}
		v->column -= n;
	}
	clamp(&shift, 0, most);
	return shift;
}

/* the keys that move the cursor in this pane and in that of a dump. Changes the place, which may be outside the pane then;
   0 when KEY is another */
int far pascal moveByKey(int key, char *column, char *row, long *line, int page, int across)
{
	int direction = 1;

	switch (key) {
	case K_LEFT:
	case K_CTRL_S:
		(*column)--;
		break;
	case K_RIGHT:
	case K_CTRL_D:
		(*column)++;
		break;
	case K_UP:
	case K_CTRL_E:
		(*row)--;
		break;
	case K_DOWN:
	case K_CTRL_X:
		(*row)++;
		break;
	case K_CTRL_HOME:
		*row = 0;
		break;
	case K_CTRL_END:
		*row = page;
		break;
	case K_PGUP:
	case K_CTRL_R:
		direction = -1;
	case K_PGDN:
	case K_CTRL_C:
		if (page == 0)
			page = 1;
		*line += page * direction;
		break;
	case K_SHIFT_TAB:
		direction = -1;
	case K_TAB:
		*column += across * direction;
		break;
	default:
		return 0;
	}
	return 1;
}

/* show the file from LINE and column SHIFT on, but so that the cursor is in the pane; 1 when it was not there yet */
static int near pascal scrollTo(window *w, fileView *v, long line, int shift)
{
	int width;
	int n;
	int moved;
	int height;

	width = viewWidth(w, v);
	height = insideHeight(w);
	moved = 0;
	shift = shiftInto(v, shift, width);
	if (line < 0)
		v->row = 0;
	if (v->row < 0) {
		line += v->row;
		v->row = 0;
	} else if ((n = v->row - height + 1) > 0) {
		line += n;
		v->row -= n;
	}
	if (line < 0)
		line = 0;
	else
		line = smallerLong(line, v->count == UNKNOWN_COUNT ? 0x7FFFFFFFL : v->count ? v->count - 1 : 0L);
	if (v->shift != shift || v->top != line) {
		long distance;
		long mark;

		distance = line - v->top;
		if (distance) {
			list *more;
			int count;

			more = 0;
			if (height < distance || -height > distance)
				count = height;
			else
				count = abs((int)distance);
			v->markFrom = 0;
			mark = 0;
			readLines(v, &more, distance > 0 && height > distance ? line + height - distance : line, count);
			if (more)
				joinLists(v->lines, more, distance > 0x7FFF ? 0x7FFF : (int)distance, height);
			if (line && v->count == line)
				line--;
		} else
			mark = v->markFrom;
		v->shift = shift;
		v->top = line;
		v->markFrom = mark;
		showView(w, v, PS_DRAW);
		showView(w, v, PS_ENTER);
		moved = 1;
	}
	if (v->count > 0 && v->row + v->top >= v->count)
		v->row = v->count - v->top - 1;
	showCursorPlace(w, v);
	return moved;
}

/* 0 when the key does nothing here.
   bug (read, not run): Ctrl-Left at the start of the first line that shows takes line 0 of the list. There is none, so the length is that of
   what lies at the start of DGROUP */
int far pascal viewKey(window *w, fileView *v, int key)
{
	int shift = v->shift;
	long line = v->top;
	long old = cursorLine(v);
	char *text;
	char *p;
	int height = insideHeight(w);
	int width = viewWidth(w, v);

	if (!v || v->handle == 0)
		return 0;
	followFile(v);
	if (!v->lines)
		readLines(v, &v->lines, v->top, height);
	p = (text = listItem(v->lines, v->row + 1)) + v->column + shift;
	if (mouseSetsPlace && (key & K_MOUSE)) {
		if ((char)key + v->top + 1 <= v->known) {
			v->row = key;
			v->column = larger(((key & ~K_MOUSE) >> 8) - ARROW_COLUMNS, 0);
		} else
			return 0;
	} else if (!moveByKey(key, &v->column, &v->row, &line, height - 1, tabSize))
		switch (key) {
			mouseEvent *e;
			int found;
			place at;

		case K_HOME:
home:			shift = 0;
			v->column = 0;
			break;
		case K_END:
end:			if ((shift = strlen(text)) >= width) {
				v->column = width - 1;
				shift -= width - 1;
			} else {
				v->column = shift;
				shift = 0;
			}
			break;
		case K_CTRL_PGUP:
			v->row = 0;
			line = 0;
			break;
		case K_CTRL_PGDN:
			if (v->kind & FV_NO_END)
				return 0;
			if (v->count == UNKNOWN_COUNT)
				v->count = countLines(v);
			line = largerLong(v->top, v->count - height + 1);
			v->row = v->count - line;
			break;
		case K_CTRL_A:
		case K_CTRL_LEFT:
			if (p == text) {
				v->row--;
				text = listItem(v->lines, v->row + 1);
				goto end;
			} else {
				nameLeft(&p, text);
				v->column = p - text - shift;
			}
			break;
		case K_CTRL_F:
		case K_CTRL_RIGHT:
			if (text + strlen(text) <= p) {
				shift = 0;
				v->row++;
				goto home;
			} else {
				nameRight(&p);
				v->column = p - text - shift;
			}
			break;
		case K_CLICK:
			e = lastMouseEvent();
			at = e->at;
			if ((found = paneAt(w, &at, 0)) < 0)
				break;
			at.row = found;
			at.column = found >> 8;
			if (at.row + v->top + 1 > v->known) {
				waitForRelease();
				break;
			}
			if (at.column < ARROW_COLUMNS) {
				if (v->markFrom)
					unmark(w, v);
				clickBreakpoint(w, &v->row);
			} else {
				int first;		/* columns of the pane */
				int start;		/* column of the line */
				int there;
				int column;

				/* mark text as long as the button is down */
				first = v->column = at.column - ARROW_COLUMNS;
				start = v->shift + v->column;
				v->row = at.row;
				if (v->markFrom)
					unmark(w, v);
				mouseSetsPlace = 1;
				for (;;) {
#if defined(BC30) && !defined(TD286)
					do
						;
					while ((e = nextMouseEvent()) == 0);
#else
					while ((e = nextMouseEvent()) == 0)
						;
#endif
#ifdef BC30
					if (isRelease(e))
						break;
					at = e->at;
					if ((there = paneAt(w, &at, 1)) < 0)
						continue;
					at.row = there;
					at.column = there >> 8;
					if (e->changed & ME_MOVED) {
#else
					at = e->at;
					if ((there = paneAt(w, &at, 1)) >= 0) {
						at.row = there;
						at.column = there >> 8;
					}
					if (isRelease(e))
						break;
					if ((e->changed & ME_MOVED) && there >= 0) {
#endif
						if ((column = at.column - ARROW_COLUMNS) == first) {
							if (v->markFrom)
								unmark(w, v);
						} else {
							if (!v->markFrom) {
								v->markLine = v->row + (int)v->top + 1;
								v->markFrom = start + 1;
							}
							if (column > first)
								column--;
							else
								column++;
							there = ((column + ARROW_COLUMNS) << 8) + v->row;
							viewKey(w, v, there | K_MOUSE);
							v->markTo = v->shift + v->column + 1;
							showMark(w, v, height);
						}
					}
				}
				mouseSetsPlace = 0;
				column = at.column - ARROW_COLUMNS;
				if (first == column)
					unmark(w, v);
				else
					v->column = column + (column > first ? -1 : 1);
			}
			break;
		case K_INS:
			if (v->kind != FV_BYTES) {
				if (v->markFrom)
					unmark(w, v);
				else {
					v->markLine = v->row + (int)v->top + 1;
					v->markFrom = v->markTo = v->shift + v->column + 1;
				}
			} else
				return 0;
			break;
		default:
			return 0;
		}
	scrollTo(w, v, line, shift);
	if (v->markFrom && (mouseSetsPlace || !(key & K_MOUSE))) {
		v->markTo = v->shift + v->column + 1;
		if (cursorLine(v) != old)
			unmark(w, v);
		else
			showMark(w, v, height);
	}
	return 1;
}

/* go back over the line before the place in F. The line is put into BUFFER, but nobody uses it; 0 at the start of the file.
   bug (read, not run): the line in BUFFER lacks its first character */
static char * near pascal lineBefore(char *buffer, int room, readFile *f)
{
	int c;
	int done = 0;
	char *p;

	p = buffer + room;
	*--p = 0;
	if ((c = previousByteFrom(f)) == END_OF_TEXT)
		return 0;
	*--p = c;
	while (!done) {
#if defined(BC30) && !defined(TD286)
		if ((c = previousByteFrom(f)) == '\n') {
#else
		c = previousByteFrom(f);
		if (c == '\n') {
#endif
			nextByteFromFile(f);
			done = 1;
			break;
		}
		if (c == 0)
			c = ' ';
		else if (c == END_OF_TEXT) {
			done = 1;
			break;
		}
		if (p > buffer)
			*--p = c;
		else {
			movmem(p, p + 1, room - 1);
			*p = c;
		}
	}
	strcpy(buffer, p + 1);
	return buffer;
}

static long far pascal seekLine(fileView *v, long line)
{
	readFile *f;

	f = fileOfHandle(&v->handle);
	if (v->atLine / 2 > line) {
		v->atLine = 0;
		seekPosition(f, 0L, SEEK_SET);
	}
	while (v->atLine > line && lineBefore(oneLine, MOST, f))
		v->atLine--;
	while (v->atLine < line && readLineFromFile(oneLine, MOST, f))
		v->atLine++;
	f->line = v->atLine;
	return v->atLine;
}

/* put blanks for the tabs in LINE. The answer is where character number COLUMN of the file's line is now. *SHOWN is a column
   of the new line, and gets the number of the file's character there */
int far pascal expandTabs(char *line, int column, int *shown)
{
	int last;
	int n;
	int place;
	char *p = line;

	last = strlen(line) - 1;
	if (line[last] == '\n') {
		line[last] = 0;
		if (line[last - 1] == '\r')
			line[last - 1] = 0;
	}
	if (line[last] == END_OF_DOS_TEXT)
		line[last] = 0;
	for (n = 0; *p && line + MOST > p; n++) {
		if (n == column)
			place = p - line;
		if (squeeze && *p == '\t')
			*p = ' ';
		if (*p == '\t') {
			int room;
			int blanks;

			blanks = smaller(tabSize, room = MOST - (p - line));
			if (tabSize == blanks)
				blanks -= (p - line) % tabSize;
			movmem(p + 1, p + blanks, room - blanks);
			setmem(p, blanks, ' ');
			p += blanks;
		} else if (squeeze && *p == ' ' && p[-1] == ' ')
			strcpy(p, p + 1);
		else
			p++;
		if (shown && *shown < p - line) {
			*shown = n;
			shown = 0;
		}
	}
	*p = 0;
#ifdef TDW
	fromAnsi(line);
#endif
	return place;
}

/* all of the file; a file of text is read to its end */
static long far pascal countLines(fileView *v)
{
	readFile *f;

	f = fileOfHandle(&v->handle);
	if (f == 0)
		return 0;
#ifndef PROFILER
	if (v->kind & FV_BYTES)
		return (seekPosition(f, 0L, SEEK_END) + BYTES_IN_LINE - 1) / BYTES_IN_LINE;
#endif
	seekPosition(f, v->knownAt, SEEK_SET);
	v->atLine = v->known;
	while (readLineFromFile(oneLine, MOST, f))
		v->atLine++;
	f->line = v->atLine;
	return v->atLine;
}

/* a new list of the texts of N lines from FIRST on; how many there are */
#if defined(BC30) && !defined(TD286)
static int far pascal readLines(fileView *v, list **to, long first, int n)
#else
static int far pascal readLines(register fileView *v, list **to, long first, ONLY_TEXT int n)	/* match: register */
#endif
{
	int got;
	int wanted = n;
#ifndef PROFILER
	char *p;
#endif
	readFile *f;
#if !defined(PROFILER) && (!defined(BC30) || defined(TD286))
	unsigned i;
#endif

#ifndef TD286
	f = fileOfHandle(&v->handle);
	if (!f)
#else
	if ((f = fileOfHandle(&v->handle)) == 0)
#endif
		return 0;
	followFile(v);
	*to = newList(n);
	if (v->kind & FV_BYTES) {
#ifndef PROFILER
		long at;
		unsigned char bytes[BYTES_IN_LINE];
#if defined(BC30) && !defined(TD286)
		unsigned i;
#endif

		at = first * BYTES_IN_LINE;
		seekPosition(f, at, SEEK_SET);
		while (n-- && (got = readFileBlock((char *)bytes, BYTES_IN_LINE, f)) > 0) {
			sprintf(oneLine, "%5.5lx: ", at);
			at += got;
			for (i = 0; i < BYTES_IN_LINE; i++)
				sprintf(oneLine + FIRST_BYTE + i * 3, i < got ? "%2.2x " : "   ", bytes[i]);
			p = oneLine + FIRST_BYTE + i * 3;
			*p++ = ' ';
			printable(p, (char *)bytes, got);
			if (!addString(*to, oneLine))
				addString(*to, noText);
		}
#endif
	} else {
		seekLine(v, first);
		while (n-- && readLineFromFile(oneLine, MOST, f)) {
			expandTabs(oneLine, 0, 0);
			if (!addString(*to, oneLine))
				addString(*to, noText);
			v->atLine++;
		}
		if (v->atLine > v->known) {
			v->known = v->atLine;
			v->knownAt = seekPosition(f, 0L, SEEK_CUR);
		}
		f->line = v->atLine;
	}
	if ((n = listCount(*to)) < wanted && v->count == UNKNOWN_COUNT)
		v->count = first + n;
	return n;
}

void far pascal forgetLines(fileView *v)
{
	if (v && v->lines) {
		disposeListAndItems(v->lines);
		v->lines = 0;
	}
}

/* put the cursor on line atLine, counted from 1. When the pane does not show it, it comes into the upper part; 1 then */
int far pascal showCentred(window *w, fileView *v)
{
	long old = v->top;
	int height;

	height = insideHeight(w);
	if (v->top + height - 1 < v->atLine || v->atLine <= v->top) {
#if defined(BC30) && !defined(TD286)
		if ((v->row = height / 4) > v->atLine)
#else
		v->row = height / 4;
		if (v->row > v->atLine)
#endif
			v->row = v->atLine;
		v->top = v->atLine - v->row;
	} else
		v->row = v->atLine - v->top;
	if (v->row > 0)
		v->row--;
	if (v->top != old) {
		forgetLines(v);
		return 1;
	}
	return 0;
}

/* draws or uses the scroll bars, as markCurrentItem() of LISTPANE.C does */
int far pascal markView(window *w, fileView *v, int what)
{
	if (v) {
		int key;
		int result = 1;
		int barHeight;
		int barWidth;
		int shift = v->shift;
		int done = 0;
		int first = 0;			/* the key that the bars gave for the first time */
		int most;			/* the largest shift */
		long line;
		rectangle verticalBar;
		rectangle horizontalBar;
		place at;
		int horizontal;			/* places of the thumbs */
		int vertical;
		long last;

		most = LINE_SIZE - viewWidth(w, v);
		line = v->top;
		last = (v->count == UNKNOWN_COUNT ? v->known : v->count) - 1;
		barAreas(w, &verticalBar, &horizontalBar);
		horizontal = (barWidth = widthOf(&horizontalBar) - 3) * v->shift / most + 1;
#if defined(BC30) && !defined(TD286)
		vertical = barHeight = heightOf(&verticalBar) - 2;
		vertical = vertical > 1 && last > 0 ? (int)(v->top * (vertical - 1) / last) + 1 : 0;
#else
		vertical = (vertical = barHeight = heightOf(&verticalBar) - 2) > 1 && last > 0
			? (int)(v->top * (vertical - 1) / last) + 1 : 0;
#endif
		if ((what & PM_VALUE_U) > PM_LINE) {
			int n;

			if (what & PM_SIDEWAYS) {
				n = (what & PM_VALUE_U) - PM_LINE;
				shift = most * (n - 1) / barWidth;
			} else {
				n = what - PM_LINE;
				line = last * (n - 1) / (barHeight - 2);
			}
		} else {
			if (!(what & PM_SIDEWAYS) && vertical == -1)
				return 0;
again:
			done = 0;
			result = key = useBars(w, what, &at, &verticalBar, &horizontalBar, vertical, horizontal);
			if (first == 0 || key == first)
				switch (key) {
				case K_UP:
					line--;
					break;
				case K_DOWN:
					line++;
					break;
				case K_PAGE_LEFT:
					shift -= tabSize;
					break;
				case K_LEFT:
					shift--;
					break;
				case K_PAGE_RIGHT:
					shift += tabSize;
					break;
				case K_RIGHT:
					shift++;
					break;
				default:
					if (key != 0)
						keyToPane(w, key);
					done = 1;
					break;
				}
			else
				done = 1;
		}
		if (done == 0) {
			if (!scrollTo(w, v, line, shift))
				markLine(w, PM_SHOW);
			result = 1;
		}
		if ((key != 0 || first != 0) && stillPressed(what, first)) {
			if (first == 0)
				first = key;
			line = v->top;
			shift = v->shift;
			goto again;
		}
		return result;
	}
	return 0;
}

/* LINE is counted from 1; 1 when it did not show yet */
int far pascal goToLine(window *w, fileView *v, long line)
{
	setState(STATE_WAIT);
	followFile(v);
	seekLine(v, line);
	return showCentred(w, v);
}

/* ---- commands that ask for something */
#ifndef TDW
#pragma codeseg VIEWASK_TEXT "OVRCODE"
#endif

#define ASK_OFFSET	0		/* listTitles: "Enter new file offset" */
#define ASK_LINE	1		/* "Enter new line number" */
#define ASK_BYTES	2		/* "Enter search bytes" */
#define ASK_STRING	3		/* "Enter search string" */
#define ASK_NEW_BYTES	4		/* "Enter new bytes" */
#define NO_SEARCH	0		/* messages: "No previous search expression" */
#define NOT_FOUND	1		/* "Search expression not found" */
#define INVALID_NUMBER	2		/* "Invalid number entered" */
#define WRITE_ERROR	BY_VERSION(37, 33)		/* errors: "Error writing to file" */

/* asks for a line, or an offset in a file of bytes, and goes there; 1 when it did */
int far pascal askWhereTo(window *w, fileView *v, list **history)
{
	char *line;

	followFile(v);
	if (v->kind & FV_BYTES) {
#ifndef PROFILER
		address to;
		char *text;

		text = askText(&listTitles[ASK_OFFSET], history);
		if (text && readNumber(text, (unsigned long *)&to)) {
			v->top = (to.offset + ((long)to.segment << 16)) / BYTES_IN_LINE;
			if (v->top < 0)
				v->top = 0;
			else
				v->top = smallerLong(v->top, countLines(v) - 1);
			v->row = 0;
			forgetLines(v);
			readLines(v, &v->lines, v->top, insideHeight(w));
			showView(w, v, PS_DRAW);
			return 1;
		}
#endif
	} else if ((line = askText(&listTitles[ASK_LINE], history)) != 0) {
		long number;

		number = numberOf(line);
		if (number > 0) {
			goToLine(w, v, number);
			showView(w, v, PS_DRAW);
		} else
			showMessage(&messages[INVALID_NUMBER]);
		dispose(line);
		return number > 0;
	}
	return 0;
}

#ifndef PROFILER
/* put the readFile at the byte that the cursor is on; the cursor's column */
static int far pascal seekToCursor(fileView *v)
{
	long at;
	readFile *f;
	int column;

	at = (v->top + v->row) * BYTES_IN_LINE;
	f = fileOfHandle(&v->handle);
	if (!f)
		return 0;
	if ((column = v->shift + v->column) < FIRST_CHARACTER) {
		if ((column -= FIRST_BYTE) < 0)
			column = 0;
		at += column / 3;
	} else
		at += smaller(column - FIRST_CHARACTER, BYTES_IN_LINE - 1);
	seekPosition(f, at, SEEK_SET);
	return column;
}
#endif

/* asks for a text or for bytes, or with AGAIN looks for the last ones, from the cursor on; 1 when they are found.
   bug (read, not run): when bytes are asked for, the old ones are not given back.
   bug (read, not run): when bytes differ in the middle, the search goes on behind them and not one byte after the start, so 01 01 02 is not
   found in 01 01 01 02 */
int far pascal searchFileView(window *w, fileView *v, int again, list **history)
{
	char *wanted = 0;
	int size;
	readFile *f;

	f = fileOfHandle(&v->handle);
	if (f == 0)
		return 0;
	followFile(v);
	if (again) {
		if ((wanted = v->wanted) == 0) {
			showMessage(&messages[NO_SEARCH]);
			return 0;
		}
		size = v->wantedSize;
		v->column++;
	} else if (v->kind & FV_BYTES) {
#ifndef PROFILER
		if ((v->wantedSize = askBytes(&wanted, &listTitles[ASK_BYTES], history)) == 0)
			return 0;
		v->wanted = wanted;
#endif
	} else {
		char *proposal = textAtCursor(v);

		wanted = editWithHistory(&listTitles[ASK_STRING], history, proposal
#ifdef BC30
			, PASTE_TEXT | PASTE_ENTERS
#endif
			);
		dispose(proposal);
		if (wanted) {
			lowerCase(wanted);
			dispose(v->wanted);
			v->wanted = wanted;
		} else
			return 0;
	}
	setState(STATE_WAIT);
	if (v->kind & FV_BYTES) {
#ifndef PROFILER
		int n;
		int column;
		int c;

		column = seekToCursor(v);
		if (again)
			nextByteFromFile(f);
		n = 0;
		while (!ctrlBreakHit && (c = nextByteFromFile(f)) != END_OF_TEXT) {
			if ((unsigned char)wanted[n] == c) {
				if (++n == v->wantedSize) {
					int rest;
					long at;

					v->top = (at = seekPosition(f, 0L, SEEK_CUR) - v->wantedSize) / BYTES_IN_LINE;
					rest = at % BYTES_IN_LINE;
					v->column = column < FIRST_CHARACTER ? rest * 3 + FIRST_BYTE : rest + FIRST_CHARACTER;
					v->row = 0;
					forgetLines(v);
					showView(w, v, PS_DRAW);
					return 1;
				}
			} else
				n = 0;
		}
#endif
	} else {
		int n;
		char *line;

		line = newZeroed(LINE_SIZE);
		if (line) {
			seekLine(v, v->top + v->row);
			n = v->column + v->shift;
			while (!ctrlBreakHit && readLineFromFile(oneLine, MOST, f)) {
				movmem(oneLine, line, LINE_SIZE);
#ifdef TDW
				fromAnsi(line);
#endif
				expandTabs(oneLine, 0, &n);
				lowerCase(line);
				v->atLine++;
				size = strlen(line);
				while (n < size) {
					if (matchWithWildcard(wanted, line + n, 1)) {
						showCentred(w, v);
						v->column = expandTabs(line, n, 0);
						v->shift = shiftInto(v, 0, viewWidth(w, v));
						f->line = v->atLine;
						showView(w, v, PS_DRAW);
						dispose(line);
						return 1;
					}
					n++;
				}
				n = 0;
			}
			f->line = v->atLine;
			dispose(line);
		}
	}
	showMessage(&messages[NOT_FOUND]);
	return 0;
}

#ifndef PROFILER
#ifdef BC30
void far pascal writeBytes(window *w, fileView *v, char *bytes, int size)
{
	readFile *f;

	f = fileOfHandle(&v->handle);
	if (f) {
		long at;

		seekToCursor(v);
		lseek(f->handle, at = seekPosition(f, 0L, SEEK_CUR), SEEK_SET);
		if (write(f->handle, bytes, size) != size)
			showMessage(&errors[WRITE_ERROR]);
		seekPosition(f, at, SEEK_SET);
		v->count = UNKNOWN_COUNT;
		forgetLines(v);
		showView(w, v, PS_DRAW);
	}
	dispose(bytes);
}

/* asks for bytes, and writes them into the file from the cursor on */
void far pascal changeBytes(window *w, fileView *v, list **history)
{
	char *bytes = 0;
	int size;

	size = askBytes(&bytes, &listTitles[ASK_NEW_BYTES], history);
	if (size > 0)
		writeBytes(w, v, bytes, size);
}

char far byteAtCursor(fileView *v)
{
	char c;
	readFile *f;

	f = fileOfHandle(&v->handle);
	c = 0;
	if (f) {
		seekToCursor(v);
		c = nextByteFromFile(f);
	}
	return c;
}
#else
/* asks for bytes, and writes them into the file from the cursor on */
void far pascal changeBytes(window *w, fileView *v, list **history)
{
	char *bytes = 0;
	int size;
	readFile *f;

	if ((size = askBytes(&bytes, &listTitles[ASK_NEW_BYTES], history)) > 0) {
		f = fileOfHandle(&v->handle);
		if (f) {
			long at;

			seekToCursor(v);
			lseek(f->handle, at = seekPosition(f, 0L, SEEK_CUR), SEEK_SET);
			if (write(f->handle, bytes, size) != size)
				showMessage(&errors[WRITE_ERROR]);
			seekPosition(f, at, SEEK_SET);
			dispose(bytes);
			v->count = UNKNOWN_COUNT;
			forgetLines(v);
			showView(w, v, PS_DRAW);
		}
	}
}
#endif
#endif
#ifndef TDW
#pragma codeseg
#endif

/* ---- text for others */

/* a copy of the marked text, or the name at the cursor; 0 when there is none.
   bug (read, not run): when more than 80 characters are marked from right to left it should be the last 80, but it begins three too early */
#if defined(BC30) && !defined(TD286)
char * far pascal textAtCursor(fileView *v)
{
	int n;
	char *p;
	int size;
#else
char * far pascal textAtCursor(register fileView *v)
{
	int n;
	register int size;
#endif

	textAtColumn = -1;
	if (!(v->kind & FV_BYTES)) {
		n = v->markFrom ? v->markLine - (int)v->top : v->row + 1;
		strcpy(oneLine, listItem(v->lines, n));
		if (v->markFrom) {
#if !defined(BC30) || defined(TD286)
			char *p;

#endif
			p = oneLine;
			textAtColumn = v->markFrom;
			if ((size = v->markTo - v->markFrom) < 0) {
				p += v->markTo - 1;
				size = -size;
				if (size > LONGEST_MARK)
					p += size - (LONGEST_MARK + 2);
			} else
				p += v->markFrom - 1;
			size = smaller(++size, LONGEST_MARK);
			if (strlen(p) > size)
				p[size] = 0;
			return copyText(p);
		}
		textAtColumn = v->shift + v->column;
		return findName(oneLine, &textAtColumn);
	}
	return 0;
}

/* close the file of sourceLine() */
void far forgetSourceFile(void)
{
	disposeView(viewKept);
	viewKept = 0;
	viewModule = 0;
}

/* the text of a line of the source, without the blanks that indent it; empty when there is no such file.
   TO needs ROOM characters and one more for the 0 */
void far pascal sourceLine(sourcePlace *place, char *to, int room)
{
	char path[80];

	if (!viewModule || place->module != viewModule || place->file != fileKept) {
		forgetSourceFile();
		viewModule = place->module;
		fileKept = place->file;
		if (findSourceFile(path, place)) {
			viewKept = newFileView(0);
			openView(viewKept, path, O_RDONLY | O_BINARY);
		}
	}
	if (viewKept) {
		forgetLines(viewKept);
		squeeze++;
		readLines(viewKept, &viewKept->lines, (long)(place->line - 1), 1);
		squeeze--;
		strncpy(to, listItem(viewKept->lines, 1), room);
		to[room] = 0;
	} else
		*to = 0;
}

#ifdef PROFILER
#ifndef TDW
#pragma codeseg VIEWASK_TEXT "OVRCODE"
#endif
/* prints a line, counted from 0, behind TEXT; 0 at the end of the file */
int far pascal printFileLine(fileView *v, unsigned line, char *text)
{
	readFile *f;

	f = fileOfHandle(&v->handle);
	seekLine(v, (long)line);
	if (readLineFromFile(oneLine, MOST, f)) {
		expandTabs(oneLine, 0, 0);
		printLine("%-14.14s%s", text, oneLine);
		v->atLine++;
		if (v->atLine > v->known) {
			v->known = v->atLine;
			v->knownAt = seekPosition(f, 0L, SEEK_CUR);
		}
		f->line = v->atLine;
		return 1;
	}
	return 0;
}
#ifndef TDW
#pragma codeseg
#endif
#endif

/* which character of line LINE shows at COLUMN: the tabs count as one. -1 for a file of bytes */
int far pascal placeInLine(fileView *v, unsigned line, int column)
{
	readFile *f;

	if (!(v->kind & FV_BYTES)) {
		f = fileOfHandle(&v->handle);
		followFile(v);
		seekLine(v, (long)(line - 1));
		readLineFromFile(oneLine, MOST, f);
		expandTabs(oneLine, 0, &column);
		f->line = ++v->atLine;
		return column;
	}
	return -1;
}

int far columnFound(void)
{
	return textAtColumn;
}
