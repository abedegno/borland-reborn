/* target: ovr124 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr125 */
/* FILEWIN.C: the File window, which shows a file of the disk as text or as bytes. The functions of its pane are in an
   overlay of their own, ovr125. VIEWFILE.C does the work */
#include <fcntl.h>
#include "D3.H"
#include "A4.H"

int far pascal editFile(char *name);	/* DOSSHELL.C: runs the user's editor; 0 when he has given none */

#define SEEK_SET	0
#define ASK_FILE	19		/* headings: "Enter name of file to view" */
#define CANNOT_OPEN	29		/* errors: "Error writing log file %s" */
#define TITLE_SIZE	81

/* what a File window keeps */
typedef struct {
	fileView *view;
	char *name;
	char mode;			/* FM_ */
	list *places;			/* what was typed: numbers of lines, ... */
	list *searches;
	list *bytes;
} fileData;
#define DATA(w)		((fileData *)(w)->data)
#define FM_UNKNOWN	0		/* look at the file first */
#define FM_TEXT		1
#define FM_BYTES	2
#define FIRST_BYTES	128		/* a file is text when none of so many is above 7Fh */

list *fileNames;			/* what was typed as the name of a file */

extern char gotoText[], searchText[], nextText[], editText[], hexText[];	/* shared texts */
extern menuItem fileItems[];

menu fileMenu = { fileItems, 0, 0, 0, ML_FIRST, 'S' - '@' };
menuItem fileItems[] = {
	{ gotoText, 'G', jumpToLine, 0, MF_ASKS, 224, 0, 0, MI_CLOSES, 20 },
	{ searchText, 'S', findText, 0, MF_ASKS, 225, 0, 0, MI_CLOSES, 21 },
	{ nextText, 'N', repeatSearch, 0, 0, 226, 0, 1, MI_CLOSES, 22 },
	{ "Display as        ", 'D', (menuCommand)changeDisplayMode, displayAs, 0, 227, 0, 0, MI_SETTING, 23 },
	{ fileTitle, 'F', (menuCommand)chooseOtherFile, 0, MF_ASKS, 355, 0, 0, MI_CLOSES, 24 },
	{ editText, 'E', (menuCommand)editThisFile, 0, MF_ASKS, 228, 0, 0, MI_CLOSES, 25 },
	{ 0 }
};
#define FILE_HELP	0x84
paneType filePane = { drawFile, useFileKey, 0, markFileLine, (void *)&fileMenu, FILE_HELP };
place leastFile = { 30, 4 }, usualFileSize = { 50, 8 };
windowType fileWindow = { &leastFile, 2, WB_SINGLE, arrangeFile, fileWindowClosed, W_FILE, sizeof(fileData), FILE_HELP };

void far arrangeFile(register window *w)
{
	dropFileLines(w);
	addPane(w, 0, 0, &filePane);
}

char * far askFileToView(void)
{
	return chooseFileName(&headings[ASK_FILE], anyFile, FILE_EXISTS, &fileNames);
}

/* the handle, or 0 */
static int far openForView(register fileData *d)
{
	register int handle;

	if ((handle = openView(d->view, d->name, O_RDWR | O_BINARY)) == 0)
		handle = openView(d->view, d->name, O_RDONLY | O_BINARY);
	return handle;
}

/* open the file that the window's data names, and show it; 0 when that fails */
static int near pascal showFile(window *w)
{
	int handle;
	readFile *f;
	char *p;
	int n;
	char title[90];
	char start[FIRST_BYTES];
	register fileData *d = DATA(w);
	register char *mode;

	closeFileView(w);
	d->view = newFileView(0);
	if ((handle = openForView(d)) > 0) {
		f = fileOfHandle(&handle);
		mode = &d->mode;
		seekPosition(f, 0L, SEEK_SET);
		if (*mode == FM_UNKNOWN) {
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
		strcpy(title, "File ");
		strncat(title, d->name, TITLE_SIZE - strlen(title));
		shortenText(title + 5, widthOf(&w->frame) - 26);
		setCurrentTitle(w, title);
		drawFile(w, PS_DRAW);
		return 1;
	}
	return 0;
}

/* bug: this says "Error writing log file". It is the message before that one, "Error opening file %s", that belongs here,
   and LOGWIN.C shows that when it cannot write */
static void near pascal sayCannotOpen(register char *name)
{
	if (!placesGiven)
		showMessage(&errors[CANNOT_OPEN], name);
}

/* NAME is a new block, which the window keeps */
int far pascal newFileWindow(char *name, register place *size)
{
	place *wanted;
	rectangle frame;
	register window *w;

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
	}
	return 0;
}

/* in the current window, a File window.
   bug: when NAME cannot be opened the window gets its old name back, but not its file, which showFile() has closed; and NAME
   is not given back */
void far viewAnotherFile(char *name)
{
	register fileData *d = DATA(currentWindow);
	register char *old = d->name;

	d->name = name;
	d->mode = FM_UNKNOWN;
	if (showFile(currentWindow)) {
		showWindow(currentWindow);
		dispose(old);
	} else {
		sayCannotOpen(name);
		d->name = old;
	}
}

/* ---- commands of the local menu */
int far chooseOtherFile(void)
{
	register char *name;

	if ((name = askFileToView()) != 0)
		viewAnotherFile(name);
	return 0;
}

int far changeDisplayMode(void)
{
	register fileData *d = DATA(currentWindow);

	d->mode = d->mode == FM_BYTES ? FM_TEXT : FM_BYTES;
	redraw = 1;
	showFile(currentWindow);
	if (menusOpen)
		updateScreen(1);
	return 0;
}

char *modeNames[] = { "Ascii", hexText };

char * far displayAs(void)
{
	return modeNames[DATA(currentWindow)->mode == FM_TEXT ? 0 : 1];
}

int far jumpToLine(window *w)
{
	register fileData *d = DATA(w);

	return askWhereTo(w, d->view, &d->places);
}

int far findText(window *w)
{
	register fileData *d = DATA(w);

	return searchFileView(w, d->view, 0, &d->searches);
}

int far repeatSearch(register window *w)
{
	return searchFileView(w, DATA(w)->view, 1, 0);
}

/* bytes are changed here, and text by the user's editor */
void far editThisFile(window *w)
{
	register fileData *d = DATA(w);

	if (d->mode == FM_BYTES)
		changeBytes(w, d->view, &d->bytes);
	else if (editFile(d->name)) {
		closeFile(d->view->handle);
		showFile(w);
	}
}

char * far pascal shownFile(register window *w)
{
	return DATA(w)->name;
}

fileView * far viewOfFileWindow(register window *w)
{
	return DATA(w)->view;
}

/* READFILE.C calls it after the program has run, for DOS may have closed the file */
void far openItsFile(window *w)
{
	register fileData *d = DATA(w);
	register readFile *f;

	if (d->view->handle == 0) {
		if ((f = openBufferedFile(d->name, O_RDWR | O_BINARY)) == 0)
			f = openBufferedFile(d->name, O_RDONLY | O_BINARY);
		if (f)
			d->view->handle = f->handle;
	}
}

/* ---- the window's pane */
#pragma codeseg FILEPANE_TEXT

void far closeFileView(register window *w)
{
	register fileData *d = DATA(w);

	if (d->view) {
		disposeView(d->view);
		d->view = 0;
	}
}

void far drawFile(register window *w, register int what)
{
	selectPane(w, 1);
	showView(w, DATA(w)->view, what);
}

int far useFileKey(register window *w, register int key)
{
	return viewKey(w, DATA(w)->view, key);
}

int far markFileLine(register window *w, register int what)
{
	return markView(w, DATA(w)->view, what);
}

void far fileWindowClosed(register window *w)
{
	fileData *d;

	if (w && (d = DATA(w)) != 0) {
		dispose(d->name);
		closeFileView(w);
	}
}

/* the lines are read again, from the first column on */
void far pascal dropFileLines(register window *w)
{
	register fileData *d = DATA(w);

	if (d->view) {
		d->view->shift = 0;
		forgetLines(d->view);
	}
}
#pragma codeseg
