/* target: ovr128 */
/* opts: -mm -p -Y -O -Z -d -y -DIDE */
/* in 3.0: 10 at 0000 */
/* MSGWIN.C: the Message window: drawing its lines, moving the bar through them, showing the place of a
   message in an editor window, and the texts of the messages.

   The messages themselves are in MESSAGE.C.  Here a line is known by its number, from 1 on.

   The texts of the compiler's and the linker's messages lie in overlays that hold only data.
   OVR_ENSURE_IMAGE_LOADED brings one into memory and returns its present address, which holds until the
   next overlay is loaded. */
#include <dos.h>
#include "NAMES30.H"
#include "VERSION.H"
#include "RTL.H"
#include "DATA.H"
#include "IDEMAIN.H"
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
#include "MSGWIN.H"
#include "ERRORBOX.H"
#include "HELPNUMS.H"
#include "MAINLOOP.H"
#include "USERSCR.H"

/* places in messageColours */
#define TRACKING_BAR	4
#define TRACKING_CURSOR	5

/* what listKey() gives for a key that has no meaning, as a character */
#define NO_KEY		(-1)

struct trackEntry {			/* see MESSAGE.C */
	int column, line, message;
};

extern unsigned far BCC_MESSAGE_IMAGE[];	/* offsets of the compiler's messages, by number */
#ifdef BC30
extern unsigned far librarianMessages[];	/* likewise of the librarian */
#define LAST_LIBRARIAN_ERROR	22		/* above it they are warnings */
#endif

int barActive = 0;		/* the window has the keyboard */
int currentLine = 1;		/* the line with the bar */
int textWidth = 160;		/* how far the window scrolls to the right */

char trackedFile[PATH_SIZE];		/* the file whose lines trackedLines has */
char formatText[256];
int firstLine;			/* the line at the top of the window, 0 when nothing is shown */
int lineCount, lineWidth;	/* the size of the window */
int leftColumn;			/* the characters scrolled out on the left */
int linkErrors;			/* the linker's messages below this number are errors; 0 until it is needed */

#ifdef BC30
#define FAR(segment, offset)	((void far *)MK_FP(segment, offset))
#define TEXT_OF(table, number)	((char far *)MK_FP(FP_SEG(table), table[number]))
#define FILE_OF_MESSAGE	((char far *)MK_FP(*CURRENT_FILE_POOL, FP_OFF(CURRENT_FILE_NAME)))
/* goSourceLine(): the previous place of the window, to which the user can return, stays as it is */
#define PLACE_TO_GO	temporary
#define ED_GO_TO_PLACE	ED_MOVE_TO_TEMP_POS
#else
#define PLACE_TO_GO	previous
#define ED_GO_TO_PLACE	ED_MOVE_TO_PREV_POS
#define TEXT_OF(table, number)	((char far *)((unsigned long)FP_SEG(table) << 16 | table[number]))
#define FAR(segment, offset)	((void far *)((unsigned long)(segment) << 16 | (offset)))
#define FILE_OF_MESSAGE	((char far *)FAR(*CURRENT_FILE_POOL, CURRENT_FILE_NAME))
#endif

void far paintLine(REGISTER_20 unsigned line, int colour)
{
	unsigned page;
	REGISTER_101 char *text;
	register struct window near *window;

	if (kindIsOpen(MESSAGE_WINDOW)) {
		text = (char *)TOKEN_TEXT_BUFFER;
		window = topOfKind(MESSAGE_WINDOW);
		page = usePage(PAGE_OF(window));
		if (line <= countedLines) writeMessageAsText(line);
		else TOKEN_TEXT_BUFFER[0] = 0;
		windowColours = messageColours;
		paintEntryLine(text, line - firstLine + 1, colour, lineWidth, &leftColumn);
		usePage(page);
	}
}

void far listLines(struct window near *window)
{
	redrawLines(MESSAGE_WINDOW, countedLines, currentLine, barActive, &firstLine, &lineCount, &lineWidth, &leftColumn, 1);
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
	if (countedLines) {
		if (currentLine < firstLine) drawMessages();
		else if (firstLine == 0 || firstLine + lineCount <= currentLine) drawMessages();
		else paintLine(currentLine, barActive ? SELECTED_ACTIVE : SELECTED);
	}
}

/* the message STEP lines from the bar, over headings; the present one when there is none */
int far nextMessage(REGISTER_20 int step)
{
	register int line;
	REGISTER_101 int kind;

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
		for (currentLine = 1; currentLine <= countedLines; ++currentLine) {
			if (writeMessageAsText(currentLine) && CURRENT_FILE_POOL && *CURRENT_FILE_POOL
			 && STRING_COMPARE(firstFile, FILE_OF_MESSAGE) == 0) break;
		}
		firstLine = 0;
#ifdef BC30
		if (--currentLine == 0) ++currentLine;
#endif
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
	char name[PATH_SIZE];
	register int left, number;

#ifdef BC30
	if (countedLines < currentLine || !CURRENT_FILE_NAME) return 0;
	writeMessageAsText(currentLine);
	fullPath(name, FILE_OF_MESSAGE);
#else
	if (countedLines < currentLine) return 0;
	if (!CURRENT_FILE_NAME) return 0;
	STRING_COPY(name, FILE_OF_MESSAGE);
#endif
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
#ifdef BC30
		STRING_COPY(name, trackedFile);
		makeRelative(name);			/* as the messages have it */
		followLines(name);
#else
		followLines(trackedFile);
#endif
		writeMessageAsText(currentLine);
		text = EDITOR_RECORD(window)->text;
		NEED(text);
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
		EDITOR_RECORD(window)->PLACE_TO_GO.column = entry->column ? entry->column : 1;
		EDITOR_RECORD(window)->PLACE_TO_GO.line = entry->line ? entry->line : 1;
	}
	CallEditor(window, ED_GO_TO_PLACE);
	return 1;
}

/* "Track": the editor window behind follows the bar */
static void near trackBar(void)
{
	char mark;
	windowHandle window;
	register unsigned colour;
#ifdef BC30
	char name[PATH_SIZE];
#endif

	if (!tracking) return;
	if (!kindIsOpen(EDITOR_WINDOW)) return;
	if ((window = findTopmost()) == 0) return;
	if (!barActive || (lookUpMessage(currentLine), (int)(messageGroup == LINKING_GROUP)) || !CURRENT_FILE_NAME
#ifdef BC30
	 || (fullPath(name, FILE_OF_MESSAGE), (int)(!sameFile(whichFile(window), name) && tracking == TRACK_CURRENT))
	 || !goSourceLine()) {
#else
	 || !sameFile(whichFile(window), FILE_OF_MESSAGE) && tracking == TRACK_CURRENT || !goSourceLine()) {
#endif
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
void far startMessages(REGISTER_20 int keep)
{
#ifdef BC30
	windowHandle window;

#endif
	linesDone = (int)(ERROR_TOTAL = DIAGNOSTIC_COUNT = mistakesMade = messagesMade = 0);
	if (countedLines) {
		barActive = 0;
		copyText(firstFile, " ");
#ifdef BC30
		if ((window = findTopmost()) != 0) endTracking(window);
#else
		if (findTopmost()) endTracking(findTopmost());
#endif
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
	if (countedLines) trackBar();
}

/* F1 then explains the current message */
static void near setHelp(void)
{
	int kind;

	kind = lookUpMessage(currentLine);
	if (kind == A_MESSAGE) {
		switch (messageGroup) {
		case FIRST_PROGRAM:
			helpNumber = HC_MESSAGE_WINDOW;
			break;
		case LINKING_GROUP:
			helpNumber = messageNumber + HC_LINKER_MESSAGE;
			break;
		case COMPILING_GROUP:
			helpNumber = messageNumber + HC_COMPILER_MESSAGE;
			break;
#ifdef BC30
		case LIBRARIAN_GROUP:
			helpNumber = messageNumber + HC_LIBRARIAN_MESSAGE;
			break;
#endif
		}
	} else helpNumber = HC_MESSAGE_WINDOW;
}

/* the window has the keyboard until the user leaves it; returns what comes next: the order that the key gave, or
   PART_EDITOR when Enter has taken the user to the place of a message */
int far useMessages(void)
{
	register int key;
	REGISTER_20 int oldLine;
	int oldFirst, tracked, oldColumn;
	REGISTER_101 int oldTracking;
	int first;

	oldTracking = -1;
	first = 1;
	oldLine = tracked = currentLine;
	oldFirst = firstLine;
	oldColumn = leftColumn;
	activate(1);
	setHelp();
	setCursor(cursorShape(countedLines ? 0 : 1));
	drawMessages();
	for (;;) {
#ifdef BC30
		if (messageGroup != LINKING_GROUP && CURRENT_FILE_NAME) statusText = messageStatus;
		else statusText = noSourceStatus;
#else
		statusText = messageStatus;
#endif
		if ((key = listKey(countedLines, lineCount, lineWidth, &leftColumn, &currentLine, &firstLine, textWidth, 3, 0, first)) < NO_KEY) break;
		first = 0;
		if (key == NO_KEY && (char)lastKey->key == ' ' || key == SK_SPACE) {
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
	if (key == ENTER) key = PART_EDITOR;
	else if (key != ORDER_QUIT) activate(0);
	return key;
}

/* the words before the file in the heading of a group */
char far * far groupTitle(int group)
{
	char *mark;

	if (group == COMPILING_GROUP) return "Compiling";
	if (group == LINKING_GROUP) return "Linking";
#ifdef BC30
	if (group == LIBRARIAN_GROUP) return "Building";
#endif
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
		text = TEXT_OF(table, number);
		if (number < firstError) STRING_COPY(formatText, "Fatal");
		else if (number < firstWarning) STRING_COPY(formatText, "Error");
		else STRING_COPY(formatText, "Warning");
		STRING_APPEND(formatText, " %f %n: ");
	} else if (group == LINKING_GROUP) {
		if (!linkErrors) linkErrors = lastLinkerError();
		table = OVR_ENSURE_IMAGE_LOADED(linkerMessages);
		text = TEXT_OF(table, number);
		if ((int)number < linkErrors) STRING_COPY(formatText, "Linker Error: ");
		else if ((int)number > linkErrors) STRING_COPY(formatText, "Linker Warning: ");
		else formatText[0] = 0;
#ifdef BC30
	} else if (group == LIBRARIAN_GROUP) {
		if ((int)number > LAST_LIBRARIAN_ERROR) STRING_COPY(formatText, "Librarian Warning: ");
		else STRING_COPY(formatText, "Librarian Error: ");
		table = OVR_ENSURE_IMAGE_LOADED(librarianMessages);
		text = TEXT_OF(table, number);
	} else if (group == RESOURCE_GROUP) return "Resource Error: %s";
	else if (group >= FIRST_PROGRAM) return "Transfer %f %n: %s";
#else
	} else if (group >= FIRST_PROGRAM) return "Transfer %f %n: %s";
#endif
	STRING_APPEND(formatText, text);
	return formatText;
}
#ifndef TC101
/* the messages as text: into a new editor window when WHERE is TO_EDITOR (0), or to the printer when it is TO_PRINTER */
void far sendMessages(register int where)
{
	unsigned text;
	register int line;

	if (!where) {
#ifdef BC30
		POOL_INIT(&text, 4096);
#else
		POOL_INIT(&text, 256);
#endif
		if (memoryShort()) {
			tellMemoryShort();
			return;
		}
		movedBlockText = 0;
		appendOutputList(&movedBlockText, &text, 0);
	}
	for (line = 1; line <= countedLines; ++line) {
		writeMessageAsText(line);
		if (!where) {
			formatInto(FAR(text, 0), "%s\n", (char far *)TOKEN_TEXT_BUFFER);
			appendOutputList(&movedBlockText, &text, STRING_LENGTH(TOKEN_TEXT_BUFFER) + 1);
		} else if (where == TO_PRINTER) {
			writeFile(PRINTER, TOKEN_TEXT_BUFFER, STRING_LENGTH(TOKEN_TEXT_BUFFER));
			writeFile(PRINTER, "\r\n", 2);
		}
	}
	if (!where) {
		toEndOfClipboard(0);
		FREE_HANDLE_BLOCK(&text);
	}
}
#endif

#ifdef BC30
/* the file of the current message, or 0 when it has none. The commands of the menus work on it while the Message window is active */
char far *far fileOfMessage(void)
{
	if (currentLine <= countedLines) {
		writeMessageAsText(currentLine);
		if (CURRENT_FILE_NAME && messageGroup != LINKING_GROUP) return FILE_OF_MESSAGE;
	}
	return 0;
}
#endif
