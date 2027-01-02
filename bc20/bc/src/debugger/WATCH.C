/* target: ovr185 */
/* opts: -mm -p -Y -O -Z -d -y -rd */
/* in 3.0: 59 at 0367 */
/* WATCH.C: the Watch window: the expressions that the user watches and their values.

   A watch is known by its number, from 1 on. The last line is always an empty text: there a new expression goes. The texts lie
   one behind another in one block, and a second block has the offset of each. A project keeps both (PROJFILE.C) */
#include "NAMES30.H"
#include "RTL.H"
#include "HEAP.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "KEYS.H"
#include "SCREEN.H"
#include "IDEWIN.H"
#include "LISTKEY.H"
#include "MENUS.H"
#include "MENUCMDS.H"
#include "IDEMAIN.H"
#include "IDEMEM.H"
#include "NOTICE.H"
#include "TEXTS.H"
#include "HELPNUMS.H"
#include "DIALOGS.H"
#include "DEBUGGER.H"
#include "INSPITEM.H"
#include "WATCH.H"
#include "VERSION.H"

#define EXPRESSION	256			/* the most characters of an expression, with the 0 */
#define WATCH_LINE	(2 * EXPRESSION + 2)	/* expression, ": ", value */

extern char far hintWatchExpression[], far hintWatchNewExpression[];	/* HINTTEXT.C */

int watchesActive = 0;		/* the window has the keyboard */
int firstWatch = 1;		/* the line at the top of the window */
int watchWidth = 160;		/* how far the window scrolls to the right */

unsigned watchTextsUsed;	/* bytes of watchBlock */
int chosenWatch;		/* the one with the bar */
int lastWatch;			/* the empty one; so also how many lines there are */
unsigned watchBlock, watchIndex;	/* handles */
int watchLines, viewWidth;	/* the size of the window */
int firstColumn;		/* the characters scrolled out on the left */
char *chosenWatchLine;		/* the line with the bar as text, in a variable of the function that is at work */

/* puts TEXT in front of the current watch, which stays the current one */
static void near insertWatch(REGISTER_20 char *text)
{
	char far *to;
	int far *start;
	REGISTER_101 int at;
	register int i;

	resizeHandle(watchBlock, watchTextsUsed + STRING_LENGTH(text) + 1);
	to = handleAddress(watchBlock) + watchTextsUsed;
	STRING_COPY(to, text);
	at = watchTextsUsed;
	watchTextsUsed += STRING_LENGTH(to) + 1;
	++lastWatch;
	resizeHandle(watchIndex, lastWatch * sizeof(int));
	start = (int far *)handleAddress(watchIndex) + (lastWatch - 1);
	for (i = lastWatch; i-- != chosenWatch; --start) *start = start[-1];
	*start = at;
	++chosenWatch;
}

/* at the start of the IDE: only the empty line. Always 1 */
int initWatches(void)
{
	watchBlock = allocHandle(0);
	watchIndex = allocHandle(0);
	++chosenWatch;
	insertWatch("");
	--chosenWatch;
	unlockHandle(watchBlock);
	unlockHandle(watchIndex);
	return 1;
}

/* where the expression of watch NUMBER lies; holds until the blocks move */
static char far *near watchText(int number)
{
	int at;

	at = *((int far *)handleAddress(watchIndex) + (number - 1));
	return handleAddress(watchBlock) + at;
}

/* copies the expression of watch NUMBER to TO */
void readWatch(char far *to, int number)
{
	STRING_COPY(to, watchText(number));
}

/* the line of a watch: expression and value. The evaluator must be open */
static void near makeLine(REGISTER_20 unsigned number, register char *line)
{
	int isChangeable;
	textPlace from;
	char value[EXPRESSION];

	RTL_MEMSET(&from, 0, sizeof from);
	if (number >= lastWatch) *line = 0;
	else {
		readWatch(line, number);
		expressionAsText(line, value, &isChangeable, 0, from, 0);
		leaveProgram();
		joinText(line, ": ");
		joinText(line, value);
	}
}

/* paints watch LINE in its place in the window, when there is a Watch window. The line with the bar is taken from chosenWatchLine,
   any other is evaluated here. COLOUR: PLAIN, SELECTED or SELECTED_ACTIVE; the bar on the only, empty line is shown plain */
void showOneWatch(register int line, int colour)
{
	char buffer[WATCH_LINE];
	register char *text;

	text = buffer;
	if (kindIsOpen(WATCH_WINDOW)) {
		if (line == chosenWatch) copyText(text, chosenWatchLine);
		else makeLine(line, text);
		windowColours = windowKinds[WATCH_WINDOW].colours;
		paintEntryLine(text, line - firstWatch + 1, colour == SELECTED && lastWatch == 1 ? PLAIN : colour, viewWidth, &firstColumn);
	}
}

/* all lines; the window's page is in use */
void drawWatchLines(struct window near *w)
{
	char line[WATCH_LINE];

	if (!watchesActive) chosenWatchLine = line;
	if (!openEvaluator()) {
		makeLine(chosenWatch, chosenWatchLine);
		redrawLines(WATCH_WINDOW, lastWatch, chosenWatch, watchesActive, &firstWatch, &watchLines, &viewWidth, &firstColumn, 0);
		closeEvaluator();
	}
}

/* draws the lines of the Watch window again, when there is one */
void redrawWatches(void)
{
	register struct window near *w;

	if ((w = topOfKind(WATCH_WINDOW)) != NO_WINDOW) {
		usePage(PAGE_OF(w));
		drawWatchLines(w);
	}
}

/* the dialog in which the user writes an expression into TEXT. REPLACED: the size of the one that goes away. -1: he gave up */
static int near askExpression(char far *title, REGISTER_20 char *text, unsigned replaced)
{
	REGISTER_101 unsigned room;
	register int length;

	room = 0xFFFF - watchTextsUsed + replaced;
	for (;;) {
		((dialog far *)farAddress(&watchDialog))->window.title = title;
		((inputField far *)farAddress(&watchExpressionField))->text = text;
		((inputField far *)farAddress(&watchExpressionField))->size = EXPRESSION - 1;
		if (showDialog(&watchDialog) == -1) return -1;
		if ((length = textLength(text)) == 0) return -1;
		if (length >= room || HEAP_SPACE_BELOW_LIMIT() < (unsigned long)(length + 3)) {
			showFatal(noRoomForWatch, 0);
			continue;
		}
		return 0;
	}
}

/* removes the current watch */
static void near removeWatch(void)
{
	REGISTER_20 int size;
	REGISTER_101 unsigned at;
	char far *text;
	unsigned far *start;
	register int i;

	text = watchText(chosenWatch);
	size = STRING_LENGTH(text) + 1;
	watchTextsUsed -= size;
	at = (unsigned)text;
	if (watchTextsUsed - at > 0) RTL_MEMMOVE(text, text + size, watchTextsUsed - at);
	start = (unsigned far *)handleAddress(watchIndex);
	for (i = 1; i != lastWatch; ++i, ++start) {
		if (i >= chosenWatch) *start = start[1];
		if (*start > at) *start -= size;
	}
	if (--lastWatch < chosenWatch) chosenWatch = lastWatch ? lastWatch : 1;
	if (firstWatch > 1 && firstWatch > lastWatch) --firstWatch;
	resizeHandle(watchBlock, watchTextsUsed);
	resizeHandle(watchIndex, lastWatch * sizeof(int));
}

/* Add Watch: asks for an expression and puts it in front of the current watch; opens the Watch window when there is none.
   WITHWORD: the dialog begins with the word at the cursor */
int enterWatchExpression(int withWord)
{
	char text[EXPRESSION];

	text[0] = 0;
	if (withWord) takeWordAtCursor(text, sizeof text);
	((inputField far *)farAddress(&watchExpressionField))->head.help = HC_WATCH_EXPRESSION;
	((inputField far *)farAddress(&watchExpressionField))->head.hint = hintWatchExpression;
	((button far *)farAddress(&watchHelp))->head.help = HC_WATCH_HELP;
	if (askExpression(addWatchTitle, text, 0) < 0) return DONE;
	insertWatch(text);
	if (topOfKind(WATCH_WINDOW) == NO_WINDOW) makeNewWindow(WATCH_WINDOW);
	redrawWatches();
	return DONE;
}

int commandAddWatch(void)
{
	return enterWatchExpression(1);
}

/* removes the watch with the bar; the empty line stays */
int commandDeleteWatch(void)
{
	closeMenus(-1);
	if (chosenWatch < lastWatch) removeWatch();
	redrawWatches();
#ifdef BC30
	if (activeWindow != NO_WINDOW && topOfKind(WATCH_WINDOW) == activeWindow)
#else
	if (topOfKind(WATCH_WINDOW) == activeWindow)
#endif
		changeSliderDown(activeWindow, partAt(1, lastWatch, chosenWatch));
	return DONE;
}

/* shows watch LINE in COLOUR, with the window scrolled back to the first column */
static void near paintFromLeft(int line, int colour)
{
	firstColumn = 0;
	if (!openEvaluator()) {
		showOneWatch(line, colour);
		closeEvaluator();
	}
}

/* shows the bar; scrolls when its line is not in the window */
static void near showSelected(void)
{
	if (chosenWatch < firstWatch) redrawWatches();
	else if (firstWatch + watchLines <= chosenWatch) redrawWatches();
	else if (!openEvaluator()) {
		makeLine(chosenWatch, chosenWatchLine);
		showOneWatch(chosenWatch, watchesActive ? SELECTED_ACTIVE : SELECTED);
		closeEvaluator();
	}
}

/* Edit Watch: the user changes the expression with the bar. On the empty line this adds a watch */
int commandEditWatch(void)
{
	char text[WATCH_LINE];

	if (!watchesActive) chosenWatchLine = text;
	readWatch(text, chosenWatch);
	((inputField far *)farAddress(&watchExpressionField))->head.help = HC_WATCH_NEW_EXPRESSION;
	((inputField far *)farAddress(&watchExpressionField))->head.hint = hintWatchNewExpression;
	((button far *)farAddress(&watchHelp))->head.help = HC_EDIT_WATCH_HELP;
	if (askExpression(editWatchTitle, text, chosenWatch < lastWatch ? textLength(text) + 1 : 0) < 0) return DONE;
	if (chosenWatch < lastWatch) removeWatch();
	insertWatch(text);
	--chosenWatch;
	redrawWatches();
	return DONE;
}

/* the window gets the keyboard, or loses it. Not 0: the program's memory cannot be read now */
static int near activate(int active)
{
	register int failed;

	firstColumn = 0;
	watchesActive = active;
	if (watchesActive) failed = openEvaluator();
	else {
		closeEvaluator();
		failed = 0;
	}
	if (failed) showSelected();
	return failed;
}

/* the window has the keyboard until the user leaves it; returns the key that did it */
int visitWatches(void)
{
	int oldFirst, oldColumn, first;
	char line[WATCH_LINE];
	register int key, oldWatch;

	key = DONE;
	first = 1;
	chosenWatchLine = line;
	oldWatch = chosenWatch;
	oldFirst = firstWatch;
	oldColumn = firstColumn;
	if (!activate(1)) {
		setCursor(cursorShape(CURSOR_HIDDEN));
		redrawWatches();
		do {
			statusText = watchStatus;
			helpNumber = HC_WATCH_WINDOW;
			if ((key = listKey(lastWatch, watchLines, viewWidth, &firstColumn, &chosenWatch, &firstWatch, watchWidth, 3, 0, first)) < -1) break;
			first = 0;
			if (firstWatch != oldFirst) redrawWatches();
			else if (chosenWatch != oldWatch) {
				paintFromLeft(oldWatch, PLAIN);
				showSelected();
			}
			if (oldColumn != firstColumn) {
				showOneWatch(chosenWatch, SELECTED_ACTIVE);
				changeAcrossSlider(activeWindow, partAt(0, watchWidth, firstColumn));
			}
			oldFirst = firstWatch;
			oldWatch = chosenWatch;
			oldColumn = firstColumn;
			switch (key) {
			case ENTER:
				key = commandEditWatch();
				break;
			case INSERT_KEY:
			case CTRL_N:
				key = commandAddWatch();
				break;
			case DELETE_KEY:
			case CTRL_Y:
				commandDeleteWatch();
				break;
			}
		} while (key >= -1);
		activate(0);
	}
	paintFromLeft(chosenWatch, SELECTED);
	return key;
}

/* Remove All Watches */
int commandRemoveWatches(void)
{
	chosenWatch = 1;
	while (lastWatch > 1) removeWatch();
	redrawWatches();
	return DONE;
}
