/* LISTPANE.H: panes that show a list of lines (LISTPANE.C) */
#ifndef LISTPANE_H
#define LISTPANE_H

#include "WINDOWS.H"

/* ---- list panes. A pane that shows lines and lets the user select one keeps one of these. Lines are numbered from 1.
   The lines are pairs (PAIRS.C) or a list (LIST.C), whose first pointers are texts or go through FORMAT, or they come from
   functions, which get CONTEXT */
typedef char * (far *lineText)(int n, void far *context);
typedef void * (far *lineValue)(void far *context, int n);
typedef int (far *lineCounter)(void far *context);
typedef int (far *lineColourer)(int n, void far *context);
typedef void (far *lineFormatter)(char *to, void *item, void far *second);	/* SECOND: of a pair; of a list, the line's number */

typedef struct {
	unsigned marked;		/* a line that stays coloured while another is the current one, or 0 */
	int top;			/* the first line that shows */
	int line;			/* the selected line */
#ifdef BC30
	int anchor;			/* several lines can be selected: the other end of them, or 0 */
#endif
	unsigned char typed;		/* how many of its characters were typed to find it: the cursor's column */
	unsigned char shift;		/* columns that are out of sight at the left */
	unsigned char kind;		/* LP_ */
	union {
		struct {
			void *lines;		/* a list or pairs */
			lineFormatter format;	/* or 0: the first pointers are texts */
		} items;
		struct {
			lineText text;
#ifndef BC30
			lineValue value;	/* what selectedValue() gives back */
#endif
			lineCounter count;
			lineColourer colour;	/* or 0 */
			void far *context;
		} functions;
	} from;
} listPane;

#define LP_PAIRS	0
#define LP_FUNCTIONS	1
#define LP_LIST		2

#define LONGEST_LINE	80		/* columns that a list can be shifted over */

/* how the letters that are typed find a line */
#define FIND_NOTHING	0		/* they do not: they are no keys for the list */
#define FIND_SORTED	1		/* the lines are sorted: the search halves them */
#define FIND_ANY	2		/* the lines have any order */

#if defined(BC30) && defined(PROFILER)
/* match: the stub of Turbo Profiler 2.0 has the functions in this order. What they do is said below */
listPane * far pascal newFunctionPane(lineText text, lineCounter count, lineColourer colour, void far *context);
listPane * far pascal buildListPane(lineFormatter format, void *lines, int kind);
void far pascal showListAndCursor(window *w, listPane *l, int what);
int far pascal findSortedLine(window *w, listPane *l, int key);
int far pascal listKey(window *w, listPane *l, int key);
int far pascal findAnyLine(window *w, listPane *l, int key);
int far pascal keyForHistory(window *w, listPane *l, int key);
void far pascal showList(window *w, listPane *l, int what);
char * far pascal selectedItem(listPane *l);
void * far pascal selectedValue(listPane *l);
void far pascal highlightALine(listPane *l, int line);
int far pascal getSizeOfList(listPane *l);

#endif
/* ---- LISTPANE.C. WHAT is PM_ or a mouse's action as for useBars(), and the answer that of a pane's functions */
void far pascal selectFirst(listPane *l);					/* select the first line */
listPane * far pascal buildListPane(lineFormatter format, void *lines, int kind);	/* LP_PAIRS or LP_LIST */
#ifdef BC30
listPane * far pascal newFunctionPane(lineText text, lineCounter count, lineColourer colour, void far *context);	/* COLOUR: or 0 */
#define NEW_LINES(text, count, context)	newFunctionPane((lineText)text, (lineCounter)count, 0, context)
#else
listPane * far pascal newFunctionPane(lineText text, lineValue value, lineCounter count, void far *context);
#define NEW_LINES(text, count, context)	newFunctionPane((lineText)text, 0, (lineCounter)count, context)
#endif
int far pascal getSizeOfList(listPane *l);
char * far pascal selectedItem(listPane *l);				/* the text, or what FORMAT makes one of; or 0 */
void * far pascal selectedValue(listPane *l);				/* of a pair, the second; of a list, the item */
void far pascal showListAndCursor(window *w, listPane *l, int what);	/* SL_ */
void far pascal showList(window *w, listPane *l, int what);		/* the same without a cursor */
#define SL_ALL		0		/* draw every line */
#define SL_SELECTED	1		/* colour the selected line as selected ... */
#define SL_PLAIN	2		/* ... or as the others are */
int far pascal findSortedLine(window *w, listPane *l, int key);		/* a pane's key function; letters go to the line
									   that begins so. The lines are sorted */
int far pascal listKey(window *w, listPane *l, int key);		/* letters do nothing */
int far pascal findAnyLine(window *w, listPane *l, int key);		/* as 0BAA, for lines in any order */
int far pascal keyForHistory(window *w, listPane *l, int key);		/* for the history of an input line, where some keys
									   belong to the text */
void far pascal highlightALine(listPane *l, int line);			/* select it, and keep it coloured */
int far pascal markCurrentItem(window *w, listPane *l, int what, int cursor);	/* a pane's mark function */

#if defined(BC30) && !defined(PROFILER)
void far pascal forSelectedLines(window *w, listPane *l, int (far *visit)(int n, void *context), void *context);
#endif

/* where the lines come from, when they are given by functions. They get CONTEXT */
typedef struct {
	lineText text;
#ifndef BC30
	lineValue value;		/* the value of a line, for selectedValue() */
#endif
	lineCounter count;
#ifdef BC30
	lineColourer colour;		/* or 0 */
#endif
	void far *context;
	int (far *key)(listPane *l, int key);	/* gets the keys that the list does not know, or 0 */
} listSource;

#endif
