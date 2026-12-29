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

extern statusItem far *statusText;		/* what it shows now */

/* ---- STATLINE.C */
extern statusItem far usualStatus[];
extern statusItem far hintStatus[];
extern statusItem far nextMessageStatus[];
extern statusItem far messageStatus[];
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
