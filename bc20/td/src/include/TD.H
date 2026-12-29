/* TD.H: what the files of Turbo Debugger share. Names are descriptive: the program has none of its own. */

/* ---- the run-time library's */
void *memcpy(void *to, void *from, unsigned n);
void *memset(void *to, int c, unsigned n);
void movmem(void *from, void *to, unsigned n);
unsigned strlen(char *s);
char *strcpy(char *to, char *from);
void setmem(void *to, unsigned n, char c);
long atol(char *s);
char *strcat(char *to, char *from);
int strcmp(char *a, char *b);
int sprintf(char *to, char *format, ...);

/* ---- numbers (MINMAX.C) */
int far pascal clamp(int *n, int least, int most);
int far pascal larger(int a, int b);
int far pascal smaller(int a, int b);
unsigned long far pascal largerLong(long a, long b);
unsigned long far pascal smallerLong(long a, long b);
int far pascal between(int n, int least, int most);

/* ---- memory (MEMORY.C) */
void * far pascal newZeroed(unsigned size);
void * far pascal newBlock(unsigned size);
int far pascal dispose(void *block);
int far pascal enoughMemory(int size);
int far haveMemory(void);

/* ---- growing arrays (ARRAY.C) and lists of pointers, which are numbered from 1 (LIST.C) */
typedef struct {
	unsigned count;
	unsigned room;			/* elements there is memory for */
	char *items;
} array;
typedef struct {
	unsigned count;
	unsigned room;
	void **items;
} list;
typedef int (far *visitor)(void *item, void *context, int number);

void * far pascal newArray(int room, int headerSize, int itemSize);
int far pascal growArray(array *a, int more, int itemSize);
void far pascal disposeList(list *l);
void far pascal disposeItems(list *l);
void far pascal disposeListAndItems(list *l);
list * far pascal newList(int room);
void * far pascal listItem(list *l, int n);
int far pascal addItem(list *l, void *item);
int far pascal removeItem(list *l, void *item);
int far pascal findItem(list *l, void *item);
int far pascal forEach(list *l, visitor visit, void *context);
int far pascal listCount(list *l);
int far pascal insertList(list *l, list *from, unsigned at);
void far pascal removeRange(list *l, int first, int n, int disposeThem);
int far pascal insertItem(list *l, void *item, unsigned at);

/* ---- strings (STRINGS.C) */
char * far pascal copyText(char *s);

/* ---- sorting */
void far pascal quickSort(void *array, int count, int size, int (far *compare)(void *a, void *b));

/* ---- searches (SEARCH.C) */
typedef int (far pascal *comparison)(void *key, void far *element);

/* ---- windows */
typedef struct {
	char left, top, right, bottom;
} rectangle;
/* ---- places and rectangles. Both corners of a rectangle belong to it. The code often handles a place, or a
   corner, as one int, with the row in the high byte: so two places are added, too */
typedef struct {
	char column, row;
} place;
#define WHOLE(p)	(*(int *)&(p))			/* a place as one int */
#define FIRST(r)	(*(int *)&(r)->left)		/* the corners of a rectangle */
#define LAST(r)		(*(int *)&(r)->right)

/* ---- colours. An attribute is one of the foregrounds with one of the backgrounds; a kind of window has a set */
typedef struct {
	unsigned char unknown0;
	unsigned char text;		/* foregrounds: text, and the frame of a window that is not the current one */
	unsigned char unknown2;
	unsigned char shadow;		/* of a button */
	unsigned char unknown4;
	unsigned char bar;		/* scroll bars */
	unsigned char unknown6;
	unsigned char frame;		/* the frame of the current window */
	unsigned char background;
	unsigned char background2;	/* of the first set: while a window is moved, the background of that window */
	unsigned char unknown10;
	unsigned char barBackground;	/* of scroll bars, while a dialog is open that the window is not */
	unsigned char unknown12[3];
	unsigned char symbol;		/* foreground of the symbols in the frame that the mouse can press */
	unsigned char unknown16[4];
	char flat;			/* the window throws no shadow */
} colourSet;
extern colourSet *colourSets;		/* DS:90C6 */

/* ---- panes: the parts of a window. They are numbered from 1 */
struct window;
struct menu;
typedef struct {
	void (far *show)(struct window *w, int what);		/* PS_ */
	int (far *key)(struct window *w, int key);
	int (far *click)(struct window *w, int row, int line);	/* called by the list pane */
	int (far *mark)(struct window *w, int what);		/* PM_: shows or moves the selected line */
	struct menu *localMenu;
	int help;			/* number of the help text */
} paneType;
typedef struct {
	rectangle area;			/* counted from the window's corner */
	paneType type;
} pane;
#define PS_DRAW		0
#define PS_ENTER	1		/* it becomes the current pane */
#define PS_LEAVE	2
#define PM_SHOW		0
#define PM_HIDE		1
#define PM_LINE		4		/* and more: go to that line less 4 */
#define PM_SIDEWAYS	0x8000		/* with the others: the column, not the line */

/* ---- windows */
typedef struct window {
	rectangle restored;		/* the frame it had before it was zoomed or made an icon */
	rectangle frame;
	rectangle inside;		/* the current pane, or all within the frame */
	place least;			/* the smallest size */
	list *panes;
	char pane;			/* number of the current one */
	char entered;			/* number of the one that got PS_ENTER, or 0 */
	char border;			/* WB_ */
	char attribute;			/* of the text */
	colourSet *colours;
	char flags;			/* WF_ */
	int kind;			/* W_ */
	unsigned char image;		/* what is in it: number of a block of seg012 */
	int *covered;			/* the cells that a window without kind covers */
	char *title;
	void (far *arrange)(struct window *w);	/* adds the panes, whenever the size is new */
	void (far *closed)(struct window *w);
	void *data;			/* the window's own */
	struct windowType *type;
	char *shadowed;			/* the attributes that its shadow covers */
} window;

#define WB_NONE		0
#define WB_BLANK	1
#define WB_SINGLE	2
#define WB_DOUBLE	3

#define WF_ZOOMED	1
#define WF_CENTRED	2		/* the title is in the middle */
#define WF_CLOSED	4		/* off the screen, kept for "undo close"; also while it is drawn */
#define WF_CHANGED	8		/* has to be drawn anew */
#define WF_ICON		0x10
#define WF_NOZOOM	0x20
#define WF_CLOSEBOX	0x40		/* there is a symbol to close it, and the title begins after it */

/* window.kind. A window without one (a menu, a dialog, a message) is not in the list of windows by itself */
#define W_NONE		0
#define W_CPU		1
#define W_FILE		2
#define W_MODULE	3
#define W_VARIABLES	4
#define W_LOG		5
#define W_INSPECTOR	7
#define W_WATCHES	8
#define W_COPROCESSOR	9
#define W_STACK		10
#define W_BREAKPOINTS	11
#define W_DUMP		12
#define W_REGISTERS	13
#define W_HIERARCHY	14
#define W_CLASS		15
#define W_HISTORY	16
#define W_MESSAGES	17		/* of Windows */
#define W_EVERY		18		/* for changedKind(): every window */

/* what buildWindow() makes a window from */
typedef struct windowType {
	place *least;
	char colours;			/* which of colourSets */
	char border;			/* WB_ */
	void (far *arrange)(window *w);
	void (far *closed)(window *w);
	int kind;			/* W_ */
	int dataSize;
	int help;
	rectangle last;			/* where the last one of them was, if there was one */
} windowType;

typedef int (far *windowTest)(window *w, void *context);
extern window *currentWindow;
window * far pascal findWindow(windowTest test, void *context);
void far pascal bringToFront(window *w);
window * far pascal windowAt(int number);	/* in the list of windows: the last one is in front */
void far pascal disposeWindow(window *w);
int far pascal takeNumber(window *w);
void far pascal yieldNumber(window *w);
void far toggleIcon(window *w);

extern list *windows;

/* ---- what a program window says when memory runs out */
void far outOfMemory(void);

/* ---- time (CLOCK.C) and sound (BEEP.C) */
long far ticks(void);
void far pascal waitTicks(int n);
int far pascal formatTime(char *to);
void far errorBeep(void);
void far shortBeep(void);

/* ---- closed windows (UNDOCLOSE.C) */
void far forgetClosed(void);
int far pascal showKind(int kind);
window * far pascal findKind(int kind);

/* ---- the program's memory (PROGMEM.C) */
typedef struct {
	unsigned offset, segment;
} address;
typedef union {
	address at;
	char far *pointer;
} location;
int far pascal readWord(address *from);
void far pascal writeBlock(void *from, address *to, int n);
char far pascal readByte(address *from);
void far pascal writeByte(address *to, char c);
int far pascal compareAddresses(address *a, address *b);

/* ---- more strings (STRINGS.C) */
void far pascal assignString(char **to, char *s);
void * far pascal cloneBlock(void *from, unsigned size);
void far pascal lowerCase(char *s);
void far pascal toCapitals(char *s);
int far pascal matchWithWildcard(char *pattern, char *s, int prefixWillDo);
void far pascal nameLeft(char **at, char *start);
void far pascal nameRight(char **at);
char * far pascal passBlanks(char *s);
void far pascal shortenText(char *s, int width);
long far numberOf(char *s);
char * far findName(char *line, int *column);
int far changeName(char *line, int column, int removed, char *with);

/* ---- names in the language of the current module (ovr077) */
int far pascal isNameStart(char c);
int far pascal isNameCharacter(char c);

/* ---- the types of the symbol table: DEBUGTAB.H of ../tdconvrt has all of them */
#define TID_SCHAR	4
#define TID_TYPEDEF	0x29		/* inferred: the record only leads on to another */

/* ---- bit fields (BITFIELD.C) */
void far pascal bitFieldMask(int width, int shift, unsigned *mask);
void far pascal writeBitField(unsigned mask, unsigned value, address *where);
int far pascal extractBitFieldValue(unsigned mask, unsigned word, int type);
int far pascal readBitField(int width, int shift, address *where, int type);

/* ---- lists of pairs (PAIRS.C) */
typedef struct {
	void *first, *second;
} pair;
typedef struct {
	unsigned count;
	unsigned room;
	pair *items;
} pairs;
typedef int (far *pairVisitor)(pair *item, void *context);

pairs * far pascal newPairList(int room);
void far pascal freeListOfPairs(pairs *l);
void far pascal emptyPairList(pairs *l);
int far pascal addPair(pairs *l, void *first, void *second);
int far pascal visitPairs(pairs *l, pairVisitor visit, void *context);

/* a record of the type table, with the numbers of others in it */
typedef struct {
	unsigned char id;		/* TID_ */
	int name;
	int size;
	unsigned char info;
	int to;				/* the type it points to, returns, has as elements ... */
	int unknown8[2];
	int members;			/* of an enumeration: the first one's number */
} typeRecord;
typedef struct {
	unsigned char bits;
	int name;
	int value;			/* or the type */
} member;
#define LAST_MEMBER	0x80

member far * far pascal memberAt(int number);
typeRecord far * far pascal typeNumbered(int number);
void far pascal nameText(int name, char *to);
void far pascal enumerationName(char *to, int value, typeRecord far *type);
typeRecord far * far plainType(typeRecord far *type);

/* ---- asking (ovr168), and reading a list of bytes out of its own text (ovr081) */
char * far pascal askText(char *title, int history, int help);
int far pascal textToBytes(char *text);

/* ---- the two screens (seg010) and the mouse (seg019) */
void far hideMouse(void);
void far showMouse(void);
void far waitForKey(void);
void far saveOwnScreen(void);
void far showProgramScreen(void);
void far showOwnScreen(void);


/* ---- texts that several files use: they lie together in DGROUP, 5443h to 5605h and about 5AF0h to 5BC8h */
extern char blankText[];		/* " " */
extern char bracketText[];		/* "(%d)" */
extern char starText[];			/* "*" */

/* ---- more of the lists of pairs, which are numbered from 1 here (PAIRS2.C) */
void * far pascal secondOf(pairs *l, int n);
void * far pascal firstOfPair(pairs *l, int n);
void far sortPairList(pairs *l, int (far *compare)(void *a, void *b));
void far pascal cutPairs(pairs *l, int first, int n);
