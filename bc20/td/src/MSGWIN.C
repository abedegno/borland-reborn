/* target: ovr187 */
/* opts: -mm -O -d -Y -Z */
/* MSGWIN.C: the "Windows messages" window. Its first pane has the targets: the windows and window procedures whose messages
   are watched. The second has the filters of the selected target: which messages, and whether they stop the program or only
   go to the log. The third pane is that log. MSGBREAK.C (seg046) sets the breakpoints and fills the log */
#include "B2.H"
#include "B3.H"
#include "E1.H"
#include "A4.H"
#include "C2.H"
#include "C3.H"
#include "C4.H"

#define K_INS		0x152
#define NO_SUCH_HANDLE	89		/* errors: "Invalid window handle" */

typedef struct {
	listPane *targets;		/* messageBreak */
	listPane *log;			/* messageRecord */
	listPane *filters;		/* messageChoice: those of the selected target */
} messagePanes;
#define TARGETS_PANE	1		/* the numbers of the panes */
#define LOG_PANE	2
#define FILTERS_PANE	3

list *messageBreaks;
static list *filterHistory;		/* names and numbers of messages that were typed */
static window *messagesWindow;
static list *watchedHistory;		/* procedures and handles that were typed */
list *messageLog;

extern char removeText[], deleteAllText[], okText[], cancelText[];

int far dropTarget(window *w);
int far removeOneFilter(window *w);
void far closeMessageWindow(window *w);
void far createMessagePanes(window *w);
int far enterTargetWindow(window *w);
int far enterFilterMessages(window *w);
int far useForTargets(window *w, int key);
int far noTargetClicked(window *w, int row, int line);
int far useFiltersList(window *w, int key);
int far clearFilters(window *w);
void far updateFilters(window *w, int what);
void far showTargetLines(window *w, int what);
void far displayLog(window *w, int what);
int far wipeMessages(window *w);
int far markTargets(window *w, int what);
int far highlightLog(window *w, int what);
int far markFiltersBar(window *w, int what);

/* the names of the classes, MC_ */
static char mouseText[] = "Mouse", windowText[] = "Window", inputText[] = "Input", systemText[] = "System";
static char startText[] = "Initialization", clipboardText[] = "Clipboard", ddeText[] = "DDE", nonClientText[] = "Non-client";
static char otherText[] = "Other";
static char *classNames[] = { mouseText, windowText, inputText, systemText, startText, clipboardText, ddeText, nonClientText,
	otherText };

extern menuItem targetItems[], logItems[], filterItems[];
static menu targetsMenu = { targetItems, 0, 0, 0, ML_BAR, 'A' - '@' };
static menuItem targetItems[] = {
	{ "Add", 'A', enterTargetWindow, 0, MF_ASKS, 610, 0, 0, MI_CLOSES, HT_MESSAGES_ADD_WINDOW },
	{ removeText, 'R', dropTarget, 0, 0, 611, 0, 0, MI_CLOSES, HT_MESSAGES_REMOVE_WINDOW },
	{ deleteAllText, 'D', forgetEveryTarget, 0, 0, 612, 0, 0, MI_CLOSES, HT_MESSAGES_DELETE_WINDOWS },
	{ 0 }
};
static menu logMenu = { logItems, 0, 0, 0, ML_BAR, 0 };
static menuItem logItems[] = {
	{ "Send to log window  On", 'S', (menuCommand)toggleMessageLog, messageLogText, 0, 629, 0, 0, MI_SETTING, HT_MESSAGES_TO_LOG },
	{ "Erase log", 'E', wipeMessages, 0, 0, 613, 0, 0, MI_CLOSES, HT_MESSAGES_ERASE_LOG },
	{ 0 }
};
static menu filtersMenu = { filterItems, 0, 0, 0, ML_BAR, 'A' - '@' };
static menuItem filterItems[] = {
	{ "Add", 'A', enterFilterMessages, 0, MF_ASKS, 614, 0, 0, MI_CLOSES, HT_MESSAGES_ADD },
	{ removeText, 'R', removeOneFilter, 0, 0, 616, 0, 0, MI_CLOSES, HT_MESSAGES_REMOVE },
	{ deleteAllText, 'D', clearFilters, 0, 0, 617, 0, 0, MI_CLOSES, HT_MESSAGES_DELETE_ALL },
	{ 0 }
};
static paneType filtersPane = { updateFilters, useFiltersList, 0, markFiltersBar, (void *)&filtersMenu, 618 };
static paneType logPane = { displayLog, useMessagesLog, 0, highlightLog, (void *)&logMenu, 619 };
static paneType targetsPane = { showTargetLines, useForTargets, noTargetClicked, markTargets, (void *)&targetsMenu, 620 };
static place leastMessages = { 30, 7 }, messagesSize = { 55, 9 };
static windowType messagesType = { &leastMessages, 5, WB_SINGLE, createMessagePanes, closeMessageWindow, W_MESSAGES,
	sizeof(messagePanes) };

/* the line of the selected filter */
static int far filterLine(register window *w)
{
	return ((messagePanes *)w->data)->filters->line;
}

/* the line of the selected target, or 0 when there is none */
static int far targetLine(void)
{
	return listCount(messageBreaks) == 0 ? 0 : ((messagePanes *)messagesWindow->data)->targets->line;
}

/* the filters of the selected target, or 0 */
static list * far targetFilters(void)
{
	register int line;

	return (line = targetLine()) > 0 ? ((messageBreak *)listItem(messageBreaks, line))->choices : 0;
}

/* another target was selected */
static void far targetChanged(register window *w)
{
	updateFilters(w, SL_ALL);
	selectPane(w, TARGETS_PANE);
}

void far showTargetLines(window *w, int what)
{
	register messagePanes *panes = w->data;

	selectPane(w, TARGETS_PANE);
	if (what == SL_PLAIN)
		panes->targets->marked = panes->targets->line;	/* it stays coloured while another pane is used */
	else if (what == SL_SELECTED)
		panes->targets->marked = 0;
	showList(w, panes->targets, what);
}

static void far targetsChanged(register window *w)
{
	if (w) {
		updateFilters(w, SL_ALL);
		showTargetLines(w, SL_ALL);
		showTargetLines(w, SL_SELECTED);
	}
}

int far dropTarget(register window *w)
{
	register int line;

	if ((line = targetLine()) > 0) {
		disposeListAndItems(targetFilters());
		removeRange(messageBreaks, line, 1, 1);
		targetsChanged(w);
	}
	return 0;
}

int far useForTargets(register window *w, int key)
{
	int result;
	messagePanes *panes = w->data;

	result = 1;
	if (isDeleteKey(key))
		dropTarget(w);
	else
		result = listKey(w, panes->targets, key);
	targetChanged(w);
	listKey(w, panes->targets, K_INS);		/* a key that does nothing */
	return result;
}

int far markTargets(register window *w, int what)
{
	int result;
	messagePanes *panes = w->data;

	result = markList(w, panes->targets, what, 0);
	targetChanged(w);
	return result;
}

/* the first pane's function for a click on a line that is selected already: there is nothing to do */
int far noTargetClicked(window *w, int row, int line)
{
	return 1;
}

int far useMessagesLog(register window *w, int key)
{
	messagePanes *panes = w->data;

	return listKey(w, panes->log, key);
}

void far displayLog(register window *w, int what)
{
	messagePanes *panes = w->data;

	selectPane(w, LOG_PANE);
	showList(w, panes->log, what);
}

int far highlightLog(register window *w, int what)
{
	messagePanes *panes = w->data;

	return markList(w, panes->log, what, 0);
}

static void far filtersChanged(register window *w)
{
	updateFilters(w, SL_ALL);
	updateFilters(w, SL_SELECTED);
	markLine(w, PM_SHOW);
}

int far removeOneFilter(register window *w)
{
	removeRange(targetFilters(), filterLine(w), 1, 1);
	filtersChanged(w);
	return 0;
}

int far useFiltersList(register window *w, int key)
{
	messagePanes *panes = w->data;
	int result = 1;

	if (isDeleteKey(key))
		removeOneFilter(w);
	else
		result = listKey(w, panes->filters, key);
	return result;
}

/* shows the filters of the target that is selected now. A target without any gets all messages */
void far updateFilters(register window *w, int what)
{
	messagePanes *panes = w->data;

	panes->filters->from.items.lines = targetFilters();
	selectPane(w, FILTERS_PANE);
	if (listCount(targetFilters()) == 0 && listCount(messageBreaks) > 0) {
		int at;				/* match: a place, as in createMessagePanes() */

		at = 0;
		clearInside(w);
		putText(w, (place *)&at, "Log all messages");
		showLines(w);
		if (what == SL_SELECTED || what == SL_PLAIN) {
			(void)0;			/* match: both tests jump to the goto */
			goto show;
		}
		return;
	}
	(void)0;				/* match: keeps the jump over it */
show:	showList(w, panes->filters, what);
}

int far markFiltersBar(register window *w, int what)
{
	messagePanes *panes = w->data;

	return markList(w, panes->filters, what, 0);
}

/* the lines of the three panes */
void far putTargetText(register char *to, register messageBreak *m)
{
	char name[82];

	symbolicAddress(&m->at, name, NAME_ANY);
	if (m->window)
		sprintf(to, "Handle %4.4x (%s)", m->window, name);
	else
		sprintf(to, "Windowproc %s", name);
}

void far messageLine(register char *to, register messageRecord *m)
{
	char name[40];

	messageName(name, m->message);
	sprintf(to, "Hwnd:%4.4x wParam:%4.4x lParam:%8.8lx (%4.4x) %s", m->window, m->wParam, m->lParam, m->message, name);
}

void far describeTheFilter(char *to, register messageChoice *c)
{
	char name[40];
	register char *end;

	strcpy(to, c->breaks ? "Break on" : "Log");
	end = to + strlen(to);
	if (c->all)
		sprintf(end, " all messages");
	else if (c->byClass)
		sprintf(end, " class %s", classNames[c->class]);
	else {
		messageName(name, c->message);
		sprintf(end, " message %s", name);
	}
}

void far closeMessageWindow(register window *w)
{
	register messagePanes *panes;

	if (w && (panes = w->data) != 0) {
		dispose(panes->targets);
		dispose(panes->log);
		dispose(panes->filters);
	}
}

void far createMessagePanes(register window *w)
{
	int size;			/* match: a place that is set as one int: the column is the low byte */

	size = 4 << 8;
	addPane(w, 1, (place *)&size, &logPane);
	size = insideWidth(w) / 2;
	addPane(w, 1, (place *)&size, &filtersPane);
	addPane(w, 0, 0, &targetsPane);
}

/* 0 when there is no memory for it. The breakpoints and the log stay when the window is closed */
int far pascal openMessagesWindowSized(place *size)
{
	rectangle frame;
	place *wanted;
	register window *w;
	register messagePanes *panes;

	if (debugsWindows() && !showKind(W_MESSAGES)) {
		wanted = size ? size : &messagesSize;
		placeAtCursor(&frame, wanted);
		if ((messagesWindow = w = buildWindow(&frame, &messagesType)) != 0) {
			if (!messageBreaks) {
				messageBreaks = newList(0);
				messageLog = newList(0);
			}
			redraw = 1;
			panes = w->data;
			panes->targets = newListPane((lineFormatter)putTargetText, messageBreaks, LP_LIST);
			panes->log = newListPane((lineFormatter)messageLine, messageLog, LP_LIST);
			panes->filters = newListPane((lineFormatter)describeTheFilter, 0, LP_LIST);
			if (!panes->targets || !panes->log || !panes->filters)
				return noRoomForWindow(w);
			setCurrentTitle(w, "Windows messages");
			addWindow(w);
			changePane(w, TARGETS_PANE);
		} else
			return 0;
	}
	return 1;
}

int far openMessagesWindow(void)
{
	return openMessagesWindowSized(0);
}

/* 0 when they are the same */
int far isOtherFilter(register messageChoice *a, register messageChoice *b)
{
	return memcmp(a, b, sizeof(messageChoice));
}

/* ---- the dialog of a filter */
extern dialogItem filterDialogItems[];
static dialog filterDialog = { { 0, 0 }, { 42, 16 }, 1, 0, 12, "Set message filter", filterDialogItems };
static dialogItem filterDialogItems[] = {
	{ DI_TEXT, { 1, 0 }, { 20, 11 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Message class" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "All messages", 'A', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, mouseText, 'M', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, windowText, 'W', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, inputText, 'n', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, systemText, 'S', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, startText, 'I', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, clipboardText, 'C', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, ddeText, 'D', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, nonClientText, 'o', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, otherText, 't', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Single message", 'g', { 0 }, 627, HT_MESSAGES_CLASS },
	{ DI_INPUT, { 2, 13 }, { 20, 1 }, DF_STOP | DF_GROUP, "Single message name", 'e', { &filterHistory }, 626, HT_MESSAGES_NAME },
	{ DI_TEXT, { 27, 12 }, { 10, 2 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Action" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Break", 'B', { 0 }, 615, HT_MESSAGES_ACTION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Log", 'L', { 0 }, 615, HT_MESSAGES_ACTION },
	{ DI_BUTTON, { 29, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, 33, 226 },
	{ DI_BUTTON, { 29, 3 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, 34, 227 },
	{ DI_BUTTON, { 29, 5 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 628, 228 },
	{ DI_END }
};
#define ITEM_ALL	1		/* behind it the classes, in the order of MC_ */
#define ITEM_NON_CLIENT	9
#define ITEM_SINGLE	11
#define ITEM_MESSAGE	12
#define ITEM_BREAK	14
#define ITEM_FILTER_OK	16
#define GO_TO(item)	((item) + 1)	/* an answer of the handler: stay open, and go to that item */
/* the radio buttons from ITEM_ALL on */
#define CHOSE_ALL	0
#define CHOSE_SINGLE	(ITEM_SINGLE - ITEM_ALL)
/* those from ITEM_BREAK on */
#define CHOSE_LOG	1
#define EVERY_CLASS	((char)-1)

/* FILTERS: of the selected target.
   bug: with "Other" the name of the message can still be typed; the test should go to ITEM_SINGLE - 1.
   bug: the text is only disposed of when it is not a name (readNumber() does it), and the filter is not when the list has it already */
int far handleFilterDialog(register dialog *d, int item, int event, list **filters)
{
	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_ALL, CHOSE_SINGLE);
		selectRadioButton(d, ITEM_BREAK, CHOSE_LOG);
		refreshItem(d, ITEM_MESSAGE);
		return 1;
	case DE_CHANGED:
		if (item == ITEM_SINGLE)
			refreshItem(d, ITEM_MESSAGE);
		else if (item >= ITEM_ALL && item <= ITEM_NON_CLIENT)
			setItemOff(d, ITEM_MESSAGE);
		break;
	case DE_DONE:
		if (item == ITEM_FILTER_OK) {
			char byClass;
			char class;
			int message;
			char *text;
			long number;
			register messageChoice *c;

			byClass = 0;
			message = 0;
			if ((class = whichIsOn(d, ITEM_ALL)) == CHOSE_SINGLE) {
				text = itemText(d, ITEM_MESSAGE);
				if ((message = findNumberNamed(text)) == -1) {
					if (!readNumber(text, (unsigned long *)&number))
						return GO_TO(ITEM_MESSAGE);
					message = number;
				}
			} else if (class == CHOSE_ALL)
				class = EVERY_CLASS;
			else {
				byClass++;
				class--;
			}
			c = newZeroed(sizeof(messageChoice));
			c->byClass = byClass;
			if (class == EVERY_CLASS)
				c->all = 1;
			c->breaks = 1 - whichIsOn(d, ITEM_BREAK);
			c->class = class;
			c->message = message;
			if (forEach(*filters, (visitor)isOtherFilter, c))
				addItem(*filters, c);
		}
	}
	return 0;
}

int far enterFilterMessages(register window *w)
{
	list *filters;
	register int done;

	if (!targetLine())
		return 0;
	filters = targetFilters();
	done = runDialogBox(&filterDialog, (dialogHandler)handleFilterDialog, &filters);
	filtersChanged(w);
	return done;
}

int far clearFilters(register window *w)
{
	disposeItems(targetFilters());
	filtersChanged(w);
	return 0;
}

int far wipeMessages(register window *w)
{
	disposeItems(messageLog);
	displayLog(w, SL_ALL);
	displayLog(w, SL_SELECTED);
	return 0;
}

/* ---- the dialog of a target */
extern dialogItem targetDialogItems[];
static dialog targetDialog = { { 0, 0 }, { 39, 8 }, 1, 0, 0, "Add window or handle to watch", targetDialogItems };
static dialogItem targetDialogItems[] = {
	{ DI_INPUT, { 2, 1 }, { 20, 1 }, DF_STOP | DF_GROUP, "Window identifier", 'W', { &watchedHistory }, 622, HT_MESSAGES_IDENTIFIER },
	{ DI_TEXT, { 1, 4 }, { 20, 2 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Identify by" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Window proc", 'p', { 0 }, 623, HT_MESSAGES_SPECIFY_BY },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Handle", 'H', { 0 }, 623, HT_MESSAGES_SPECIFY_BY },
	{ DI_BUTTON, { 29, 2 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, 33, 226 },
	{ DI_BUTTON, { 29, 4 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, 34, 227 },
	{ DI_BUTTON, { 29, 6 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 624, 228 },
	{ DI_END }
};
#define ITEM_TARGET	0
#define ITEM_PROCEDURE	2
#define ITEM_HANDLE	3
#define ITEM_TARGET_OK	4

int far targetWindowDialog(dialog *d, int item, int event)
{
	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_PROCEDURE, 0);
		return 1;
	case DE_DONE:
		if (item == ITEM_TARGET_OK) {
			address at;
			char *text;
			register messageBreak *m;
			register int handle;

			text = itemText(d, ITEM_TARGET);
			handle = 0;
			switch (whichIsOn(d, ITEM_PROCEDURE) + ITEM_PROCEDURE) {
			case ITEM_PROCEDURE:
				if (!evaluateAddress(text, &at, programCs))
					return GO_TO(ITEM_TARGET);
				break;
			case ITEM_HANDLE:
				if (!readNumber(text, (unsigned long *)&at))
					return GO_TO(ITEM_TARGET);
				handle = at.offset;
				windowProcedure(handle, &at);
				if (at.segment == 0) {
					showMessage(&errors[NO_SUCH_HANDLE]);
					return GO_TO(ITEM_TARGET);
				}
			}
			m = newZeroed(sizeof(messageBreak));
			m->choices = newList(0);
			m->window = handle;
			m->at = at;
			addItem(messageBreaks, m);
		}
	}
	return 0;
}

int far enterTargetWindow(register window *w)
{
	listPane *targets;
	int done;

	targets = ((messagePanes *)w->data)->targets;
	if ((done = runDialogBox(&targetDialog, (dialogHandler)targetWindowDialog, 0)) != 0)
		markOneLine(targets, listCount(messageBreaks));
	targetsChanged(w);
	return done;
}

int far freeFilters(register messageBreak *m)
{
	disposeListAndItems(m->choices);
	return 1;
}

int far forgetEveryTarget(register window *w)
{
	forEach(messageBreaks, (visitor)freeFilters, 0);
	disposeItems(messageBreaks);
	targetsChanged(w);
	return 0;
}
