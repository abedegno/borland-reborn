/* HELPPAGE.H: a page of help and what may be done with it: HELPREAD.C (122A), HELPPAGE.C (1231), HELPHIST.C (1225), HELPWIN.C (1221) */
#ifndef HELPPAGE_H
#define HELPPAGE_H

struct window;

/* what is kept of a page to come back to it.  Lines and columns of the text count from 0 */
struct helpPlace {
	unsigned topic;				/* number of the text in the help file */
	int top, left;				/* what the window shows at its upper left corner.  top -1: not known, the page is new */
	int line, column;			/* the cursor */
	int width;				/* the lines were wrapped for this width */
};

#define HELP_COLOURS	4			/* a link, text, the link that is chosen, an example */
#define SEARCH_LENGTH	38

struct helpPage {
	int flags;				/* HP_ */
	struct helpPlace at;
	struct window *window;
	int height, width;			/* of the window, inside */
	unsigned char colours[2 * HELP_COLOURS];	/* the second four in the marked block */
	unsigned text, links;			/* handles.  The lines, each with a 0 behind it, and the topics of the links */
	unsigned textSize;
	int lineCount, linkCount;
	int link;				/* the one that is chosen, or NO_LINK */
	unsigned char search[SEARCH_LENGTH];	/* the capitals typed to find a link */
	int searchLength;
	int margin;				/* empty columns on both sides */
	int wrapped;				/* the width for which the lines are wrapped now */
	int markTop, markLeft;			/* the marked block, from here */
	int markBottom, markRight;		/* to before there */
	int upperMoves;				/* the cursor is at the upper end */
	int exampleTop, exampleLeft;		/* the first example, */
	int exampleBottom, exampleRight;	/* and its end */
	int hasExample;
};
#define HP_LOADED	1
#define HP_WRAPS	2			/* its lines may be broken in other places */
#define NO_LINK		(-2)

/* codes in a text.  Everything below PRINTABLE takes no column */
#define END_OF_LINE	0
#define LINK_CODE	2			/* before and behind a link */
#define EXAMPLE_CODE	5			/* the same for an example */
#define PRINTABLE	7

/* topics */
#define HELP_ON_HELP	1
#define CONTENTS_TOPIC	2			/* also for a topic that the file does not have */
#define INDEX_TOPIC	4

/* ---- HELPREAD.C */
extern int openHelpFile(int keepMenus);		/* 061F: 1, or 0 after a message */
extern void closeHelpFile(void);		/* 0611 */
extern int sideMargin(void);			/* 0607 */
extern unsigned readIndex(void);		/* 0056: a handle, for HELPFILE.C */
extern int loadHelpText(struct helpPage *page, int *line);	/* 04F9: 0 without memory; the line where the topic begins */

/* ---- HELPPAGE.C */
extern void backToFirst(void);						/* 0069: forget which line was looked at last */
extern void paintCells(struct helpPage *page, char *cells, int line, int column, int width);	/* 027A: a piece of a line as the screen shows it */
extern void whereIsLink(struct helpPage *page, int link, int *line, int *column, int *width);	/* 04BA */
extern int linkOfLetters(struct helpPage *page, int *length);		/* 04F5: the first link that begins as page->search, or -1 */
extern int linkUnderCursor(struct helpPage *page, int line, int column);	/* 05F6: or NO_LINK */
extern int nextLink(struct helpPage *page);			/* 066D */
extern int endMark(struct helpPage *page);				/* 06FC: the block becomes empty; 1: it was not */
extern void moveMark(struct helpPage *page);				/* 0740: the end that moves goes to the cursor */
extern void moveNearer(struct helpPage *page);			/* 07DE */
extern void seekExample(struct helpPage *page);				/* 082A */
extern void copyHelp(struct helpPage *page, int top, int left, int bottom, int right);	/* 0964: into the clipboard */
extern void wrapPage(struct helpPage *page, int moving);		/* 108F: moving 1: for the window's width, and the cursor stays
										at its letter; 0: for the width in page->at */
extern char letterAt(struct helpPage *page, int line, int column);	/* 12F4 */
extern int insideWord(struct helpPage *page, int line, int column);		/* 1326: 1, 0, or -1 behind the end of the line */
extern void pickWord(struct helpPage *page, char far *word, int size);	/* 1351 */
extern char helpWordLetters[];	/* DS:0F2A: the characters of a word: "..#", then as in wordLetters */

/* ---- HELPHIST.C.  HISTORY is a handle */
extern unsigned allocHistory(int size);					/* 0000 */
extern void closeHistory(unsigned history);				/* 0062: (nothing calls it) */
extern void noteWidth(struct helpPage *page);				/* 0071: into page->at */
extern void readHelpPage(struct helpPage *page, unsigned history);	/* 01E0: that of page->at */
extern void freePage(struct helpPage *page);			/* 0323 */
extern void goToTopic(struct helpPage *page, unsigned history, unsigned topic);	/* 0343: the page before goes into the history */
extern void previousTopic(struct helpPage *page, unsigned history);	/* 036E */
extern void goToLink(struct helpPage *page, unsigned history);	/* 03A6: the one that is chosen */

/* ---- HELPWIN.C */
extern int chooseHere(void);					/* 0794: the link there; 0 is none */
extern int useHelp(struct helpPage *page, unsigned history, int isInDialog, int firstKey, int typeWord);	/* 0B0A: until a key
										that does not belong to it. TYPEWORD: helpWord is typed first */
extern void drawHelpText(struct helpPage *page);			/* 1089 */
extern void copyMarkedText(struct helpPage *page);				/* 109E: into the clipboard */
extern void copyExample(struct helpPage *page);				/* 10C8 */

/* ---- HELPCMD.C */
extern char helpWord[33];						/* DS:9F15, in HELPDLG.C */
extern int chooseHelp(int command);					/* 0097: opens the help window, or changes its page, and lets the
								   user read; gives the key that left it */
#define HELP_ACTIVE	8			/* windowKinds[HELP_WINDOW].help: the window that is there got active */
#define HELP_AGAIN	9			/* reopenHelp() has set the place; does not wait for keys */
#define HELP_ABOUT_HELP	10
#define HELP_CONTENTS	11
#define HELP_BY_NUMBER	12			/* helpNumber */
#define HELP_PREVIOUS	13
#define HELP_INDEX	14
#define HELP_ON_WORD	15			/* the one at the cursor of the editor or help window */

#endif
