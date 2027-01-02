/* STATLINE.H: the last line of the screen */
#ifndef STATLINE_H
#define STATLINE_H

typedef struct {
	char far *text;
	int key;			/* SK_: what the key gives */
#ifdef BC30
	char when;			/* ST_ */
#endif
	char left, right;		/* where it begins, and the column behind it; filled in when it is shown */
} statusItem;
/* 3.0 can show an item only with one of the two command sets, whose keys are different (alternateKeys, MENUS.H) */
#define ST_ALWAYS	1
#define ST_ALTERNATE	2
#define ST_CUA		4
#ifdef BC30
#define ITEM(text, key)		{ text, key, ST_ALWAYS }
#define ALTERNATE_ITEM(text, key)	{ text, key, ST_ALTERNATE }	/* the key does something else with the command set CUA */
#define EMPTY_ITEM		{ 0, SK_NONE, ST_ALWAYS }	/* the end, or a place that the program fills in */
#else
#define ITEM(text, key)		{ text, key }
#define ALTERNATE_ITEM(text, key)	{ text, key }
#define EMPTY_ITEM		{ 0, SK_NONE }
#endif

/* in a text: the key has another colour */
#define KEY_ON		"\xFF\x03"
#define KEY_OFF		"\xFF\x04"

/* 3.0 has three orders more, -112 to -110, and the numbers of those behind them are higher; so are the keys' behind BACK_TAB (KEYS.H) */
#ifdef BC30
#define NEW_ORDERS	3
#else
#define NEW_ORDERS	0
#endif

/* what the keys give, by KEYTABLE.C. Below 0: a command of a menu */
#define SK_HELP	(-124)				/* F1 */
#define SK_PREVIOUS_TOPIC	(-123)		/* Alt-F1 */
#define SK_HELP_ON_WORD	(-122)			/* Ctrl-F1 */
#define SK_HELP_RIGHT_BUTTON	(-121)		/* about the place of the mouse */
#define SK_HELP_INDEX	(-120)			/* Shift-F1 */
#define SK_HELP_CONTENTS	(-119)
#define SK_HELP_ON_HELP	(-118)			/* F1 in the help window */
#define SK_MENU	(-116)				/* F10 */
#define SK_CLOSE	(-115)			/* Esc in the help window */
#define SK_OPEN	(-114)				/* F3 */
#define SK_SAVE	(-113)				/* F2 */
#define SK_NEXT_MESSAGE	(-112 + NEW_ORDERS)			/* Alt-F8 */
#define SK_PREVIOUS_MESSAGE	(-111 + NEW_ORDERS)		/* Alt-F7 */
#define SK_COMPILE	(-110 + NEW_ORDERS)			/* Alt-F9 */
#define SK_MAKE	(-109 + NEW_ORDERS)				/* F9 */
#define SK_TRACE	(-106 + NEW_ORDERS)			/* F7 */
#define SK_STEP	(-105 + NEW_ORDERS)				/* F8 */
#define SK_ENTER	0x1D
#define SK_ESC	0x1E
#define SK_INS	0x1F
#define SK_DEL	0x20
#define SK_BREAK	0x34			/* Ctrl-C and Ctrl-Break */
#define SK_SPACE	(0x4F + NEW_ORDERS)
#define SK_CTRL_O	(0x50 + NEW_ORDERS)
#define SK_NONE	(-1)				/* not a key: only text */

#define KEY_COLOUR	2
#define PLAIN_COLOUR	3		/* for the usual text */
#define CHOSEN_COLOUR	4		/* the item under the mouse */
#define DESKTOP_COLOUR	5		/* not for this line: the empty screen */

extern statusItem far *statusText;		/* what it shows now */

/* ---- STATLINE.C */
extern statusItem far usualStatus[];
extern statusItem far hintStatus[];
extern statusItem far nextMessageStatus[];
extern statusItem far messageStatus[];
#ifdef BC30
extern statusItem far noSourceStatus[];		/* Help and Menu only: the message has no place in a source */
extern statusItem far searchStatus[];		/* not used */
#endif
extern statusItem far debugStatus[];
extern statusItem far helpStatus[];
extern statusItem far savingConfigStatus[];
extern statusItem far loadingConfigStatus[];
extern statusItem far savingDesktopStatus[];
extern statusItem far loadingDesktopStatus[];
extern statusItem far savingProjectStatus[];
extern statusItem far loadingProjectStatus[];
extern statusItem far makingStatus[];
extern statusItem far scrollStatus[];
extern statusItem far moveStatus[];
extern statusItem far dragTitleStatus[];
extern statusItem far dragCornerStatus[];
extern statusItem far watchStatus[];
extern statusItem far fileStatus[];
extern statusItem far projectStatus[];
extern char far helpKey[];
extern char far menuKey[];
extern char far outOfScopeText[];
extern char far inspectKey[];
extern char far modifyFieldKey[];
extern char far setIndexRangeKey[];
extern char far viewFunctionKey[];

#endif
