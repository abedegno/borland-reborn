/* STATLINE.H: the last line of the screen */
#ifndef STATLINE_H
#define STATLINE_H

typedef struct {
	char far *text;
	int key;			/* SK_: what the key gives */
	char left, right;		/* where it begins, and the column behind it; filled in when it is shown */
} statusItem;
#define EMPTY_ITEM		{ 0, SK_NONE }		/* the end, or a place that the program fills in */

/* in a text: the key has another colour */
#define KEY_ON		"\xFF\x03"
#define KEY_OFF		"\xFF\x04"

/* keys as numbers. The ones below 0 are in KEYTABLE.C */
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
#define SK_NEXT_MESSAGE	(-112)			/* Alt-F8 */
#define SK_PREVIOUS_MESSAGE	(-111)		/* Alt-F7 */
#define SK_COMPILE	(-110)			/* Alt-F9 */
#define SK_MAKE	(-109)				/* F9 */
#define SK_TRACE	(-106)			/* F7 */
#define SK_STEP	(-105)				/* F8 */
#define SK_ENTER	0x1D
#define SK_ESC	0x1E
#define SK_INS	0x1F
#define SK_DEL	0x20
#define SK_BREAK	0x34			/* Ctrl-C and Ctrl-Break */
#define SK_RIGHT	0x3E
#define SK_LEFT	0x3F
#define SK_SPACE	0x4F
#define SK_CTRL_O	0x50
#define SK_NONE	(-1)				/* not a key: only text */

#define KEY_COLOUR	2
#define PLAIN_COLOUR	3		/* for the usual text */
#define CHOSEN_COLOUR	4		/* the item under the mouse */
#define DESKTOP_COLOUR	5		/* not for this line: the empty screen */

extern statusItem far *statusText;		/* DS:2238: what it shows now */

/* ---- STATLINE.C (12A4) */
extern statusItem far usualStatus[];			/* 0097 */
extern statusItem far hintStatus[];			/* 00D2 */
extern statusItem far nextMessageStatus[];		/* 011E */
extern statusItem far messageStatus[];			/* 0184 */
extern statusItem far debugStatus[];			/* 01AC */
extern statusItem far helpStatus[];			/* 023D */
extern statusItem far savingConfigStatus[];		/* 0286 */
extern statusItem far loadingConfigStatus[];		/* 02B8 */
extern statusItem far savingDesktopStatus[];		/* 02E3 */
extern statusItem far loadingDesktopStatus[];		/* 030F */
extern statusItem far savingProjectStatus[];		/* 033A */
extern statusItem far loadingProjectStatus[];		/* 0366 */
extern statusItem far makingStatus[];			/* 03B7 */
extern statusItem far scrollStatus[];			/* 03F5 */
extern statusItem far moveStatus[];			/* 043C */
extern statusItem far dragTitleStatus[];		/* 0489 */
extern statusItem far dragCornerStatus[];		/* 04CC */
extern statusItem far watchStatus[];			/* 04F3 */
extern statusItem far fileStatus[];			/* 0533 */
extern statusItem far projectStatus[];			/* 0578 */
extern char far helpKey[];				/* 0000 */
extern char far menuKey[];				/* 004D */
extern char far outOfScopeText[];			/* 05B8 */
extern char far inspectKey[];				/* 05ED */
extern char far modifyFieldKey[];			/* 05FF */
extern char far setIndexRangeKey[];			/* 0618 */
extern char far viewFunctionKey[];			/* 0634 */

#endif
