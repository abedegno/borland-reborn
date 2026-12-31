/* target: seg046 */
/* also target: ovr187 */
/* tdw: seg036_0000 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg046_0000 */
/* td bc30: seg047 ovr197 */
/* MSGWIN.C: the "Windows messages" window. Its first pane has the targets: the windows and window procedures whose messages
   are watched. The second has the filters of the selected target: which messages, and whether they stop the program or only
   go to the log. The third pane is that log. The second part sets the breakpoints and fills the log; it is resident, for it works
   while the program runs. That both are one source is shown by TDW.EXE, where the second part calls the first as its own file */
#include "HINTTEXT.H"
#include "ASK.H"
#include "PROGRAM.H"
#include "SYMBOLS.H"
#include "WINPROG.H"
#include "MSGWIN.H"
#include "BREAKS.H"
#include "LOGWIN.H"
#include "CONFIG.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef BC30
#include <dos.h>
#include "FILES.H"
#include "SYMLOAD.H"
#include "LOADPROG.H"
#include "EXPR.H"
#endif

/* where the arguments of a window procedure are when it starts: above its far return address */
#define ARG_LPARAM	4
#define ARG_MESSAGE	10
#define ARG_WINDOW	12

/* errors: "Invalid window handle" */
#if defined(TDW) && defined(BC30)
#define NO_SUCH_HANDLE	83
#elif defined(TDW) || defined(BC30)
#define NO_SUCH_HANDLE	86
#else
#define NO_SUCH_HANDLE	89
#endif

typedef struct {
	listPane *targets;		/* messageBreak */
	listPane *log;			/* messageRecord */
	listPane *filters;		/* messageChoice: those of the selected target */
} messagePanes;
#ifdef BC30
#define OWL_HOOK				/* this debugger can take the messages from the ObjectWindows Library */
typedef struct {			/* a message that has come */
	char result;			/* 1 to stop, -1 to go on, or 0: it is none of ours. -2: owlHook() has stopped, go on */
	int message;
	int window;
	long lParam;
	int wParam;
	address procedure;		/* owlHook() alone gives these three */
} arrival;
#endif
#define TARGETS_PANE	1		/* the numbers of the panes */
#define FILTERS_PANE	3

/* a key that does nothing in the list of the targets */
#ifdef OWL_HOOK
#define DOES_NOTHING	K_COPY
#else
#define DOES_NOTHING	K_INS
#endif

static list *messageBreaks;
#ifdef OWL_HOOK				/* match: the order in memory */
static list *messageLog;
static window *messagesWindow;
static list *filterHistory;		/* names and numbers of messages that were typed */
static list *watchedHistory;		/* procedures and handles that were typed */
#else
static list *filterHistory;		/* names and numbers of messages that were typed */
static window *messagesWindow;
static list *watchedHistory;		/* procedures and handles that were typed */
static list *messageLog;
#endif
#ifdef OWL_HOOK
static address argumentAt;		/* where owlHook() has an argument */
static address handlerAt;		/* the function that gets the message next: the program stops there */
#endif

#ifdef OWL_HOOK				/* match: the order of the overlay's entries */
void far updateFilters(window *w, int what);
int far enterTargetWindow(window *w);
int far dropTarget(window *w);
int far forgetEveryTarget(window *w);		/* no window is watched any more. W: to draw it again, or 0 */
int far wipeMessages(window *w);
int far enterFilterMessages(window *w);
int far removeOneFilter(window *w);
int far clearFilters(window *w);
void far showTargetLines(window *w, int what);
int far useForTargets(window *w, int key);
int far markTargets(window *w, int what);
int far useMessagesLog(window *w, int key);		/* a key for the pane of the log */
void far displayLog(window *w, int what);
int far highlightLog(window *w, int what);
int far useFiltersList(window *w, int key);
int far markFiltersBar(window *w, int what);
void far putTargetText(char *to, messageBreak *m);
void far messageLine(char *to, messageRecord *m);
int far countTheFilters(window *w);
char * far describeTheFilter(int n, window *w);
void far closeMessageWindow(window *w);
void far createMessagePanes(window *w);
#else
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
#endif

/* the names of the classes, MC_ */
char logsMessages = 0;
#ifdef OWL_HOOK
static char owlHooked = 0;		/* the messages come from owlHook(); the window procedures have no INT3 */
static char stopsInOwl = 0;		/* a temporary breakpoint at handlerAt is on its way */
#endif
static char mouseText[] = "Mouse", windowText[] = "Window", inputText[] = "Input", systemText[] = "System";
static char startText[] = "Initialization", clipboardText[] = "Clipboard", ddeText[] = "DDE", nonClientText[] = "Non-client";
static char otherText[] = "Other";
static char *classNames[] = { mouseText, windowText, inputText, systemText, startText, clipboardText, ddeText, nonClientText,
	otherText };

extern menuItem MENU_FAR targetItems[], MENU_FAR logItems[], MENU_FAR filterItems[];
static menu MENU_FAR targetsMenu = { targetItems, 0, 0, 0, ML_BAR, 'A' - '@' };
static menuItem MENU_FAR targetItems[] = {
	{ "Add", 'A', enterTargetWindow, 0, MF_ASKS, BY_VERSION(610, 624), 0, 0, MI_CLOSES, HT_MESSAGES_ADD_WINDOW },
	{ removeText, 'R', dropTarget, 0, 0, BY_VERSION(611, 625), 0, 0, MI_CLOSES, HT_MESSAGES_REMOVE_WINDOW },
	{ deleteAllText, 'D', forgetEveryTarget, 0, 0, BY_VERSION(612, 626), 0, 0, MI_CLOSES, HT_MESSAGES_DELETE_WINDOWS },
	{ 0 }
};
static menu MENU_FAR logMenu = { logItems, 0, 0, 0, ML_BAR, 0 };
static menuItem MENU_FAR logItems[] = {
	{ "Send to log window  On", 'S', (menuCommand)toggleMessageLog, messageLogText, 0, BY_VERSION(629, 643), 0, 0, MI_SETTING, HT_MESSAGES_TO_LOG },
	{ "Erase log", 'E', wipeMessages, 0, 0, BY_VERSION(613, 627), 0, 0, MI_CLOSES, HT_MESSAGES_ERASE_LOG },
	{ 0 }
};
static menu MENU_FAR filtersMenu = { filterItems, 0, 0, 0, ML_BAR, 'A' - '@' };
static menuItem MENU_FAR filterItems[] = {
	{ "Add", 'A', enterFilterMessages, 0, MF_ASKS, BY_VERSION(614, 628), 0, 0, MI_CLOSES, HT_MESSAGES_ADD },
	{ removeText, 'R', removeOneFilter, 0, 0, BY_VERSION(616, 630), 0, 0, MI_CLOSES, HT_MESSAGES_REMOVE },
	{ deleteAllText, 'D', clearFilters, 0, 0, BY_VERSION(617, 631), 0, 0, MI_CLOSES, HT_MESSAGES_DELETE_ALL },
	{ 0 }
};
#ifdef OWL_HOOK
static paneType filtersPane = { updateFilters, useFiltersList, 0, markFiltersBar, &filtersMenu, 0, 632 };
static paneType logPane = { displayLog, useMessagesLog, 0, highlightLog, &logMenu, 0, 633 };
static paneType targetsPane = { showTargetLines, useForTargets, 0, markTargets, &targetsMenu, 1, 634 };
#else
static paneType filtersPane = { updateFilters, useFiltersList, 0, markFiltersBar, (void *)&filtersMenu, 618 };
static paneType logPane = { displayLog, useMessagesLog, 0, highlightLog, (void *)&logMenu, 619 };
static paneType targetsPane = { showTargetLines, useForTargets, noTargetClicked, markTargets, (void *)&targetsMenu, 620 };
#endif
static place leastMessages = { 30, 7 }, messagesSize = { 55, 9 };
static windowType messagesType = { &leastMessages, 5, WB_SINGLE, createMessagePanes, closeMessageWindow, W_MESSAGES,
	sizeof(messagePanes) };
#ifdef OWL_HOOK
static char owlMessagesTitle[] = "OWL Windows messages";	/* without the first word for programs that do not use the library */
#define WITHOUT_OWL	4
#endif

#ifndef TDW
#pragma codeseg MSGPANES_TEXT "OVRCODE"
#endif
/* the line of the selected filter */
static int far filterLine(window *w)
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
	int line;

	line = targetLine();
	return line > 0 ? ((messageBreak *)listItem(messageBreaks, line))->choices : 0;
}

/* another target was selected */
static void far targetChanged(window *w)
{
	updateFilters(w, SL_ALL);
	selectPane(w, TARGETS_PANE);
}

void far showTargetLines(window *w, int what)
{
	messagePanes *panes = w->data;

	selectPane(w, TARGETS_PANE);
	if (what == SL_PLAIN)
		panes->targets->marked = panes->targets->line;	/* it stays coloured while another pane is used */
	else if (what == SL_SELECTED)
		panes->targets->marked = 0;
	showList(w, panes->targets, what);
}

static void far targetsChanged(window *w)
{
	if (w) {
		updateFilters(w, SL_ALL);
		showTargetLines(w, SL_ALL);
		showTargetLines(w, SL_SELECTED);
	}
}

int far dropTarget(window *w)
{
	int line;

	line = targetLine();
	if (line > 0) {
		disposeListAndItems(targetFilters());
		removeRange(messageBreaks, line, 1, 1);
		targetsChanged(w);
	}
	return 0;
}

int far useForTargets(window *w, int key)
{
	int result;
	messagePanes *panes = w->data;

	result = 1;
	if (isDeleteKey(key))
		dropTarget(w);
	else
		result = listKey(w, panes->targets, key);
	targetChanged(w);
	listKey(w, panes->targets, DOES_NOTHING);
	return result;
}

int far markTargets(window *w, int what)
{
	int result;
	messagePanes *panes = w->data;

	result = markCurrentItem(w, panes->targets, what, 0);
	targetChanged(w);
	return result;
}

#ifndef OWL_HOOK
/* the first pane's function for a click on a line that is selected already: there is nothing to do */
int far noTargetClicked(window *w, int row, int line)
{
	return 1;
}
#endif

int far useMessagesLog(window *w, int key)
{
	messagePanes *panes = w->data;

	return listKey(w, panes->log, key);
}

void far displayLog(window *w, int what)
{
	messagePanes *panes = w->data;

	selectPane(w, LOG_PANE);
	showList(w, panes->log, what);
}

int far highlightLog(window *w, int what)
{
	messagePanes *panes = w->data;

	return markCurrentItem(w, panes->log, what, 0);
}

static void far filtersChanged(window *w)
{
	updateFilters(w, SL_ALL);
	updateFilters(w, SL_SELECTED);
	markLine(w, PM_SHOW);
}

int far removeOneFilter(window *w)
{
	removeRange(targetFilters(), filterLine(w), 1, 1);
	filtersChanged(w);
	return 0;
}

int far useFiltersList(window *w, int key)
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
#ifdef OWL_HOOK
void far updateFilters(window *w, int what)
{
	messagePanes *panes = w->data;

	selectPane(w, FILTERS_PANE);
	showList(w, panes->filters, what);
}
#else
void far updateFilters(window *w, int what)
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
		if (what == SL_SELECTED || what == SL_PLAIN)
			showList(w, panes->filters, what);
	} else
		showList(w, panes->filters, what);
}
#endif

int far markFiltersBar(window *w, int what)
{
	messagePanes *panes = w->data;

	return markCurrentItem(w, panes->filters, what, 0);
}

/* the lines of the three panes */
void far putTargetText(char *to, messageBreak *m)
{
	char name[82];

	symbolicAddress(&m->at, name, NAME_ANY);
	if (m->window)
		sprintf(to, "Handle %4.4x (%s)", m->window, name);
	else
#ifdef OWL_HOOK
		sprintf(to, owlHooked ? "Window object %s" : "Window proc %s", name);
#else
		sprintf(to, "Windowproc %s", name);
#endif
}

void far messageLine(char *to, messageRecord *m)
{
	char name[40];

	messageName(name, m->message);
	sprintf(to, "Hwnd:%4.4x wParam:%4.4x lParam:%8.8lx (%4.4x) %s", m->window, m->wParam, m->lParam, m->message, name);
}

#ifdef OWL_HOOK
/* a target without filters gets all messages; there is one line then that says so */
static int near logsAll(void)
{
	return listCount(targetFilters()) == 0 && listCount(messageBreaks) > 0;
}

int far countTheFilters(window *w)
{
	int n;

	n = listCount(targetFilters());
	return n > 0 ? n : logsAll();
}

char * far describeTheFilter(int n, window *w)
{
	char name[40];
	messageChoice *c;
	char *end;

	c = listItem(targetFilters(), n);
	if (logsAll())
		strcpy(scratch, "Log all messages");
	else {
		strcpy(scratch, c->breaks ? "Break on" : "Log");
		end = scratch + strlen(scratch);
		if (c->all)
			sprintf(end, " all messages");
		else if (c->byClass)
			sprintf(end, " class %s", classNames[c->class]);
		else {
			messageName(name, c->message);
			sprintf(end, " message %s", name);
		}
	}
	return scratch;
}
#else
void far describeTheFilter(char *to, messageChoice *c)
{
	char name[40];
	char *end;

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
#endif

void far closeMessageWindow(window *w)
{
	messagePanes *panes;

	if (w && (panes = w->data) != 0) {
		dispose(panes->targets);
		dispose(panes->log);
		dispose(panes->filters);
	}
}

void far createMessagePanes(window *w)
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
	window *w;
	messagePanes *panes;

#ifdef TDW
	if (!showKind(W_MESSAGES)) {
#else
	if (debugsWindows() && !showKind(W_MESSAGES)) {
#endif
		wanted = size ? size : &messagesSize;
		placeAtCursor(&frame, wanted);
		if ((messagesWindow = w = buildWindow(&frame, &messagesType)) != 0) {
			if (!messageBreaks) {
				messageBreaks = newList(0);
				messageLog = newList(0);
			}
			redraw = 1;
			panes = w->data;
			panes->targets = buildListPane((lineFormatter)putTargetText, messageBreaks, LP_LIST);
			panes->log = buildListPane((lineFormatter)messageLine, messageLog, LP_LIST);
#ifdef OWL_HOOK
			panes->filters = newFunctionPane((lineText)describeTheFilter, (lineCounter)countTheFilters, 0, 0);
#else
			panes->filters = buildListPane((lineFormatter)describeTheFilter, 0, LP_LIST);
#endif
			if (!panes->targets || !panes->log || !panes->filters)
				return noRoomForWindow(w);
#ifdef OWL_HOOK
			setCurrentTitle(w, owlHooked ? owlMessagesTitle : owlMessagesTitle + WITHOUT_OWL);
#else
			setCurrentTitle(w, "Windows messages");
#endif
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
int far isOtherFilter(messageChoice *a, messageChoice *b)
{
	return memcmp(a, b, sizeof(messageChoice));
}

/* ---- the dialog of a filter */
extern dialogItem filterDialogItems[];
static dialog filterDialog = { { 0, 0 }, { 42, 16 }, 1, 0, 0, 12, "Set message filter", filterDialogItems };
static dialogItem filterDialogItems[] = {
	{ DI_TEXT, { 1, 0 }, { 20, 11 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Message class" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "All messages", 'A', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, mouseText, 'M', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, windowText, 'W', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, inputText, 'n', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, systemText, 'S', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, startText, 'I', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, clipboardText, 'C', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, ddeText, 'D', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, nonClientText, 'o', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, otherText, 't', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Single message", 'g', { 0 }, BY_VERSION(627, 641), HT_MESSAGES_CLASS },
	{ DI_INPUT, { 2, 13 }, { 20, 1 }, DF_STOP | DF_GROUP, "Single message name", 'e', INPUT_OF(&filterHistory, PASTE_ANY), BY_VERSION(626, 640), HT_MESSAGES_NAME },
	{ DI_TEXT, { 27, 12 }, { 10, 2 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Action" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Break", 'B', { 0 }, BY_VERSION(615, 629), HT_MESSAGES_ACTION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Log", 'L', { 0 }, BY_VERSION(615, 629), HT_MESSAGES_ACTION },
	{ DI_BUTTON, { 29, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 29, 3 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 29, 5 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(628, 642), HT_HELP },
	{ DI_END }
};
#define ITEM_ALL	1		/* behind it the classes, in the order of MC_ */
#define ITEM_NON_CLIENT	9
#define ITEM_SINGLE	11
#define ITEM_MESSAGE	12
#define ITEM_BREAK	14
#define ITEM_FILTER_OK	16
/* the radio buttons from ITEM_ALL on */
#define CHOSE_ALL	0
#define CHOSE_SINGLE	(ITEM_SINGLE - ITEM_ALL)
/* those from ITEM_BREAK on */
#define CHOSE_LOG	1
#define EVERY_CLASS	((char)-1)

/* FILTERS: of the selected target.
   bug: with "Other" the name of the message can still be typed; the test should go to ITEM_SINGLE - 1.
   bug: the text is only disposed of when it is not a name (readNumber() does it), and the filter is not when the list has it already */
int far handleFilterDialog(dialog *d, int item, int event, list **filters)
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
			messageChoice *c;

			byClass = 0;
			message = 0;
			if ((class = whichIsOn(d, ITEM_ALL)) == CHOSE_SINGLE) {
				text = itemText(d, ITEM_MESSAGE);
				message = findNumberNamed(text);
				if (message == -1) {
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
		break;
	}
	return 0;
}

int far enterFilterMessages(window *w)
{
	list *filters;
	int done;

	if (!targetLine())
		return 0;
	filters = targetFilters();
	done = runDialogBox(&filterDialog, (dialogHandler)handleFilterDialog, &filters);
	filtersChanged(w);
	return done;
}

int far clearFilters(window *w)
{
	disposeItems(targetFilters());
	filtersChanged(w);
	return 0;
}

int far wipeMessages(window *w)
{
	disposeItems(messageLog);
	displayLog(w, SL_ALL);
	displayLog(w, SL_SELECTED);
	return 0;
}

/* ---- the dialog of a target */
extern dialogItem targetDialogItems[];
static dialog targetDialog = { { 0, 0 }, { 39, 8 }, 1, 0, 0, 0, "Add window or handle to watch", targetDialogItems };
static dialogItem targetDialogItems[] = {
	{ DI_INPUT, { 2, 1 }, { 20, 1 }, DF_STOP | DF_GROUP, "Window identifier", 'W', INPUT_OF(&watchedHistory, PASTE_ANY), BY_VERSION(622, 636), HT_MESSAGES_IDENTIFIER },
	{ DI_TEXT, { 1, 4 }, { 20, 2 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Identify by" },
#ifdef OWL_HOOK
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, noText, 'p', { 0 }, 637, HT_MESSAGES_SPECIFY_BY },	/* the dialog's
											   function puts the text in */
#else
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Window proc", 'p', { 0 }, BY_VERSION(623, 637), HT_MESSAGES_SPECIFY_BY },
#endif
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Handle", 'H', { 0 }, BY_VERSION(623, 637), HT_MESSAGES_SPECIFY_BY },
	{ DI_BUTTON, { 29, 2 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 29, 4 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 29, 6 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(624, 638), HT_HELP },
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
#ifdef OWL_HOOK
		d->items[ITEM_PROCEDURE].text = owlHooked ? "Window object" : "Window proc";
		d->items[ITEM_PROCEDURE].key = owlHooked ? 'o' : 'p';
#endif
		selectRadioButton(d, ITEM_PROCEDURE, 0);
		return 1;
	case DE_DONE:
		if (item == ITEM_TARGET_OK) {
#ifdef OWL_HOOK
			int size;
#endif
			address at;
			char *text;
			messageBreak *m;
			int handle;

			text = itemText(d, ITEM_TARGET);
			handle = 0;
			switch (whichIsOn(d, ITEM_PROCEDURE) + ITEM_PROCEDURE) {
			case ITEM_PROCEDURE:
#ifdef OWL_HOOK
				if ((size = evaluateAddress(text, &at, programCs)) == 0)
					return GO_TO(ITEM_TARGET);
				if (owlHooked) {		/* a pointer to the object, near or far, was named */
					if (size != sizeof(address) && size != sizeof(int)) {
						showMessage(&errors[ERROR_INVALID_VALUE]);
						return GO_TO(ITEM_TARGET);
					}
					readBlock(&at, &at, sizeof(address));
				}
#else
				if (!evaluateAddress(text, &at, programCs))
					return GO_TO(ITEM_TARGET);
#endif
				break;
			case ITEM_HANDLE:
				if (!readNumber(text, (unsigned long *)&at))
					return GO_TO(ITEM_TARGET);
				handle = at.offset;
#ifdef OWL_HOOK
				if (owlHooked) {
					at.segment = 0;		/* any object */
					break;
				}
#endif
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
		break;
	}
	return 0;
}

int far enterTargetWindow(window *w)
{
	listPane *targets;
	int done;

	targets = ((messagePanes *)w->data)->targets;
	done = runDialogBox(&targetDialog, (dialogHandler)targetWindowDialog, 0);
	if (done)
		highlightALine(targets, listCount(messageBreaks));
	targetsChanged(w);
	return done;
}

int far freeFilters(messageBreak *m)
{
	disposeListAndItems(m->choices);
	return 1;
}

int far forgetEveryTarget(window *w)
{
	forEach(messageBreaks, (visitor)freeFilters, 0);
	disposeItems(messageBreaks);
	targetsChanged(w);
	return 0;
}

/* ---- breakpoints on messages: there is an INT3 at the start of the window's procedure */

#ifndef TDW
#pragma codeseg
#endif
int far plantMessageBreak(messageBreak *m)
{
	m->savedByte = readByte(&m->at);
	if (compareAddresses(&m->at, &programCounter))
		writeByte(&m->at, INT3);
	return 1;
}

void far plantMessageBreaks(void)
{
#ifdef OWL_HOOK
	stopsInOwl = 0;
	if (!owlHooked)
#endif
		forEach(messageBreaks, (visitor)plantMessageBreak, 0);
}

int far liftMessageBreak(messageBreak *m)
{
	if (readByte(&m->at) == (char)INT3)
		writeByte(&m->at, m->savedByte);
	return 1;
}

void far liftMessageBreaks(void)
{
#ifdef OWL_HOOK
	if (!owlHooked)
#endif
		forEach(messageBreaks, (visitor)liftMessageBreak, 0);
}

/* the program stands at a window procedure: is the message one that was chosen? *RESULT gets 1 to stop, or -1.
   bug (read, not run): newZeroed() may give 0, and then the message is written over the start of the debugger's data */
#ifdef OWL_HOOK
int far testMessage(messageBreak *m, arrival *a)
{
	char wanted = 0;

	if (owlHooked ? m->at.segment == 0 || !compareAddresses(&a->procedure, &m->at)
			: !compareAddresses(&programCounter, &m->at)) {
		if (a->result == 0)
			a->result = -1;
		if (m->window == 0 || m->window == a->window) {
			if (listCount(m->choices) == 0)
				wanted++;
			else {
				int n;
				char fits;
				messageChoice *c;

				for (n = 1; listCount(m->choices) >= n; n++) {
					c = listItem(m->choices, n);
					fits = 0;
					if (c->all)
						fits++;
					else
						fits = c->byClass ? isOfClass(a->message, c->class) : a->message == c->message;
					if (fits) {
						if (c->breaks)
							a->result = 1;
						wanted = 1;
					}
				}
			}
			if (wanted) {
				address at;
				messageRecord *r;
				window *w;
				char text[80];

				r = newZeroed(sizeof(messageRecord));
				if (owlHooked) {
					r->wParam = a->wParam;
					r->lParam = a->lParam;
				} else {
					at.segment = programStack;
					at.offset = REG16(esp) + ARG_LPARAM;
					readBlock(&r->lParam, &at, sizeof(long));
					at.offset += sizeof(long);
					r->wParam = readWord(&at);
				}
				r->message = a->message;
				r->window = a->window;
				addItem(messageLog, r);
				if (listCount(messageLog) > MOST_MESSAGES)
					removeRange(messageLog, 1, 1, 1);
				changedKind(W_MESSAGES);
				if (logsMessages) {
					messageLine(text, r);
					reportLog(text);
				}
				w = findKind(W_MESSAGES);
				if (w) {
					selectPane(w, LOG_PANE);
					useMessagesLog(w, K_CTRL_PGDN);
				}
				redrawOrShow();
			}
		}
	}
	return 1;
}
#else
int far testMessage(messageBreak *m, char *result)
{
	char wanted = 0;
	int message, handle;

	message = wordAt(programStack, REG16(esp) + ARG_MESSAGE);
	handle = wordAt(programStack, REG16(esp) + ARG_WINDOW);
	if (compareAddresses(&programCounter, &m->at) == 0) {
		if (*result == 0)
			*result = -1;
		if (m->window == 0 || m->window == handle) {
			if (listCount(m->choices) == 0)
				wanted++;
			else {
				int n;
				char fits;
				messageChoice *c;

				for (n = 1; listCount(m->choices) >= n; n++) {
					c = listItem(m->choices, n);
					fits = 0;
					if (c->all)
						fits++;
					else
						fits = c->byClass ? isOfClass(message, c->class) : c->message == message;
					if (fits) {
						if (c->breaks)
							*result = 1;
						wanted = 1;
					}
				}
			}
			if (wanted) {
				address at;
				window *w;
				messageRecord *r;
				char text[80];

				r = newZeroed(sizeof(messageRecord));
				at.segment = programStack;
				at.offset = REG16(esp) + ARG_LPARAM;
				readBlock(&r->lParam, &at, sizeof(long));
				at.offset += sizeof(long);
				r->wParam = readWord(&at);
				r->message = message;
				r->window = handle;
				addItem(messageLog, r);
				if (listCount(messageLog) > MOST_MESSAGES)
					removeRange(messageLog, 1, 1, 1);
				changedKind(W_MESSAGES);
				if (logsMessages) {
					messageLine(text, r);
					reportLog(text);
				}
				if ((w = findKind(W_MESSAGES)) != 0) {
					selectPane(w, LOG_PANE);
					useMessagesLog(w, K_CTRL_PGDN);
				}
				redrawOrShow();
			}
		}
	}
	return 1;
}

int far messageArrived(void)
{
	char result;

	result = 0;
	forEach(messageBreaks, (visitor)testMessage, &result);
	return result;
}
#endif

int far relocateMessageBreak(messageBreak *m, segmentMove *move)
{
	if (m->at.segment == move->from)
		m->at.segment = move->to;
	return 1;
}

void far messageBreaksMoved(int segment, int number, int back)
{
	segmentMove move;

	if (back) {
		move.from = number;
		move.to = segment;
	} else {
		move.from = segment;
		move.to = number;
	}
	forEach(messageBreaks, (visitor)relocateMessageBreak, &move);
}

int far isElsewhere(messageBreak *m, address *at)
{
	return compareAddresses(&m->at, at);
}

int far isMessageBreak(address *at)
{
	return !forEach(messageBreaks, (visitor)isElsewhere, at);
}

/* the menu's switch: do messages go to the Log window, too? */
int far toggleMessageLog(void)
{
	logsMessages = 1 - logsMessages;
	return 0;
}

char * far messageLogText(void)
{
	return noYesBothTexts[logsMessages];
}

void far clearMessages(void)
{
	disposeItems(messageLog);
	forgetEveryTarget(0);
	changedKind(W_MESSAGES);
}

#ifdef OWL_HOOK
/* ---- programs with the ObjectWindows Library. In them a window's messages do not go to a procedure of its own, but the library's
   dispatcher calls a hook with them when there is one. The debugger puts the address of owlHook() there, which stops with an INT3 */

/* it runs as a part of the program. The registers tell messageArrived() what the arguments are, and where the longer ones begin */
void far pascal owlHook(int window, int message, int wParam, long lParam, void far *handler, void far *procedure)
{
	_DX = window;
	_CX = message;
	_BX = wParam;
	_SI = (unsigned)&handler;
	_DI = (unsigned)&procedure;
	_AX = (unsigned)&lParam;
	geninterrupt(3);
}

static char owlHookName[] = "___OWL_DISPATCH_HOOK__";	/* the library's variable */
static char hookPlanted = 0;		/* watchOwlDispatch() has been here for this program */

/* put HOOK into the library's variable, which the program has or OWL.DLL */
static void near pascal setOwlHook(void far *hook)
{
	address at;

	owlHooked = 0;
	if (owlMessages && isWindows()) {
		if (findGlobalSymbolNamed(&at, owlHookName, 0) == UNKNOWN_TYPE) {
			int n;
			char *name;

			for (n = 1; (name = dllName(n)) != 0 && stricmp(nameIn(name), "OWL.DLL") != 0; n++)
				;
			if (name && moduleHasSymbols(n)) {
				savedTable TABLE_FAR *old;

				old = currentTable;
				loadTheTable(name);
				fetchSelectors(name);
				if (findGlobalSymbolNamed(&at, owlHookName, 0) != UNKNOWN_TYPE)
					owlHooked++;
				useSavedTable(old);
			}
		} else
			owlHooked++;
		if (owlHooked)
			writeBlock(&hook, &at, sizeof(hook));
	}
}

void far watchOwlDispatch(void)
{
	if (!hookPlanted) {
		setOwlHook(owlHook);
		hookPlanted++;
	}
}

/* freeProgram() calls it, in Turbo Debugger for Windows only */
void far leaveOwlDispatch(void)
{
	if (hookPlanted) {
		setOwlHook(0);
		hookPlanted = 0;
	}
}

int far messageArrived(void)
{
	arrival a;

	a.result = 0;
	if (owlHooked) {
		if (programCs == FP_SEG(owlHook)) {
			a.message = REG16(ecx);
			a.window = REG16(edx);
			a.wParam = REG16(ebx);
			argumentAt.segment = programStack;
			argumentAt.offset = REG16(eax);
			readBlock(&a.lParam, &argumentAt, sizeof(long));
			argumentAt.offset = REG16(edi);
			readBlock(&a.procedure, &argumentAt, sizeof(address));
			argumentAt.offset = REG16(esi);
			readBlock(&handlerAt, &argumentAt, sizeof(address));
			forEach(messageBreaks, (visitor)testMessage, &a);
			if (a.result > 0) {
				setTemporary(&handlerAt);
				stopsInOwl++;
			}
			a.result = -2;
		} else {
			a.result = stopsInOwl;
			stopsInOwl = 0;
		}
	} else {
		a.message = wordAt(programStack, REG16(esp) + ARG_MESSAGE);
		a.window = wordAt(programStack, REG16(esp) + ARG_WINDOW);
		forEach(messageBreaks, (visitor)testMessage, &a);
	}
	return a.result;
}
#endif
