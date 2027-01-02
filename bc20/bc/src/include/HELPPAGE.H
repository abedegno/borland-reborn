/* HELPPAGE.H: a page of help and what may be done with it: HELPREAD.C, HELPPAGE.C, HELPHIST.C, HELPWIN.C */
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
	struct window near *window;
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
#ifdef BC30
#define HELP_ON_HELP	398
#define CONTENTS_TOPIC	399
#define INDEX_TOPIC	401
#else
#define HELP_ON_HELP	1
#define CONTENTS_TOPIC	2			/* also for a topic that the file does not have */
#define INDEX_TOPIC	4
#endif

/* ---- HELPREAD.C */
#define GIVE_UP()	LONG_JUMP(&catches[catchDepth], 1)	/* back to the place that waits for an error (CATCH.H) */
#define HISTORY_SIZE	20

extern int openHelpFile(int keepMenus);		/* 1, or 0 after a message */
extern void closeHelpFile(void);
extern int sideMargin(void);
extern int loadHelpText(struct helpPage near *page, int near *line);	/* 0 without memory; the line where the topic begins */

/* ---- HELPPAGE.C */
extern void backToFirst(void);						/* forget which line was looked at last */
extern void paintCells(struct helpPage near *page, char near *cells, int line, int column, int width);	/* a piece of a line as the screen shows it */
extern void whereIsLink(struct helpPage near *page, int link, int near *line, int near *column, int near *width);
extern int linkOfLetters(struct helpPage near *page, int near *length);		/* the first link that begins as page->search, or -1 */
extern int linkUnderCursor(struct helpPage near *page, int line, int column);	/* or NO_LINK */
extern int nextLink(struct helpPage near *page);
extern int endMark(struct helpPage near *page);				/* the block becomes empty; 1: it was not */
extern void moveMark(struct helpPage near *page);				/* the end that moves goes to the cursor */
extern void moveNearer(struct helpPage near *page);
extern void seekExample(struct helpPage near *page);
extern void copyHelp(struct helpPage near *page, int top, int left, int bottom, int right);	/* into the clipboard */
extern void wrapPage(struct helpPage near *page, int moving);		/* moving 1: for the window's width, and the cursor stays
										at its letter; 0: for the width in page->at */
extern char letterAt(struct helpPage near *page, int line, int column);
extern int insideWord(struct helpPage near *page, int line, int column);		/* 1, 0, or -1 behind the end of the line */
extern void pickWord(struct helpPage near *page, char far *word, int size);

/* ---- HELPHIST.C.  HISTORY is a handle */
extern unsigned allocHistory(int size);
extern void closeHistory(unsigned history);				/* (nothing calls it) */
extern void noteWidth(struct helpPage near *page);				/* into page->at */
extern void readHelpPage(struct helpPage near *page, unsigned history);	/* that of page->at */
extern void freePage(struct helpPage near *page);
extern void goToTopic(struct helpPage near *page, unsigned history, unsigned topic);	/* the page before goes into the history */
extern void previousTopic(struct helpPage near *page, unsigned history);
extern void goToLink(struct helpPage near *page, unsigned history);	/* the one that is chosen */

/* ---- HELPWIN.C */
extern int chooseHere(void);					/* 1: there is a link, which is now the chosen one */
extern int useHelp(struct helpPage near *page, unsigned history, int isInDialog, int firstKey, int typeWord);	/* until a key
										that does not belong to it. TYPEWORD: helpWord is typed first */
extern void drawHelpText(struct helpPage near *page);
extern void copyMarkedText(struct helpPage near *page);				/* into the clipboard */
extern void copyExample(struct helpPage near *page);

/* ---- HELPCMD.C */
extern char helpWord[33];						/* in HELPDLG.C */
extern int chooseHelp(int command);					/* opens the help window, or changes its page, and lets the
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
