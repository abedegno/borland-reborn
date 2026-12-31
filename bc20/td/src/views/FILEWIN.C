/* target: ovr124 */
/* tprof: ovr140 ovr141 */
/* tdw: seg018_0E64 */
/* td286: seg059 */
/* td286 bc30: seg063 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr125 */
/* td bc30: ovr130 ovr131 */
/* tprof bc30: ovr151 ovr152 */
/* tdw bc30: seg022_0000 */
/* tprofw bc30: seg039_1846 */
/* FILEWIN.C: the File window, which shows a file of the disk as text or as bytes. The functions of its pane are in an
   overlay of their own. VIEWFILE.C does the work.
   Turbo Profiler shows only text there */
#include <fcntl.h>
#include "MESSAGES.H"
#include "COMMANDS.H"
#include "ASK.H"
#include "FILEWIN.H"
#include "HINTTEXT.H"
#include "CONFIG.H"
#include "SHELL.H"
#include "TEXTS.H"
#if defined(BC30) && !defined(PROFILER)
#include "CLIPBRD.H"
#include "MEMORY.H"
#endif
#ifdef PROFILER
#include "AREALIST.H"

#define ASK_FILE	BY_VERSION(22, 23)	/* headings: "Enter name of file to view" */
#define CANNOT_OPEN	42		/* errors: "Error opening file %s" */
#define filePane	diskFilePane	/* FILESWIN.C has a filePane */
#else
#define ASK_FILE	19		/* headings: "Enter name of file to view" */
#define CANNOT_OPEN	BY_VERSION(29, 26)		/* errors: "Error writing log file %s"; in 3.0 "Error opening file %s" */
#endif
#define TITLE_SIZE	81
#define TITLE_FREE	26		/* columns of the frame that the name must leave free */

/* what a File window keeps */
typedef struct {
	fileView *view;
	char *name;
#ifndef PROFILER
	char mode;			/* FM_ */
#endif
	list *places;			/* what was typed: numbers of lines, ... */
	list *searches;
	list *bytes;			/* Turbo Profiler has it, but does not use it */
} fileData;
#define DATA(w)		((fileData *)(w)->data)
#define FM_UNKNOWN	0		/* look at the file first */
#define FM_TEXT		1
#define FM_BYTES	2
#define FIRST_BYTES	128		/* a file is text when none of so many is above 7Fh */

static list *fileNames;			/* what was typed as the name of a file */

extern menuItem MENU_FAR fileItems[];

menu MENU_FAR fileMenu = { fileItems, 0, 0, 0, ML_FIRST, 'S' - '@' };
menuItem MENU_FAR fileItems[] = {
#ifdef PROFILER
	{ gotoText, 'G', jumpToLine, 0, BY_VERSION(0, MF_ASKS), BY_VERSION(371, 378), 0, 0, MI_CLOSES, HT_TEXT_LINE },
	{ searchText, 'S', findText, 0, BY_VERSION(0, MF_ASKS), BY_VERSION(372, 379), 0, 0, MI_CLOSES, HT_TEXT_SEARCH },
	{ nextText, 'N', repeatSearch, 0, 0, BY_VERSION(373, 380), 0, 1, MI_CLOSES, HT_TEXT_NEXT },
	{ "File", 'F', (menuCommand)chooseOtherFile, 0, MF_ASKS, BY_VERSION(374, 381), 0, 0, MI_CLOSES, HT_TEXT_FILE },
#ifndef TDW				/* no editor can be started */
	{ editText, 'E', (menuCommand)editThisFile, 0, 0, BY_VERSION(375, 382), 0, 0, MI_CLOSES, HT_TEXT_EDIT },
#endif
#else
	{ gotoText, 'G', jumpToLine, 0, MF_ASKS, BY_VERSION(224, 226), 0, 0, MI_CLOSES, HT_FILE_GOTO },
	{ searchText, 'S', findText, 0, MF_ASKS, BY_VERSION(225, 227), 0, 0, MI_CLOSES, HT_FILE_SEARCH },
	{ nextText, 'N', repeatSearch, 0, 0, BY_VERSION(226, 228), 0, 1, MI_CLOSES, HT_FILE_NEXT },
	{ "Display as        ", 'D', (menuCommand)changeDisplayMode, displayAs, 0, BY_VERSION(227, 229), 0, 0, MI_SETTING, HT_FILE_DISPLAY_AS },
	{ fileTitle, 'F', (menuCommand)chooseOtherFile, 0, MF_ASKS, BY_VERSION(355, 366), 0, 0, MI_CLOSES, HT_FILE_FILE },
#ifndef TDW				/* no editor can be started */
	{ editText, 'E', (menuCommand)editThisFile, 0, MF_ASKS, BY_VERSION(228, 230), 0, 0, MI_CLOSES, HT_FILE_EDIT },
#endif
#endif
	{ 0 }
};
#ifdef PROFILER
#define FILE_HELP	BY_VERSION(376, 383)		/* number of a help text */
#else
#define FILE_HELP	BY_VERSION(132, 135)
#endif
#if defined(BC30) && !defined(PROFILER)
#define CLIP_FILE	clipFile
#else
#define CLIP_FILE	0
#endif
paneType filePane = { drawFile, useFileKey, CLIP_FILE, markFileLine, (void *)&fileMenu, CLICK_AND_HELP(0, FILE_HELP) };
place leastFile = { 30, 4 }, usualFileSize = { 50, 8 };
windowType fileWindow = { &leastFile, SET_TEXT, WB_SINGLE, arrangeFile, fileWindowClosed, W_FILE, sizeof(fileData), FILE_HELP };

/* ---- the window's pane */
#ifndef TDW
#pragma codeseg FILEPANE_TEXT
#endif
void far closeFileView(window *w)
{
	fileData *d = DATA(w);

	if (d->view) {
		disposeView(d->view);
		d->view = 0;
	}
}

void far drawFile(window *w, int what)
{
	selectPane(w, 1);
	showView(w, DATA(w)->view, what);
}

int far useFileKey(window *w, int key)
{
	return viewKey(w, DATA(w)->view, key);
}

int far markFileLine(window *w, int what)
{
	return markView(w, DATA(w)->view, what);
}

#if defined(BC30) && !defined(PROFILER)
/* the pane's function for the clipboard: the byte at the cursor, or the marked text or the name there. Bytes can be pasted, too */
void far clipFile(window *w, int what)
{
	char *text;
	fileData *d = DATA(w);

	if (what == PC_COPY) {
		clip *c;

		if ((c = newZeroed(sizeof(clip))) != 0) {
			fileData *d = DATA(w);

			if (d->mode == FM_BYTES) {
				if ((text = newBlock(1)) != 0) {
					c->kind = CK_FILE;
					c->of.file.name = copyText(d->name);
					c->of.file.position = cursorLine(d->view);	/* the line, not the place of the byte (read, not run) */
					c->of.file.bytes = text;
					c->of.file.count = 1;
					*text = byteAtCursor(d->view);
					addToClipboard(c);
				} else
					dispose(c);
			} else {
				text = textAtCursor(d->view);
				if (text) {
					c->kind = CK_STRING;
					c->of.text = text;
					addToClipboard(c);
				} else
					dispose(c);
			}
		}
	} else if (what == PC_PASTE)
		if (d->mode == FM_BYTES) {
			int size;

			if ((size = bytesToPaste(&text, 0, 0)) != 0)
				writeBytes(w, d->view, text, size);
		}
}

#endif
void far fileWindowClosed(window *w)
{
	fileData *d;

	if (w && (d = DATA(w)) != 0) {
		dispose(d->name);
		closeFileView(w);
	}
}

#ifdef PROFILER
/* no areas are marked here */
int far chooseFileColour(window *w, int line)
{
	startMark = ' ';
	areaCharacter = ' ';
	return w->colours->sourceText | w->colours->background;
}
#endif

/* the lines are read again, from the first column on */
void far pascal dropFileLines(window *w)
{
	fileData *d = DATA(w);

	if (d->view) {
		d->view->shift = 0;
		forgetLines(d->view);
	}
}

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
void far arrangeFile(window *w)
{
	dropFileLines(w);
	addPane(w, 0, 0, &filePane);
}

char * far askFileToView(void)
{
	return chooseFileName(&headings[ASK_FILE], anyFile, FILE_EXISTS, &fileNames);
}

#ifndef PROFILER
/* the handle, or 0 */
static int far openForView(fileData *d)
{
	int handle;

	if ((handle = openView(d->view, d->name, O_RDWR | O_BINARY)) == 0)
		handle = openView(d->view, d->name, O_RDONLY | O_BINARY);
	return handle;
}
#endif

#ifdef BC30
void far showFileTitle(window *w)
{
	char title[90];
	fileData *d = DATA(w);

	strcpy(title, "File ");
	strncat(title, d->name, TITLE_SIZE - strlen(title));
	shortenText(title + 5, widthOf(&w->frame) - TITLE_FREE);
	setCurrentTitle(w, title);
}

#endif

/* open the file that the window's data names, and show it; 0 when that fails. Until the user has chosen, Turbo Debugger shows a file
   as bytes when one of its first ones is above 7Fh */
#ifdef PROFILER
static int near pascal showFile(window *w)
{
	int handle;
	readFile *f;
#ifndef BC30
	char title[90];
#endif
	fileData *d = DATA(w);

	closeFileView(w);
	d->view = newFileView(chooseFileColour);
	if ((handle = openView(d->view, d->name, O_RDWR | O_BINARY)) == 0)
		handle = openView(d->view, d->name, O_RDONLY | O_BINARY);
	if (handle > 0) {
		f = fileOfHandle(&handle);
		seekPosition(f, 0L, SEEK_SET);
		d->view->kind = FV_ARROWS;
#ifdef BC30
		showFileTitle(w);
#else
		strcpy(title, "File ");
		strncat(title, d->name, TITLE_SIZE - strlen(title));
		setCurrentTitle(w, title);
#endif
		drawFile(w, PS_DRAW);
		return 1;
	}
	return 0;
}
#else
static int near pascal showFile(window *w)
{
	int handle;
#ifndef BC30
	char title[90];
#endif
#ifdef BC30
	char *mode;
	fileData *d = DATA(w);
#else
	fileData *d = DATA(w);
	char *mode;
#endif

	closeFileView(w);
	d->view = newFileView(0);
	if ((handle = openForView(d)) > 0) {
		readFile *f;

		f = fileOfHandle(&handle);
		mode = &d->mode;
		seekPosition(f, 0L, SEEK_SET);
		if (*mode == FM_UNKNOWN) {
			char start[FIRST_BYTES];
			char *p;
			int n;

			n = readFileBlock(start, FIRST_BYTES, f);
			seekPosition(f, 0L, SEEK_SET);
			*mode = FM_TEXT;
			for (p = start; start + n > p; p++)
				if (*p & 0x80) {
					*mode = FM_BYTES;
					break;
				}
		}
		d->view->kind = *mode == FM_BYTES ? FV_BYTES : FV_ARROWS;
#ifdef BC30
		showFileTitle(w);
#else
		strcpy(title, "File ");
		strncat(title, d->name, TITLE_SIZE - strlen(title));
		shortenText(title + 5, widthOf(&w->frame) - TITLE_FREE);
		setCurrentTitle(w, title);
#endif
		drawFile(w, PS_DRAW);
		return 1;
	}
	return 0;
}
#endif

/* bug (read, not run), in Turbo Debugger 2.x only: this says "Error writing log file". It is the message before that one, "Error opening file
   %s", that belongs here, and LOGWIN.C shows that when it cannot write */
static void near pascal sayCannotOpen(char *name)
{
	if (!rectanglesGiven)
		showMessage(&errors[CANNOT_OPEN], name);
}

/* NAME is a new block, which the window keeps */
int far pascal newFileWindow(char *name, place *size)
{
	place *wanted;
	rectangle frame;
	window *w;

	wanted = size ? size : &usualFileSize;
	placeAtCursor(&frame, wanted);
	if ((w = buildWindow(&frame, &fileWindow)) != 0) {
		DATA(w)->name = name;
		redraw = 1;
		if (showFile(w)) {
			addWindow(w);
			return 1;
		}
		sayCannotOpen(name);
		disposeWindow(w);
#if defined(BC30) && !defined(PROFILER)
	} else
		dispose(name);
#else
	}
#endif
	return 0;
}

/* in the current window, a File window.
   bug (read, not run): when NAME cannot be opened the window gets its old name back, but not its file, which showFile() has closed; and NAME
   is not given back */
void far viewAnotherFile(char *name)
{
	fileData *d = DATA(frontWindow);
	char *old = d->name;

	d->name = name;
#ifndef PROFILER
	d->mode = FM_UNKNOWN;
#endif
	if (showFile(frontWindow)) {
		showWindow(frontWindow);
		dispose(old);
	} else {
		sayCannotOpen(name);
		d->name = old;
	}
}

/* ---- commands of the local menu */
/* "File" */
int far chooseOtherFile(void)
{
	char *name;

	name = askFileToView();
	if (name)
		viewAnotherFile(name);
	return 0;
}

#ifndef PROFILER
/* "Display as" */
int far changeDisplayMode(void)
{
	fileData *d = DATA(frontWindow);

	d->mode = d->mode == FM_BYTES ? FM_TEXT : FM_BYTES;
	redraw = 1;
	showFile(frontWindow);
	if (menusOpen)
		updateScreen(1);
	return 0;
}

char *modeNames[] = { "Ascii", hexText };

/* the text of this setting, for the menu */
char * far displayAs(void)
{
	return modeNames[DATA(frontWindow)->mode == FM_TEXT ? 0 : 1];
}
#endif

/* "Goto": a line, or in a file of bytes an offset */
int far jumpToLine(window *w)
{
	fileData *d = DATA(w);

	return askWhereTo(w, d->view, &d->places);
}

int far findText(window *w)
{
	fileData *d = DATA(w);

	return searchFileView(w, d->view, 0, &d->searches);
}

int far repeatSearch(window *w)
{
	return searchFileView(w, DATA(w)->view, 1, 0);
}

#ifndef TDW
/* "Edit": bytes are changed here, and text by the user's editor */
void far editThisFile(window *w)
{
	fileData *d = DATA(w);

#ifndef PROFILER
	if (d->mode == FM_BYTES)
		changeBytes(w, d->view, &d->bytes);
	else
#endif
	if (editFile(d->name)) {
		closeFile(d->view->handle);
		showFile(w);
	}
}
#endif

char * far pascal shownFile(window *w)
{
	return DATA(w)->name;
}

fileView * far viewOfFileWindow(window *w)
{
	return DATA(w)->view;
}

#ifndef PROFILER
/* READFILE.C calls it after the program has run, for DOS may have closed the file */
void far openItsFile(window *w)
{
	fileData *d = DATA(w);
	readFile *f;

	if (d->view->handle == 0) {
		if ((f = openBufferedFile(d->name, O_RDWR | O_BINARY)) == 0)
			f = openBufferedFile(d->name, O_RDONLY | O_BINARY);
		if (f)
			d->view->handle = f->handle;
	}
}
#endif

#if defined(BC30) && !defined(PROFILER)
/* POSITION is a line, from 1 on; 0 leaves the window at the start.
   bug (read, not run): when the window does not open, newFileWindow() or fileWindowClosed() has given NAME back already */
void far pascal openFileAt(char *name, long position)
{
	window *w;
	fileData *d;

	if (newFileWindow(name, 0)) {
		w = frontWindow;
		if (position != 0 && w->kind == W_FILE) {
			d = DATA(frontWindow);
			goToLine(w, d->view, position);
			showView(w, d->view, PS_DRAW);
		}
	} else
		dispose(name);
}
#endif
