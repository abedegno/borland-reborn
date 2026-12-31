/* target: ovr069 */
/* tdw: seg041_02CE */
/* td286: seg068 */
/* td286 bc30: seg072 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr070 */
/* tdw bc30: seg053_03E0 */
/* td bc30: ovr070 ovr071 */
/* LOGWIN.C: the Log window, and the file that the log can go to as well. The functions of the window's pane are in an
   overlay of their own */
#include <fcntl.h>
#include <sys\stat.h>
#include <io.h>
#include "MESSAGES.H"
#include "HINTTEXT.H"
#include "ASK.H"
#ifdef BC30
#include "DIALOG.H"
#endif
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
#include "HINTTEXT.H"
#ifdef BC30
#include "CLIPBRD.H"
#endif

#define FREE_FOR_LINE	2048		/* bytes of memory that must be there for another line */
#define ASK_FILE_NAME	20		/* headings: "Enter log file name" */
#define ASK_COMMENT	21		/* "Enter comment to add to end of log" */
#define LOG_ERROR	BY_VERSION(28, 25)		/* errors: "Error opening file %s" */
#define ALREADY_LOGGING	BY_VERSION(30, 27)
#ifdef BC30
#define LOGGING_TEXT	"Logging              On"
#else
#define LOGGING_TEXT	"Logging       On"
#endif

#if defined(BC30) && !defined(TD286)		/* match: the order in memory */
static list *logLines;
#endif
static readFile *logFile;			/* or 0 */
#if !defined(BC30) || defined(TD286)
static list *logLines;				/* texts; at most logLength of them */
#endif
#ifndef TD286					/* TD286.EXE knows nothing of Windows */
static list *typedHandles;			/* what was typed as a starting handle */
#endif

char *logTitles[] = { logTitle, "Log to " };
char *pausedText = " (Paused)";
char logging = 1;			/* 0: paused */
#ifndef TD286
char globalHeapText[] = "Global heap", localHeapText[] = "Local heap", moduleListText[] = "Module list";
#endif

extern menuItem MENU_FAR logItems[];
#if defined(BC30) && defined(TD286)
void far clipOfLog(window *w, int what);
#endif

menu MENU_FAR logMenu = { logItems, 0, 0, 0, ML_FIRST, 'A' - '@' };
menuItem MENU_FAR logItems[] = {
	{ "Open log file", 'O', openLogOutput, 0, MF_ASKS, BY_VERSION(180, 182), 0, 0, MI_CLOSES, HT_LOG_OPEN },
	{ "Close log file", 'C', closeLogFile, 0, 0, BY_VERSION(181, 183), 0, 0, MI_CLOSES, HT_LOG_CLOSE },
	{ LOGGING_TEXT, 'L', (menuCommand)toggleLogging, pauseSetting, 0, BY_VERSION(183, 185), 0, 0, MI_SETTING, HT_LOG_LOGGING },
	{ "Add comment", 'A', (menuCommand)putComment, 0, MF_ASKS, BY_VERSION(378, 389), 0, 0, MI_CLOSES, HT_LOG_COMMENT },
	{ "Erase log", 'E', (menuCommand)dropLogContents, 0, 0, BY_VERSION(182, 184), 0, 0, MI_CLOSES, HT_LOG_ERASE },
#if !defined(TD286) || defined(BC30)
	{ "Display Windows info", 'D', (menuCommand)showWindowsHeaps, 0, MF_ASKS, BY_VERSION(605, 619), 0, 0, MI_CLOSES, HT_HEAP_DISPLAY },
#endif
	{ 0 }
};
#define LOG_HELP	BY_VERSION(369, 380)		/* number of a help text */
#ifdef BC30
paneType logPane = { drawLog, passLogKey, clipOfLog, markLogLine, (void *)&logMenu, 0, LOG_HELP };
#else
paneType logPane = { drawLog, passLogKey, 0, markLogLine, (void *)&logMenu, LOG_HELP };
#endif
place leastLog = { 30, 6 }, logSize = { 45, 8 };
windowType logWindow = { &leastLog, SET_OTHER, WB_SINGLE, arrangeLogPane, disposeLogList, W_LOG, sizeof(listPane *), LOG_HELP };
char logBanner[] = "Turbo Debugger Log\r\n";

/* ---- the window's pane: a list pane (LISTPANE.C) */
#ifndef TDW
#pragma codeseg LOGPANE_TEXT
#endif
int far passLogKey(window *w, int key)
{
	return listKey(w, *(listPane **)w->data, key);
}

void far drawLog(window *w, int what)
{
	selectPane(w, 1);
	showList(w, *(listPane **)w->data, what);
}

int far markLogLine(window *w, int what)
{
	return markCurrentItem(w, *(listPane **)w->data, what, 0);
}

#ifdef BC30
/* the visitor of forSelectedLines(): line N of the log goes to the clipboard. 0 when there is no memory */
int far copyLogLine(int n, void *context)
{
	clip *c;
	char *text;

	if ((c = newZeroed(sizeof(clip))) != 0) {
		text = copyText(listItem(logLines, n));
		if (text) {
			c->kind = CK_STRING;
			c->of.text = text;
			addToClipboard(c);
			return 1;
		}
		dispose(c);
	}
	return 0;
}

/* a pasted text becomes a line above the selected one. It does not go to the log's file */
void far clipOfLog(window *w, int what)
{
	listPane **l = w->data;
	char *text;

	if (what == PC_COPY)
		forSelectedLines(w, *l, copyLogLine, 0);
	else if (what == PC_PASTE) {
		if ((text = anyClipToPaste(0, 0)) != 0) {
			insertItem(logLines, text, (*l)->line);
			if (listCount(logLines) > logLength)
				removeRange(logLines, 1, 1, 1);
		}
	}
}
#endif

void far arrangeLogPane(window *w)
{
	addPane(w, 0, 0, &logPane);
}

void far disposeLogList(window *w)
{
	listPane **l;

	if (w && (l = w->data) != 0)
		dispose(*l);
}

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
/* the title has the name of the file, and says when the log is paused */
static void near pascal showLogTitle(window *w)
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

/* the window that is there comes to the front; else a new one is opened, with the lines that the log has already */
int far pascal openSizedLog(place *size)
{
	rectangle frame;
#ifndef TD286
	place *wanted;
	listPane **l;
#else
	listPane **l;
	place *wanted;
#endif
	window *w;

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

/* 1 when TEXT is in the file. bug (read, not run): there is only room for 119 characters, and TEXT can have more */
static int near pascal writeToFile(char *text)
{
	char line[122];
	int n;
	int written = 1;

	openIfClosed(logFile);
	seekPosition(logFile, 0L, SEEK_END);
	sprintf(line, "%s\r\n", text);
	if (_write(logFile->handle, line, n = strlen(line)) != n)
		written = 0;
	return written;
}

/* "Open log file": asks for a name, and writes all that is in the window already */
int far openLogOutput(window *w)
{
	int opened = 0;
	char *name;
	char *proposal;

	if (!logFile) {
		proposal = newNameWith("LOG");
		if (proposal && (name = chooseFileName(&headings[ASK_FILE_NAME], proposal, FILE_NEW, 0)) != 0) {
			int handle;

			if ((handle = open(name, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE)) == -1)
				showMessage(&errors[LOG_ERROR], name);
			else {
				close(handle);
				if ((logFile = openBufferedFile(name, O_RDWR | O_BINARY)) != 0) {
					char *text;
					int n;
					int length;

					n = 0;
					logFile->flags |= RF_KEEP;
					showLogTitle(w);
					showWindow(w);
					opened = 1;
					seekPosition(logFile, 0L, SEEK_END);
					length = strlen(logBanner);
#ifdef TD286				/* match: the two compilers keep different ones of the two calls; no single form was found */
					if (_write(logFile->handle, logBanner, length) != length)
						showMessage(&errors[LOG_ERROR], logFile->name);
					else
						while ((text = listItem(logLines, ++n)) != 0)
							if (!writeToFile(text)) {
								showMessage(&errors[LOG_ERROR], logFile->name);
								break;
							}
#else
					if (_write(logFile->handle, logBanner, length) != length)
failed:						showMessage(&errors[LOG_ERROR], logFile->name);
					else
						while ((text = listItem(logLines, ++n)) != 0)
							if (!writeToFile(text)) {
								(void)0;		/* match: keeps the jump over the goto */
								goto failed;
							}
#endif
				}
			}
			dispose(name);
		}
		dispose(proposal);
	} else
		showMessage(&errors[ALREADY_LOGGING]);
	return opened;
}

/* "Close log file" */
int far closeLogFile(window *w)
{
	if (logFile) {
		logFile->flags &= ~RF_KEEP;
#if defined(BC30) && !defined(TD286)
		while (0)
			;		/* match: the compiler takes logFile from memory again behind it. Some empty statement stood here */
#endif
		closeFile(logFile->handle);
		logFile = 0;
		showLogTitle(w);
		showWindow(w);
	}
	return 0;
}

/* "Erase log": only the window, not the file */
int far dropLogContents(void)
{
	removeRange(logLines, 1, listCount(logLines), 1);
	changedKind(W_LOG);
	return 1;
}

/* 0 when it could not be written to the file */
static int near pascal addLine(char *text)
{
	int written = 1;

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

void far pascal recordLine(char *text)
{
	if (logging)
		addLine(text);
}

/* "Add comment" */
int far putComment(void)
{
	char *text;

#ifdef BC30
	text = askTextDialog(&headings[ASK_COMMENT], 0, noText, 1, PASTE_TEXT | PASTE_ENTERS);
#else
	text = askMaybeEmpty(&headings[ASK_COMMENT], noText);
#endif
	if (text) {
		if (logging && !addLine(text))
			showMessage(&errors[LOG_ERROR], logFile->name);
		dispose(text);
		return 1;
	}
	return 0;
}

/* "Logging": while it is paused, nothing goes to the window or to the file */
int far toggleLogging(void)
{
	logging = 1 - logging;
	showLogTitle(frontWindow);
	showWindow(frontWindow);
	return 0;
}

/* the text of this setting, for the menu */
char * far pauseSetting(void)
{
	return noYesBothTexts[logging];
}

/* a line for the log. FORMAT and what follows are as for printf().
   bug (read, not run): a text of more than 79 characters runs over the stack */
void far reportLog(char *format, ...)
{
	char line[80];
	void *arguments;

	arguments = ...;
	vsprintf(line, format, arguments);
	recordLine(line);
}

#ifdef TD286
#ifdef BC30
/* "Display Windows info": the menu has it, but this debugger has none of its code. When it has loaded a program for Windows
   over a link, nothing happens at all, else there is a message */
int far showWindowsHeaps(void)
{
	debugsWindows();
	return 0;
}
#endif
#else
/* recordLine() for a pointer to a function */
void far putString(char *s)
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
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, globalHeapText, 'G', { 0 }, BY_VERSION(606, 620), HT_HEAP_LIST },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, localHeapText, 'L', { 0 }, BY_VERSION(606, 620), HT_HEAP_LIST },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, moduleListText, 'M', { 0 }, BY_VERSION(606, 620), HT_HEAP_LIST },
	{ DI_TEXT, { 1, 5 }, { 20, 3 }, DF_HIDDEN | DF_STOP | DF_GROUP, "Start at" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Top", 'T', { 0 }, BY_VERSION(607, 621), HT_HEAP_START },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Bottom", 'B', { 0 }, BY_VERSION(607, 621), HT_HEAP_START },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Handle", 'H', { 0 }, BY_VERSION(607, 621), HT_HEAP_START },
	{ DI_INPUT, { 2, 10 }, { 18, 1 }, DF_STOP | DF_GROUP, "Starting handle", 'S', INPUT_OF(&typedHandles, PASTE_ANY), BY_VERSION(608, 622), HT_HEAP_HANDLE },
	{ DI_BUTTON, { 24, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 24, 3 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 24, 6 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(609, 623), HT_HELP },
	{ DI_END }
};

/* the handler of the dialog. Only the global heap has a place to start at, so the items for it are off for the other lists */
int far windowsInfoBoxChange(dialog *d, int item, int event, infoChoice *choice)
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
#if !defined(BC30) || defined(TD286)	/* match */
			break;
#endif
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
				return GO_TO(HANDLE_LINE);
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
#endif
#if !defined(TDW) || defined(BC30)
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
#endif
