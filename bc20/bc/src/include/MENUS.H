/* MENUS.H: the menus. MENUS.C has the records; ovr166 shows them and calls the commands */
#ifndef MENUS_H
#define MENUS_H

typedef struct {
	char far *text;			/* the letter of a ~ is its key */
	char letter;			/* the same letter, or another one that also works */
	int (far *run)(void);		/* the command. Gives a key back: -1 goes back to the menu, other ones leave it (inferred) */
	char bit;			/* CB_: the bit in disabledCommands (COMMANDS.H) */
	char kind;			/* MK_ */
	void far *argument;		/* the menu that opens, the dialog that commandDialog() shows, or a shownText */
	int help;			/* HC_ */
	char far *hint;			/* for the last line of the screen */
} menuItem;

#define MK_PLAIN	0
#define MK_MENU		1		/* argument is a menu */
#define MK_SHOWS	5		/* a second text stands under it: argument is a shownText */
#define MK_LINE		7		/* a line between items */
/* and 20h, 40h: only there while DS:2598 is not 0, or is 0; no item has them */
#define SEPARATOR	{ emptyText, 0, commandNothing, CB_ALWAYS, MK_LINE, 0, 0, 0 }

/* the name of a file that shows in the menu */
typedef struct {
	int width;
	char far *text;
} shownText;

typedef struct {
	char far *unused;
	char kind;			/* ME_ */
	int current;			/* number of the item that the bar is on; -1: none yet */
	unsigned char far *colours;
	int help;			/* the topic for F1 while it is open; -1: that of the item */
	char left, top, right, bottom;	/* on the screen; the program computes them */
	char unused2;
	unsigned char count;
	menuItem far *items;
	void far *unused3;
} menu;
#define ME_BAR		0
#define ME_FROM_BAR	1
#define ME_FROM_MENU	2
#define MENU(kind, colours, items, count)	{ 0, kind, -1, colours, -1, 0, 0, 0, 0, 0, count, items, 0 }

/* bits of commands that are not always possible (after the items that have them) */
#define CB_ZOOM		0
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
#define CB_UNDO		20
#define CB_PRINT	21
#define CB_REDO		22
#define CB_ALWAYS	23		/* nothing sets it */

/* the colours are in the table at DS:13F2 */
extern unsigned char menuBarColours[];		/* DS:13F2 */
extern unsigned char menuColours[];		/* DS:13F9 */
extern unsigned char submenuColours[];		/* DS:1400 */

/* ---- MENUS.C (ovr127) */
extern menu far mainMenu;
extern menu far systemMenu;				/* the programs of Options|Transfer come at its end */
extern menuItem far transferMenuItems[];		/* they: 17 places */
extern char far menuLine25[], far menuLineMore[];
extern char menuLine[5];			/* DS:0A97: a copy of one of them */

/* ---- the engine (124A) */
extern void openMenu(menu far *m);		/* 0A83; 0 begins a new chain of menus */
extern void closeMenu(int count);		/* 0CC4: the last ones */
extern void closeMenus(int all);		/* 1912 */
extern void useMenuLine(char *line);		/* 1942 */
extern void drawMenu(void);			/* 194F */

#endif
