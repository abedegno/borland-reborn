/* FILEVIEW.H: the pane that shows a file, as text or as bytes (VIEWFILE.C, seg004 and ovr073) */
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

/* ---- VIEWFILE.C (seg004 and ovr073) */
fileView * far pascal newFileView(viewColourer colour);			/* 0004 */
int far pascal openView(fileView *v, char *name, int access);		/* 002A: the handle, or 0 */
void far pascal followFile(fileView *v);				/* 009D: the file was moved by others */
void far pascal closeView(fileView *v);					/* 0136 */
void far pascal disposeView(fileView *v);				/* 015F: closes it, too */
long far pascal cursorLine(fileView *v);				/* 0242: from 1 on */
int far pascal viewWidth(window *w, fileView *v);			/* 03EC */
void far pascal showView(window *w, fileView *v, int what);		/* 040E: PS_ */
int far pascal shiftInto(fileView *v, int shift, int width);		/* 05C6 */
int far pascal moveByKey(int key, char *column, char *row, long *line, int page, int across);	/* 0652 */
int far pascal viewKey(window *w, fileView *v, int key);		/* 0987 */
long far pascal seekLine(fileView *v, long line);			/* 0EB1: the line it came to */
int far pascal expandTabs(char *line, int column, int *shown);		/* 0F6D */
long far pascal countLines(fileView *v);				/* 1094 */
int far pascal readLines(fileView *v, list **to, long first, int n);	/* 112C */
void far pascal forgetLines(fileView *v);				/* 1333 */
int far pascal showCentred(window *w, fileView *v);			/* 1356 */
int far pascal markView(window *w, fileView *v, int what);		/* 141F: PM_ */
int far pascal goToLine(window *w, fileView *v, long line);		/* 168F */
char * far pascal textAtCursor(fileView *v);				/* 16BE */
void far pascal sourceLine(sourcePlace *place, char *to, int room);	/* 17BC */
int far pascal placeInLine(fileView *v, unsigned line, int column);	/* 187A */
int far columnFound(void);						/* 18E9 */
int far pascal askWhereTo(window *w, fileView *v, list **history);	/* ovr073_0000 */
int far pascal searchFileView(window *w, fileView *v, int again, list **history);	/* ovr073_01ED */
#ifdef PROFILER
int far pascal printFileLine(fileView *v, unsigned line, char *text);	/* ovr108_027F: a line from 0, behind TEXT; 0 at the end of the file */
extern char beginMark;			/* 6E2Ah: stands before a line of source, behind areaCharacter: whether an area begins there */
#endif
void far pascal changeBytes(window *w, fileView *v, list **history);	/* ovr073_04D9 */
extern unsigned char tabSize;		/* 2D41h: a tab goes to its next multiple. The scroll bars move by it, too */
#define LINE_SIZE	192		/* longer lines are cut off */
extern char oneLine[LINE_SIZE];					/* 7F0Ch */
extern int textAtColumn;							/* 7FCCh */

#endif
