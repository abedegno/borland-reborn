/* target: ovr128 */
/* opts: -mm -p -Y -O -Z -d -y -DIDE */
/* MSGWIN.C: the Message window: drawing its lines, moving the bar through them, showing the place of a
   message in an editor window, and the texts of the messages.

   The messages themselves are in MESSAGE.C.  Here a line is known by its number, from 1 on.

   The texts of the compiler's and the linker's messages lie in overlays that hold only data.
   OVR_ENSURE_IMAGE_LOADED brings one into memory and returns its present address, which holds until the
   next overlay is loaded. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "IDE.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "ROOM.H"
#include "FILES.H"
#include "FILENAME.H"
#include "KEYS.H"
#include "SCREEN.H"
#include "IDEWIN.H"
#include "LISTKEY.H"
#include "EDITOR.H"
#include "TEXTLIST.H"
#include "TRANSFER.H"
#include "LINKER.H"
#include "MESSAGE.H"
#include "COMPRUN.H"
#include "SCRCOLRS.H"
#include "EDBUFFER.H"

/* places in messageColours */
#define TRACKING_BAR	4
#define TRACKING_CURSOR	5

/* keys as the window's loop gets them */
#define NO_KEY		(-1)
#define ENTER		0x1D
#define GO_TO_SOURCE	0x4F
#define CLOSED		(-126)
#define LEAVE		1

/* the option "Track": which files the bar takes to an editor window */
#define TRACK_OFF	0
#define TRACK_ALL	1
#define TRACK_CURRENT	2

/* the colour of a line */
#define PLAIN		0
#define SELECTED	1
#define SELECTED_ACTIVE	2		/* the window has the keyboard */

struct trackEntry {			/* see MESSAGE.C */
	int column, line, message;
};

extern int tracking;				/* DS:06A4 */
extern int DIAGNOSTIC_COUNT;

extern unsigned far BCC_MESSAGE_IMAGE[];	/* 1435:0000: offsets of the compiler's messages, by number */

int barActive = 0;		/* the window has the keyboard */
int currentLine = 1;		/* the line with the bar */
int textWidth = 160;		/* how far the window scrolls to the right */

char trackedFile[80];		/* the file whose lines trackedLines has */
char formatText[256];
int firstLine;			/* the line at the top of the window, 0 when nothing is shown */
int lineCount, lineWidth;	/* the size of the window */
int leftColumn;			/* the characters scrolled out on the left */
int linkErrors;			/* the linker's messages below this number are errors; 0 until it is needed */

#define FAR(segment, offset)	((void far *)((unsigned long)(segment) << 16 | (offset)))
#define FILE_OF_MESSAGE	((char far *)FAR(*CURRENT_FILE_POOL, CURRENT_FILE_NAME))

void far paintLine(register unsigned line, int colour)
{
	unsigned page;
	char *text;
	register struct window near *window;

	if (kindIsOpen(MESSAGE_WINDOW)) {
		text = (char *)TOKEN_TEXT_BUFFER;
		window = topOfKind(MESSAGE_WINDOW);
		page = usePage(PAGE_OF(window));
		if (line <= messageCount) writeMessageAsText(line);
		else TOKEN_TEXT_BUFFER[0] = 0;
		windowColours = messageColours;
		paintEntryLine(text, line - firstLine + 1, colour, lineWidth, &leftColumn);
		usePage(page);
	}
}

void far listLines(struct window near *window)
{
	redrawLines(MESSAGE_WINDOW, messageCount, currentLine, barActive, &firstLine, &lineCount, &lineWidth, &leftColumn, 1);
}

void far drawMessages(void)
{
	register struct window near *window;

	window = topOfKind(MESSAGE_WINDOW);
	if (window != NO_WINDOW) {
		usePage(PAGE_OF(window));
		listLines(window);
	}
}

/* takes the bar away from LINE */
void far showWithoutBar(int line)
{
	leftColumn = 0;
	paintLine(line, PLAIN);
}

/* shows the bar; scrolls when its line is not in the window */
void far drawSelection(void)
{
	if (messageCount) {
		if (currentLine < firstLine) drawMessages();
		else if (firstLine == 0 || firstLine + lineCount <= currentLine) drawMessages();
		else paintLine(currentLine, barActive ? SELECTED_ACTIVE : SELECTED);
	}
}

/* the message STEP lines from the bar, over headings; the present one when there is none */
int far nextMessage(register int step)
{
	int kind;
	register int line;

	line = currentLine;
	do {
		if (line + step == 0) return currentLine;
		kind = writeMessageAsText(line += step);
	} while (kind == A_HEADING);
	return kind == NO_MESSAGE ? currentLine : line;
}

/* after a build: the bar goes to the first message about the first file that it compiled */
void far goToFirstFileMessage(void)
{
	if (firstFile[0] != ' ') {
		for (currentLine = 1; currentLine <= messageCount; ++currentLine) {
			if (writeMessageAsText(currentLine) && CURRENT_FILE_POOL && *CURRENT_FILE_POOL
			 && COMPARE_NAME(firstFile, FILE_OF_MESSAGE) == 0) break;
		}
		firstLine = 0;
		currentLine = nextMessage(1);
	}
}

/* brings the place of the current message into an editor window, which it opens when necessary; 0 when
   the message has no file or the file does not open.  writeMessageAsText() has read the message */
int far goSourceLine(void)
{
	struct trackEntry far *entry;
	windowHandle window;
	unsigned far *text;
	struct editorText far *record;
	char name[80];
	register int left, number;

	if (messageCount < currentLine) return 0;
	if (!CURRENT_FILE_NAME) return 0;
	STRING_COPY(name, FILE_OF_MESSAGE);
	window = findTopmost();
	if (!sameFile(name, whichFile(window))) {
		if (!openInEditor(name)) {
			endTracking(findTopmost());
			return 0;
		}
		window = findTopmost();
	}
	if (!sameFile(trackedFile, whichFile(window))) {
		copyText(trackedFile, whichFile(window));
		followLines(trackedFile);
		writeMessageAsText(currentLine);
		text = EDITOR_RECORD(window)->text;
		if (*text <= 0x1000) HEAP_MODE_SET_BIT13(text);
		record = MK_FP(*text, 0);
		record->tracked = &trackedLines;
	}
	if (trackedLines) {
		entry = FAR(trackedLines, 2);
		number = 0;
		for (left = *(int far *)MK_FP(trackedLines, 0); entry->message != currentLine && left; --left) {
			++entry;
			++number;
		}
	}
	if (left) {
		EDITOR_RECORD(window)->previous.column = entry->column ? entry->column : 1;
		EDITOR_RECORD(window)->previous.line = entry->line ? entry->line : 1;
	}
	CallEditor(window, ED_MOVE_TO_PREV_POS);
	return 1;
}

/* "Track": the editor window behind follows the bar */
static void near trackBar(void)
{
	char mark;
	windowHandle window;
	register unsigned colour;

	if (!tracking) return;
	if (!kindIsOpen(EDITOR_WINDOW)) return;
	if ((window = findTopmost()) == 0) return;
	if (!barActive || (lookUpMessage(currentLine), (int)(messageGroup == LINKING_GROUP)) || !CURRENT_FILE_NAME
	 || !sameFile(whichFile(window), FILE_OF_MESSAGE) && tracking == TRACK_CURRENT || !goSourceLine()) {
		window = findTopmost();
		CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
		CallEditor(window, ED_FULL_PAINT_SCREEN);
	} else {
		window = findTopmost();
		usePage(EDITOR_RECORD(window)->page);
		CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
		CallEditor(window, ED_FULL_PAINT_SCREEN);
		showPosition(window, 0);
		mark = 'P';
		colour = '*' | messageColours[TRACKING_BAR] << 8;
		writeWithOptions(1, 0, &mark, colour);
		mark = 1;
		colour = '*' | messageColours[TRACKING_CURSOR] << 8;
		writeWithOptions(0, 0, &mark, colour);
		usePage(PAGE_OF(activeWindow));
	}
}

/* before a compilation: the counts go to 0 and, unless KEEP is set, the messages are removed */
void far startMessages(register int keep)
{
	linesDone = (int)(ERROR_TOTAL = DIAGNOSTIC_COUNT = mistakesMade = messagesMade = 0);
	if (messageCount) {
		barActive = 0;
		copyText(firstFile, " ");
		if (findTopmost()) endTracking(findTopmost());
		restartMessages(keep);
		if (!keep) firstLine = currentLine = 1;
	}
}

/* the window gets the keyboard, or loses it */
static void near activate(int active)
{
	leftColumn = 0;
	barActive = active;
	drawSelection();
	if (messageCount) trackBar();
}

/* F1 then explains the current message */
static void near setHelp(void)
{
	int kind;

	kind = lookUpMessage(currentLine);
	if (kind == A_MESSAGE) {
		switch (messageGroup) {
		case FIRST_PROGRAM:
			helpNumber = 10;
			break;
		case LINKING_GROUP:
			helpNumber = messageNumber + 1000;
			break;
		case COMPILING_GROUP:
			helpNumber = messageNumber + 500;
			break;
		}
	} else helpNumber = 10;
}

/* the window has the keyboard until the user leaves it; returns the key that did it */
int far useMessages(void)
{
	int oldFirst, tracked, oldColumn, oldTracking, first;
	register int key, oldLine;

	oldTracking = -1;
	first = 1;
	oldLine = tracked = currentLine;
	oldFirst = firstLine;
	oldColumn = leftColumn;
	activate(1);
	setHelp();
	setCursor(cursorShape(messageCount ? 0 : 1));
	drawMessages();
	for (;;) {
		statusText = messageStatus;
		if ((key = listKey(messageCount, lineCount, lineWidth, &leftColumn, &currentLine, &firstLine, textWidth, 3, 0, first)) < NO_KEY) break;
		first = 0;
		if (key == NO_KEY && (char)lastKey->key == ' ' || key == GO_TO_SOURCE) {
			goSourceLine();
			trackBar();
		}
		if (firstLine != oldFirst) {
			drawMessages();
			setHelp();
		} else if (currentLine != oldLine) {
			showWithoutBar(oldLine);
			drawSelection();
			setHelp();
		}
		if (oldColumn != leftColumn) {
			drawSelection();
			changeAcrossSlider(activeWindow, partAt(0, textWidth, leftColumn));
		}
		oldFirst = firstLine;
		oldLine = currentLine;
		oldColumn = leftColumn;
		if (key == ENTER) {
			lookUpMessage(currentLine);
			if (messageGroup != LINKING_GROUP && CURRENT_FILE_NAME) {
				activate(0);
				oldTracking = tracking;
				tracking = TRACK_ALL;
				writeMessageAsText(currentLine);
				if (goSourceLine()) {
					CallEditor(findTopmost(), ED_CENTER_FIX_SCREEN_POS);
					CallEditor(findTopmost(), ED_FULL_PAINT_SCREEN);
					leaveToEditor = 1;
				} else {
					tracking = oldTracking;
					activate(1);
					continue;
				}
				tracking = oldTracking;
				break;
			}
		}
		if (currentLine != tracked) {
			if (!PEEK_KEY()) {
				tracked = currentLine;
				trackBar();
			}
		}
	}
	if (key == ENTER) key = LEAVE;
	else if (key != CLOSED) activate(0);
	return key;
}

/* the words before the file in the heading of a group */
char far * far groupTitle(int group)
{
	char *mark;

	if (group == COMPILING_GROUP) return "Compiling";
	if (group == LINKING_GROUP) return "Linking";
	STRING_COPY(formatText, "Transfer to program: ");
	STRING_APPEND(formatText, ((struct transferProgram far *)OVR_ENSURE_IMAGE_LOADED(transferPrograms))[group - FIRST_PROGRAM].title);
	if ((mark = findCharacter(formatText, '~')) != 0) copyText(mark, mark + 1);
	return formatText;
}

/* the format of message NUMBER, with %f for the file and %n for the line */
char far * far formatOfMessage(int group, unsigned number)
{
	unsigned far *table;
	char far *text;

	if (group == COMPILING_GROUP) {
		table = OVR_ENSURE_IMAGE_LOADED(BCC_MESSAGE_IMAGE);
		text = (char far *)((unsigned long)FP_SEG(table) << 16 | table[number]);
		if (number < firstError) STRING_COPY(formatText, "Fatal");
		else if (number < firstWarning) STRING_COPY(formatText, "Error");
		else STRING_COPY(formatText, "Warning");
		STRING_APPEND(formatText, " %f %n: ");
	} else if (group == LINKING_GROUP) {
		if (!linkErrors) linkErrors = lastLinkerError();
		table = OVR_ENSURE_IMAGE_LOADED(linkerMessages);
		text = (char far *)((unsigned long)FP_SEG(table) << 16 | table[number]);
		if ((int)number < linkErrors) STRING_COPY(formatText, "Linker Error: ");
		else if ((int)number > linkErrors) STRING_COPY(formatText, "Linker Warning: ");
		else formatText[0] = 0;
	} else if (group >= FIRST_PROGRAM) return "Transfer %f %n: %s";
	STRING_APPEND(formatText, text);
	return formatText;
}
/* the messages as text: into a new editor window when WHERE is 0, or to the printer when it is 1 */
void far sendMessages(register int where)
{
	unsigned text;
	register int line;

	if (!where) {
		POOL_INIT(&text, 256);
		if (memoryShort()) {
			tellMemoryShort();
			return;
		}
		movedBlockText = 0;
		appendOutputList(&movedBlockText, &text, 0);
	}
	for (line = 1; line <= messageCount; ++line) {
		writeMessageAsText(line);
		if (!where) {
			formatInto(FAR(text, 0), "%s\n", (char far *)TOKEN_TEXT_BUFFER);
			appendOutputList(&movedBlockText, &text, STRING_LENGTH(TOKEN_TEXT_BUFFER) + 1);
		} else if (where == 1) {
			writeFile(PRINTER, TOKEN_TEXT_BUFFER, STRING_LENGTH(TOKEN_TEXT_BUFFER));
			writeFile(PRINTER, "\r\n", 2);
		}
	}
	if (!where) {
		appendOutput(0);
		FREE_HANDLE_BLOCK(&text);
	}
}
