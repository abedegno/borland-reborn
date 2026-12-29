/* B4.H: package B4: messages, questions, asking for a text, an address, a file or a line of a list, buffered files, and
   the help. It reads TD.H, B1.H and B5.H itself. The dialog boxes themselves are package B3 */
#ifndef B4_H
#define B4_H

#include "B5.H"

/* ---- dialog boxes (ovr117). A dialog is a table of items. The handler is called for all that happens, with the number
   of the item it happens to, from 0 on, or -1 */
struct dialog;

/* where a list of lines comes from, when it is not a list of texts. The functions get CONTEXT */
typedef struct {
	char * (far *text)(int n, void far *context);
	void (far *unknown4)(void);
	int (far *count)(void far *context);
	void far *context;
	int (far *key)(listPane *l, int key);
} listSource;

/* what an input line or a list has while the dialog is open; the item's text points to it then */
typedef struct {
	char *title;			/* the item's text */
	void *lines;			/* the list pane; an input line has one for its history */
	char unknown4[10];
	char untouched;			/* of an input line: nothing was typed into it yet */
	char unknown15;
} itemState;

typedef struct {
	int kind;			/* DI_ */
	place at;
	place size;
	unsigned flags;			/* DF_ */
	char *text;			/* a title, or the text itself */
	char key;			/* the letter that selects it */
	union {
		struct {
			list **history;		/* or 0 */
			char *initial;		/* the text at the start, or 0 */
		} input;
		struct {
			char flags;
			listSource *source;
		} choice;
	} of;
	int help;			/* number of the help text */
	int line;			/* number of the text in the last line of the screen */
} dialogItem;
#define STATEOF(item)	((itemState *)(item)->text)

#define DI_END		0		/* the last one */
#define DI_CHECK	1
#define DI_RADIO	2
#define DI_LINE		3		/* a line of text that is written over a rectangle */
#define DI_LIST		4
#define DI_INPUT	5
#define DI_BUTTON	6
#define DI_TEXT		7

#define DF_ON		1
#define DF_DEFAULT	0x10		/* the button that Enter presses */
#define DF_CANCEL	0x20
#define DF_HIDDEN	0x40		/* cannot be reached */
#define DF_HELP		0x800		/* the button that shows the help */
#define DF_NO_LINE	0x2000		/* of a list: the selected line does not show yet */

typedef struct dialog {
	place at;
	place size;
	unsigned atCursor : 1;		/* AT is counted from the cursor; else 0, 0 is the middle */
	unsigned open : 1;
	char first;			/* the item that is current at the start */
	char far *title;
	dialogItem *items;
} dialog;

/* the handler gives back 0, except where another meaning is told here */
typedef int (far *dialogHandler)(dialog *d, int item, int event, void *context, int key);
#define DE_CHANGED	0		/* a box was checked, or the check was taken away */
#define DE_PRESSED	1		/* a button that does not close the dialog */
#define DE_PREPARE	2		/* before it is opened: the place to fill in the texts */
#define DE_DONE		3		/* a button that closes it: ITEM is -1 for Esc, and KEY the item that was the current
					   one. The number of an item, plus 1: stay open, and go there */
#define DE_IDLE		4		/* no key waits. The answer is as with DE_DONE */
#define DE_CLOSED	6
#define DE_OPENED	7
#define DE_KEY		8		/* 1: end as with Esc */
#define DE_ENTERED	9		/* ITEM is now the current one */
#define NO_ITEM		(-1)

/* the names of ovr117's functions are mine, and fit the order of its stubs */
int far runDialogBox(dialog *d, dialogHandler handler, void *context);	/* ovr117_1FF7: 0 when Esc closed it */
void far setInputString(dialog *d, int item, char *text, int flags);	/* ovr117_3417: of an input line; copies TEXT. With
									   KEEP_TEXT it goes to the history, and TEXT is not copied */
#define KEEP_TEXT	(-1)
void far switchBoxOn(dialog *d, int item, int on);			/* ovr117_2F80 */
int far isChecked(dialog *d, int item);					/* ovr117_3044 */
char * far itemText(dialog *d, int item);				/* ovr117_30F3: what was typed, or the selected line of a
									   list. It is a new block */
void far changeList(dialog *d, int item);				/* ovr117_31D0: the variable of a list has another list now */
int far chosenNumber(dialog *d, int item);				/* ovr117_30C3: of the selected line, from 1 on; 0 if none */
void far resetChoice(dialog *d, int item);				/* ovr117_345A: no line of a list is selected */
void far refreshItem(dialog *d, int item);				/* ovr117_323A: draw it again, after a change */

/* ---- MESSAGE.C (ovr170) and QUESTION.C (ovr171). FORMAT and what follows are as for printf() */
int far askForKey(message far *m, ...);		/* shows it until a key is pressed; the key, or 0 for Esc and buttons */
void far pascal outOfRange(int least, int most, int help);	/* "Value must be between %d and %d" */
void far showWithoutBeep(message far *m, ...);
int far askQuestion(message far *m, ...);	/* 1 for Yes */

/* ---- ASKTEXT.C (ovr168): asks for a line of text. The answers are new blocks. 0 for Esc, and, but for askMaybeEmpty()
   and askTextDialog() with EMPTYTOO, for an empty line */
char * far pascal askLine(message far *title, char *initial);
char * far pascal askText(message far *title, list **history);
char * far pascal askTextDialog(message far *title, list **history, char *initial, char emptyToo);
char * far pascal askMaybeEmpty(message far *title, char *initial);
char * far pascal editWithHistory(message far *title, list **history, char *initial);
struct hints * far textHints(void);

/* ---- ASKADDR.C (ovr165): the value of a text that was typed. TEXT is a new block, or 0, and is disposed of. All but
   nextAddress() give back 0 when it is empty or wrong; an error has been shown then. SEGMENT is for an offset alone */
int far pascal askAddress(address *to, unsigned segment, message far *title, list **history);
int far pascal evaluateAddress(char *text, address *to, unsigned segment);
int far pascal readNumber(char *text, unsigned long *to);
int far pascal textToRange(char *text, address *to, unsigned segment, int *size);	/* "address, size" */
int far pascal nextAddress(char **text, address *to, unsigned segment, int *size);	/* *TEXT goes on behind it */

/* ---- PICKLIST.C (ovr166): shows a list; the number of the line that was selected, from 1 on, or 0 */
int far pascal pickFromList(message far *title, char * (far *text)(int n, void far *context), void (far *unknown)(void),
	int (far *count)(void far *context), int (far *key)(listPane *l, int key), void far *context, char flags);

/* ---- ASKFILE.C (ovr159): asks for the name of a file, with a list of the files and one of the directories. The two
   functions are the same. The answer is a new block with drive and directory, or 0 */
#define FILE_ANY	0		/* any name will do */
#define FILE_EXISTS	1		/* there must be such a file */
#define FILE_NEW	2		/* the file is made; an old one only when the user agrees */
char * far pascal askFile(message far *title, char *mask, char mode, list **history);
char * far pascal chooseFileName(message far *title, char *mask, char mode, list **history);
int far pascal currentPathName(char **to);	/* put the current drive and directory in *TO; 0 when the drive fails */

/* ---- SAVEOPTS.C (ovr130) */
int far askSaveConfiguration(void);		/* asks what to save, and in which file */

#define K_ALT_O		0x118
#define K_ALT_D		0x120
#define K_ALT_F		0x121
#define K_ALT_H		0x123

/* ---- STARTUP.C (ovr129): called once at the start */
void far checkNumberedCalls(void);
void far openHelpFile(void);
void far startWindows(void);
void far startSavedAreas(void);

/* ---- HELP.C (ovr156) */
#define K_CTRL_PGUP	0x184
#define K_CLICK		0x4000		/* made up: the mouse was pressed and released on one place */
void far pascal showHelp(int back);		/* on helpNumber, or with BACK the text that showed before */
int far previousHelpTopic(void);		/* the commands of the Help menu */
int far helpOnHelp(void);
int far helpIndexPage(void);
extern int far topicLengths[];			/* 8B2Ch: the help file's table, see HELP.C */
#define HELP_TOPICS	646

/* ---- READFILE.C (ovr107): files that are read through a buffer. Up to 4 that nobody uses stay open, in case that they are
   wanted again. All of them can be closed for a while, when the program that is debugged ends and DOS closes them */
typedef struct {
	int handle;
	long unknown2;			/* set to 0, and never used here */
	char *name;
	char flags;			/* RF_ */
	int access;			/* for open() */
	char *buffer;
	int got;			/* bytes in the buffer */
	char *next;			/* the next one of them */
	char suspended;			/* not 0: DOS has closed it, or will */
} readFile;
#define RF_IDLE		1		/* nobody uses it */
#define RF_KEEP		2		/* never give it up */
#define END_OF_TEXT	(-1)

readFile * far pascal openAnywhere(char *name, int access);	/* also looks in the program's directories */
readFile * far pascal openBufferedFile(char *name, int access);
void far pascal releaseFileHandle(int handle);
void far pascal closeFile(int handle);
readFile * far pascal fileOfHandle(int *handle);	/* or 0. It opens a suspended file, and puts its new handle in *HANDLE */
long far pascal seekPosition(readFile *f, long to, int from);	/* the place before the move, when FROM is SEEK_CUR */
int far pascal nextByteFromFile(readFile *f);		/* or END_OF_TEXT */
int far pascal previousByteFrom(readFile *f);		/* backwards; or END_OF_TEXT */
int far pascal readIntegerFromFile(readFile *f);
int far pascal readLineFromFile(char *to, int room, readFile *f);	/* 0 at the end of the file, else the length + 1 */
int far pascal readFileBlock(char *to, int n, readFile *f);	/* how many there were */
void far suspendFiles(void);
void far reopenFiles(void);
void far closeFiles(void);

/* ---- other packages */
int far pascal parseRange(char **text, address *to, int kind, int *size);	/* the value of an expression; *TEXT goes on behind it */
int far saveConfiguration(char *name, int what);	/* ovr128_0BF4: SAVE_; it disposes of NAME; 0 when it failed */
char * far configurationName(void);			/* ovr128_0EBC */
#define SAVE_OPTIONS	1
#define SAVE_MACROS	2
#define SAVE_LAYOUT	4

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
fileView * far viewOfModuleWindow(window *w);			/* of a Module window */
void far openItsAgain(window *w);			/* opens its file again */
fileView * far viewOfFileWindow(window *w);			/* of a File window */
void far openItsFile(window *w);			/* opens its file again */

void far waitForRelease(void);				/* seg019_0370: until no button of the mouse is pressed */
void far pascal putBackEvent(mouseEvent *e);		/* seg019_0388 */
int far pascal waitPaneKey(window *w);			/* seg019_091B */
extern int waitingKey;					/* 89F2h: the next key, or 0 (seg015) */
int far pascal addString(list *l, char *s);		/* LIST.C */

extern message far headings[];				/* seg304 */
#define FILE_NOT_FOUND		18			/* messages: "Path or file not found" */
#define TOO_MANY_FILES		17
#define MAY_OVERWRITE		19			/* "Overwrite %s?" */
#define NO_HELP_FILE		4
#define VALUE_RANGE		32

extern char asks;					/* 9DD0h: the message box waits for a key */
extern char helpShows;					/* 9DA3h */
extern char noText[], dotText[];
extern char anyFile[];					/* 589Ch: "*.*" */
extern char helpTitle[];				/* 58A0h: "Help" */
extern char helpFileName[];				/* 5819h: "tdhelp.tdh" */
int vsprintf(char *to, char *format, void *arguments);
#endif
