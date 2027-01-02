/* KEYS.H: keys, the mouse's events, and the status line */
#ifndef KEYS_H
#define KEYS_H

#include "STATLINE.H"

/* one key or event of the mouse in the queue */
struct keyEvent {
	int key;		/* the BIOS's: scan code in the high byte, character in the low byte; or KEY_ */
	int shifts;		/* Ctrl, Alt and so on, as the BIOS gives them */
	int buttons;		/* of the mouse */
	unsigned at;		/* where the mouse was: row in the high byte, column in the low byte, from 1 on */
};
extern struct keyEvent *lastKey;	/* the one that was taken last */
#define ROW_OF(at)	((unsigned char)((at) >> 8))
#define COLUMN_OF(at)	((unsigned char)(at))
#define EITHER_SHIFT	3		/* in .shifts */

/* values of .key that are no keys. MOUSEINT.ASM makes C000h to CF00h of the mouse */
#define KEY_COMMAND	0xF100		/* givenCommand */
#define KEY_MEANING	0xF200		/* givenMeaning */
#define CODE(scan)	((scan) << 8)	/* a key without a character, by its scan code; also what the mouse did */
#define KEY_F1		CODE(0x3B)

extern int givenMeaning, givenCommand;	/* what KEY_MEANING and KEY_COMMAND stand for, or -1 */

/* ---- KEYBOARD.ASM */
#ifdef BC30
/* in 3.0 these are cdecl and get a far pointer that they do not use */
extern void cdecl installKeyboard(void far *unused);
extern void cdecl restoreKeyboard(void far *unused);
extern void cdecl switchInt9(void far *unused);
extern void cdecl keysOff(void far *unused);
extern void cdecl keysOn(void far *unused);
#define installKeyboard()	installKeyboard(0L)
#define restoreKeyboard()	restoreKeyboard(0L)
#define switchInt9()		switchInt9(0L)
#define keysOff()		keysOff(0L)
#define keysOn()		keysOn(0L)
#else
extern void installKeyboard(void);	/* INT 11h and 12h, by which copies of the program find one another */
extern void restoreKeyboard(void);
extern void switchInt9(void);		/* the handler of the keyboard in; called again, out */
extern void keysOff(void);		/* that handler does not make codes of Shift+Ins and other keys without one; */
extern void keysOn(void);		/* it does */
#endif
extern unsigned char far sessionNumber;	/* how many copies ran already. 3.0 has a function with this name there, and does not call it */
#ifdef BC30
extern unsigned shiftsOfKey(void);	/* the shift keys that were down when the next key was pressed */
#endif
extern void findSideKick(void);
#ifdef BC30
extern void cdecl popUpSideKick(void far *unused);
extern unsigned cdecl sideKickSegment(void far *unused);
#define popUpSideKick()		popUpSideKick(0L)
#define sideKickSegment()	sideKickSegment(0L)
#else
extern void popUpSideKick(void);
extern unsigned sideKickSegment(void);	/* 0 without SideKick */
#endif

/* ---- the queue: KEYQUEUE.ASM */
extern long clockTicks(void);		/* the BIOS's */
extern void collectKeys(void);		/* takes the next key that was typed from the BIOS */
extern void collectAll(void);		/* all of them */
extern void dropKeys(void);		/* forgets what was typed and not collected yet */

/* ---- KEYTABLE.C */
struct keyMeaning {
	unsigned key;		/* with 0 in the high byte: any key with this character. 0 ends the table */
	int meaning;		/* one of the numbers below, SK_ (STATLINE.H) or an order (MAINLOOP.H) */
};
#define NO_MEANING	(-1)		/* the key is a character */
extern struct keyMeaning *keyMap;
#ifdef BC30
/* 3.0 has two sets of keys, each with a table here and one of the editor (ALTKEYS.ASM, CUAKEYS.ASM): those of Windows (CUA), and the
   ones that the IDE always had, Alternate. Options|Environment|Preferences chooses */
extern struct keyMeaning alternateMeanings[], cuaMeanings[];
extern char far alternateEditorKeys[], far cuaEditorKeys[];
extern char far *editorKeys;			/* the table that the editor uses, or 0 before it has one */
extern void useEditorKeys(char far *table);
extern int commandSet;				/* COMMANDS_ */
#define COMMANDS_CUA		0
#define COMMANDS_ALTERNATE	1
#define COMMANDS_NATIVE		2		/* in the IDE for DOS the same as Alternate (inferred) */
#endif
extern char altLetters[];
#ifdef BC30
extern char ideKeys[], windowsKeys[];		/* for editorKeyOf() */
#endif

/* ---- KEYMAP.C */
#ifdef BC30
extern int editorKeyOf(int key, int shifts);	/* the key as the tables of the editor have it (KEYLISTS.INC), or 0 */
#endif
extern int keyOf(int key);		/* what the key means: a number of the menus, or one of the following */
#define LINE_UP		0x13
#define LINE_DOWN	0x14
#define COLUMN_LEFT	0x15
#define COLUMN_RIGHT	0x16
#define ENTER		0x1D
#define ESCAPE		0x1E
#define MARK_UP		0x17		/* Shift and the arrow */
#define MARK_DOWN	0x18
#define MARK_LEFT	0x19
#define MARK_RIGHT	0x1A
#define MARK_LEFT_END	0x23		/* Shift and Home, End, PgUp, PgDn */
#define MARK_RIGHT_END	0x25
#define MARK_PAGE_UP	0x27
#define MARK_PAGE_DOWN	0x29
#define WORD_LEFT	0x1B		/* Ctrl+Left */
#define WORD_RIGHT	0x1C		/* Ctrl+Right */
#define INSERT_KEY	0x1F
#define DELETE_KEY	0x20
#define BACKSPACE	0x21
#define LEFT_END	0x22
#define RIGHT_END	0x24
#define PAGE_UP		0x26
#define PAGE_DOWN	0x28
#define PAGE_LEFT	0x2A
#define PAGE_RIGHT	0x2B
#define FIRST_LINE	0x2C
#define LAST_LINE	0x2D
#define SCREEN_TOP	0x35
#define SCREEN_BOTTOM	0x36
#define CTRL_Y		0x3B
#define CTRL_N		0x3C
#define ALT_I		0x3D
#define TAB_KEY		0x3E
#define BACK_TAB	0x3F		/* Shift+Tab */
#define NUM_LOCK	0x2E		/* the keys themselves; they come without being typed */
#define CAPS_LOCK	0x2F
#define SCROLL_LOCK	0x30
#define SHIFT_KEY	0x31		/* the left one */
#define CTRL_KEY	0x32
#define ALT_KEY		0x33
#ifdef BC30
#define SEARCH_NEXT	0x40		/* F3 or Ctrl+L */
#define UNDO_KEY	0x41		/* Alt+Backspace (inferred) */
#define REDO_KEY	0x42		/* Shift+Alt+Backspace (inferred) */
#endif
#define GIVEN_MEANING	(0x40 + NEW_ORDERS)
#define GIVEN_COMMAND	(0x41 + NEW_ORDERS)
#define MOUSE_MOVED	(0x42 + NEW_ORDERS)
#define MOUSE_DOWN	(0x43 + NEW_ORDERS)
#define MOUSE_UP	(0x44 + NEW_ORDERS)
#define MOUSE_TWICE	(0x45 + NEW_ORDERS)
#define RIGHT_UP	(0x47 + NEW_ORDERS)		/* right button; rightButtonDoes says what its press means */
#define ALT_M		(0x4D + NEW_ORDERS)
#define DOWN_BAR_DRAGGED (0x49 + NEW_ORDERS)		/* lastKey->at has the part in ten thousandths */
#define ACROSS_BAR_DRAGGED (0x4A + NEW_ORDERS)
#define PRESSED_OUTSIDE	(-81 + NEW_ORDERS)		/* the command of a click that is not in the window */
extern int altCharacter(unsigned key);	/* 0 is none */
extern int ctrlCharacter(unsigned key);
extern int rightButton(void);		/* what it means */
extern void setRightButton(int meaning);

/* ---- EVENTS.C: what getEvent() gives is a key, or KEY_COMMAND, KEY_MEANING, or what MOUSEINT.ASM makes */
extern struct keyEvent *nextKey, *freeKey;	/* the oldest key in the queue, and the place behind the newest one */
extern struct keyEvent *keyQueueStart, *keyQueueEnd;
extern struct keyEvent *newestKey;
extern int dropMouse;		/* leave out the movements of the mouse and the end of its press, until a button goes down or a key */
extern int noHelp;			/* F1 is a key like others */
extern statusItem far *drawnLine;		/* what the status line shows; 0 makes it draw again. In front of dialogActive: their keys are equal */
extern int dialogActive;

extern int getEvent(void);		/* what waits, or 0. It stays in the queue */
extern int nextEvent(void);		/* takes it */
extern int keyReady(void);
extern void dropKey(void);
extern void idle(void);
extern int peekAnyKey(int givesHelp);	/* as getEvent(), without the keys that only change a state. givesHelp: F1 shows help and does not come back */
extern int readAnyKey(int givesHelp);	/* takes it, waits if there is none */
extern int PEEK_KEY(void);		/* without help */
extern int READ_KEY(void);
extern int peekInput(void);		/* with help */
extern int nextInput(void);
extern void pushKey(int key);		/* gives the last key back, as KEY */
extern int command(int number);		/* the key that stands for a command, for pushKey() */
extern int mouseKey(int meaning);	/* the same for a meaning; it repeats while the button is down */

extern void showStatusLine(statusItem far *items);
extern void showStatus(statusItem far *items);	/* until the next key */
extern void setHint(char far *hint);		/* hintStatus with the hint of an item of a menu or a dialog */
extern statusItem far *statusForState(void);
extern void refreshStatus(int meaning);
#define REDRAW_STATUS	999		/* even if it is there already */

/* ---- DELAY.C */
extern void pause(int milliseconds);

extern int helpNumber;			/* the text for F1 */

#endif
