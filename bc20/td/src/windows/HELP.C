/* target: ovr156 */
/* tprof: ovr111 */
/* tdw: seg015_0000 */
/* td286: seg043 */
/* td286 bc30: seg045 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr119 */
/* tdw bc30: seg016_0000 */
/* tprofw bc30: seg023_0B00 */
/* td bc30: ovr164 */
/* also at: 04A4 */
/* HELP.C: the Help window.

   TDHELP.TDH begins with the number of topics, and for each topic the length of its text. The texts follow. All numbers
   have the high byte first. A text begins with the number of the topic that is its next page, or 0. The rest is
   written in halves of bytes, the low one first: 1 to 14 is a character of frequentLetters[], 15 comes before the two halves of any
   other character, and 0 is nothing. THELP's own files are made alike, but there
   0 to 13 are the characters, and 14 repeats one.
   A link is written as ^, two bytes with the number of the topic, the text of the link, and ^ */
#include "MESSAGES.H"
#include "MOUSE.H"
#include "MENUS.H"
#include "HELP.H"
#include "STARTUP.H"
#include "TEXTS.H"

#ifdef TD286
/* match: this compiler places the variables by a sum over their names, and only names like these give the order that they have there */
#define keptHalfByte	half
#define trailLength	trailSize
#define endOfHistory	lastVisit
#define trailTopics	topicTrail
#define helpWindow	ourWindow
#define packedByte	twoLetters
#define markedLinkNumber	linkWithBar
#define topicBefore	startingTopic
#define restOfTopic	nextTopicPage
#define pageButtonsShown	shownButtons
#define shownLink	lastLinkShown
#define mouseOnLink	linkPointedAt
#define links		linksInWindow
#endif

char helpActive;

#define COLUMNS_SHOWN	49
#define LINES_SHOWN	15		/* the line below them has the buttons for the pages */
#define INDEX_TOPIC	1
#define HELP_TOPIC	2		/* "Help on help" */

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

static int topicBefore;			/* the one with which the window was opened */
static int shownLink;			/* the one that has the other colour now, or -1 */
static char pageButtonsShown;		/* PB_ */
#define PB_PREVIOUS	1
#define PB_NEXT		2
unsigned subjectCount;
readFile *helpFile;
static visit trailTopics[VISITS];
static char trailLength;
static char endOfHistory;			/* the last entry that was filled when we went back */
static char markedLinkNumber;		/* from 1 on; 0 when the topic has none */
static int restOfTopic;			/* a topic, or 0 */
static list *links;			/* of helpLink */
static window *helpWindow;
static char mouseOnLink;		/* the mouse was on a link */
static char packedByte;			/* the byte whose second half comes next */
static char brokenEnd[COLUMNS_SHOWN + 1];		/* the end of a line that was too long, for the next one */
static char keptHalfByte;

hint helpKeys[] = {
	{ f1Text, "Index", K_F1 },
	{ "\021\304\331", "Select", K_ENTER },
	{ "PgUp", "Previous page", K_PGUP },
	{ "Ctrl PgUp", "First page", K_CTRL_PGUP },
	{ "Esc", "Exit", K_ESC },
	{ 0 }
};
struct hints helpHints = { helpKeys, altKeys };
int helpId = INDEX_TOPIC;		/* the topic that F1 shows */
char helpLoaded = 0;			/* 1 when the table is in memory, -1 when not */
char atByte = 1;			/* the next half is the first of a byte */
char frequentLetters[13] = { -1, 'e', 't', 'r', 'o', 'i', 'n', 'a', 's', 'l', 'c', 'h', ' ' };	/* from number 1 on */
#define pushedBack	frequentLetters[0]	/* a character to read again, or -1 */
int carriedLink = 0;			/* the text in brokenEnd is a link to this topic */
char *buttonTexts[2] = { "PgUp", "PgDn" };
char buttonWidths[3] = { 4, 4, 9 };	/* for each value of pageButtonsShown */
windowType helpType = { 0, SET_DIALOG, WB_SINGLE };
#ifdef BC30
int far linkClicked(helpLink *l, place *at, int number);
#endif
int far helpButtons(window *w, int key);
int far helpKey(window *w, int key);
paneType helpPane = { 0, helpKey, 0, helpButtons };

/* ---- the topics that were shown */

/* go to TOPIC, and remember the one that shows */
static void near pascal rememberTopic(int topic)
{
	visit *v;

	if (helpId != topic) {
		if (trailLength < VISITS) {
			endOfHistory = trailLength;
			v = &trailTopics[trailLength++];
		} else {
			movmem(&trailTopics[1], &trailTopics[0], (VISITS - 1) * sizeof(visit));
			v = &trailTopics[VISITS - 1];
			v->link = markedLinkNumber;
		}
		v->topic = helpId;
		v->link = markedLinkNumber;
		helpId = topic;
	}
}

static void near previousTopic(void)
{
	visit *v;

	if (trailLength) {
		if (trailLength > endOfHistory && endOfHistory < VISITS - 1) {
			(v = &trailTopics[endOfHistory = trailLength])->topic = helpId;
			v->link = markedLinkNumber;
		}
		helpId = (v = &trailTopics[--trailLength])->topic;
		markedLinkNumber = v->link;
	} else
		markedLinkNumber = 0;
}

/* ---- links */

static void near forgetLinks(void)
{
	if (links) {
		disposeListAndItems(links);
		links = 0;
	}
}

static void near pascal addLink(int topic, int column, int row, int length)
{
	helpLink *l;

	l = newZeroed(sizeof(helpLink));
	if (l) {
		l->topic = topic;
		l->at.column = column;
		l->at.row = row;
		l->length = length;
		addItem(links, l);
	}
	if (!markedLinkNumber)
		markedLinkNumber = 1;
}

/* for forEach(): is AT, a place in the window, on the link? */
int far linkClicked(helpLink *l, place *at, int number)
{
	if (l->at.row - 1 == at->row && l->at.column <= at->column + 1 && l->at.column + l->length > at->column) {
		markedLinkNumber = number;
		mouseOnLink = 1;
		return 0;
	}
	mouseOnLink = 0;
	return 1;
}

/* ---- reading a topic */

static char near nextHalf(void)
{
	if (atByte) {
		atByte = 0;
		packedByte = nextByteFromFile(helpFile);
		return packedByte & 0xF;
	}
	atByte = 1;
	return packedByte >> 4 & 0xF;
}

static void near pascal readAgain(char c)
{
	pushedBack = c;
}

static char near nextCharacter(void)
{
	if (pushedBack != -1) {
		char c = pushedBack;

		pushedBack = -1;
		return c;
	}
	if ((keptHalfByte = nextHalf()) == 15) {
		keptHalfByte = nextHalf();
		return keptHalfByte |= nextHalf() << 4;
	}
	if (keptHalfByte == 0)
		return nextCharacter();
	return frequentLetters[keptHalfByte];
}

/* read the next line of the topic into LINE, and make its links; 0 at the end. A line that is too long is broken at a blank */
static int near pascal readHelpLine(char *line, int row)
{
	char *s = brokenEnd;
	int c;
	int length;
	int topic;
	int n = 0;

	line[n++] = ' ';
	while (*s) {
		line[n] = *s++;
		n++;
	}
	if (carriedLink) {
		addLink(carriedLink, 2, row + 1, n - 2);
		carriedLink = 0;
	}
	brokenEnd[0] = 0;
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
			line[n] = 0;
			return 1;
		case '\n':
		case '\r':
#ifdef BC30
			if ((c = nextCharacter()) != '\r' && c != '\n')
#else
			c = nextCharacter();
			if (c != '\r' && c != '\n')
#endif
				readAgain(c);
			line[n] = 0;
			return 1;
		case '^':
			topic = readIntegerFromFile(helpFile);
			if (topic) {
				int most = COLUMNS_SHOWN;

				s = line + n;
				length = 0;
				while ((c = nextCharacter()) != '^') {
					line[n] = c;
					n++;
					length++;
				}
				c = nextCharacter();
				if (c != ' ')
					most--;
				readAgain(c);
				if (n > most) {
					line[n] = 0;
					strcpy(brokenEnd, s);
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
			strcpy(brokenEnd, line + n + 1);
			line[n] = 0;
			return 1;
		}
#ifdef BC30
		continue;
#endif
	}
}

/* ---- showing it */

/* colour the links, and SELECTED, if it is not 0, in another way */
static void near pascal showLinks(window *w, int selected)
{
	int n;
	rectangle r;
	helpLink *l;

	if (selected) {
		for (n = 1; (l = listItem(links, n)) != 0; n++) {
			LAST(&r) = FIRST(&r) = WHOLE(l->at) + FIRST(&w->frame);
			r.right += l->length;
			colourPart(areaAt(w->image), &w->frame, &r, n == selected
				? w->colours->selectedText | w->colours->background2 : w->colours->selectedText | w->colours->background);
			if (w->colours->flat) {		/* no colours: arrows */
				place at;

				at.column = l->at.column - 2;
				at.row = l->at.row - 1;
				putCharacter(w, &at, n == selected ? 0xAF : ' ');
				at.column += l->length + 2;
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
	helpLink *l;
	int bestRow;

	bestRow = -1;
	bestColumn = -1;
	if (!markedLinkNumber || links->count == 1) {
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
	column = (l = listItem(links, markedLinkNumber))->at.column;
	row = (l = listItem(links, markedLinkNumber))->at.row;
	for (;;) {
		if ((markedLinkNumber -= up) == end) {
			markedLinkNumber = start;
			if (!way)
				way = up;
			else if (way == up && bestRow == -1)
				way = -way;
			else {
				markedLinkNumber = best;
				return;
			}
		}
		l = listItem(links, markedLinkNumber);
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
			best = markedLinkNumber;
		}
	}
}

/* where the text of helpId begins: the number of topics and their lengths come before all texts */
static long near topicPosition(void)
{
	long at = 0;
	int n;

	for (n = 0; n < helpId; n++)
		at += TOPIC_LENGTH(n);
	return at + subjectCount * 2 + 2;
}

static void near helpBeep(void)
{
	errorBeep();
}

/* which of the buttons PgUp and PgDn the topic has: PB_ */
static void near pascal findButtons(char *to)
{
	if (trailLength)
		*to = PB_PREVIOUS;
	else
		*to = 0;
	if (restOfTopic)
		*to += PB_NEXT;
}

/* show the topic helpId; 0 when there is none */
static int near pascal showTopic(window *w)
{
	char text[80];
	place at;
	int line;

	WHOLE(at) = 0;
	forgetLinks();
	if (TOPIC_LENGTH(helpId) == 0) {
		helpBeep();
		return 0;
	}
	links = newList(0);
	atByte = 1;
	w->attribute = w->colours->text | w->colours->background;
	clearInside(w);
	seekPosition(helpFile, topicPosition(), 0);
	restOfTopic = readIntegerFromFile(helpFile);
	for (line = 0; line < LINES_SHOWN; line++) {
#ifdef BC30
		if (readHelpLine(text, line)) {
			at.row = line;
			putText(w, &at, text);
		} else
			break;
#else
		if (!readHelpLine(text, line))
			break;
		at.row = line;
		putText(w, &at, text);
#endif
	}
	w->attribute = w->colours->frame | w->colours->background;
	fillLine(w, LINES_SHOWN, 0xCD);
	findButtons(&pageButtonsShown);
	if (pageButtonsShown) {
		int n = pageButtonsShown - 1;

		w->attribute = w->colours->symbol | w->colours->background;
		at.column = insideWidth(w) - buttonWidths[n] - 1;
		at.row = LINES_SHOWN;
		putText(w, &at, buttonTexts[n % 2]);
		if (pageButtonsShown == PB_PREVIOUS + PB_NEXT) {
			at.column += 5;
			putText(w, &at, buttonTexts[1]);
			at.column--;
			w->attribute = w->colours->selectedText | w->colours->background;
			putCharacter(w, &at, '/');
		}
		showLine(w, LINES_SHOWN);
	}
	return 1;
}

/* follow a link or go to the next page; back again when there is no such topic */
static void far goToTopic(int topic)
{
	rememberTopic(topic);
	shownLink = -1;
	markedLinkNumber = 0;
	while (!showTopic(helpWindow))
		previousTopic();
}

static void near pascal showSelected(window *w)
{
	if (markedLinkNumber != shownLink) {
		showLinks(w, markedLinkNumber);
		showWindow(w);
		shownLink = markedLinkNumber;
	}
}

/* ---- keys and the mouse */

/* the mouse was pressed in the frame: on one of the buttons for the pages? */
int far helpButtons(window *w, int key)
{
	rectangle r;
#if defined(BC30) && !defined(TD286)
	int page = 0;
	mouseEvent *e;
#else
	register mouseEvent *e;	/* match: register */
	int page = 0;
#endif

	e = lastMouseEvent();
	if (pageButtonsShown == 0 || !(key & K_MOUSE) || key & 0)	/* match: a mask that is 0 */
		return 0;
	waitForRelease();
	e = lastMouseEvent();
	FIRST(&r) = LAST(&r) = LAST(&w->frame) - 1;
	r.left -= pageButtonsShown == PB_PREVIOUS + PB_NEXT ? 9 : 4;
	if (isInside(&r, &e->at) && e->changed & ME_LEFT_UP)
		switch (pageButtonsShown) {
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
			break;
		}
	if (page) {
		keyToPane(w, page);
		showSelected(w);
	} else
		putBackEvent(e);
	return page;
}

/* 0 when the window is to be closed */
int far helpKey(window *w, int key)
{
	if (key & K_MOUSE) {
		place at;

		at.row = key & 0xFF;
		at.column = key >> 8 & 0x7F;
		forEach(links, (visitor)linkClicked, &at);
	} else
		switch (key) {
		case K_LEFT:
			if (markedLinkNumber) {
				if (markedLinkNumber > 1)
					markedLinkNumber--;
				else
					markedLinkNumber = links->count;
			} else
				shortBeep();
			break;
		case K_UP:
			otherLine(1);
			break;
		case K_RIGHT:
			if (markedLinkNumber) {
				if (markedLinkNumber < links->count)
					markedLinkNumber++;
				else
					markedLinkNumber = 1;
			} else
				shortBeep();
			break;
		case K_DOWN:
			otherLine(-1);
			break;
		case K_HOME:
			if (markedLinkNumber)
				markedLinkNumber = 1;
			else
				shortBeep();
			break;
		case K_END:
			if (markedLinkNumber)
				markedLinkNumber = links->count;
			else
				shortBeep();
			break;
		case K_PGUP:
			previousTopic();
			shownLink = -1;
			showTopic(w);
			break;
		case K_PGDN:
			if (restOfTopic)
				goToTopic(restOfTopic);
			else
				shortBeep();
			break;
		case K_CTRL_PGUP:
			shownLink = -1;
			helpId = topicBefore;
			trailLength = endOfHistory = markedLinkNumber = 0;
			showTopic(w);
			break;
		case K_CLICK:
			if (!mouseOnLink)
				break;
		case K_ENTER:
			if (markedLinkNumber)
				goToTopic(((helpLink *)listItem(links, markedLinkNumber))->topic);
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

/* Opens the Help window and stays in it until Esc. It works like a dialog: dialogWindow is the window that updateScreen() keeps in front */
void far pascal showHelp(int back)
{
	hintTable oldHints;
	place oldPlace;
	rectangle r;
	char hadCursor;
	window *oldDialog;

	shownLink = -1;
	if (helpLoaded == -1)
		openHelpFile();
	if (helpLoaded == -1) {
		if (!helpActive) {
			helpActive = 1;
			redrawOrShow();
			showMessage(&messages[NO_HELP_FILE], helpFileName);
			helpActive = 0;
		}
	} else if (helpActive) {			/* F1 in the Help window: the index */
		if (back)
			previousTopic();
		else {
			rememberTopic(INDEX_TOPIC);
			markedLinkNumber = 0;
		}
		showTopic(helpWindow);
		showLinks(helpWindow, markedLinkNumber);
		showWindow(helpWindow);
	} else {
		redrawOrShow();
		if (helpId == 0)
			helpBeep();
		else {
			centreRectangle(&r, 50, 15);
			if ((helpWindow = buildWindow(&r, &helpType)) != 0) {
				helpActive = 1;
				getPlace(&oldPlace);
				hadCursor = hideCursor();
				oldDialog = dialogWindow;
				dialogWindow = helpWindow;
				helpWindow->flags |= WF_CENTRED;
				setCurrentTitle(helpWindow, helpTitle);
				addCloseBox(helpWindow);
				addPane(helpWindow, 0, 0, &helpPane);
				showWindow(helpWindow);
				topicBefore = helpId;
				if (back)
					previousTopic();
				else
					trailLength = endOfHistory = markedLinkNumber = 0;
				if (!showTopic(helpWindow)) {
					disposeWindow(helpWindow);
					dialogWindow = oldDialog;
					helpActive = 0;
				} else {
					int key;

					oldHints = setHints(&helpHints);
#ifdef BC30
					for (;;) {
						showSelected(helpWindow);
						key = waitPaneKey(helpWindow);
						if (!helpKey(helpWindow, key)) {
							rememberTopic(-1);
							helpId = topicBefore;
							forgetLinks();
							disposeWindow(helpWindow);
							setHints(oldHints);
							placeCursor(&oldPlace);
							setCursorShown(hadCursor);
							dialogWindow = oldDialog;
							helpActive = 0;
							break;
						}
					}
#else
					do {
						showSelected(helpWindow);
						key = waitPaneKey(helpWindow);
					} while (helpKey(helpWindow, key));
					rememberTopic(-1);
					helpId = topicBefore;
					forgetLinks();
					disposeWindow(helpWindow);
					setHints(oldHints);
					placeCursor(&oldPlace);
					setCursorShown(hadCursor);
					dialogWindow = oldDialog;
					helpActive = 0;
#endif
				}
			}
		}
	}
}

/* ---- the Help menu */

int far helpIndexPage(void)
{
	int old = helpId;

	helpId = INDEX_TOPIC;
	showHelp(0);
	helpId = old;
}

int far previousHelpTopic(void)
{
	showHelp(1);
}

int far helpOnHelp(void)
{
	int old = helpId;

	helpId = HELP_TOPIC;
	showHelp(0);
	helpId = old;
}
