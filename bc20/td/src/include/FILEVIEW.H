/* FILEVIEW.H: the pane that shows a file, as text or as bytes (VIEWFILE.C) */
#ifndef FILEVIEW_H
#define FILEVIEW_H

#include "WINDOWS.H"
#include "FILES.H"
#include "SYMBOLS.H"

/* ---- the state of a pane that shows a file, as text or as bytes. Lines are numbered from 0 here, and a line of bytes has
   BYTES_IN_LINE of them. The readFile is shared by all that have the file open, so it moves under a view's feet:
   FILE_LINE is the line that it will read next, and AT_LINE what this view last knew of that */
typedef int (far *viewColourer)(window *w, int line);

typedef struct {
	long count;			/* of the lines, or UNKNOWN_COUNT */
	int shift;			/* columns that are out of sight at the left */
	long top;			/* the first line that shows */
	char column, row;		/* where the cursor is in the pane */
	int arrowLine;			/* this one has an arrow, counted from 1; or 0. The function COLOUR sets it */
	list *lines;			/* the texts of the lines that show, or 0 when they have to be read */
	char kind;			/* FV_ */
	int handle;			/* of the readFile, or 0 */
	long knownAt;			/* the farthest place that was read to: where in the file it is, ... */
	long known;			/* ... and which line */
	long atLine;
	char *wanted;			/* what was searched for */
	int wantedSize;
	viewColourer colour;		/* gives the colour of a line, or 0 */
	unsigned char markFrom, markTo;	/* columns of the marked text, counted from 1; the first is 0 when nothing is marked */
	int markLine;			/* counted from 1 */
} fileView;
#define UNKNOWN_COUNT	(-1L)
#define FV_BYTES	1
#define FV_ARROWS	2		/* text. Two columns at the left are free for the arrow */
#define FV_NO_END	4		/* End does not work; nothing sets this */
#define BYTES_IN_LINE	8
#ifdef PROFILER
#define ARROW_COLUMNS	3		/* before the arrow the action of the area, and whether it begins there */
#else
#define ARROW_COLUMNS	2
#endif

/* ---- VIEWFILE.C */
fileView * far pascal newFileView(viewColourer colour);
int far pascal openView(fileView *v, char *name, int access);		/* the handle, or 0 */
void far pascal followFile(fileView *v);				/* the file was moved by others */
void far pascal closeView(fileView *v);
void far pascal disposeView(fileView *v);				/* closes it, too */
long far pascal cursorLine(fileView *v);				/* from 1 on */
int far pascal viewWidth(window *w, fileView *v);
void far pascal showView(window *w, fileView *v, int what);		/* PS_ */
int far pascal shiftInto(fileView *v, int shift, int width);
int far pascal moveByKey(int key, char *column, char *row, long *line, int page, int across);
int far pascal viewKey(window *w, fileView *v, int key);
int far pascal expandTabs(char *line, int column, int *shown);
void far pascal forgetLines(fileView *v);
int far pascal showCentred(window *w, fileView *v);
int far pascal markView(window *w, fileView *v, int what);		/* PM_ */
int far pascal goToLine(window *w, fileView *v, long line);
char * far pascal textAtCursor(fileView *v);
void far pascal sourceLine(sourcePlace *place, char *to, int room);
int far pascal placeInLine(fileView *v, unsigned line, int column);
int far columnFound(void);
int far pascal askWhereTo(window *w, fileView *v, list **history);
void far pascal changeBytes(window *w, fileView *v, list **history);
#if defined(BC30) && !defined(TD286)	/* match: the order of the entries */
void far pascal writeBytes(window *w, fileView *v, char *bytes, int size);	/* into the file, from the cursor on. BYTES is given up */
#endif
#ifdef PROFILER
int far pascal printFileLine(fileView *v, unsigned line, char *text);	/* a line from 0, behind TEXT; 0 at the end of the file */
extern char startMark;			/* stands before a line of source, behind areaCharacter: whether an area begins there */
#endif
int far pascal searchFileView(window *w, fileView *v, int again, list **history);
#ifdef BC30
#ifdef TD286
void far pascal writeBytes(window *w, fileView *v, char *bytes, int size);	/* into the file, from the cursor on. BYTES is given up */
#endif
char far byteAtCursor(fileView *v);
#endif
extern unsigned char tabSize;		/* a tab goes to its next multiple. The scroll bars move by it, too */
#define LINE_SIZE	192		/* longer lines are cut off */

#endif
