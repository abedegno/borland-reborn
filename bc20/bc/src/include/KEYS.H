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
extern struct keyEvent *lastKey;	/* DS:222C: the one that was taken last */
#define ROW_OF(at)	((unsigned char)((at) >> 8))
#define COLUMN_OF(at)	((unsigned char)(at))
#define EITHER_SHIFT	3		/* in .shifts */

/* values of .key that are no keys. MOUSEINT.ASM makes C000h to CF00h of the mouse */
#define KEY_COMMAND	0xF100		/* givenCommand */
#define KEY_MEANING	0xF200		/* givenMeaning */
#define CODE(scan)	((scan) << 8)	/* a key without a character, by its scan code; also what the mouse did */
#define KEY_F1		CODE(0x3B)

extern int givenMeaning, givenCommand;	/* DS:2230 2232: what KEY_MEANING and KEY_COMMAND stand for, or -1 */

/* ---- KEYBOARD.ASM (0043) */
extern void installKeyboard(void);	/* 0043:021B: INT 11h and 12h, by which copies of the program find one another */
extern void restoreKeyboard(void);	/* 0043:0244 */
extern void switchInt9(void);		/* 0043:0103: the handler of the keyboard in; called again, out */
extern void keysOn(void);		/* 0043:0076: that handler makes codes of Shift+Ins and other keys without one; */
extern void keysOff(void);		/* 0043:008B: it does not */
extern unsigned char far sessionNumber;	/* 0043:0005: how many copies ran already */
extern void findSideKick(void);		/* 0043:00A0 */
extern void popUpSideKick(void);	/* 0043:00E9 */
extern unsigned sideKickSegment(void);	/* 0043:00FE: 0 without SideKick */

/* ---- the queue (04EF) */
extern long clockTicks(void);		/* 04EF:0039: the BIOS's */
extern void collectKeys(void);		/* 04EF:00F9: takes the next key that was typed from the BIOS */
extern void collectAll(void);		/* 04EF:011C: all of them */
extern void dropKeys(void);		/* 04EF:0134: forgets what was typed and not collected yet */

/* ---- KEYTABLE.C */
struct keyMeaning {
	unsigned key;		/* with 0 in the high byte: any key with this character. 0 ends the table */
	int meaning;		/* one of the numbers below, SK_ (STATLINE.H) or an order (MAINLOOP.H) */
};
#define NO_MEANING	(-1)		/* the key is a character */
extern struct keyMeaning *keyMap;	/* DS:255E */
extern char altLetters[];		/* DS:2560 */

/* ---- KEYMAP.C (02D0) */
extern int keyOf(int key);		/* 02D0:000D: what the key means: a number of the menus, or one of the following */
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
#define GIVEN_MEANING	0x40
#define GIVEN_COMMAND	0x41
#define MOUSE_MOVED	0x42
#define MOUSE_DOWN	0x43
#define MOUSE_UP	0x44
#define MOUSE_TWICE	0x45
#define RIGHT_UP	0x47		/* right button; rightButtonDoes says what its press means */
#define ALT_M		0x4D
#define DOWN_BAR_DRAGGED 0x49		/* lastKey->at has the part in ten thousandths */
#define ACROSS_BAR_DRAGGED 0x4A
#define PRESSED_OUTSIDE	(-81)		/* the command of a click that is not in the window */
extern int altCharacter(unsigned key);	/* 02D0:0055: 0 is none */
extern int ctrlCharacter(unsigned key);	/* 02D0:00A6 */
extern int rightButton(void);		/* 02D0:00FF: what it means */
extern void setRightButton(int meaning);	/* 02D0:0123 */

/* ---- EVENTS.C (03FF): what getEvent() gives is a key, or KEY_COMMAND, KEY_MEANING, or what MOUSEINT.ASM makes */
extern struct keyEvent *nextKey, *freeKey;	/* DS:2224 2226: the oldest key in the queue, and the place behind the newest one */
extern struct keyEvent *keyQueueStart, *keyQueueEnd;	/* DS:2228 222A */
extern struct keyEvent *newestKey;		/* DS:222E */
extern int dropMouse;		/* DS:2234: leave out the movements of the mouse and the end of its press, until a button goes down or a key */
extern int noHelp;			/* DS:2236: F1 is a key like others */
extern int dialogActive;		/* DS:95B4 */

extern int getEvent(void);		/* 0796: what waits, or 0. It stays in the queue */
extern int nextEvent(void);		/* 03E5: takes it */
extern int keyReady(void);		/* 0387 */
extern void dropKey(void);		/* 036E */
extern void idle(void);			/* 0365 */
extern int peekAnyKey(int givesHelp);	/* 0886: as getEvent(), without the keys that only change a state. givesHelp: F1 shows help and does not come back */
extern int readAnyKey(int givesHelp);	/* 093E: takes it, waits if there is none */
extern int PEEK_KEY(void);		/* 0925: without help */
extern int READ_KEY(void);		/* 0960 */
extern int peekInput(void);		/* 0931: with help */
extern int nextInput(void);		/* 096C */
extern void pushKey(int key);		/* 031F: gives the last key back, as KEY */
extern int command(int number);		/* 0339: the key that stands for a command, for pushKey() */
extern int mouseKey(int meaning);	/* 0349: the same for a meaning; it repeats while the button is down */

extern void showStatusLine(statusItem far *items);	/* 012C */
extern void showStatus(statusItem far *items);	/* 02F8: until the next key */
extern void setHint(char far *hint);		/* 0217: hintStatus with the hint of an item of a menu or a dialog */
extern statusItem far *statusForState(void);	/* 0288 */
extern void refreshStatus(int meaning);		/* 02B1 */
#define REDRAW_STATUS	999		/* even if it is there already */

/* ---- DELAY.C */
extern void pause(int milliseconds);	/* 006C:0049 */

extern int helpNumber;			/* DS:27E4: the text for F1 */

#endif
