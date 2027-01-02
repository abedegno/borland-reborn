/* MENUS.H: the menus. MENUS.C has the records; MENU.C shows them and calls the commands */
#ifndef MENUS_H
#define MENUS_H

typedef struct {
	char far *text;			/* the letter of a ~ is its key */
	char letter;			/* the key that chooses it; its first place in the text has another colour */
	int (far *run)(void);		/* the command. Gives a key back: -1 goes back to the menu, other ones leave all menus */
	unsigned char bit;		/* CB_: the bit in disabledCommands (ENABLE.H) */
	unsigned char kind;		/* MK_ */
	void far *argument;		/* the menu that opens, the dialog that showGivenDialog() shows, or what stands beside the text */
	int help;			/* HC_ */
	char far *hint;			/* for the last line of the screen */
} menuItem;

#define MK_PLAIN	0
/* in a second column stands what the argument has now */
#define MK_MENU		1		/* a menu: the text of its item *chosen */
#define MK_CHOICE	2		/* a shownChoice */
#define MK_FILLED	3		/* nothing; the first character of the text fills the line */
#define MK_TEXT		4		/* a shownText */
#define MK_SHOWS	5		/* a shownText: a file, without its directory */
#define MK_PATH		6		/* a shownText: a file with its directory, shortened to the width */
#define MK_LINE		7		/* a line between items */
#define MK_KIND		0x1F
/* the two bits hide an item. Turbo C++ 1.01 has such items. In 2.0 they are a remainder: no record has them, and nothing sets shortMenus */
#define MK_SHORT_ONLY	0x20		/* there while shortMenus is not 0 */
#define MK_FULL_ONLY	0x40		/* there while it is 0 */
#ifdef BC30
/* 3.0 uses the two bits for items with the keys of one command set. Options|Environment|Preferences has the sets, CUA or Borland's own, which
   is called Alternate */
extern int alternateKeys;		/* the keys are Alternate's */
#define shortMenus	alternateKeys
#endif
#define SEPARATOR	{ emptyText, 0, doSeparatorCommand, CB_ALWAYS, MK_LINE, 0, 0, 0 }

/* a text beside an item, as the name of a file */
typedef struct {
	int width;			/* room for it */
	char far *text;
} shownText;

typedef struct {
	unsigned char far *chosen;	/* number of the text */
	int count;
	char far * far *texts;
} shownChoice;

typedef struct {
	char far *title;		/* in the frame; no menu has one */
	unsigned char kind;		/* ME_ */
	unsigned current;		/* number of the item that the bar is on; -1: none yet */
	unsigned char far *colours;	/* IC_ */
	int page;			/* its number in the library of SCREEN.H; -1: it is not on the screen */
	unsigned char left, top, right, bottom;	/* on the screen; the program computes them */
	unsigned char secondColumn;	/* where the texts beside the items begin, from left; computed, too */
	unsigned char count;
	menuItem far *items;
	unsigned char far *chosen;	/* of ME_CHOICE: where the number of the item goes */
} menu;
#define ME_BAR		0
#define ME_FROM_BAR	1
#define ME_FROM_MENU	2
#define ME_CHOICE	3		/* the same, beside the text of the item; there is none */
#define MENU(kind, colours, items, count)	{ 0, kind, -1, colours, -1, 0, 0, 0, 0, 0, count, items, 0 }

/* colours of a menu */
#define IC_BAR_DISABLED	0		/* the marked item, when its command is not possible; also the title */
#define IC_FRAME	1
#define IC_BAR		2		/* the marked item */
#define IC_TEXT		3
#define IC_DISABLED	4
#define IC_LETTER	5
#define IC_BAR_LETTER	6

/* the borders of the menus, for openPage() (SCREEN.H); and where the bar stands now */
struct menuLook {
	unsigned char barFrame, menuFrame, submenuFrame;
	char column, row;		/* the engine fills them in */
};

/* bits of commands that are not always possible (after the items that have them) */
#define CB_ZOOM		0
#define COMMAND_BIT(bit)	(1L << (bit))		/* of one of these */
#define CB_WINDOW	1		/* there is a window */
#define CB_SAVE_ALL	2
#define CB_COPY_EXAMPLE	3
#define CB_EDITOR	4		/* an editor window is current */
#define CB_SOURCE	5		/* the same, for commands that use the line or compile the file */
#define CB_MAKE		6
#define CB_RUN		7
#define CB_CALL_STACK	8
#define CB_DEBUGGING	9		/* a program is loaded */
#define CB_MESSAGES	10
#define CB_PREVIOUS_ERROR 11
#define CB_NEXT_ERROR	12
#define CB_COPY		13
#define CB_PASTE	14
#define CB_CUT		15
#define CB_PROJECT	16		/* a project is open */
#define CB_ADD_ITEM	17
#define CB_DELETE_ITEM	18
#define CB_INCLUDES	19
#ifdef TC101
#define CB_RESTORE_LINE	20
#define CB_PRINT	20
#define CB_ALWAYS	21		/* nothing sets it */
#else
#define CB_UNDO		20
#define CB_PRINT	21
#define CB_REDO		22
#ifdef BC30
#define CB_COMPILE	23		/* there is a file to compile: in an editor window, or with the bar in the project window */
#define CB_ALWAYS	24
#else
#define CB_ALWAYS	23		/* nothing sets it */
#endif
#endif


/* ---- MENUS.C */
extern menu far mainMenu;
extern menu far systemMenu;				/* the programs of Options|Transfer come at its end */
extern menuItem far systemMenuItems[];		/* its items; the last 17 are places for those programs */
extern struct menuLook far menuLine25, far menuLineMore;
extern struct menuLook menuLine;	/* a copy of one of them */

/* ---- MENU.C: the engine. The menus that are open form a stack; menuNow is the last one */
extern int doMenu(void);			/* lets the user choose until a command has run or he leaves the menus. Gives a key, or -1 */
extern void setHelpAndHint(void);		/* of the marked item */
extern void far *currentArgument(void);		/* of the item whose command runs */
extern int menuItemAtMouse(int row, int column);	/* number of the item there, in the bar or in the open menu; -1 is none */
extern void drawOpenMenus(void);		/* all of them, as far as they are not on the screen */
extern int itemRow(int item);			/* how many items are above it */
extern void closeMenu(int count);		/* the last ones */
extern void useLineOfMenu(struct menuLook *look);
extern void closeMenus(int keep);		/* -1 is all but the bar, and takes the mark from that; else the first ones stay */
extern void pushMenu(menu far *m);		/* 0 begins a new chain of menus, over which the ones before stay as they are */
extern int canChoose(int item);			/* the item, or -1: not possible now, -2: a line, or no item */

extern struct menuLook *lookOfMenus;
extern menu far *menuNow;
extern int itemNow;			/* the marked item, or -1 */
extern int openMenus;			/* how many in this chain */
extern int menuBarStarts[20];		/* columns of the items of the bar */
#ifndef BC30
extern int shortMenus;			/* see MK_SHORT_ONLY */
#endif

/* ---- MENUDRAW.C */
extern void drawMenuItem(int item);
extern void drawMenuItems(int all);		/* ALL: with the frame */
extern void drawFrameOfMenu(void);
extern int whichFrame(void);
extern void drawItemAt(int item, int *rows);	/* counts ROWS, unless it is 0 */
extern void openMenuWindow(void);

#define THE(m)		((menu far *)farAddress(m))
#define ITEMS(m)	((menuItem far *)farAddress(THE(m)->items))
#define HIDDEN(kind)	((kind) & MK_SHORT_ONLY && !shortMenus || (kind) & MK_FULL_ONLY && shortMenus)

#endif
