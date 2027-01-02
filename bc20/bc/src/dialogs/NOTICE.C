/* target: ovr168 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 37 at 097D */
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
#include "IDETEXT.H"
#include "SHORTNAM.H"
#include "COMPILER.H"

#define ENTER_CHARACTER		13
#define ESCAPE_CHARACTER		27
#define NOTICE_SIZE	164
#define NOTICE_LINES	4
#define NAME_WIDTH	38
#define ERROR_WIDTH	74		/* the longest second line of an error */
#define LEAST_WIDTH	30

/* what the control at the top of the dialogs draws */
struct noticeText { int kind; char near *text; };

static void near errorOnScreen(char far *title, char far *text)
{
	char far *mark;

	mark = FILE_NAME_NEXT;
	if (!text) mark = text = emptyText;
	showNoticeBox(NK_ERROR | NK_CANCEL, title, mark, text, pressEsc, 0L);
}

/* An error in a window with the button OK: TITLE and, when TEXT is not 0, TEXT in a second line, of which no more than
   ERROR_WIDTH characters show. The program goes on after it. While the IDE has no windows, both go to the screen as lines */
void showFatal(char far *title, char far *text)
{
	int width, size;
	char second[ERROR_WIDTH + 1];
	register int titleLength, secondLength;

	if (!windowsOpen) {
		errorOnScreen(title, text);
		return;
	}
	if (text) {
		((dialog far *)farAddress(&errorDialog))->count = 3;
		RTL_STRNCPY(second, farAddress(text), ERROR_WIDTH);
		second[ERROR_WIDTH] = 0;
		secondLength = STRING_LENGTH(second);
		((caption far *)farAddress(&errorLine2Title))->text = second;
	} else {
		((dialog far *)farAddress(&errorDialog))->count = 2;
		secondLength = 0;
	}
	titleLength = STRING_LENGTH(farAddress(title));
	((caption far *)farAddress(&errorLine1Title))->text = title;
	width = (titleLength > secondLength ? titleLength : secondLength) + 4;
	if (width < LEAST_WIDTH) width = LEAST_WIDTH;
	((dialog far *)farAddress(&errorDialog))->window.width = width;
	size = ((dialog far *)farAddress(&errorDialog))->count * 2 + 3;
	((dialog far *)farAddress(&errorDialog))->window.height = size;
	((caption far *)farAddress(&errorLine1Title))->column = (width - titleLength >> 1) + 1;
	((caption far *)farAddress(&errorLine1Title))->width = titleLength;
	((caption far *)farAddress(&errorLine2Title))->column = (width - secondLength >> 1) + 1;
	((caption far *)farAddress(&errorLine2Title))->width = secondLength;
	if (((dialog far *)farAddress(&errorDialog))->count == 2) ((button far *)farAddress(&errorOk))->head.row = 4;
	else ((button far *)farAddress(&errorOk))->head.row = 6;
	size = (width - STRING_LENGTH(farAddress(((button far *)farAddress(&errorOk))->text))) / 2 + 1;
	((button far *)farAddress(&errorOk))->head.column = size;
	askInDialog(&errorDialog);
}

/* asks whether the file NAME may be written over: 1 is yes */
int mayOverwrite(char *name)
{
	return showNoticeBox(NK_WARNING | NK_YES_NO, overwriteAsk, FILE_NAME_NEXT, (char far *)name, 0L) == ANSWER_YES ? 1 : 0;
}

static void near drawText(drawnControl far *control)
{
	int row;
	char colour;
	register char *at, *end;
	int kind;
	drawnControl far *drawn;
	char text[NOTICE_SIZE], line[44];

	drawn = farAddress(control);
	copyText(text, ((struct noticeText far *)drawn->data)->text);
	at = text;
	kind = ((struct noticeText far *)drawn->data)->kind;
	switch (kind & NK_WORD) {
	case NK_INFORMATION:
		colour = dialogColours[DC_NOTICE];
		break;
	case NK_WARNING:
		colour = dialogColours[DC_WARNING];
		break;
	case NK_ERROR:
		colour = dialogColours[DC_ERROR];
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
	if (!(event & CD_DISABLED)) drawText(control);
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
	return askDialog(&askCancelDialog, keepMenus);
}

#ifdef BC30
static int near askYesOrNo(int keepMenus)
{
	return askDialog(&askYesOrNoDialog, keepMenus);
}

#endif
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
	return askDialog(&askEnterOrCancelDialog, keepMenus);
}

/* Shows the texts of PARTS, a list with 0 at its end, and lets the user answer. While the IDE has no windows, the texts are lines on
   the screen and the answer is a letter. Returns an ANSWER_ */
static int near putNotice(int kind, int keepMenus, char far **parts)
{
	int length;
	char key;
	char *keys;
	char far *part;
	char far *file;
	char *nameAt;
	struct noticeText shown;
	char text[NOTICE_SIZE], name[PATH_SIZE], longName[PATH_SIZE];

	file = 0;
	shown.kind = kind;
	shown.text = text;
	((drawnControl far *)farAddress(&noticeDrawn))->data = &shown;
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
#ifdef BC30
		case NK_YES_OR_NO:
			return askYesOrNo(keepMenus);
#endif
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
	case ESCAPE_CHARACTER:
		return ANSWER_CANCEL;
	case 'Y':
		return ANSWER_YES;
	case 'N':
		return ANSWER_NO;
	case 'A':
		return ANSWER_ABORT;
	case 'R':
		return ANSWER_RETRY;
	case ENTER_CHARACTER:
		return ANSWER_ENTER;
	}
	return ANSWER_CANCEL;
}

int cdecl showNoticeBox(int kind, ...)
{
	return putNotice(kind, 1, (char far **)(&kind + 1));
}

int cdecl showNoticeOver(int kind, int keepMenus, ...)
{
	return putNotice(kind, keepMenus, (char far **)(&keepMenus + 1));
}
