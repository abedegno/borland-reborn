/* target: ovr156 */
/* opts: -mm -O -d -Y -Z */
/* also at: 04A4 */
/* HELP.C: the Help window.

   TDHELP.TDH begins with the number of topics, and for each topic the length of its text. The texts follow. All numbers
   have the high byte first. A text begins with the number of the topic that is its next page, or 0. The rest is
   written in halves of bytes, the low one first: 1 to 14 is a character of frequentLetters[], 15 comes before the two halves of any
   other character, and 0 is nothing. THELP's own files are made alike, but there
   0 to 13 are the characters, and 14 repeats one.
   A link is written as ^, two bytes with the number of the topic, the text of the link, and ^ */
#include "B4.H"
#include "A3.H"

#define COLUMNS_SHOWN	49
#define LINES_SHOWN	15		/* the line below them has the buttons for the pages */

typedef struct {
	int topic;
	place at;
	int length;
} helpLink;

/* the topics that Alt-F1 goes back to */
typedef struct {
	int topic;
	char link;			/* the one that was selected */
} visit;
#define VISITS		20

extern visit visits[VISITS];		/* 9D54h */
extern char selectedLink;		/* 9D90h: from 1 on; 0 when the topic has none */
extern char visitCount;			/* 9D91h */
extern char lastVisit;			/* 9D92h: the last entry that was filled when we went back */
extern char pageButtons;		/* 9D93h: PB_ */
#define PB_PREVIOUS	1
#define PB_NEXT		2
extern char onLink;		/* 9D94h: the mouse was on a link */
extern int firstTopic;			/* 9D96h: the one with which the window was opened */
extern list *links;			/* 9D98h: of helpLink */
extern int shownLink;			/* 9D9Ah: the one that has the other colour now, or -1 */
extern readFile *helpFile;		/* 9D9Ch */
extern window *helpWindow;		/* 9D9Eh */
extern int nextPage;			/* 9DA0h: a topic, or 0 */
extern char textByte;			/* 9DA2h: the byte whose second half comes next */
extern unsigned topicCount;		/* 9DA4h */

extern struct hints helpHints;		/* 5DE6h */
extern char helpLoaded;			/* 5DF2h: 1 when the table is in memory, -1 when not */
extern char atByte;			/* 5DF3h: the next half is the first of a byte */
extern char frequentLetters[];		/* 5DF4h: "etroinaslch " and others, from number 1 on */
#define pushedBack	frequentLetters[0]	/* a character to read again, or -1 */
extern int carriedLink;			/* 5E01h: the text in carriedText is a link to this topic */
extern char *buttonTexts[2];		/* 5E03h: "PgUp", "PgDn" */
extern char buttonWidths[3];		/* 5E07h: for each value of pageButtons */
extern windowType helpType;		/* 5E0Ah */
extern paneType helpPane;		/* 5E20h */

extern char halfByte;			/* 9D20h */
extern char carriedText[];		/* 9D21h: the end of a line that was too long, for the next one */

/* ---- the topics that were shown */

/* go to TOPIC, and remember the one that shows */
static void near pascal rememberTopic(register int topic)
{
	register visit *v;

	if (helpNumber != topic) {
		if (visitCount < VISITS) {
			lastVisit = visitCount;
			v = &visits[visitCount++];
		} else {
			movmem(&visits[1], &visits[0], (VISITS - 1) * sizeof(visit));
			v = &visits[VISITS - 1];
			v->link = selectedLink;
		}
		v->topic = helpNumber;
		v->link = selectedLink;
		helpNumber = topic;
	}
}

static void near previousTopic(void)
{
	register visit *v;

	if (visitCount) {
		if (visitCount > lastVisit && lastVisit < VISITS - 1) {
			(v = &visits[lastVisit = visitCount])->topic = helpNumber;
			v->link = selectedLink;
		}
		helpNumber = (v = &visits[--visitCount])->topic;
		selectedLink = v->link;
	} else
		selectedLink = 0;
}

/* ---- links */

static void near forgetLinks(void)
{
	if (links) {
		disposeListAndItems(links);
		links = 0;
	}
}

static void near pascal addLink(int topic, int column, int row, register int length)
{
	register helpLink *l;

	if ((l = newZeroed(sizeof(helpLink))) != 0) {
		l->topic = topic;
		l->at.column = column;
		l->at.row = row;
		l->length = length;
		addItem(links, l);
	}
	if (!selectedLink)
		selectedLink = 1;
}

/* for forEach(): is AT, a place in the window, on the link? */
int far linkClicked(register helpLink *l, register place *at, register int number)
{
	if (l->at.row - 1 == at->row && l->at.column <= at->column + 1 && l->at.column + l->length > at->column) {
		selectedLink = number;
		onLink = 1;
		return 0;
	}
	onLink = 0;
	return 1;
}

/* ---- reading a topic */

static char near nextHalf(void)
{
	if (atByte) {
		atByte = 0;
		textByte = nextByteFromFile(helpFile);
		return textByte & 0xF;
	}
	atByte = 1;
	return textByte >> 4 & 0xF;
}

static void near pascal readAgain(register char c)
{
	pushedBack = c;
}

static char near nextCharacter(void)
{
	if (pushedBack != -1) {
		register char c = pushedBack;

		pushedBack = -1;
		return c;
	}
	if ((halfByte = nextHalf()) == 15) {
		halfByte = nextHalf();
		return halfByte |= nextHalf() << 4;
	}
	if (halfByte == 0)
		return nextCharacter();
	return frequentLetters[halfByte];
}

/* read the next line of the topic into LINE, and make its links; 0 at the end. A line that is too long is broken at a blank */
static int near pascal readHelpLine(register char *line, int row)
{
	char *s = carriedText;
	int c;
	int length;
	int topic;
	register int n = 0;

	line[n] = ' ';
	while (n++, *s)
		line[n] = *s++;
	if (carriedLink) {
		addLink(carriedLink, 2, row + 1, n - 2);
		carriedLink = 0;
	}
	carriedText[0] = 0;
	for (;;) {
		switch (c = nextCharacter()) {
		case -1:
			if (n == 1)
				return 0;
			return 1;
		case 0:
			if (n == 1)
				return 0;
			readAgain(0);
			goto end;
		case '\n':
		case '\r':
			c = nextCharacter();
			if (c != '\r' && c != '\n') {
				readAgain(c);
				goto end;
			}
			(void)0;		/* match: the jumps above go to the jump behind this, and not straight to `end' */
			goto end;
		case '^':
			if ((topic = readIntegerFromFile(helpFile)) != 0) {
				int most = COLUMNS_SHOWN;

				s = line + n;
				length = 0;
				while ((c = nextCharacter()) != '^') {
					line[n] = c;
					n++;
					length++;
				}
				if ((c = nextCharacter()) != ' ')
					most--;
				readAgain(c);
				if (n > most) {
					line[n] = 0;
					strcpy(carriedText, s);
					*s = 0;
					carriedLink = topic;
					return 1;
				}
				length--;
				addLink(topic, n - length, row + 1, length);
				continue;
			}
		}
		if (c == '\t')
			c = ' ';
		line[n] = c;
		n++;
		if (n > COLUMNS_SHOWN) {
			line[n] = 0;
			while ((c = line[--n]) != ' ')
				;
			strcpy(carriedText, line + n + 1);
			break;
		}
	}
end:
	line[n] = 0;
	return 1;
}

/* ---- showing it */

/* colour the links, and SELECTED, if it is not 0, in another way */
static void near pascal showLinks(register window *w, int selected)
{
	int n;
	rectangle r;
	place at;
	register helpLink *l;

	if (selected) {
		for (n = 1; (l = listItem(links, n)) != 0; n++) {
			LAST(&r) = FIRST(&r) = WHOLE(l->at) + FIRST(&w->frame);
			r.right += l->length;
			colourPart(areaAt(w->image), &w->frame, &r, n == selected
				? w->colours->unknown0 | w->colours->background2 : w->colours->unknown0 | w->colours->background);
			if (w->colours->flat) {		/* no colours: arrows */
				at.column = l->at.column - 2;
				at.row = l->at.row - 1;
				putCharacter(w, &at, n == selected ? 0xAF : ' ');
				at.column = l->length + at.column + 2;
				putCharacter(w, &at, n == selected ? 0xAE : ' ');
			}
		}
	}
}

/* go to a link in another line: up when UP is 1, down when it is -1. If a link in that direction begins in the same column,
   it is the one; else the nearest one there; and if there is none, the one that is farthest in the other direction */
static void near pascal otherLine(int up)
{
	char way = 0;			/* 0: still looking in the same column; then UP, and at last -UP */
	int row, column;
	int end;
	int start;
	int best;			/* number of the best link until now, and its place */
	int bestColumn;
	register helpLink *l;
	int bestRow;

	bestRow = -1;
	bestColumn = -1;
	if (!selectedLink || links->count == 1) {
		shortBeep();
		return;
	}
	if (up > 0) {
		end = 0;
		start = links->count;
	} else {
		end = links->count + 1;
		start = 1;
	}
	best = start;
	column = (l = listItem(links, selectedLink))->at.column;
	row = (l = listItem(links, selectedLink))->at.row;
	for (;;) {
		if ((selectedLink -= up) == end) {
			selectedLink = start;
			if (!way)
				way = up;
			else if (way == up && bestRow == -1)
				way = -way;
			else {
				selectedLink = best;
				return;
			}
		}
		l = listItem(links, selectedLink);
		if (!way) {
			if (l->at.column == column)
				return;
		} else if (way * l->at.row < way * row
			&& (bestRow == -1 || (way == up
				? way * l->at.row > way * bestRow
					|| way * l->at.row == way * bestRow && way * l->at.column > way * bestColumn
				: way * l->at.row < way * bestRow
					|| way * l->at.row == way * bestRow && way * l->at.column < way * bestColumn))) {
			bestColumn = l->at.column;
			bestRow = l->at.row;
			best = selectedLink;
		}
	}
}

static long near topicPosition(void)
{
	long at = 0;
	register int n;

	for (n = 0; n < helpNumber; n++)
		at += topicLengths[n];
	return at + topicCount * 2 + 2;
}

static void near helpBeep(void)
{
	errorBeep();
}

static void near pascal findButtons(register char *to)
{
	if (visitCount)
		*to = PB_PREVIOUS;
	else
		*to = 0;
	if (nextPage)
		*to += PB_NEXT;
}

/* show the topic helpNumber; 0 when there is none */
static int near pascal showTopic(register window *w)
{
	place at;
	int line;
	char text[80];

	WHOLE(at) = 0;
	forgetLinks();
	if (topicLengths[helpNumber] == 0) {
		helpBeep();
		return 0;
	}
	links = newList(0);
	atByte = 1;
	w->attribute = w->colours->text | w->colours->background;
	clearInside(w);
	seekPosition(helpFile, topicPosition(), 0);
	nextPage = readIntegerFromFile(helpFile);
	for (line = 0; line < LINES_SHOWN; line++) {
		if (!readHelpLine(text, line))
			break;
		at.row = line;
		putText(w, &at, text);
	}
	w->attribute = w->colours->frame | w->colours->background;
	fillLine(w, LINES_SHOWN, 0xCD);
	findButtons(&pageButtons);
	if (pageButtons) {
		register int n = pageButtons - 1;

		w->attribute = w->colours->symbol | w->colours->background;
		at.column = insideWidth(w) - buttonWidths[n] - 1;
		at.row = LINES_SHOWN;
		putText(w, &at, buttonTexts[n % 2]);
		if (pageButtons == PB_PREVIOUS + PB_NEXT) {
			at.column += 5;
			putText(w, &at, buttonTexts[1]);
			at.column--;
			w->attribute = w->colours->unknown0 | w->colours->background;
			putCharacter(w, &at, '/');
		}
		showLine(w, LINES_SHOWN);
	}
	return 1;
}

static void far goToTopic(register int topic)
{
	rememberTopic(topic);
	shownLink = -1;
	selectedLink = 0;
	while (!showTopic(helpWindow))
		previousTopic();
}

static void near pascal showSelected(register window *w)
{
	if (selectedLink != shownLink) {
		showLinks(w, selectedLink);
		showWindow(w);
		shownLink = selectedLink;
	}
}

/* ---- keys and the mouse */

/* the mouse was pressed in the frame: on one of the buttons for the pages? */
int far helpButtons(window *w, int key)
{
	rectangle r;
	register mouseEvent *e;
	int page = 0;

	e = lastMouseEvent();
	if (pageButtons == 0 || !(key & K_MOUSE) || key & 0)	/* match: a mask that is 0 */
		return 0;
	waitForRelease();
	e = lastMouseEvent();
	FIRST(&r) = LAST(&r) = LAST(&w->frame) - 1;
	r.left -= pageButtons == PB_PREVIOUS + PB_NEXT ? 9 : 4;
	if (isInside(&r, &e->at) && e->changed & 4)
		switch (pageButtons) {
		case PB_PREVIOUS:
			page = K_PGUP;
			break;
		case PB_NEXT:
			page = K_PGDN;
			break;
		case PB_PREVIOUS + PB_NEXT:
			r.left += 4;
			if (isInside(&r, &e->at)) {
				r.left++;
				if (isInside(&r, &e->at))
					page = K_PGDN;
			} else
				page = K_PGUP;
		}
	if (page) {
		keyToPane(w, page);
		showSelected(w);
	} else
		putBackEvent(e);
	return page;
}

/* 0 when the window is to be closed */
int far helpKey(register window *w, int key)
{
	place at;

	if (key & K_MOUSE) {
		at.row = key & 0xFF;
		at.column = key >> 8 & 0x7F;
		forEach(links, (visitor)linkClicked, &at);
	} else
		switch (key) {
		case K_LEFT:
			if (selectedLink) {
				if (selectedLink > 1)
					selectedLink--;
				else
					selectedLink = links->count;
			} else
				shortBeep();
			break;
		case K_UP:
			otherLine(1);
			break;
		case K_RIGHT:
			if (selectedLink) {
				if (selectedLink < links->count)
					selectedLink++;
				else
					selectedLink = 1;
			} else
				shortBeep();
			break;
		case K_DOWN:
			otherLine(-1);
			break;
		case K_HOME:
			if (selectedLink)
				selectedLink = 1;
			else
				shortBeep();
			break;
		case K_END:
			if (selectedLink)
				selectedLink = links->count;
			else
				shortBeep();
			break;
		case K_PGUP:
			previousTopic();
			shownLink = -1;
			showTopic(w);
			break;
		case K_PGDN:
			if (nextPage)
				goToTopic(nextPage);
			else
				shortBeep();
			break;
		case K_CTRL_PGUP:
			shownLink = -1;
			helpNumber = firstTopic;
			visitCount = lastVisit = selectedLink = 0;
			showTopic(w);
			break;
		case K_CLICK:
			if (!onLink)
				break;
		case K_ENTER:
			if (selectedLink)
				goToTopic(((helpLink *)listItem(links, selectedLink))->topic);
			else
				shortBeep();
			break;
		case K_ESC:
		case K_MENU:
			return 0;
		default:
			errorBeep();
		}
	return 1;
}

void far pascal showHelp(register int back)
{
	hintTable oldHints;
	place oldPlace;
	rectangle r;
	char hadCursor;
	int key;
	register window *oldDialog;

	shownLink = -1;
	if (helpLoaded == -1)
		openHelpFile();
	if (helpLoaded == -1) {
		if (!helpShows) {
			helpShows = 1;
			redrawOrShow();
			showMessage(&messages[NO_HELP_FILE], helpFileName);
			helpShows = 0;
		}
	} else if (helpShows) {			/* F1 in the Help window: the index */
		if (back)
			previousTopic();
		else {
			rememberTopic(1);
			selectedLink = 0;
		}
		showTopic(helpWindow);
		showLinks(helpWindow, selectedLink);
		showWindow(helpWindow);
	} else {
		redrawOrShow();
		if (helpNumber == 0)
			helpBeep();
		else {
			centreRectangle(&r, 50, 15);
			if ((helpWindow = buildWindow(&r, &helpType)) != 0) {
				helpShows = 1;
				getPlace(&oldPlace);
				hadCursor = hideCursor();
				oldDialog = dialogWindow;
				dialogWindow = helpWindow;
				helpWindow->flags |= WF_CENTRED;
				setCurrentTitle(helpWindow, helpTitle);
				addCloseBox(helpWindow);
				addPane(helpWindow, 0, 0, &helpPane);
				showWindow(helpWindow);
				firstTopic = helpNumber;
				if (back)
					previousTopic();
				else
					visitCount = lastVisit = selectedLink = 0;
				if (!showTopic(helpWindow))
					disposeWindow(helpWindow);
				else {
					oldHints = setHints(&helpHints);
					do
						showSelected(helpWindow);
					while (helpKey(helpWindow, key = waitPaneKey(helpWindow)));
					rememberTopic(-1);
					helpNumber = firstTopic;
					forgetLinks();
					disposeWindow(helpWindow);
					setHints(oldHints);
					placeCursor(&oldPlace);
					setCursorShown(hadCursor);
				}
				dialogWindow = oldDialog;
				helpShows = 0;
			}
		}
	}
}

/* ---- the Help menu */

int far helpIndexPage(void)
{
	register int old = helpNumber;

	helpNumber = 1;
	showHelp(0);
	helpNumber = old;
}

int far previousHelpTopic(void)
{
	showHelp(1);
}

int far helpOnHelp(void)
{
	register int old = helpNumber;

	helpNumber = 2;
	showHelp(0);
	helpNumber = old;
}
