/* target: ovr120 */
/* opts: -mm -p -Y -O -Z -d -y */
/* PROGRESS.C: what the window of COMPRUN.C shows besides the numbers: which step is at work, and how it has ended. Also the text of the
   dialog File|Get info */
#include <dos.h>
#include "RTL.H"
#include "SCREEN.H"
#include "FILENAME.H"
#include "FILES.H"
#include "EDITOR.H"
#include "KEYS.H"
#include "HELPNUMS.H"
#include "TEXTS.H"
#include "LINKER.H"
#include "OPTIONS.H"
#include "MESSAGE.H"
#include "LOADPROG.H"
#include "IDEWIN.H"
#include "COMPRUN.H"
#include "IDETEXT.H"
#include "IDEMAIN.H"
#include "PROGRESS.H"

extern void closeMenus(int level);		/* 124A:1912 */
extern void startMessages(int);			/* 117C:050A */
extern void drawMessages(void);			/* 117C:00B0 */
extern void goToFirstFileMessage(void);		/* 117C:017A */
extern int commandMessages(void);		/* 1270:09B0 */
extern void shortenPath(int width);		/* 11AE:00A5: the directory of the path that splitName() has left */
extern statusItem far *STATUS_LINE_FOR_STATE(void);
extern int READ_KEY(void);
extern int CTRL_BREAK_PRESSED(void);
extern void USER_BREAK(void);
extern int CTRL_BREAK_SEEN;
extern int STATUS_FILE_CHANGED;
extern long ROOM_LEFT(void);
extern void DOS_CALL(void);			/* 02C3:0008 */
extern void unsignedText(unsigned number, char far *to);	/* 0C06:00B6 */
extern void unsignedLongText(unsigned long number, char far *to);	/* 0C06:0080 */
extern unsigned stoppedSegment;			/* DS:1FCE */
extern int DEBUG_PROGRAM_STATE;
extern unsigned long programRoom;		/* DS:9E9C */
extern unsigned long totalTime, lastStepTime;	/* DS:900C 9016: in microseconds */

#define TITLE_COLUMN	2
#define MAIN_FILE_LINE	2
#define COLUMNS_LINE	5
#define HINT_LINE	11
#define KEY_COLUMN	20		/* "Press any key", behind the hint */

#define KEY_CLOSES	0x1E		/* what keyOf() gives for Esc */
#define NOTHING_ASKED	(-126)

int progressReady;		/* the texts for a compile, or for a link, are in the window */
int linking;
int lastTold;
int linkPass;
int STATUS_FILE_CHANGED;

void showHint(char *text)
{
	writeInColour(1, HINT_LINE, text, boxes[STATUS_WINDOW].colours[SELECTED_COLOUR]);
}

static void near showEnd(char *text)
{
	showStatusWindow();
	showHint(text);
	writeInColour(KEY_COLUMN, HINT_LINE, pressAnyKey, boxes[STATUS_WINDOW].colours[SELECTED_COLOUR] | BLINKING);
}

void openProgress(register int purpose)
{
	register char *text;

	closeMenus(-1);
	startMessages(keepOldMessages);
	if (boxes[STATUS_WINDOW].page == NO_PAGE) openSimpleWindow(STATUS_WINDOW);
	else showStatusWindow();
	if (purpose != NOTHING_DONE) {
		if (purpose != TO_BUILD && purpose != TO_LINK) text = checkingFiles;
		else text = thinking;
		writeAt(TITLE_COLUMN, MAIN_FILE_LINE, text);
		showHint(breakHint);
		CTRL_BREAK_SEEN = 0;
		showPage(1);
	}
}

static void near showFrame(void)
{
	showStatusWindow();
	clearPage();
	writeAt(5, LINES_LINE, linesFrame);
	writeAt(11, WARNINGS_LINE, warningsFrame);
	writeAt(13, ERRORS_LINE, errorsFrame);
	writeAt(3, ROOM_LINE, roomTitle);
	showHint(breakHint);
}

void prepareStatusWindow(int purpose)
{
	if (!progressReady) {
		progressReady = 1;
		linking = 0;
		if (purpose != TO_BUILD) {
			showFrame();
			writeAt(TITLE_COLUMN, MAIN_FILE_LINE, mainFileTitle);
			writeAt(TITLE_COLUMN, FILE_LINE, compiledFileTitle);
			writeAt(SUM_COLUMN, COLUMNS_LINE, compileColumns);
		}
	}
}

/* takes away what belongs to one file */
void showCheckText(register int purpose)
{
	register char *text;

	progressReady = 0;
	linking = 0;
	if (purpose != TO_BUILD && purpose != TO_LINK) text = checkingFiles;
	else text = thinking;
	writeAt(TITLE_COLUMN, MAIN_FILE_LINE, text);
	clearTail();
	writeAt(TITLE_COLUMN, FILE_LINE, "");
	clearTail();
	writeAt(THIS_COLUMN, LINES_LINE, "");
	clearTail();
	writeAt(THIS_COLUMN, WARNINGS_LINE, "");
	clearTail();
	writeAt(THIS_COLUMN, ERRORS_LINE, "");
	clearTail();
	writeAt(SUM_COLUMN, ROOM_LINE, "");
	clearTail();
}

void showCurrentFile(char *name)
{
	char text[FILE_WIDTH + 2];

	lastTold = -1;
	STATUS_FILE_CHANGED = 0;
	shortPath(name, text, FILE_WIDTH);
	showStatusWindow();
	writeAt(FILE_COLUMN, MAIN_FILE_LINE, text);
	typeText(blankLine);
	writeAt(FILE_COLUMN, FILE_LINE, blankLine);
	writeAt(THIS_COLUMN + 1, LINES_LINE, blankLine);
	writeAt(THIS_COLUMN + 1, WARNINGS_LINE, blankLine);
	writeAt(THIS_COLUMN + 1, ERRORS_LINE, blankLine);
	STOP_COMPILING(0);
}

/* The key that closes the window can be a command already. TO_RUN: the program can be started; when there are messages, their window
   comes to the top */
int closeProgress(int state)
{
	register int next;
	register char *text = endedWell;

	if (state == INTERRUPTED) text = endedByBreak;
	else if (state == BROKEN_OFF) text = endedByFatal;
	else if (state == COMPILED) {
		if (mistakesMade) text = endedWithErrors;
		else if (messagesMade) text = endedWithWarnings;
	} else if (stopAfter <= 1 && mistakesMade) text = endedWithErrors;
	/* match: the casts; without them there is an OR more */
	else if (stopAfter == 0 && (int)messagesMade - (int)mistakesMade) text = endedWithWarnings;
	else if (stopAfter <= 2 && mistakesMade) text = endedByFatal;
	else if (stopAfter == 3) text = endedBeforeLink;
	showEnd(text);
	if (state == TO_RUN && mayLink && !mistakesMade) next = TO_RUN;
	else {
		next = NOTHING_ASKED;
		if (!batchMode) {
			statusText = STATUS_LINE_FOR_STATE();
			helpNumber = 11;
			next = keyOf(READ_KEY());
			if (next == KEY_CLOSES) next = DONE;
			else if (next >= -1) next = 4;
		}
	}
	dropOpenBox(STATUS_WINDOW);
	goToFirstFileMessage();
	drawMessages();
	if (next != DONE && next != NOTHING_ASKED) {
		if (next < 0 && messagesMade) commandMessages();
		if (next == 4) {
			if (messagesMade) {
				commandMessages();
				next = 4;
			} else next = DONE;
		}
	}
	return next;
}

void showLinkerTitles(char *program)
{
	usePage(boxes[STATUS_WINDOW].page);
	setTitle(linkingTitle, boxes[STATUS_WINDOW].colours[TITLE_COLOUR]);
	if (!progressReady) showFrame();
	showCurrentFile(program);
	writeAt(TITLE_COLUMN, MAIN_FILE_LINE, exeFileTitle);
	writeAt(TITLE_COLUMN, FILE_LINE, linkingFile);
	writeAt(SUM_COLUMN, COLUMNS_LINE, linkColumns);
	writeAt(THIS_COLUMN, LINES_LINE, firstPass);
	progressReady = linking = 1;
	linkPass = 1;
}

void beginStep(char *title)
{
	usePage(boxes[STATUS_WINDOW].page);
	setTitle(title, boxes[STATUS_WINDOW].colours[TITLE_COLOUR]);
	if (!progressReady) showFrame();
	progressReady = 1;
}

void clearStepLines(void)
{
	writeAt(TITLE_COLUMN, MAIN_FILE_LINE, "");
	clearTail();
	writeAt(TITLE_COLUMN, FILE_LINE, "");
	clearTail();
}

void tellNothingToDo(char *program)
{
	usePage(boxes[STATUS_WINDOW].page);
	setTitle(makingTitle, boxes[STATUS_WINDOW].colours[TITLE_COLOUR]);
	clearPage();
	writeAt(TITLE_COLUMN, MAIN_FILE_LINE, program);
	writeAt(13, 6, isUpToDate);
	showHint(endedWell);
}

/* the compiler calls it where statements begin and end */
void NESTING_CHECK(void)
{
	if (CTRL_BREAK_PRESSED()) {
		mayLink = 0;
		USER_BREAK();
	}
}

/* DOS gives no block of 0xFFFF paragraphs, and says how many it has */
static unsigned far roomInDos(void)
{
	_AH = 0x48;
	_BX = 0xFFFF;
	DOS_CALL();
	return _BX;
}

#define LEFT_INFO	3		/* the two columns of the dialog */
#define RIGHT_INFO	33

void drawInfo(void far *control, int event)
{
	unsigned long room;
	char line[80];
	char text[80];
	register char *state;
	register int length;

	copyText(line, directoryInfo);
	currentDirectory(0, text);
	if ((length = STRING_LENGTH(text)) > 3) text[length - 1] = 0;
	joinText(line, text);
	writeAt(LEFT_INFO, 2, line);

	copyText(line, fileInfo);
	splitName(WINDOW_FILE_NAME(EDITED_WINDOW));
	shortenPath(42);
	joinName(text);
	joinText(line, text);
	writeAt(LEFT_INFO, 3, line);

	unsignedLongText(extendedMemory, text);
	joinText(copyText(line, extendedInfo), text);
	writeAt(LEFT_INFO, 4, line);
	unsignedLongText(expandedMemory, text);
	joinText(copyText(line, emsInfo), text);
	writeAt(LEFT_INFO, 5, line);
	unsignedLongText(linesDone, text);
	joinText(copyText(line, linesInfo), text);
	writeAt(LEFT_INFO, 7, line);
	unsignedText(messagesMade - mistakesMade, text);
	joinText(copyText(line, warningsInfo), text);
	writeAt(LEFT_INFO, 8, line);
	unsignedText(mistakesMade, text);
	joinText(copyText(line, errorsInfo), text);
	writeAt(LEFT_INFO, 9, line);

	switch (DEBUG_PROGRAM_STATE) {
		case PROGRAM_LOADED: state = runningInfo; break;
		case PROGRAM_ENDED: state = terminatedInfo; break;
		default: state = noProgramInfo; break;
	}
	copyText(line, state);
	writeAt(RIGHT_INFO, 7, line);

	text[0] = 0;
	if (stoppedSegment != 0xFFFF) unsignedText(stoppedSegment, text);
	copyText(line, exitCodeInfo);
	joinText(line, text);
	writeAt(RIGHT_INFO, 8, line);

	if (DEBUG_PROGRAM_STATE == PROGRAM_LOADED) room = (unsigned long)roomInDos() << 4;
	else if (DEBUG_PROGRAM_STATE == 0) room = ROOM_LEFT();
	else room = programRoom;
	unsignedText((unsigned)((long)room / 1024), text);
	joinText(text, kilobytes);
	joinText(copyText(line, roomTitle), text);
	writeAt(RIGHT_INFO, 9, line);

	copyText(line, "Total time: ");
	unsignedLongText(totalTime / 1000, text);
	joinText(line, text);
	joinText(line, ".");
	unsignedLongText(totalTime / 100 % 10, text);
	joinText(line, text);
	joinText(line, " ms");
	writeAt(LEFT_INFO, 10, line);
	copyText(line, "Last step time: ");
	unsignedLongText(lastStepTime / 1000, text);
	joinText(line, text);
	joinText(line, ".");
	unsignedLongText(lastStepTime / 100 % 10, text);
	joinText(line, text);
	joinText(line, " ms");
	writeAt(RIGHT_INFO, 10, line);
}
