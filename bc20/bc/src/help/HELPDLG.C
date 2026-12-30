/* target: ovr169 */
/* opts: -mm -p -Y -O -Z -d -y */
/* HELPDLG.C: help by F1.  It is a dialog (MISCDLG.C) with a page of help in it, so it can come over menus and other dialogs.  The page
   is a pane like a small window; it is opened again each time something is to be done with it */
#include "HELPPAGE.H"
#include "RTL.H"
#include "SCREEN.H"
#include "IDEWIN.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "KEYS.H"
#include "HELPFILE.H"
#include "HANDLES.H"
#include "CATCH.H"

#define NO_USE		0x200		/* a flag that WINDOW.C does not look at */
#define HINT_ITEM	2		/* the item of hintStatus that has the hint */

extern statusItem far *shownStatusText;		/* EVENTS.C: what the status line shows; 0 makes it draw again */

int helpNumber = HELP_ON_HELP;
struct helpPage pageInDialog = { 0 };
unsigned dialogHistory = NO_HANDLE;
int helpShows = 0;			/* calls of showHelp() that run: F1 within the help does nothing */
int keyForPage = -1;			/* what a button of the dialog stands for; the page gets it as its first key */
struct windowKind pane;			/* windowKinds[HELP_PANE], with the place in the dialog */
char helpWord[33];

static void fitPane(struct window near *window)
{
	char far *colours;

	pageInDialog.window = window;
	pageInDialog.width = windowWidth(window);
	pageInDialog.height = windowLines(window);
	colours = farAddress(OF(window, kind)->colours);
	RTL_MEMMOVE(pageInDialog.colours, colours + SELECTED_COLOUR, HELP_COLOURS);
}

void showHelp(void)
{
	unsigned page;
	statusItem far *oldStatus = statusText;
	char far *hint;
	int oldHelp, oldMode;

	oldMode = noMemoryMode;
	oldHelp = helpNumber;
	if (oldStatus == hintStatus) hint = RECORD(statusItem, oldStatus)[HINT_ITEM].text;
	page = currentPage();
	if (helpShows++ == 0 && openHelpFile(1)) {
		noMemoryMode = 1;
		if (CATCH_ERROR()) pageInDialog.flags = 0;
		else {
			if (dialogHistory == NO_HANDLE) dialogHistory = allocHistory(HISTORY_SIZE);
			goToTopic(&pageInDialog, dialogHistory, helpNumber);
			askInDialog(&helpWindowDialog);
		}
		catchDepth--;
		noMemoryMode = oldMode;
		closeHelpFile();
	}
	usePage(page);
	if (oldStatus == hintStatus) RECORD(statusItem, oldStatus)[HINT_ITEM].text = hint;
	statusText = oldStatus;
	shownStatusText = 0;
	helpNumber = oldHelp;
	helpShows--;
}

static void giveKey(int key)
{
	keyForPage = key;
	selectThisControl(&helpWindowOwn);
}

int pressHelpCrossRef(void)
{
	giveKey(SK_ENTER);
	return 0;
}

int pressedPrevious(void)
{
	giveKey(SK_PREVIOUS_TOPIC);
	return 0;
}

int pressHelpContents(void)
{
	giveKey(SK_HELP_CONTENTS);
	return 0;
}

int pressedIndex(void)
{
	giveKey(SK_HELP_INDEX);
	return 0;
}

/* opens a window for the contents of a help page inside the dialog, and returns its record */
static struct window near *openPane(int event, int withBorder)
{
	struct window near *window;
	char border, textColour, borderKind;
	char far *colours;

	RTL_MEMMOVE(&pane, &windowKinds[HELP_PANE], sizeof(struct windowKind));
	pane.place.left = OF(activeWindow, place.left) + 2;
	pane.place.top = OF(activeWindow, place.top) + 1;
	pane.place.right = pane.place.left + pane.width;
	pane.place.bottom = pane.place.top + pane.height;
	pane.flags = (event & CD_KIND) == CD_ACTIVE ? NO_USE | HAS_ACROSS_BAR | HAS_DOWN_BAR : NO_USE;
	window = fillNew(makeWindowRecord(), &pane);
	colours = farAddress(OF(window, kind)->colours);
	switch (event & CD_KIND) {
	case CD_ACTIVE:
		border = colours[ACTIVE_BORDER];
		break;
	default:
		border = colours[BORDER_COLOUR];
	}
	borderKind = OF(window, kind)->activeBorder;
	textColour = colours[TEXT_COLOUR];
	OF(window, page) = openPage(OF(window, place.left) + 1, OF(window, place.top) + 1, OF(window, place.right) + 1,
		OF(window, place.bottom) + 1, borderKind, border, textColour, 0, 0, 1);
	showPage(0);
	if (withBorder) {
		setBorder(borderKind, SAME_COLOUR);
		drawScrollBars(window);
	}
	checkDisplay();
	return window;
}

static void closePane(struct window near *window)
{
	hidePage(0);
	closePage();
	removeThenActivateNext(window);
}

int hitOnHelp(void far *control, int column, int row)
{
	struct window near *window;
	int hit;
	unsigned place;

	window = openPane(CD_ACTIVE, 0);
	hit = pageAt(lastKey->at, &place) == pageForClicks();
	closePane(window);
	keyForPage = -1;
	return hit;
}

int letterHelp(void far *control, char letter)
{
	return 0;
}

int runPane(void far *control)
{
	int key, oldMode = noMemoryMode;
	struct window near *window;

	window = openPane(CD_ACTIVE, 1);
	fitPane(window);
	setHint(RECORD(ownControl, control)->data);
	noMemoryMode = 1;
	if (CATCH_ERROR()) key = SK_ESC;
	else key = useHelp(&pageInDialog, dialogHistory, 1, keyForPage, 0);
	catchDepth--;
	noMemoryMode = oldMode;
	keyForPage = -1;
	closePane(window);
	closePane(openPane(CD_NORMAL, 1));
	return key;
}

void showHelpPage(void far *control, int event)
{
	int oldMode = noMemoryMode;
	struct window near *window;

	window = openPane(event, 1);
	noMemoryMode = 1;
	if (!CATCH_ERROR() && pageInDialog.flags & HP_LOADED) {
		fitPane(window);
		drawHelpText(&pageInDialog);
	}
	catchDepth--;
	noMemoryMode = oldMode;
	closePane(window);
}
