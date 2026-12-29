/* B2.H: package B2: the lines at the top and the bottom of the screen, menus, keys, macros and the mouse.
   It reads TD.H, B1.H and B5.H itself; include it before the headers of other packages */
#ifndef B2_H
#define B2_H

/* B5.H had incomplete structures for hints and menus. Until they are taken out of it, they get other names here */
#define hints		oldHints
#define hintTable	oldHintTable
#define setHints	oldSetHints
#define dragHints	oldDragHints
#define sizeHints	oldSizeHints
#define menuItem	oldMenuItem
#define menu		oldMenu
#define windowMenu	oldWindowMenu
#define addWindows	oldAddWindows
#define runMenu		oldRunMenu
#define mouseEvent	oldMouseEvent
#define lastMouseEvent	oldLastMouseEvent
#define nextMouseEvent	oldNextMouseEvent
#include "B5.H"
#undef hints
#undef hintTable
#undef setHints
#undef dragHints
#undef sizeHints
#undef menuItem
#undef menu
#undef windowMenu
#undef addWindows
#undef runMenu
#undef mouseEvent
#undef lastMouseEvent
#undef nextMouseEvent

/* ---- hints: the last line of the screen says what the function keys do */
typedef struct {
	char *key;			/* its name; 0 ends the table */
	char *text;			/* what it does; 0 when KEY says it all */
	int code;			/* what a click on it gives: a K_ */
} hint;
typedef struct hints {
	hint *plain;
	hint *alt;			/* while Alt is down, or 0 */
	hint * (far *ctrl)(void);	/* while Ctrl is down: made of the local menu */
	hint *shift;
} *hintTable;

/* HINTLINE.C (seg009) */
void far showHints(int shifts);		/* SHIFT_ */
void far updateHints(void);		/* when a shift key was pressed or released, or hintsStale is set */
void far drawMenuLine(void);
hintTable far pascal setHints(hintTable new);		/* gives back the old one */
int far pressHint(int column, int press);	/* the code of the hint at COLUMN; with PRESS 0, but it shows as pressed */
extern char hintsStale;			/* 8716h */

/* the BIOS's shift flags */
#define SHIFT_SHIFT	3
#define SHIFT_CTRL	4
#define SHIFT_ALT	8
#define SHIFT_ALL	(SHIFT_SHIFT | SHIFT_CTRL | SHIFT_ALT)

/* ---- colours. The menus, the hints and the state have the seventh set, which has fields of its own */
#define MENU_COLOURS		colourSets[6]
#define C_MENU			(MENU_COLOURS.text | MENU_COLOURS.background)
#define C_MENU_LETTER		(MENU_COLOURS.unknown6 | MENU_COLOURS.background)
#define C_MENU_DISABLED		(MENU_COLOURS.shadow | MENU_COLOURS.background)
#define C_MENU_SELECTED		(MENU_COLOURS.unknown4 | MENU_COLOURS.unknown12[0])
#define C_LETTER_SELECTED	(MENU_COLOURS.unknown6 | MENU_COLOURS.unknown12[0])
#define C_HINT_PRESSED		(MENU_COLOURS.text | MENU_COLOURS.background2)
#define C_KEY_PRESSED		(MENU_COLOURS.unknown6 | MENU_COLOURS.background2)
#define C_STATE			(MENU_COLOURS.unknown0 | MENU_COLOURS.background2)

/* ---- KEYS.C (seg015) */
/* The debugger waits with keyWaits(), which does all that goes on meanwhile and gives the keys that work everywhere to
   their commands; readKey() then takes the key. Macros put their keys between these and the BIOS */
int far pascal altCharacter(int key);		/* the letter or digit that was pressed together with Alt, or 0 */
void far askLeave(void);
int far pascal readMacros(int file, int size);	/* 1 when they were read */
int far pascal readMacroKeys(int file, int size);
int far pascal writeMacros(int file);
int far fetchKey(void);			/* waits; from waitingKey, a macro, or the BIOS */
int far takeKey(void);			/* the same, and does what macros need: records the key, or runs its macro */
int far createMacro(void);		/* commands of the Options menu */
int far stopRecordingMacro(void);
int far deleteMacro(void);
int far deleteAllMacros(void);
int far peekKey(void);			/* the next key stays where it is; or 0 */
int far shiftKeys(void);		/* the BIOS's flags, SHIFT_ among them */
int far pascal ownCode(int key);	/* the BIOS's key as a K_ */

extern char macroState;			/* MACRO_ */
#define MACRO_NONE	0
#define MACRO_ASKS	1		/* the next key gets the new macro */
#define MACRO_RECORDS	2
#define MACRO_PLAYS	3
#define MACRO_DELETES	4		/* the next key loses its macro */

/* keys that B5.H does not have. Alt and a letter: 110h for Q to 132h for M, in the order of the keyboard; Alt and a
   digit: 178h to 181h */
#define K_ALT_Q		0x110
#define K_ALT_X		0x12D
#define K_ALT_M		0x132
#define K_F1		0x13B
#define K_F2		0x13C
#define K_F3		0x13D
#define K_F4		0x13E
#define K_F5		0x13F
#define K_F6		0x140
#define K_F7		0x141
#define K_F8		0x142
#define K_F9		0x143
#define K_F10		0x144
#define K_DEL		0x153
#define K_CTRL_Y	0x19
#define K_SHIFT_F1	0x154
#define K_CTRL_F5	0x162
#define K_CTRL_F10	0x167
#define K_ALT_F1	0x168
#define K_ALT_F10	0x171
#define K_ALT_1		0x178
#define K_ALT_0		0x181
#define K_ALT_MINUS	0x182
#define K_ALT_EQUALS	0x183
#define K_BACKSPACE	0xE08
#define K_ALT_BLANK	0x2000		/* made up by ownCode() */

/* ---- MOUSE.C (seg019) */
typedef struct {
	place at;
	unsigned char changed;		/* ME_ */
	char buttons;			/* MB_: those that are down */
	unsigned char since;		/* ticks since the last event, or 255 */
} mouseEvent;
#define ME_MOVED	1		/* these six are the mouse driver's */
#define ME_LEFT_DOWN	2
#define ME_LEFT_UP	4
#define ME_RIGHT_DOWN	8
#define ME_RIGHT_UP	0x10
#define ME_DOUBLE	0x80		/* soon after the button was released before */
#define ME_DOWN		(ME_LEFT_DOWN | ME_RIGHT_DOWN)
#ifndef MB_LEFT
#define MB_LEFT		1
#endif
#define MB_RIGHT	2
void far pascal readMouseState(void *to);
void far pascal writeMouseState(void *from);
void far mouseHandler(void);
void far pascal readMouse(mouseEvent *to);
void far initMouse(void);
void far setPointer(int character);	/* 0: a cell in other colours, else that character */
void far showPointer(void);
void far hidePointer(void);
void far pascal moveMouse(place *to);
void far setMouseLimits(void);
void far waitForRelease(void);
void far pascal putBackEvent(mouseEvent *e);
void far waitForKey(void);		/* or for a button */
mouseEvent * far nextMouseEvent(void);	/* 0 when there is none, or when it was for the hints */
mouseEvent * far lastMouseEvent(void);
void far dropMouseEvents(void);
int far pascal isRelease(mouseEvent *e);
int far pascal isPress(mouseEvent *e);
int far pascal isDoubleClick(mouseEvent *e);
typedef void (far *idler)(window *w, void *context);
int far pascal waitPaneKey(window *w);	/* a key, or what the mouse does in W, as a K_: K_MOUSE with the place, K_CLICK ... */
int far pascal waitDialogKey(window *w, idler idle, void *context);
void far mouseToCursor(void);
void far clickPlace(place *p);		/* in the current window */
void far seg019_0A3F(void);		/* gives the driver back the state that it had when the debugger started */
int far pascal stillPressed(int action, int again);
int far pascal keyAboveBelow(mouseEvent *e, window *w);	/* K_UP or K_DOWN when the left button is held just outside of the */
int far pascal keyLeftRight(mouseEvent *e, window *w);	/* pane, K_LEFT or K_RIGHT; else 0 */
void far pascal clickBreakpoint(window *w, char *line);	/* on the edge of a line of code: *LINE is the selected one */
extern char hintHeld;		/* 9052h: a mouse button is down on a hint */
extern char mousePresent;		/* 2CFDh */
extern char mouseSetsPlace;		/* 904Fh: the key that a pane gets came from the mouse */
#define K_RIGHT_CLICK	0x4001		/* made up, as K_CLICK: a button other than the left one was released */
#define K_DOUBLE_CLICK	0x4002

/* ---- menus. A menu is a table of items with a structure that points to it */
struct menu;
typedef struct menuItem {
	char *text;			/* 0 ends the table */
	char key;			/* the letter that chooses it */
	union {
		int (far *command)(window *w);
		struct menu *menu;
	} does;
	char * (far *setting)(void);	/* MI_SETTING: the value that shows at the right, or 0 */
	unsigned char flags;		/* MF_ */
	unsigned help : 10;		/* number of the help text */
	unsigned opensMenu : 1;		/* DOES is a menu */
	unsigned lineBelow : 1;
	unsigned kind : 3;		/* MI_ */
	int line;			/* number of the text for the last line of the screen, HT_ (HINTTEXT.C) */
} menuItem;
#define MF_ASKS		1		/* "..." follows: the command opens a dialog */
#define MF_ARROW	2		/* a menu opens: the arrow at the right */
#define MF_DISABLED	0x80
#define MI_CLOSES	0		/* the menus are closed, and the command runs then */
#define MI_RUNS		1		/* it runs at once, and its menu stays */
#define MI_ASKS		2		/* it runs at once, and closes the menus if it did something */
#define MI_SETTING	3		/* it changes a setting, which the menu shows */

typedef struct menu {
	menuItem *items;
	int (far *prepare)(window *w);	/* or 0. It fits the items to the window, and gives the one to begin with, or -1 */
	unsigned selected : 7;		/* number of an item, or NO_LINE */
	unsigned isBar : 1;		/* the menu line, whose items are menus */
	unsigned level : 3;		/* ML_ */
	unsigned typed : 5;		/* local menus: a letter or digit that is typed chooses the item with this Ctrl key */
} menu;
#define NO_LINE		0x7F		/* the mouse is on none */
#define ML_LOCAL	0		/* inferred */
#define ML_BAR		1		/* inferred */
#define ML_PULLED	2		/* it hangs from the menu line */

/* MENUS.C (ovr076) */
typedef int (far *menuCommand)(window *w);
int far onlyClose(void);
hint * far menuCtrlHints(void);
int far pascal previousItem(menu *m);
int far itemHint(void);			/* the number of the text in the last line */
void far closeMenu(void);
void far openMenuBar(void);		/* these four take effect as soon as the debugger waits again */
hint * far ctrlHints(void);		/* the keys of the current pane's local menu */
void far openPopup(void);		/* the local menu */
int far pascal nextItem(menu *m);
void far pascal openNumbered(int n);	/* a menu of the menu line, from 0 */
menuCommand far pickItem(menu *m, rectangle *line);	/* shows it and gives the command that was chosen, or 0 */
int far pascal itemSpacing(menu *m, int width);
int far pascal runMenu(menu *m);	/* shows it and runs the command */
int far menuPressed(void);		/* openMenuBar() or openNumbered() was called */
int far pascal runCommand(menuCommand command);
int far menuIsWanted(void);		/* one of the three, or a key of the program window */
void far setItemHint(int n);
int far paneMenuAsked(void);		/* openPopup() was called */
extern menu *windowMenu;		/* 26C0h */
extern window *worksOn;			/* 8088h: the window that the next command gets, if not the current one */
extern place cursorInMenu;		/* 808Ah: where the cursor was when an item was chosen */
void far addWindows(menuItem *items);	/* ICONS.C */

/* MAINLOOP.C (ovr103) */
int far mainMenuNumber(void);		/* the selected item of the menu line */
int far pascal lookUpMenu(int letter);	/* the item of the menu line with that letter, or -1 */
void far pascal chooseMenu(int n);
void far mainLoop(void);
int far menuBefore(void);
int far nextMainMenu(void);
extern menu *mainMenu;			/* 26BEh */

/* ---- other packages, whose files are not finished */
void far ovr163_0517(void);		/* the first dialog: "Turbo Debugger", unless a box shows */

/* COMMANDS.C (ovr105). Most commands of its menus are used only there */
int far toggleBreakpointAtCursor(void);	/* 005C: 1 when there is a place at the cursor */
void far disableMenuCommands(void);	/* 0029: those that a Windows program or a remote link does not have */
int far pascal pointerOfData(window *w, address *at, int *type);	/* 0235: what the current pane of W shows; 0 when that has
									   no address. TYPE is 0 when it is not known */
void far showACpu(window *w);		/* 02B2: opens a CPU window at the place that W shows */
void far loadNewTable(char *name, char tell);	/* 0813: the symbol table of that file. TELL: with a message if it fails */
void far loadDllInScratch(void);		/* 0963: its name is in scratch */
void far writeLanguage(void);		/* 0993: the name of the language into the Options menu */

/* ---- the texts for the last line of the screen that explain a menu item, a dialog's item or a pane (HINTTEXT.C, ovr104).
   menuItem.line and dialogItem.line are numbers of these. The same text can have several numbers */
#define HT_NONE				0	/* no text */
#define HT_NEW_VALUE			1	/* Set new value for variable */
#define HT_EVALUATE			2	/* Evaluate expression */
#define HT_ENTER_VALUE			3	/* Enter new value */
#define HT_ENTER_EXPRESSION		4	/* Enter expression to evaluate */
#define HT_RESULT			5	/* Result of evaluating expression */
#define HT_PICK_DIRECTORY		6	/* Pick a new directory */
#define HT_ENTER_FILE			7	/* Enter a file name */
#define HT_PICK_FILE			8	/* Pick a file name */
#define HT_MODULE_INSPECT		9	/* Open an inspector for variable under cursor */
#define HT_MODULE_WATCH			10	/* Add variable under cursor to watches window */
#define HT_MODULE_MODULE		11	/* Load a new module */
#define HT_MODULE_FILE			12	/* Load a new file in a multi-file module */
#define HT_MODULE_PREVIOUS		13	/* Return to the position before the current position in a module */
#define HT_MODULE_LINE			14	/* Display a line number in source file */
#define HT_MODULE_SEARCH		15	/* Search for a text string */
#define HT_MODULE_NEXT			16	/* Search for next occurrence of a string */
#define HT_MODULE_ORIGIN		17	/* Position to current program location */
#define HT_MODULE_GOTO			18	/* Display a routine or code address */
#define HT_MODULE_EDIT			19	/* Start external editor or modify file directly */
#define HT_FILE_GOTO			20	/* Display a line number or offset into file */
#define HT_FILE_SEARCH			21	/* Search for a text string or list of bytes */
#define HT_FILE_NEXT			22	/* Search for next occurrence of string or bytes */
#define HT_FILE_DISPLAY_AS		23	/* Toggle between hex or ASCII display */
#define HT_FILE_FILE			24	/* Load a new file */
#define HT_FILE_EDIT			25	/* Start external editor or modify file directly */
#define HT_LOG_OPEN			26	/* Specify disk file name to log to */
#define HT_LOG_CLOSE			27	/* Stop logging to a disk file */
#define HT_LOG_LOGGING			28	/* Toggle logging enabled/disabled */
#define HT_LOG_COMMENT			29	/* Add a comment to the end of the log */
#define HT_LOG_ERASE			30	/* Clear the log window */
#define HT_FPU_ZERO			31	/* Zero the highlighted register */
#define HT_FPU_EMPTY			32	/* Set highlighted register to empty status */
#define HT_FPU_CHANGE			33	/* Change the value of the highlighted register */
#define HT_FPU_CONTROL			34	/* Cycle through the available settings */
#define HT_FPU_STATUS			35	/* Cycle through the available settings */
#define HT_INSPECT_RANGE		36	/* Set starting array index and number of items to display */
#define HT_INSPECT_CHANGE		37	/* Change the value of the highlighted item */
#define HT_INSPECT_METHODS		38	/* Toggle whether methods are shown */
#define HT_INSPECT_INHERITED		39	/* Toggle whether inherited object members are shown */
#define HT_INSPECT_HIERARCHY		40	/* Open hierarchy window positioned to current object type */
#define HT_INSPECT_INSPECT		41	/* Open a new inspector for the highlighted item */
#define HT_INSPECT_DESCEND		42	/* Replace inspector contents with highlighted item */
#define HT_INSPECT_NEW			43	/* Specify a new data item to inspect */
#define HT_INSPECT_CAST			44	/* Cast the inspected item to a new type */
#define HT_WATCH_WATCH			45	/* Add a new variable or expression */
#define HT_WATCH_EDIT			46	/* Edit the highlighted watch expression */
#define HT_WATCH_REMOVE			47	/* Remove the highlighted watch expression */
#define HT_WATCH_DELETE_ALL		48	/* Remove all watch expressions */
#define HT_WATCH_INSPECT		49	/* Open an inspector for the highlighted expression */
#define HT_WATCH_CHANGE			50	/* Change the value of the highlighted data item */
#define HT_BREAK_ADDRESS		51	/* Enter address for breakpoint */
#define HT_BREAK_ACTION			52	/* Set action performed when breakpoint encountered */
#define HT_BREAK_CONDITION		53	/* Set condition that causes breakpoint to occur */
#define HT_BREAK_EXECUTE		54	/* Enter expression to execute when breakpoint encountered */
#define HT_BREAK_EXPRESSION		55	/* Enter conditional expression to qualify breakpoint */
#define HT_BREAK_PASS_COUNT		56	/* Set pass count for highlighted breakpoint */
#define HT_BREAK_HARDWARE		57	/* Set the hardware debugger conditions for breakpoint */
#define HT_BREAK_OPTIONS		58	/* Set the conditions and actions for a breakpoint */
#define HT_HARDWARE_OPTIONS		59	/* Set the conditions for a hardware breakpoint */
#define HT_HARDWARE_CYCLE		60	/* Set the type of bus cycle to match */
#define HT_HARDWARE_ADDRESS_MATCH	61	/* Set the type of addresses to match */
#define HT_HARDWARE_DATA_MATCH		62	/* Set the type of data values to match */
#define HT_HARDWARE_ADDRESS		63	/* Set the address or range of addresses that trigger hardware breakpoint */
#define HT_HARDWARE_DATA		64	/* Set the data value or range of values that trigger hardware breakpoint */
#define HT_BREAK_DISABLED		65	/* Toggle whether this breakpoint is enabled/disabled */
#define HT_BREAK_ADD			66	/* Add a new breakpoint */
#define HT_BREAK_ADD_GLOBAL		67	/* Add a new global breakpoint */
#define HT_BREAK_REMOVE			68	/* Remove the highlighted breakpoint */
#define HT_BREAK_DELETE_ALL		69	/* Remove all the breakpoints */
#define HT_BREAK_INSPECT		70	/* Look at source code or instructions for highlighted breakpoint */
#define HT_REGISTER_INCREMENT		71	/* Increment the highlighted register */
#define HT_REGISTER_DECREMENT		72	/* Decrement the highlighted register */
#define HT_REGISTER_ZERO		73	/* Set the highlighted register to zero */
#define HT_REGISTER_CHANGE		74	/* Change the value of the highlighted register */
#define HT_REGISTER_32_BIT		75	/* Toggle whether 32-bit registers are shown */
#define HT_IO_IN_BYTE			76	/* Input value from a byte I/O location */
#define HT_IO_OUT_BYTE			77	/* Output value to a byte I/O location */
#define HT_IO_READ_WORD			78	/* Input value from a word I/O location */
#define HT_IO_WRITE_WORD		79	/* Output value to a word I/O location */
#define HT_CODE_GOTO			80	/* Set new address for disassembly */
#define HT_CODE_ORIGIN			81	/* Set to current program cs:ip location */
#define HT_CODE_FOLLOW			82	/* Follow jump or call to destination */
#define HT_CODE_CALLER			83	/* Show where current routine called from */
#define HT_CODE_PREVIOUS		84	/* Return to previous displayed address */
#define HT_CODE_SEARCH			85	/* Search for a byte sequence or instruction */
#define HT_CODE_VIEW_SOURCE		86	/* Show source code for current location */
#define HT_CODE_MIXED			87	/* Cycle through disassembly display modes */
#define HT_CODE_NEW_CS_IP		88	/* Set the cs:ip to the current location */
#define HT_CODE_ASSEMBLE		89	/* Assemble a new instruction at the current location */
#define HT_CODE_IO			90	/* Read or write from/to I/O port */
#define HT_BLOCK_CLEAR			91	/* Clear a block of memory */
#define HT_BLOCK_MOVE			92	/* Copy a block of memory to a new address */
#define HT_BLOCK_SET			93	/* Set a block of memory to a value */
#define HT_BLOCK_READ			94	/* Read from a disk file to a memory block */
#define HT_BLOCK_WRITE			95	/* Write from a memory block to a disk file */
#define HT_AS_BYTES			96	/* Display data as single bytes */
#define HT_AS_WORDS			97	/* Display data as words */
#define HT_AS_LONGS			98	/* Display data as double words */
#define HT_AS_COMP			99	/* Display data as composite numbers */
#define HT_AS_FLOAT			100	/* Display data as single precision (4-byte) floating point */
#define HT_AS_REAL			101	/* Display data in Turbo Pascal real format */
#define HT_AS_DOUBLE			102	/* Display data as double precision (8-byte) floating point */
#define HT_AS_EXTENDED			103	/* Display data as long double precision (10-byte) floating point */
#define HT_DATA_GOTO			104	/* Set new address for data display */
#define HT_DATA_SEARCH			105	/* Search for a sequence of bytes */
#define HT_DATA_NEXT			106	/* Search for next instance of byte sequence */
#define HT_DATA_CHANGE			107	/* Change the byte(s) at the cursor location */
#define HT_DATA_FOLLOW			108	/* Use data at cursor as new address for code or data display */
#define HT_DATA_PREVIOUS		109	/* Return to previous address displayed */
#define HT_DATA_DISPLAY_AS		110	/* Set the data display format */
#define HT_DATA_BLOCK			111	/* Manipulate a block of data */
#define HT_STACK_GOTO			112	/* Set a new stack display address */
#define HT_STACK_ORIGIN			113	/* Show the stack at the current ss:sp */
#define HT_STACK_FOLLOW			114	/* Use word at cursor as new offset to display */
#define HT_STACK_PREVIOUS		115	/* Return to previous address displayed */
#define HT_STACK_CHANGE			116	/* Change the contents of the current stack word */
#define HT_FLAG_TOGGLE			117	/* Toggle the state of the current CPU flag */
#define HT_CALLS_INSPECT		118	/* Show the source code or instructions for the highlighted context */
#define HT_HISTORY_REVERSE		119	/* Trace backwards to the highlighted context */
#define HT_HISTORY_FULL			120	/* Toggle full backtrace mode */
#define HT_HISTORY_INSPECT		121	/* Show the source code or instructions for the highlighted context */
#define HT_HISTORY_REPLAY		122	/* Restore to highlighted state by replaying keystrokes */
#define HT_OBJECT_INSPECT		123	/* Open an inspector for the currently highlighted item */
#define HT_OBJECT_HIERARCHY		124	/* Open hierarchy window positioned to current object type */
#define HT_OBJECT_INHERITED		125	/* Toggle whether inherited object members are shown */
#define HT_CLASSES_INSPECT		126	/* Open a type inspector for the highlighted type */
#define HT_CLASSES_TREE			127	/* Switch to the tree display, positioning to the highlighted type */
#define HT_TREE_INSPECT			128	/* Open a type inspector for the highlighted type */
#define HT_TREE_PARENTS			129	/* Toggle class parents display on or off */
#define HT_PARENTS_INSPECT		130	/* Open a type inspector for the highlighted type */
#define HT_CALLS_SOURCE			131	/* Show the source code or instructions for the highlighted routine */
#define HT_CALLS_LOCALS			132	/* Show the local variables for the highlighted routine */
#define HT_GLOBALS_INSPECT		133	/* Open an inspector for the highlighted variable */
#define HT_GLOBALS_CHANGE		134	/* Change the value of the highlighted variable */
#define HT_LOCALS_INSPECT		135	/* Open an inspector for the highlighted variable */
#define HT_LOCALS_CHANGE		136	/* Change the value of the highlighted variable */
#define HT_WINDOW_NEXT			137	/* Go to next window */
#define HT_WINDOW_ZOOM			138	/* Zoom or unzoom the current window */
#define HT_WINDOW_PICK			139	/* Pick new current window from list */
#define HT_WINDOW_NEXT_PANE		140	/* Move to next pane in window */
#define HT_WINDOW_MOVE			141	/* Move or change size of window */
#define HT_WINDOW_CLOSE			142	/* Remove current window */
#define HT_WINDOW_ICONIZE		143	/* Iconize or restore the current window */
#define HT_WINDOW_UNDO_CLOSE		144	/* Restore last erased window */
#define HT_WINDOW_DUMP			145	/* Copy current window to log */
#define HT_DESKTOP_RESTORE		146	/* Restore standard window arrangement */
#define HT_DESKTOP_REPAINT		147	/* Redisplay entire screen */
#define HT_CHOOSE_LANGUAGE		148	/* Select the expression syntax */
#define HT_MACRO_CREATE			149	/* Create a new keystroke macro */
#define HT_MACRO_STOP			150	/* Stop recording a keystroke macro */
#define HT_MACRO_REMOVE			151	/* Remove a keystroke macro */
#define HT_MACRO_DELETE_ALL		152	/* Remove all keystroke macros */
#define HT_SCREEN_LINES			153	/* Set the number of screen lines */
#define HT_INTEGER_FORMAT		154	/* Set the integer display format */
#define HT_SCREEN_SWAPPING		155	/* Set the display update mode */
#define HT_TAB_SIZE			156	/* Set the tab column width */
#define HT_SAVE_OPTIONS			157	/* Save all configuration information */
#define HT_SAVE_LAYOUT			158	/* Save window layout only */
#define HT_SAVE_MACROS			159	/* Save keystroke macros only */
#define HT_OPTIONS_LANGUAGE		160	/* Set the expression language */
#define HT_OPTIONS_MACROS		161	/* Create or remove keystroke macros */
#define HT_OPTIONS_DISPLAY		162	/* Set the appearance of the screen display */
#define HT_OPTIONS_PATH			163	/* Specify directories to search for source files */
#define HT_RUN_ARGUMENTS		164	/* Set command line arguments for debugged program */
#define HT_OPTIONS_SAVE			165	/* Save the current configuration to disk */
#define HT_OPTIONS_RESTORE		166	/* Restore a configuration from disk */
#define HT_BREAK_TOGGLE			167	/* Toggle breakpoint at current location */
#define HT_BREAK_AT			168	/* Set breakpoint at specified address */
#define HT_BREAK_CHANGED		169	/* Set breakpoint on changed memory area */
#define HT_BREAK_TRUE			170	/* Set breakpoint on expression becoming true */
#define HT_BREAKPOINTS_DELETE_ALL	171	/* Remove all breakpoints */
#define HT_DATA_INSPECT			172	/* Open inspector on specified variable or expression */
#define HT_DATA_EVALUATE		173	/* Evaluate and display value of expression */
#define HT_DATA_WATCH			174	/* Add a new expression to watches window */
#define HT_DATA_RETURN_VALUE		175	/* Show value about to be returned from a routine */
#define HT_RUN_RUN			176	/* Run program at full speed */
#define HT_RUN_RESET			177	/* Reload program from disk */
#define HT_RUN_TO_CURSOR		178	/* Run to current location */
#define HT_RUN_TRACE			179	/* Execute a single source line or instruction */
#define HT_RUN_STEP			180	/* Execute a source line or instruction, skipping calls */
#define HT_RUN_EXECUTE_TO		181	/* Run to a specified location */
#define HT_RUN_UNTIL_RETURN		182	/* Run until current routine returns to its caller */
#define HT_RUN_ANIMATE			183	/* Trace source lines or instructions continuously */
#define HT_RUN_BACK			184	/* Undo last traced instruction or source line */
#define HT_RUN_INSTRUCTION		185	/* Trace a single machine instruction */
#define HT_FILE_OPEN			186	/* Load a new program to debug */
#define HT_FILE_CHANGE_DIR		187	/* Change to a new current directory */
#define HT_FILE_GET_INFO		188	/* Display information about program being debugged */
#define HT_FILE_DOS_SHELL		189	/* Run the DOS command processor */
#define HT_FILE_QUIT			190	/* Exit from Turbo Debugger */
#define HT_FILE_RESIDENT		191	/* Make Turbo Debugger terminate and stay resident */
#define HT_ANOTHER_MODULE		192	/* Open another module window */
#define HT_ANOTHER_DUMP			193	/* Open another dump window */
#define HT_ANOTHER_FILE			194	/* Open another file window */
#define HT_VIEW_BREAKPOINTS		195	/* Open a breakpoint window */
#define HT_VIEW_STACK			196	/* Open a stack window */
#define HT_VIEW_LOG			197	/* Open a log window */
#define HT_VIEW_WATCHES			198	/* Open a watches window */
#define HT_VIEW_VARIABLES		199	/* Open a variables window */
#define HT_VIEW_MODULE			200	/* Open a module window */
#define HT_VIEW_FILE			201	/* Open a file window */
#define HT_VIEW_CPU			202	/* Open a CPU window */
#define HT_VIEW_DUMP			203	/* Open a dump window */
#define HT_VIEW_REGISTERS		204	/* Open a CPU registers window */
#define HT_VIEW_NUMERIC			205	/* Open a numeric processor (80x87) window */
#define HT_VIEW_HISTORY			206	/* Open an execution history window */
#define HT_VIEW_HIERARCHY		207	/* Open a class hierarchy window */
#define HT_USER_SCREEN			208	/* Look at the screen of the program being debugged */
#define HT_VIEW_ANOTHER			209	/* Open a new instance of a window */
#define HT_MENU_FILE			210	/* File oriented functions */
#define HT_MENU_VIEW			211	/* Open a new window */
#define HT_MENU_RUN			212	/* Run the program being debugged */
#define HT_MENU_BREAKPOINTS		213	/* Set and clear breakpoints */
#define HT_MENU_DATA			214	/* Evaluate, inspect and watch expressions */
#define HT_MENU_WINDOW			215	/* Manipulate windows and their contents */
#define HT_MENU_OPTIONS			216	/* Set display, macro, configuration options */
#define HT_FILE_SYMBOL_LOAD		217	/* Load a new symbol table */
#define HT_FILE_RELOCATE		218	/* Specify a new segment base for a symbol table */
#define HT_CODE_FROM_NEAR		219	/* Set code pane to near address at cursor */
#define HT_CODE_FROM_FAR		220	/* Set code pane to far address at cursor */
#define HT_DATA_FROM_OFFSET		221	/* Set data pane to new offset at cursor */
#define HT_DATA_FROM_FAR		222	/* Set data pane to new segment:offset at cursor */
#define HT_DATA_FROM_SEGMENT		223	/* Set data pane to segment:0 at cursor */
#define HT_MENU_SYSTEM			224	/* System menu */
#define HT_ABOUT			225	/* Get information about Turbo Debugger */
#define HT_OK				226	/* Accept current settings and proceed */
#define HT_CANCEL			227	/* Cancel dialog box without changing settings */
#define HT_HELP				228	/* Get help on this dialog */
#define HT_SAVE_CONFIGURATION		229	/* Save configuration information to a file */
#define HT_SAVE_NAME			230	/* Enter file name for saved configuration */
#define HT_PICK_ITEM			231	/* Pick an item from the list */
#define HT_ENTER_ITEM			232	/* Enter item prompted for in dialog title */
#define HT_WINDOW_GO			233	/* Go to the highlighted window */
#define HT_MENU_HELP			234	/* Get online help */
#define HT_HELP_INDEX			235	/* Show index for online help */
#define HT_HELP_PREVIOUS		236	/* Show previous online help screen */
#define HT_HELP_ON_HELP			237	/* How to use online help */
#define HT_BREAK_SET_HARDWARE		238	/* Set a hardware breakpoint */
#define HT_PANE_CONTENTS		239	/* Set what to show in this pane */
#define HT_VARIABLE_CATEGORY		240	/* Choose variable category to display */
#define HT_GLOBALS_WATCH		241	/* Add variable under cursor to watches window */
#define HT_LOCALS_WATCH			242	/* Add variable under cursor to watches window */
#define HT_HEAP_DISPLAY			243	/* Display one of the Windows allocation information lists */
#define HT_HEAP_LIST			244	/* Select which allocation list to display */
#define HT_HEAP_START			245	/* Set where to starting displaying heap */
#define HT_HEAP_HANDLE			246	/* Enter starting global handle */
#define HT_MESSAGES_ADD_WINDOW		247	/* Add a window procedure or handle to message watch list */
#define HT_MESSAGES_REMOVE_WINDOW	248	/* Remove the highlighted window from the message watch list */
#define HT_MESSAGES_DELETE_WINDOWS	249	/* Remove all windows from the message watch list */
#define HT_MESSAGES_ERASE_LOG		250	/* Erase the message log */
#define HT_MESSAGES_ADD			251	/* Add a message or class to log or break on */
#define HT_MESSAGES_ACTION		252	/* Choose action when message occurs */
#define HT_MESSAGES_REMOVE		253	/* Remove the highlighted message or class */
#define HT_MESSAGES_DELETE_ALL		254	/* Remove all messages and classes */
#define HT_VIEW_MESSAGES		255	/* Open a Windows messages window */
#define HT_MESSAGES_IDENTIFIER		256	/* Enter identifier for class, window or handle */
#define HT_MESSAGES_SPECIFY_BY		257	/* Choose how to specify a window */
#define HT_MESSAGES_NAME		258	/* Enter message name or number */
#define HT_MESSAGES_CLASS		259	/* Specify a class of messages */
#define HT_MESSAGES_TO_LOG		260	/* Toggle logging to log window */
#define HT_DLL_PICK			261	/* Pick a DLL or program to load symbols for */
#define HT_DLL_LOAD			262	/* Load symbols for highlighted DLL or program */
#define HT_DLL_STARTUP			263	/* Specify whether to debug DLL startup code */
#define HT_DLL_NAME			264	/* Enter name of DLL not already loaded */
#define HT_DLL_ADD			265	/* Add named DLL to list */
#define HT_DLL_SYMBOLS			266	/* Choose whether to load symbols for DLL or program */
#define HT_PICK_MODULE			267	/* Pick a source module to load */
#define HT_MODULE_LOAD			268	/* Load the highlighted source module */
void far hintText(char far *to, int n);	/* copies one of them */

#endif
