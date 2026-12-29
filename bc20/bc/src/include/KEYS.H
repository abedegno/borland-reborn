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

/* values of .key that are no keys. MOUSEINT.ASM makes C000h to CF00h of the mouse */
#define KEY_COMMAND	0xF100		/* givenCommand */
#define KEY_MEANING	0xF200		/* givenMeaning */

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

/* ---- KEYMAP.C (02D0) */
extern int keyOf(int key);		/* 02D0:000D: what the key means: a number of the menus, or one of the following */
#define LINE_UP		0x13
#define LINE_DOWN	0x14
#define COLUMN_LEFT	0x15
#define COLUMN_RIGHT	0x16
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
#define GIVEN_MEANING	0x40
#define GIVEN_COMMAND	0x41
#define MOUSE_MOVED	0x42
#define MOUSE_DOWN	0x43
#define MOUSE_UP	0x44
#define MOUSE_TWICE	0x45
#define DOWN_BAR_DRAGGED 0x49		/* lastKey->at has the part in ten thousandths */
#define ACROSS_BAR_DRAGGED 0x4A
#define PRESSED_OUTSIDE	0xFFAF		/* the command of a click that is not in the window */
extern int altCharacter(unsigned key);	/* 02D0:0055: 0 is none */
extern int ctrlCharacter(unsigned key);	/* 02D0:00A6 */
extern int rightButton(void);		/* 02D0:00FF: what it means */
extern void setRightButton(int meaning);	/* 02D0:0123 */

/* ---- STATLINE.C (03FF) */
extern int peekAnyKey(int keepHelp);	/* 03FF:0886: the key that waits, or 0. KEEPHELP: also when it is F1, which is done there otherwise */
extern int readAnyKey(int keepHelp);	/* 03FF:093E */
extern int nextEvent(void);		/* 03FF:03E5 */
extern int pushKey(int key);		/* 03FF:031F */
extern int command(int key);		/* 03FF:0339 */
extern int mouseKey(int key);		/* 03FF:0349 */
extern int PEEK_KEY(void);		/* 03FF:0925 */

extern int helpNumber;			/* DS:27E4: the text for F1 */

#endif
