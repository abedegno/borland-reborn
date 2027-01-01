/* target: ovr158 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 30 at 1106 */
/* HELPHIST.C: which page of help is open, and the pages before it.  The help window and the help in a dialog each have a
   struct helpPage and a history.  A history is a handle; when it is full the oldest place falls out */
#include "HELPPAGE.H"
#include "RTL.H"
#include "HANDLES.H"
#include "CATCH.H"


struct helpHistory {
	unsigned size, count;
	struct helpPlace places[1];		/* there are SIZE of them, the newest is the first */
};

unsigned allocHistory(int size)
{
	unsigned handle;
	struct helpHistory far *history;

	handle = allocHandle(size * sizeof(struct helpPlace) + 2 * sizeof(int));
	if (handle != NO_HANDLE) {
		unlockHandle(handle);
		history = (struct helpHistory far *)handleAddress(handle);
		history->size = size;
		history->count = 0;
	} else
		GIVE_UP();
	return handle;
}

void closeHistory(unsigned history)
{
	freeHandle(history);
}

void noteWidth(struct helpPage near *page)
{
	page->at.width = page->wrapped;
}

/* does the page show the topic that was put into the history last */
static int isNewest(unsigned handle, struct helpPage near *page)
{
	struct helpHistory far *history;
	struct helpPlace far *newest;

	history = (struct helpHistory far *)handleAddress(handle);
	newest = history->places;
	return history->count > 0 && page->at.topic == newest->topic;
}

static void keepPlace(unsigned handle, struct helpPage near *page)
{
	struct helpHistory far *history;
	struct helpPlace far *newest;

	noteWidth(page);
	if (!isNewest(handle, page)) {
		history = (struct helpHistory far *)handleAddress(handle);
		newest = history->places;
		RTL_MEMMOVE(newest + 1, newest, (history->size - 1) * sizeof(struct helpPlace));
		RTL_MEMMOVE(newest, &page->at, sizeof(struct helpPlace));
		if (++history->count > history->size) history->count = history->size;
	}
}

/* takes the newest place out of the history.  PAGE can be 0; the function gives 0 when there was none */
static int takePlace(unsigned handle, struct helpPage near *page)
{
	struct helpHistory far *history;
	struct helpPlace far *newest;

	history = (struct helpHistory far *)handleAddress(handle);
	newest = history->places;
	if (history->count == 0) return 0;
	if (page) RTL_MEMMOVE(&page->at, newest, sizeof(struct helpPlace));
	RTL_MEMMOVE(newest, newest + 1, (history->size - 1) * sizeof(struct helpPlace));
	history->count--;
	return 1;
}

/* reads the page of page->at.topic */
void readHelpPage(struct helpPage near *page, unsigned history)
{
	int line;

	if ((page->text = allocHandle(0)) == NO_HANDLE) GIVE_UP();
	if ((page->links = allocHandle(0)) == NO_HANDLE) {
		freeHandle(page->text);
		GIVE_UP();
	}
	page->flags = HP_LOADED;
	page->searchLength = 0;
	page->margin = sideMargin();
	if (!loadHelpText(page, &line)) {
		freePage(page);
		GIVE_UP();
	}
#ifndef TC101
	backToFirst();
#endif
	if (page->at.topic == INDEX_TOPIC) page->flags &= ~HP_WRAPS;
	unlockHandle(page->text);
	unlockHandle(page->links);
	page->wrapped = -1;
	if (page->at.top < 0) {
		page->at.top = page->at.line = line;
		page->at.left = page->at.column = 0;
	} else
		wrapPage(page, 0);
	page->link = linkUnderCursor(page, page->at.line, page->at.column);
	endMark(page);
	seekExample(page);
	if (isNewest(history, page)) takePlace(history, 0);
}

static void openTopic(struct helpPage near *page, unsigned history, unsigned topic)
{
	page->at.topic = topic ? topic : CONTENTS_TOPIC;
	page->at.top = -1;
	readHelpPage(page, history);
}

void freePage(struct helpPage near *page)
{
	freeHandle(page->text);
	freeHandle(page->links);
	page->flags = 0;
}

void goToTopic(struct helpPage near *page, unsigned history, unsigned topic)
{
	if (page->flags & HP_LOADED) {
		keepPlace(history, page);
		freePage(page);
	}
	openTopic(page, history, topic);
}

void previousTopic(struct helpPage near *page, unsigned history)
{
	if (page->flags & HP_LOADED) freePage(page);
	if (!takePlace(history, page)) openTopic(page, history, CONTENTS_TOPIC);
	else readHelpPage(page, history);
}

void goToLink(struct helpPage near *page, unsigned history)
{
	unsigned topic;

	if (page->link == NO_LINK || page->link >= page->linkCount) topic = CONTENTS_TOPIC;
	else topic = ((unsigned far *)handleAddress(page->links))[page->link];
	goToTopic(page, history, topic);
}
