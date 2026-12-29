/* D3.H: package D3: the Log window (LOGWIN.C), the File window (FILEWIN.C) and the pane that shows a file (VIEWFILE.C).
   It reads B2.H, B3.H and E1.H itself, and so B4.H, B5.H, B1.H and TD.H */
#ifndef D3_H
#define D3_H

/* B4.H has the beginning of this structure only. Until it has all of it, the old one gets another name here */
#define fileView	oldFileView
#define viewOfFileWindow	oldItsView
#define colourLine	oldColourLine	/* B5.H declares it with a char, but its callers pass an int */
#include "B2.H"
#undef colourLine
void far pascal colourLine(window *w, int line, int colour);
#include "B3.H"
#include "E1.H"
#undef fileView
#undef viewOfFileWindow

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
#define ARROW_COLUMNS	2

#define FILE_LINE(f)	((f)->unknown2)	/* of a readFile */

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
void far pascal changeBytes(window *w, fileView *v, list **history);	/* ovr073_04D9 */
extern unsigned char tabSize;		/* 2D41h: a tab goes to its next multiple. The scroll bars move by it, too */
#define LINE_SIZE	192		/* longer lines are cut off */
extern char oneLine[LINE_SIZE];					/* 7F0Ch */
extern int textAtColumn;							/* 7FCCh */

/* ---- LOGWIN.C (ovr069 and ovr070) */
int far pascal openSizedLog(place *size);				/* 0097: with SIZE 0 it gets the usual size; 0 when it fails */
int far openLog(void);							/* 0139 */
void far closeLog(void);						/* 0074: for a while, as DOS closes it (inferred) */
int far openLogOutput(window *w);						/* 01CD: 1 when it is open */
int far closeLogFile(window *w);					/* 030C */
int far dropLogContents(void);							/* 0342 */
int far putComment(void);						/* 0408 */
int far toggleLogging(void);							/* 0459 */
char * far pauseSetting(void);						/* 0479 */
void far reportLog(char *format, ...);					/* 048A */
void far putString(char *s);						/* 04B6: recordLine() for a pointer to a function */
int far showWindowsHeaps(void);						/* 0657 */
void far showNewestLine(void);						/* opens the Log window, with the newest line selected */

int far passLogKey(window *w, int key);					/* ovr070_0000 */
void far drawLog(window *w, int what);					/* ovr070_001B */
int far markLogLine(window *w, int what);					/* ovr070_0040 */
void far arrangeLogPane(window *w);						/* ovr070_005E */
void far disposeLogList(window *w);						/* ovr070_0076 */
extern unsigned char logLength;						/* 2D2Bh: lines that the log keeps, 50 */

/* ---- FILEWIN.C (ovr124 and ovr125) */
int far pascal newFileWindow(char *name, place *size);			/* 01BC: SIZE may be 0; 1 when it is open */
void far arrangeFile(window *w);					/* 0000 */
void far viewAnotherFile(char *name);					/* 022B: in the current window */
fileView * far viewOfFileWindow(window *w);				/* 0389 */
char * far displayAs(void);						/* 02BE */
char * far askFileToView(void);						/* 001E */
void far openItsFile(window *w);					/* 0398: again */
void far editThisFile(window *w);					/* 0338 */
int far findText(window *w);						/* 02FC */
int far jumpToLine(window *w);					/* 02DF */
int far chooseOtherFile(void);						/* 026A */
int far repeatSearch(window *w);					/* 031C */
int far changeDisplayMode(void);					/* 0283 */

void far fileWindowClosed(window *w);					/* ovr125_007A */
void far pascal dropFileLines(window *w);				/* ovr125_00A1 */
int far useFileKey(window *w, int key);					/* ovr125_0044 */
void far closeFileView(window *w);					/* ovr125_0000 */
void far drawFile(window *w, int what);					/* ovr125_001F */
int far markFileLine(window *w, int what);				/* ovr125_005F */

#define ML_FIRST	1		/* menu.level of all local menus; B2.H calls it ML_BAR */

/* ---- other packages */
void far pascal joinLists(list *l, list *more, int drop, int limit);	/* LIST.C: puts MORE at the end or in front of L */
int far pascal askBytes(char **to, message far *title, list **history);	/* ASKBYTES.C: how many; *TO is a new block */
extern char okText[], cancelText[];	/* shared texts */
extern message far listTitles[];	/* seg349 */
#endif
