/* tprof: seg007 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg009 */
/* FILESWIN.C: the File activity window, and the record of the files that the program opens, reads, writes and closes. The first
   pane has the files, the second all events in the order of time or of duration, the third what is known of the selected file */
#include "ACTIVITY.H"
#include "COLLECT.H"
#include "CONFIG.H"
#include "DIALOG.H"
#include "FILES.H"
#include "HINTTEXT.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "PRINT.H"
#include "PROGRAM.H"
#include "TEXTS.H"
#include "TIMER.H"
#include "TIMES.H"

#define FILES_PANE	1
#define EVENTS_PANE	2
#define DETAILS_PANE	3

#define FREE_FOR_RECORD	BY_VERSION(3072, 6144)	/* bytes of memory that must be left for a new record */
#define FREE_FOR_EVENTS	BY_VERSION(4096, 6144)
#define MOST_EVENTS	50		/* in the second pane; there can be one more */
#define MOST_TRANSFERS	50		/* of a file */

/* what the window keeps */
typedef struct {
	listPane *files;
	listPane *events;
} filesData;
#define DATA(w)		((filesData *)(w)->data)

/* an event is a pair: the file, and one of its transfers or one of these */
#define EV_OPENED	((transfer *)-2)
#define EV_CLOSED	((transfer *)-1)

char staleFiles;			/* fileEvents has to be made again */
unsigned long lastTime;			/* for the numbers of events in the same tick */
unsigned char nextOrder;
list *fileRecords;			/* of fileRecord */
pairs *fileEvents;
unsigned long longestEvent;
window *filesWin;			/* the File activity window, for eventLine() */
unsigned long callStart;
int waitingHandle;			/* of the call that DOS works at */

char detailed = 1;			/* "Detail": keep each transfer */
char wraps = 0;				/* "When full": 1 the oldest is dropped, 0 nothing more is recorded */
int sortedBy = 0;
#define BY_START	0
#define BY_DURATION	1
int shownAs = 0;
#define AS_GRAPH	0
#define AS_DETAIL	1

int far toggleFileCollection(window *w);
int far toggleFileDetail(window *w);
int far toggleWhenFull(window *w);
char * far collectionSetting(void);
char * far detailSetting(void);
char * far whenFullSetting(void);
int far askDisplayOptions(window *w);
void far showFilesPane(window *w, int what);
int far filesPaneKey(window *w, int key);
int far markFile(window *w, int what);
void far showEventsPane(window *w, int what);
int far eventsPaneKey(window *w, int key);
int far markEvent(window *w, int what);
void far describeFile(window *w);
void far arrangeFilesWindow(window *w);
void far disposeFilesLists(window *w);

extern menuItem MENU_FAR collectionItems[], MENU_FAR displayItems[];
menu MENU_FAR collectionMenu = { collectionItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR collectionItems[] = {
	{ "Collection           ", 'C', toggleFileCollection, collectionSetting, 0, BY_VERSION(314, 322), 0, 0, MI_SETTING, HT_FILES_COLLECTION },
	{ "Detail               ", 'D', toggleFileDetail, detailSetting, 0, BY_VERSION(315, 323), 0, 0, MI_SETTING, HT_FILES_DETAIL },
	{ "When full            ", 'W', toggleWhenFull, whenFullSetting, 0, BY_VERSION(316, 324), 0, 0, MI_SETTING, HT_FILES_WHEN_FULL },
	{ 0 }
};
menu MENU_FAR displayMenu = { displayItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR displayItems[] = {
	{ "Display", 'D', askDisplayOptions, 0, MF_ASKS, BY_VERSION(318, 326), 0, 0, MI_CLOSES, HT_FILES_DISPLAY },
	{ 0 }
};
paneType filesPane = { showFilesPane, filesPaneKey, 0, markFile, &collectionMenu, CLICK_AND_HELP(0, BY_VERSION(312, 320)) };
paneType eventsPane = { showEventsPane, eventsPaneKey, 0, markEvent, &displayMenu, CLICK_AND_HELP(0, BY_VERSION(313, 321)) };
paneType filePane = { describeFile };
place leastFilesWindow = { 40, 9 }, filesWindowSize = { 55, 11 };
windowType filesWindowType = { &leastFilesWindow, SET_DATA, WB_SINGLE, arrangeFilesWindow, disposeFilesLists, W_FILES,
	sizeof(filesData) };

/* ---- the panes */

void far showFilesPane(window *w, int what)
{
	selectPane(w, FILES_PANE);
	showList(w, DATA(w)->files, what);
}

void far listEvents(filesData *d);

void far showEventsPane(window *w, int what)
{
	filesData *d = w->data;

	if (staleFiles)
		listEvents(d);
	selectPane(w, EVENTS_PANE);
	showList(w, d->events, what);
}

fileRecord * far selectedFile(window *w)
{
	return listItem(fileRecords, DATA(w)->files->line);
}

void far describeFile(window *w)
{
	place at;
	char line[100];
	char time[16];
	fileRecord *f;

	WHOLE(at) = 1;
	selectPane(w, DETAILS_PANE);
	w->attribute = w->colours->text | w->colours->background;
	clearInside(w);
	if ((f = selectedFile(w)) != 0) {
		sprintf(line, "Handle %d", f->handle);
		putText(w, &at, line);
		at.row++;
		strcpy(time, f->closed ? timeText(f->closed - f->opened) : "???");
		sprintf(line, "Opened at %s for %s", timeText(f->opened), time);
		putText(w, &at, line);
		at.row++;
		sprintf(line, "Open took %s", timeText(f->openTime));
		putText(w, &at, line);
		at.row++;
		sprintf(line, "%d reads, %ld bytes, %s", f->reads.count, f->reads.bytes, timeText(f->reads.time));
		putText(w, &at, line);
		at.row++;
		sprintf(line, "%d writes, %ld bytes, %s", f->writes.count, f->writes.bytes, timeText(f->writes.time));
		putText(w, &at, line);
		if (f->closeTime) {
			at.row++;
			sprintf(line, "Close took %s", timeText(f->closeTime));
			putText(w, &at, line);
		}
	} else
		putText(w, &at, "No file information");
	showLines(w);
}

static void near pascal showSelectedFile(window *w)
{
	describeFile(w);
	selectPane(w, FILES_PANE);
}

int far markFile(window *w, int what)
{
	int before;
	int answer;
	filesData *d = w->data;

	before = d->files->line;
	answer = markCurrentItem(w, d->files, what, 0);
	if (d->files->line != before)
		showSelectedFile(w);
	return answer;
}

int far markEvent(window *w, int what)
{
	return markCurrentItem(w, DATA(w)->events, what, 0);
}

int far filesPaneKey(window *w, int key)
{
	int answer;

	answer = listKey(w, DATA(w)->files, key);
	showSelectedFile(w);
	return answer;
}

int far eventsPaneKey(window *w, int key)
{
	return listKey(w, DATA(w)->events, key);
}

/* the files have the upper six lines, the first 13 columns are theirs and the file's own pane has the rest */
void far arrangeFilesWindow(window *w)
{
	place size;

	size.column = 0;
	size.row = 6;
	addPane(w, 1, &size, &eventsPane);
	WHOLE(size) = 13;		/* the columns; no rows: as high as there is room */
	addPane(w, 1, &size, &filePane);
	addPane(w, 0, 0, &filesPane);
}

void far disposeFilesLists(window *w)
{
	filesData *d = w->data;

	if (w && d) {
		dispose(d->files);
		dispose(d->events);
	}
}

/* ---- the list of events */

void far noteDuration(unsigned long time)
{
	if (time > longestEvent)
		longestEvent = time;
}

static void near pascal addEvent(fileRecord *f, transfer *t)
{
	int hasRoom = 1;

	if (fileEvents->count > MOST_EVENTS)
		if (wraps)
			cutPairs(fileEvents, 1, 1);
		else
			hasRoom = 0;
	if (hasRoom)
		addPair(fileEvents, f, t);
}

int far addTransferEvent(transfer *t, fileRecord *f)
{
	addEvent(f, t);
	if (t != EV_OPENED && t != EV_CLOSED)
		noteDuration(t->took);
	return 1;
}

int far addFileEvents(fileRecord *f)
{
	if (enoughMemory(FREE_FOR_EVENTS)) {
		addEvent(f, EV_OPENED);
		noteDuration(f->openTime);
		forEach(f->transfers, (visitor)addTransferEvent, f);
		if (f->closed) {
			addEvent(f, EV_CLOSED);
			noteDuration(f->closeTime);
		}
		return 1;
	}
	return 0;
}

#define FILE_OF(p)	((fileRecord *)(p)->first)
#define TRANSFER_OF(p)	((transfer *)(p)->second)
#define HIGH_WORD(n)	(((int *)&(n))[1])

int far compareStarts(pair *a, pair *b)
{
	unsigned long startA, startB;
	unsigned char orderA, orderB;
	int difference;

	switch ((int)a->second) {
	case (int)EV_OPENED:
		startA = FILE_OF(a)->opened;
		orderA = FILE_OF(a)->openOrder;
		break;
	case (int)EV_CLOSED:
		startA = FILE_OF(a)->closed;
		orderA = FILE_OF(a)->closeOrder;
		break;
	default:
		startA = TRANSFER_OF(a)->at;
		orderA = TRANSFER_OF(a)->order;
	}
	switch ((int)b->second) {
	case (int)EV_OPENED:
		startB = FILE_OF(b)->opened;
		orderB = FILE_OF(b)->openOrder;
		break;
	case (int)EV_CLOSED:
		startB = FILE_OF(b)->closed;
		orderB = FILE_OF(b)->closeOrder;
		break;
	default:
		startB = TRANSFER_OF(b)->at;
		orderB = TRANSFER_OF(b)->order;
	}
	if (startA == startB)
		return orderA - orderB;
	if ((difference = HIGH_WORD(startA) - HIGH_WORD(startB)) != 0)
		return difference;
	return compareNumbers(startA, startB);
}

/* the longest first */
int far compareDurations(pair *a, pair *b)
{
	unsigned long timeA, timeB;
	int difference;

	switch ((int)a->second) {
	case (int)EV_OPENED:
		timeA = FILE_OF(a)->openTime;
		break;
	case (int)EV_CLOSED:
		timeA = FILE_OF(a)->closeTime;
		break;
	default:
		timeA = TRANSFER_OF(a)->took;
	}
	switch ((int)b->second) {
	case (int)EV_OPENED:
		timeB = FILE_OF(b)->openTime;
		break;
	case (int)EV_CLOSED:
		timeB = FILE_OF(b)->closeTime;
		break;
	default:
		timeB = TRANSFER_OF(b)->took;
	}
	if ((difference = HIGH_WORD(timeB) - HIGH_WORD(timeA)) != 0)
		return difference;
	return compareNumbers(timeB, timeA);
}

typedef int (far *comparer)(void *a, void *b);

void far sortEvents(void)
{
	sortPairList(fileEvents, sortedBy == BY_START ? (comparer)compareStarts : (comparer)compareDurations);
}

/* makes the list of events anew from the files */
void far listEvents(filesData *d)
{
	int count;
	int n, room;

	count = listCount(fileRecords);
	freeListOfPairs(fileEvents);
	room = count * 2;
	for (n = 1; n <= count; n++)
		room += listCount(((fileRecord *)listItem(fileRecords, n))->transfers);
	d->events->from.items.lines = fileEvents = newPairList(smaller(MOST_EVENTS, room));
	longestEvent = 0;
	forEach(fileRecords, (visitor)addFileEvents, 0);
	sortEvents();
	staleFiles = 0;
}

void far showFilesWindow(window *w)
{
	filesData *d = w->data;

	if (staleFiles)
		listEvents(d);
	selectFirst(d->files);
	selectFirst(d->events);
	if (w == frontWindow && !menusOpen && !dialogState) {
		showFilesPane(w, PS_DRAW);
		showEventsPane(w, PS_DRAW);
		describeFile(w);
	} else {
		redraw = 1;
		changeOfKind(w, W_FILES);
	}
}

/* ---- the lines of the two lists */

void far fileLine(char *to, fileRecord *f)
{
	strcpy(to, nameIn(f->name));
}

void far eventLine(char *to, fileRecord *f, transfer *t)
{
	char *what;
	unsigned long start, time;
	int length;
	int room;
	char startText[20];

	switch ((int)t) {
	case (int)EV_OPENED:
		what = "Open";
		start = f->opened;
		time = f->openTime;
		break;
	case (int)EV_CLOSED:
		what = "Close";
		start = f->closed;
		time = f->closeTime;
		break;
	default:
		what = t->writes == 0 ? "Read" : "Write";
		start = t->at;
		time = t->took;
	}
	if (shownAs == AS_GRAPH) {
		sprintf(to, "%-5s %2d %10s \xB3", what, f->handle, timeText(time));
		length = strlen(to);
		room = insideWidth(filesWin) - length - 1;
		if (longestEvent && room > 0)
			fillText(to + length, COUNT_BAR, time * room / longestEvent);
	} else {
		strcpy(startText, timeText(start));
		sprintf(to, "At %s %s handle %d took %s", startText, what, f->handle, timeText(time));
	}
}

/* ---- the window */

int far pascal openFilesWindow(place *size)
{
	rectangle frame;
	place *wanted;
	window *w;
	filesData *d;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (!showKind(W_FILES)) {
		if (size)
			wanted = size;
		else
			wanted = &filesWindowSize;
		placeAtCursor(&frame, wanted);
		if ((filesWin = w = buildWindow(&frame, &filesWindowType)) != 0) {
			d = w->data;
			if ((d->files = buildListPane((lineFormatter)fileLine, fileRecords, LP_LIST)) == 0
			|| (d->events = buildListPane((lineFormatter)eventLine, fileEvents, LP_PAIRS)) == 0)
				return noRoomForWindow(w);
			redraw = 1;
			setCurrentTitle(w, filesTitle);
			addWindow(w);
			staleFiles = 1;
			showFilesWindow(w);
			changePane(w, FILES_PANE);
		} else
			return 0;
	}
	return 1;
}

int far toggleFileCollection(window *w)
{
	wantedKinds.files = 1 - wantedKinds.files;
	return 0;
}

int far toggleFileDetail(window *w)
{
	detailed = 1 - detailed;
	return 0;
}

int far toggleWhenFull(window *w)
{
	wraps = 1 - wraps;
	return 0;
}

char * far collectionSetting(void)
{
	return settingTexts[1 - wantedKinds.files];
}

char * far detailSetting(void)
{
	return settingTexts[1 - detailed];
}

/* bug of 2.0's (seen by running): the two texts are the wrong way round: with "Stop" in the menu the oldest records are dropped,
   and with "Wrap", which is what it is at the start, nothing more is recorded */
char * far whenFullSetting(void)
{
#ifdef BC30
	return wraps ? "Wrap" : "Stop";
#else
	return wraps ? "Stop" : "Wrap";
#endif
}

/* ---- the record of the files */

void far startFileLists(void)
{
	fileRecords = newList(0);
	fileEvents = newPairList(0);
}

int far disposeFile(fileRecord *f)
{
	disposeListAndItems(f->transfers);
	dispose(f->name);
	return 1;
}

void far forgetFiles(void)
{
	window *w;

	forEach(fileRecords, (visitor)disposeFile, 0);
	disposeItems(fileRecords);
	freeListOfPairs(fileEvents);
	fileEvents = newPairList(0);
	lastTime = 0;
	nextOrder = 0;
	if ((w = findKind(W_FILES)) != 0) {
		DATA(w)->events->from.items.lines = fileEvents;
		changeOfKind(w, W_FILES);
	}
}

/* 0 when too little memory is left */
void * far newRecord(int size)
{
	return freeMemory() >= FREE_FOR_RECORD ? newZeroed(size) : 0;
}

char *standardNames[] = { "*STDIN", "*STDOUT", "*STDERR", "*STDAUX", "*STDPRN" };
#define STANDARD_HANDLES 5

/* the file that has HANDLE now, or 0. The five standard ones are put into the list when they are used first.
   bug (seen by running): an open that failed is in the list too, with the error code of DOS as its handle. After one with
   "File not found", which is 2, all that goes to *STDERR counts for the file that is not there */
fileRecord * far fileWithHandle(int handle)
{
	fileRecord *f;
	fileRecord *added;
	int n;

	for (n = listCount(fileRecords); n > 0; n--) {
		if ((f = listItem(fileRecords, n))->handle == handle)
			return f;
	}
	if (handle < STANDARD_HANDLES) {
		fileOpened(handle, standardNames[handle], FO_OPENED);
		if ((added = listItem(fileRecords, listCount(fileRecords))) != 0) {
			added->openTime = 0;
			return added;
		}
	}
	return 0;
}

void far fileOpens(void)
{
	callStart = *clockTarget;
}

/* without memory for another file, the first one goes or nothing is recorded, as `wraps' says */
void far fileOpened(int handle, char *name, char how)
{
	unsigned long now;
	fileRecord *f;

	f = newRecord(sizeof(fileRecord));
	if (!f) {
		if (wraps) {
			disposeFile(listItem(fileRecords, 1));
			removeRange(fileRecords, 1, 1, 1);
			f = newRecord(sizeof(fileRecord));
		}
		if (!f)
			return;
	}
	if (detailed && how != FO_FAILED)
		f->transfers = newList(0);
	f->handle = handle;
	f->name = copyText(name);
	f->opened = callStart;
	if (!profileMode)
		f->opened += totalTime - startTicks;
	f->how = how;
	f->openTime = (now = *clockTarget) - callStart;
	if (callStart > lastTime) {
		lastTime = now;
		nextOrder = 0;
	}
	f->openOrder = nextOrder++;
	addItem(fileRecords, f);
}

void far fileCloses(int handle)
{
	callStart = *clockTarget;
	waitingHandle = handle;
}

void far fileClosed(int went)
{
	unsigned long now;
	fileRecord *f;

	f = fileWithHandle(waitingHandle);
	if (f) {
		f->closed = callStart;
		if (!profileMode)
			f->closed += totalTime - startTicks;
		f->closeTime = (now = *clockTarget) - callStart;
		if (callStart > lastTime) {
			lastTime = now;
			nextOrder = 0;
		}
		f->closeOrder = nextOrder++;
	}
}

void far fileReads(int handle)
{
	callStart = *clockTarget;
	waitingHandle = handle;
}

/* bugs (read, not run): when DOS gave back an error, its code counts as the number of bytes. And if the file has no list of
   transfers, because "Detail" was off when it was opened, each transfer is a block that addItem() does not take and nobody frees */
void far addTransfer(int bytes, char went, char writes)
{
	unsigned long now;
	unsigned long took;
	fileTotals *totals;
	fileRecord *f;
	transfer *t;

	f = fileWithHandle(waitingHandle);
	if (f) {
		totals = writes == 0 ? &f->reads : &f->writes;
		totals->bytes += (unsigned)bytes;
		totals->count++;
		totals->time += took = (now = *clockTarget) - callStart;
		if (detailed) {
			t = 0;
			if (listCount(f->transfers) < MOST_TRANSFERS)
				t = newRecord(sizeof(transfer));
			if (!t && wraps) {
				removeRange(f->transfers, 1, 1, 1);
				t = newRecord(sizeof(transfer));
			}
			if (t) {
				t->writes = writes;
				t->at = callStart;
				if (!profileMode)
					t->at += totalTime - startTicks;
				t->took = took;
				t->bytes = bytes;
				if (callStart > lastTime) {
					lastTime = now;
					nextOrder = 0;
				}
				t->order = nextOrder++;
				addItem(f->transfers, t);
			}
		}
	}
}

void far fileWasRead(int bytes, int went)
{
	addTransfer(bytes, went, 0);
}

void far fileWrites(int handle)
{
	callStart = *clockTarget;
	waitingHandle = handle;
}

void far fileWasWritten(int bytes, int went)
{
	addTransfer(bytes, went, 1);
}

/* ---- printing */

/* prints nothing: the files themselves are not in the printed text, only the events */
int far printFile(int n)
{
	return 1;
}

int far printEvent(int n)
{
	int width;
	int length;
	char *what;
	char *end;
	unsigned long start, time;
	int room;
#ifdef BC30
	char line[PRINTED_LINE];
#else
#define line	scratch
#endif
	char startText[20];
	fileRecord *f;
	transfer *t;

	width = paperWide();
	f = firstOfPair(fileEvents, n);
	t = secondOf(fileEvents, n);
	switch ((int)t) {
	case (int)EV_OPENED:
		what = "Open";
		start = f->opened;
		time = f->openTime;
		break;
	case (int)EV_CLOSED:
		what = "Close";
		start = f->closed;
		time = f->closeTime;
		break;
	default:
		what = t->writes == 0 ? "Read" : "Write";
		start = t->at;
		time = t->took;
	}
	if (shownAs == AS_GRAPH) {
		sprintf(line, "%-5s %2d %10s %c", what, f->handle, timeText(time), printedLines[printsGraphics]);
#ifdef BC30				/* match: the sum begins with what strlen() gave */
		end = line + (length = strlen(line));
#else
		length = strlen(line);
		end = line + length;
#endif
		room = width - length;
		if (longestEvent && room)
			fillText(end, printedBars[printsGraphics], time * room / longestEvent);
	} else {
		strcpy(startText, timeText(start));
		sprintf(line, "At %s %s handle %d for %s", startText, what, f->handle, timeText(time));
	}
	putALine(line);
	return 1;
#ifndef BC30
#undef line
#endif
}

void far pascal printFiles(window *w)
{
	int count;
	int fileCount;
	int n;
	filesData *d = w->data;

	if ((fileCount = count = getSizeOfList(d->files)) != 0) {
		printLine("File access statistics");
		for (n = 1; n <= count; n++)
			printFile(n);
		printLine("");
	}
	if ((count = getSizeOfList(d->events)) != 0) {
		if (!fileCount)
			printLine("File access statistics");
		for (n = 1; n <= count; n++)
			printEvent(n);
		printLine("");
	}
}

/* ---- the files in a statistics file .tfs: records with an id and a length, as in the configuration file (CONFFILE.C). The
   first is FILES_BEGIN */
#define FR_FILE		0x8001		/* a fileRecord */
#define FR_TRANSFER	0x8003		/* a transfer ... */
#define FR_OWNER	0x8004		/* ... and the number of its file */
#define FR_NAME		0x8005		/* of the last file */
#define FR_END		0x8006
#define LONGEST_NAME	81

void far pascal writeFiles(int file)
{
	transfer *t;
	int n;
	int count;
	int k;
	int transferCount;
	fileRecord *f;

	count = listCount(fileRecords);
	writeRecordToFile(file, FILES_BEGIN, 0, 0);
	for (n = 1; n <= count; n++) {
		writeRecordToFile(file, FR_FILE, sizeof(fileRecord), f = listItem(fileRecords, n));
		writeRecordToFile(file, FR_NAME, strlen(f->name) + 1, f->name);
		transferCount = listCount(f->transfers);
		for (k = 1; k <= transferCount; k++) {
			t = listItem(f->transfers, k);
			writeRecordToFile(file, FR_TRANSFER, sizeof(transfer), t);
			writeRecordToFile(file, FR_OWNER, sizeof(int), &n);
		}
	}
	writeRecordToFile(file, FR_END, 0, 0);
}

/* bug (read, not run): when there was no memory for a file, its name goes through F, which is 0 then */
int far pascal readFiles(register int file)	/* match: register */
{
	window *w;
	fileRecord *f = 0;
	transfer *t;
	int failed = 0;
	int done = 0;
	int length;
	int number;
	unsigned id;
#ifdef BC30
	int paneBefore;
#else
#define paneBefore	n
#endif
	fileRecord record;
	transfer readTransfer;
	int n;

	forgetFiles();
	while (!done) {
		n = 0;
		switch (id = readHeader(file, &length)) {
		case FR_FILE:
			readRecordFromFile(file, n = smaller(length, sizeof(fileRecord)), &record);
			record.transfers = newList(0);
			record.name = 0;
			if ((f = newRecord(sizeof(fileRecord))) != 0) {
				*f = record;
				addItem(fileRecords, f);
			}
			break;
		case FR_TRANSFER:
			readRecordFromFile(file, n = smaller(length, sizeof(transfer)), &readTransfer);
			if ((t = newRecord(sizeof(transfer))) != 0)
				*t = readTransfer;
			if (!skipRecord(file, length - n))
				failed = 1;
			if (readHeader(file, &length) != FR_OWNER) {
				failed = 1;
				break;
			}
			readRecordFromFile(file, n = smaller(length, sizeof(int)), &number);
			if (t)
				addItem(((fileRecord *)listItem(fileRecords, number))->transfers, t);
			break;
		case FR_NAME:
			readRecordFromFile(file, n = smaller(length, LONGEST_NAME), scratch);
			f->name = copyText(scratch);
			break;
		case FR_END:
			done = 1;
			break;
		default:
			failed = 1;
		}
		if (!skipRecord(file, length - n))
			failed = 1;
	}
	if ((w = findKind(W_FILES)) != 0) {
		paneBefore = w->pane;
		showFilesWindow(w);
		changePane(w, paneBefore);
	}
	return failed;
#ifndef BC30
#undef paneBefore
#endif
}

/* ---- "Display options" */
#define ITEM_SHOW	1
#define ITEM_SORT	4
#define ITEM_OK		6

extern dialogItem optionItems[];
dialog displayDialog = { { 0, 0 }, { 30, 8 }, 1, 0, 0, ITEM_SHOW, "Display options", optionItems };
dialogItem optionItems[] = {
	{ DI_TEXT, { 1, 0 }, { 15, 2 }, BOX, "Display" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Graph", 'G', { 0 }, BY_VERSION(319, 327), HT_FILES_KIND },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Detail", 'D', { 0 }, BY_VERSION(319, 327), HT_FILES_KIND },
	{ DI_TEXT, { 1, 4 }, { 15, 2 }, BOX, "Sort" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Start time", 'S', { 0 }, BY_VERSION(317, 325), HT_FILES_SORT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Duration", 'r', { 0 }, BY_VERSION(317, 325), HT_FILES_SORT },
	{ DI_BUTTON, { 20, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 20, 3 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 20, 5 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(318, 435), HT_HELP },
	{ DI_END }
};

int far displayOptionsEvent(dialog *d, int item, int event)
{
	int which;
	int changed;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_SHOW, shownAs);
		selectRadioButton(d, ITEM_SORT, sortedBy);
		d->first = shownAs + ITEM_SHOW;
		break;
	case DE_DONE:
		if (item == ITEM_OK) {
			changed = 0;
			if ((which = whichIsOn(d, ITEM_SHOW)) != shownAs) {
				shownAs = which;
				changed = 1;
			}
			if ((which = whichIsOn(d, ITEM_SORT)) != sortedBy) {
				sortedBy = which;
				sortEvents();
				changed = 1;
			}
			if (changed) {
				staleFiles = 1;
				redraw = 1;
				changeOfKind(frontWindow, W_FILES);
			}
		}
		break;
	}
	return 0;
}

int far askDisplayOptions(window *w)
{
	return runDialogBox(&displayDialog, (dialogHandler)displayOptionsEvent, 0);
}
