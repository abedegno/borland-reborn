/* KEYS.H: keys and the status line */
#ifndef KEYS_H
#define KEYS_H

extern char *lastKey;			/* DS:222C: the record of the last key or mouse event */
#define MOUSE_AT	(*(unsigned *)(lastKey + 6))	/* row in the high byte, column in the low byte, from 1 on */
extern int nextEvent(void);		/* 03FF:03E5 */
extern int keyOf(int event);		/* 02D0:000D */
extern int pushKey(int key);		/* 03FF:031F */
extern int command(int key);		/* 03FF:0339 */
extern int mouseKey(int key);		/* 03FF:0349 */
extern void showMouse(int hide);	/* 056B:0185 */

/* what keyOf() gives for the mouse */
#define MOUSE_MOVED	0x42
#define MOUSE_UP	0x44
#define MOUSE_TWICE	0x45
extern int PEEK_KEY(void);		/* 03FF:0925 */

extern int helpNumber;			/* DS:27E4: the text for F1 */
extern char far *statusText;		/* DS:2238 */
extern char far messageStatus[];	/* 12A4:0184 */

#endif
