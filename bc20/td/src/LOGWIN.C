/* target: ovr069 */
/* tdw: seg041_02CE */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr070 */
/* LOGWIN.C: the Log window, and the file that the log can go to as well. The functions of the window's pane are in an
   overlay of their own, ovr070 */
#include <fcntl.h>
#include <sys\stat.h>
#include <io.h>
#include "MESSAGES.H"
#include "ASK.H"
#include "FILES.H"
#include "PROGRAM.H"
#include "LOGWIN.H"
#include "REMOTE.H"
#ifdef TDW
#include "WINHEAP.H"
#endif
#include "CONFIG.H"
#include "TOOLS.H"
#include "TEXTS.H"

#define FREE_FOR_LINE	2048		/* bytes of memory that must be there for another line */
#define ASK_FILE_NAME	20		/* headings: "Enter log file name" */
#define ASK_COMMENT	21		/* "Enter comment to add to end of log" */
#define LOG_ERROR	28		/* errors: "Error opening file %s" */
#define ALREADY_LOGGING	30

readFile *logFile;			/* or 0 */
list *logLines;
list *typedHandles;

char *logTitles[] = { logTitle, "Log to " };
char *pausedText = " (Paused)";
char logging = 1;			/* 0: paused */
char globalHeapText[] = "Global heap", localHeapText[] = "Local heap", moduleListText[] = "Module list";

extern menuItem logItems[];

menu logMenu = { logItems, 0, 0, 0, ML_FIRST, 'A' - '@' };
menuItem logItems[] = {
	{ "Open log file", 'O', openLogOutput, 0, MF_ASKS, 180, 0, 0, MI_CLOSES, 26 },
	{ "Close log file", 'C', closeLogFile, 0, 0, 181, 0, 0, MI_CLOSES, 27 },
	{ "Logging       On", 'L', (menuCommand)toggleLogging, pauseSetting, 0, 183, 0, 0, MI_SETTING, 28 },
	{ "Add comment", 'A', (menuCommand)putComment, 0, MF_ASKS, 378, 0, 0, MI_CLOSES, 29 },
	{ "Erase log", 'E', (menuCommand)dropLogContents, 0, 0, 182, 0, 0, MI_CLOSES, 30 },
	{ "Display Windows info", 'D', (menuCommand)showWindowsHeaps, 0, MF_ASKS, 605, 0, 0, MI_CLOSES, 243 },
	{ 0 }
};
#define LOG_HELP	0x171
paneType logPane = { drawLog, passLogKey, 0, markLogLine, (void *)&logMenu, LOG_HELP };
place leastLog = { 30, 6 }, logSize = { 45, 8 };
windowType logWindow = { &leastLog, 5, WB_SINGLE, arrangeLogPane, disposeLogList, W_LOG, sizeof(listPane *), LOG_HELP };
char logBanner[] = "Turbo Debugger Log\r\n";

/* ---- the window's pane: a list pane (LISTPANE.C) */
#ifndef TDW
#pragma codeseg LOGPANE_TEXT
#endif
int far passLogKey(register window *w, register int key)
{
	return listKey(w, *(listPane **)w->data, key);
}

void far drawLog(register window *w, register int what)
{
	selectPane(w, 1);
	showList(w, *(listPane **)w->data, what);
}

int far markLogLine(register window *w, register int what)
{
	return markCurrentItem(w, *(listPane **)w->data, what, 0);
}

void far arrangeLogPane(register window *w)
{
	addPane(w, 0, 0, &logPane);
}

void far disposeLogList(register window *w)
{
	listPane **l;

	if (w && (l = w->data) != 0)
		dispose(*l);
}

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
static void near pascal showLogTitle(register window *w)
{
	char title[82];

	strcpy(title, logTitles[logFile ? 1 : 0]);
	if (logFile)
		strcat(title, logFile->name);
	if (!logging)
		strcat(title, pausedText);
	setCurrentTitle(w, title);
	addWindow(w);
}

void far closeLog(void)
{
	if (logFile) {
		close(logFile->handle);
		logFile->handle = 0;
		logFile->suspended++;
	}
}

int far pascal openSizedLog(place *size)
{
	rectangle frame;
	place *wanted;
	register window *w;
	register listPane **l;

	if (!showKind(W_LOG)) {
		wanted = size ? size : &logSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &logWindow)) != 0) {
			if (!logLines)
				logLines = newList(0);
			l = w->data;
			redraw = 1;
			if ((*l = buildListPane(0, logLines, LP_LIST)) == 0)
				return noRoomForWindow(w);
			showLogTitle(w);
			changePane(w, 1);
		} else
			return 0;
	}
	return 1;
}

int far openLog(void)
{
	return openSizedLog(0);
}

void far showNewestLine(void)
{
	if (openLog())
		passLogKey(frontWindow, K_CTRL_PGDN);
}

/* 1 when TEXT is in the file. bug: there is room for 119 characters */
static int near pascal writeToFile(char *text)
{
	char line[122];
	register int n;
	register int written = 1;

	openIfClosed(logFile);
	seekPosition(logFile, 0L, SEEK_END);
	sprintf(line, "%s\r\n", text);
	n = strlen(line);
	if (_write(logFile->handle, line, n) != n)
		written = 0;
	return written;
}

/* asks for a name, and writes all that is in the window already */
int far openLogOutput(window *w)
{
	int opened = 0;
	int handle;
	char *text;
	int n;
	int length;
	register char *name;
	register char *proposal;

	if (!logFile) {
		if ((proposal = newNameWith("LOG")) != 0
		&& (name = chooseFileName(&headings[ASK_FILE_NAME], proposal, FILE_NEW, 0)) != 0) {
			if ((handle = open(name, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE)) == -1)
				showMessage(&errors[LOG_ERROR], name);
			else {
				close(handle);
				if ((logFile = openBufferedFile(name, O_RDWR | O_BINARY)) != 0) {
					n = 0;
					logFile->flags = logFile->flags | RF_KEEP;
					showLogTitle(w);
					showWindow(w);
					opened = 1;
					seekPosition(logFile, 0L, SEEK_END);
					length = strlen(logBanner);
					if (_write(logFile->handle, logBanner, length) != length)
failed:						showMessage(&errors[LOG_ERROR], logFile->name);
					else
						while ((text = listItem(logLines, ++n)) != 0)
							if (!writeToFile(text)) {
								(void)0;		/* match: keeps the jump over the goto */
								goto failed;
							}
				}
			}
			dispose(name);
		}
		dispose(proposal);
	} else
		showMessage(&errors[ALREADY_LOGGING]);
	return opened;
}

int far closeLogFile(register window *w)
{
	if (logFile) {
		logFile->flags = logFile->flags & ~RF_KEEP;
		closeFile(logFile->handle);
		logFile = 0;
		showLogTitle(w);
		showWindow(w);
	}
	return 0;
}

int far dropLogContents(void)
{
	removeRange(logLines, 1, listCount(logLines), 1);
	changedKind(W_LOG);
	return 1;
}

/* 0 when it could not be written to the file */
static int near pascal addLine(register char *text)
{
	register int written = 1;

	if (enoughMemory(FREE_FOR_LINE)) {
		if (!logLines)
			logLines = newList(0);
		if (enoughMemory(FREE_FOR_LINE)) {
			addString(logLines, text);
			if (listCount(logLines) > logLength)
				removeRange(logLines, 1, 1, 1);
		}
		if (logFile)
			written = writeToFile(text);
		changedKind(W_LOG);
	}
	return written;
}

void far pascal recordLine(register char *text)
{
	if (logging)
		addLine(text);
}

int far putComment(void)
{
	register char *text;

	if ((text = askMaybeEmpty(&headings[ASK_COMMENT], noText)) != 0) {
		if (logging && !addLine(text))
			showMessage(&errors[LOG_ERROR], logFile->name);
		dispose(text);
		return 1;
	}
	return 0;
}

int far toggleLogging(void)
{
	logging = 1 - logging;
	showLogTitle(frontWindow);
	showWindow(frontWindow);
	return 0;
}

char * far pauseSetting(void)
{
	return noYesBothTexts[logging];
}

void far reportLog(register char *format, ...)
{
	char line[80];
	register void *arguments;

	arguments = ...;
	vsprintf(line, format, arguments);
	recordLine(line);
}

void far putString(register char *s)
{
	recordLine(s);
}

/* ---- "Display Windows info" */
#define GLOBAL_HEAP	1
#define LOCAL_HEAP	2
#define MODULE_LIST	3
#define FROM_TOP	5
#define FROM_BOTTOM	6
#define FROM_HANDLE	7
#define HANDLE_LINE	8
#define OK_BUTTON	9

typedef struct {
	char what;			/* INFO_ */
	int handle;			/* where to start, or START_ */
} infoChoice;
#define INFO_GLOBAL_HEAP	0
#define INFO_LOCAL_HEAP		1
#define INFO_MODULES		2
#define START_TOP		(-1)
#define START_BOTTOM		0

extern dialogItem infoItems[];
dialog infoDialog = { { 0, 0 }, { 35, 13 }, 1, 0, 0, 1, "Windows information", infoItems };
dialogItem infoItems[] = {
	{ DI_TEXT, { 1, 0 }, { 20, 3 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Display" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, globalHeapText, 'G', { 0 }, 606, 0xF4 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, localHeapText, 'L', { 0 }, 606, 0xF4 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, moduleListText, 'M', { 0 }, 606, 0xF4 },
	{ DI_TEXT, { 1, 5 }, { 20, 3 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Start at" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Top", 'T', { 0 }, 607, 0xF5 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Bottom", 'B', { 0 }, 607, 0xF5 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Handle", 'H', { 0 }, 607, 0xF5 },
	{ DI_INPUT, { 2, 10 }, { 18, 1 }, DF_STOP | DF_GROUP, "Starting handle", 'S', { &typedHandles }, 608, 0xF6 },
	{ DI_BUTTON, { 24, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, 33, 0xE2 },
	{ DI_BUTTON, { 24, 3 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, 34, 0xE3 },
	{ DI_BUTTON, { 24, 6 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 609, 0xE4 },
	{ DI_END }
};

int far windowsInfoBoxChange(register dialog *d, int item, int event, register infoChoice *choice)
{
	union {
		unsigned long number;
		int handle;
	} start;
	int valid = 1;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, FROM_TOP, 0);
		selectRadioButton(d, GLOBAL_HEAP, 0);
		refreshItem(d, FROM_TOP);
		refreshItem(d, FROM_BOTTOM);
		refreshItem(d, FROM_HANDLE);
		setItemOff(d, HANDLE_LINE);
		return 1;
	case DE_CHANGED:
		switch (item) {
		case FROM_TOP:
		case FROM_BOTTOM:
			setItemOff(d, HANDLE_LINE);
			break;
		case FROM_HANDLE:
			refreshItem(d, HANDLE_LINE);
			break;
		case GLOBAL_HEAP:
			refreshItem(d, FROM_TOP);
			refreshItem(d, FROM_BOTTOM);
			refreshItem(d, FROM_HANDLE);
			if (whichIsOn(d, FROM_TOP) == FROM_HANDLE - FROM_TOP)
				refreshItem(d, HANDLE_LINE);
			break;
		case LOCAL_HEAP:
		case MODULE_LIST:
			setItemOff(d, FROM_TOP);
			setItemOff(d, FROM_BOTTOM);
			setItemOff(d, FROM_HANDLE);
			setItemOff(d, HANDLE_LINE);
			break;
		}
		break;
	case DE_DONE:
		switch (item) {
		case OK_BUTTON:
			choice->what = whichIsOn(d, GLOBAL_HEAP);
			switch (whichIsOn(d, FROM_TOP)) {
			case FROM_HANDLE - FROM_TOP:
				valid = readNumber(itemText(d, HANDLE_LINE), &start.number);
				break;
			case FROM_TOP - FROM_TOP:
				start.handle = START_TOP;
				break;
			case FROM_BOTTOM - FROM_TOP:
				start.handle = START_BOTTOM;
				break;
			}
			if (valid)
				choice->handle = start.handle;
			else
				return HANDLE_LINE + 1;
		}
	}
	return 0;
}

/* who makes the lines: the kernel of the debugged Windows, or for Turbo Debugger for Windows a part of itself */
#ifdef TDW
#define GLOBAL_HEAP_LINES(start)	globalHeapLines(start, putString)
#define LOCAL_HEAP_LINES()	localHeapLines(putString)
#define MODULE_LINES()		moduleLines(putString)
#else
#define GLOBAL_HEAP_LINES(start)	getLines(INFO_GLOBAL_HEAP, start, putString)
#define LOCAL_HEAP_LINES()	getLines(INFO_LOCAL_HEAP, 0, putString)
#define MODULE_LINES()		getLines(INFO_MODULES, 0, putString)
#endif

int far showWindowsHeaps(void)
{
	infoChoice choice;

#ifndef TDW
	if (debugsWindows()) {
		if (!hasProgramName())
			showMessage(&errors[NO_PROGRAM_HERE]);
#endif
		if (runDialogBox(&infoDialog, (dialogHandler)windowsInfoBoxChange, &choice)) {
			hidePointer();
			switch (choice.what) {
			case INFO_GLOBAL_HEAP:
				recordLine(globalHeapText);
				GLOBAL_HEAP_LINES(choice.handle);
				break;
			case INFO_LOCAL_HEAP:
				recordLine(localHeapText);
				LOCAL_HEAP_LINES();
				break;
			case INFO_MODULES:
				recordLine(moduleListText);
				MODULE_LINES();
				break;
			}
			showPointer();
		}
#ifndef TDW
	}
#endif
	return 0;
}
