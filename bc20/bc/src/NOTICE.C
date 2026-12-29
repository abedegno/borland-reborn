/* target: ovr168 */
/* opts: -mm -p -Y -O -Z -d -y */
/* NOTICE.C: messages and questions in a window, or as lines on the screen while the IDE has no windows */
#include "RTL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "MENUCMDS.H"
#include "NOTICE.H"

#define ENTER		13
#define ESCAPE		27
#define NOTICE_SIZE	164
#define NOTICE_LINES	4
#define NAME_WIDTH	38
#define ERROR_WIDTH	74		/* the longest second line of an error */
#define LEAST_WIDTH	30

extern char far * far pascal RTL_STRNCPY(char far *to, char far *from, unsigned count);	/* bcc/src/rtl */

extern int askDialog(dialog far *what, int keepMenus);	/* 11D6:4B27: gives the answer */
extern int askInDialog(dialog far *what);	/* 11D6:4CCB: askDialog(what, 1) */
extern unsigned char windowsOpen;			/* DS:2240 */
extern char escapeKey[];			/* DS:0CAC: the keys that answer, as capitals */
extern char yesNoKeys[];			/* DS:0CAE */
extern char retryKeys[];			/* DS:0CB2 */
extern char blankText[];			/* DS:0CB6 */
extern unsigned char informationColour, warningColour, errorColour;	/* DS:14C5, 14C6, 14C7 */

/* what the control at the top of the dialogs draws */
struct noticeText { int kind; char *text; };

static void near errorOnScreen(char far *title, char far *text)
{
	char far *mark;

	mark = FILE_NAME_NEXT;
	if (!text) mark = text = emptyText;
	showNoticeBox(NK_ERROR | NK_CANCEL, title, mark, text, pressEsc, 0L);
}

void showFatal(char far *title, char far *text)
{
	int width, size;
	char second[ERROR_WIDTH + 1];
	register int titleLength, textLength;

	if (!windowsOpen) {
		errorOnScreen(title, text);
		return;
	}
	if (text) {
		((dialog far *)farAddress(&errorDialog))->count = 3;
		RTL_STRNCPY(second, farAddress(text), ERROR_WIDTH);
		second[ERROR_WIDTH] = 0;
		textLength = STRING_LENGTH(second);
		((caption far *)farAddress(&errorLine2Title))->text = second;
	} else {
		((dialog far *)farAddress(&errorDialog))->count = 2;
		textLength = 0;
	}
	titleLength = STRING_LENGTH(farAddress(title));
	((caption far *)farAddress(&errorLine1Title))->text = title;
	width = (titleLength > textLength ? titleLength : textLength) + 4;
	if (width < LEAST_WIDTH) width = LEAST_WIDTH;
	((dialog far *)farAddress(&errorDialog))->window.width = width;
	size = ((dialog far *)farAddress(&errorDialog))->count * 2 + 3;
	((dialog far *)farAddress(&errorDialog))->window.height = size;
	((caption far *)farAddress(&errorLine1Title))->column = (width - titleLength >> 1) + 1;
	((caption far *)farAddress(&errorLine1Title))->width = titleLength;
	((caption far *)farAddress(&errorLine2Title))->column = (width - textLength >> 1) + 1;
	((caption far *)farAddress(&errorLine2Title))->width = textLength;
	if (((dialog far *)farAddress(&errorDialog))->count == 2) ((button far *)farAddress(&errorOk))->head.row = 4;
	else ((button far *)farAddress(&errorOk))->head.row = 6;
	size = (width - STRING_LENGTH(farAddress(((button far *)farAddress(&errorOk))->text))) / 2 + 1;
	((button far *)farAddress(&errorOk))->head.column = size;
	askInDialog(&errorDialog);
}

int mayOverwrite(char *name)
{
	return showNoticeBox(NK_WARNING | NK_YES_NO, overwriteAsk, FILE_NAME_NEXT, (char far *)name, 0L) == ANSWER_YES ? 1 : 0;
}

static void near drawText(drawnControl far *control)
{
	int row;
	char colour;
	int kind;
	drawnControl far *drawn;
	char text[NOTICE_SIZE], line[44];
	register char *end, *at;

	drawn = farAddress(control);
	copyText(text, ((struct noticeText far *)drawn->data)->text);
	at = text;
	kind = ((struct noticeText far *)drawn->data)->kind;
	switch (kind & NK_WORD) {
	case NK_INFORMATION:
		colour = informationColour;
		break;
	case NK_WARNING:
		colour = warningColour;
		break;
	case NK_ERROR:
		colour = errorColour;
		break;
	}
	for (row = 1; row < NOTICE_LINES + 1; ++row) {
		if ((end = findCharacter(at, '\n')) != 0) {
			*end = 0;
			if (end[-1] == '\r') end[-1] = 0;
		}
		formatInto(line, "   %-40s" + (row > 1 ? 0 : 3), (char far *)at);	/* the first line, the word, is not indented */
		writeInColour(1, row, line, colour);
		if (end) at = ++end;
		else *at = 0;
	}
}

/* ---- the functions that the records of the dialogs name */
void drawNoticeInDialog(void far *control, int event)
{
	if (!(event & 8)) drawText(control);
}

int pressedYesButton(void)
{
	return ANSWER_YES;
}

int pressedNoButton(void)
{
	return ANSWER_NO;
}

int pressedNeitherButton(void)
{
	return ANSWER_CANCEL;
}

int pressedRetryButton(void)
{
	return ANSWER_RETRY;
}

int pressedReturnButton(void)
{
	return ANSWER_ENTER;
}

static int near askCancel(int keepMenus)
{
	return askDialog(&askEnterDialog, keepMenus);
}

static int near askYesNo(int keepMenus)
{
	return askDialog(&askYesNoDialog, keepMenus);
}

static int near askRetry(int keepMenus)
{
	return askDialog(&askRetryDialog, keepMenus);
}

static int near askEnter(int keepMenus)
{
	return askDialog(&askOkDialog, keepMenus);
}

static int near putNotice(int kind, int keepMenus, char far * near *parts)
{
	int length;
	char key;
	char *keys;
	char far *part;
	char far *file;
	char *nameAt;
	struct noticeText shown;
	char text[NOTICE_SIZE], name[80], longName[80];

	file = 0;
	shown.kind = kind;
	shown.text = text;
	((drawnControl far *)farAddress(&askEnterDrawn))->data = &shown;
	switch (kind & NK_WORD) {
	case NK_INFORMATION:
		part = "Information:\n";
		break;
	case NK_WARNING:
		part = "WARNING:\n";
		break;
	case NK_ERROR:
		part = "ERROR:\n";
		break;
	}
	STRING_COPY(text, part);
	while ((part = *parts++) != 0) {
		if (part == FILE_NAME_NEXT) {
			nameAt = text + textLength(text);
			file = *parts++;
		} else STRING_APPEND(text, farAddress(part));
	}
	if (file && *file) {
		STRING_COPY(longName, file);
		shortPath(longName, name, NAME_WIDTH);
		length = textLength(name);
		RTL_MEMMOVE(nameAt + length, nameAt, sizeof(text) - (nameAt - text) - length);
		RTL_MEMMOVE(nameAt, name, length);
	}
	if (windowsOpen) {
		switch (kind & NK_BUTTONS) {
		case NK_YES_NO:
			return askYesNo(keepMenus);
		case NK_RETRY:
			return askRetry(keepMenus);
		case NK_ENTER:
			return askEnter(keepMenus);
		default:
			return askCancel(keepMenus);
		}
	}
	writeText(text);
	writeText(blankText);
	switch (kind & NK_BUTTONS) {
	case NK_YES_NO:
		keys = yesNoKeys;
		break;
	case NK_RETRY:
		keys = retryKeys;
		break;
	case NK_ENTER:
		keys = "\r\x1B";
		break;
	default:
		keys = escapeKey;
		break;
	}
	do {
		key = RTL_TOUPPER(readAnyKey(keepMenus) & 0xFF);
	} while (key == 0 || !findCharacter(keys, key));
	text[0] = key < ' ' ? ' ' : key;
	*(int *)&text[1] = '\n';
	writeText(text);
	switch (key) {
	case ESCAPE:
		return ANSWER_CANCEL;
	case 'Y':
		return ANSWER_YES;
	case 'N':
		return ANSWER_NO;
	case 'A':
		return ANSWER_ABORT;
	case 'R':
		return ANSWER_RETRY;
	case ENTER:
		return ANSWER_ENTER;
	}
	return ANSWER_CANCEL;
}

int cdecl showNoticeBox(int kind, ...)
{
	return putNotice(kind, 1, (char far * near *)(&kind + 1));
}

int cdecl showNoticeOver(int kind, int keepMenus, ...)
{
	return putNotice(kind, keepMenus, (char far * near *)(&keepMenus + 1));
}
