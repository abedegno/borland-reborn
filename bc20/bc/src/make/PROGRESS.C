/* target: ovr120 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 2 at 0000 */
/* opts in 3.0: -y */
/* PROGRESS.C: what the window of COMPRUN.C shows besides the numbers: which step is at work, and how it has ended. Also the text of the
   dialog File|Get info */
#include <dos.h>
#include "VERSION.H"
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
#include "VECTORS.H"
#include "MENUS.H"
#include "MSGWIN.H"
#include "MENUCMDS.H"
#include "COMPILER.H"
#include "NUMTEXT.H"
#include "DEBUGGER.H"
#include "MAINLOOP.H"

#define TITLE_COLUMN	2
#define MAIN_FILE_LINE	2
#define COLUMNS_LINE	5
#define HINT_LINE	11
#define KEY_COLUMN	20		/* "Press any key", behind the hint */

int progressReady;		/* the texts for a compile, or for a link, are in the window */
int linking;
int lastTold;
int linkPass;
int STATUS_FILE_CHANGED;

/* a text in the lowest line of the window */
void showHint(char *text)
{
	writeInColour(1, HINT_LINE, text, boxes[STATUS_WINDOW].colours[SELECTED_COLOUR]);
}

/* how it has ended, and a blinking "Press any key" behind it */
static void near showEnd(char *text)
{
	showStatusWindow();
	showHint(text);
	writeInColour(KEY_COLUMN, HINT_LINE, pressAnyKey, boxes[STATUS_WINDOW].colours[SELECTED_COLOUR] | BLINKING);
}

/* opens the window, or brings it to the front, with the text for what is done first: the check of the files, but for TO_BUILD and TO_LINK.
   NOTHING_DONE: only the window */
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
		stopSeen = 0;
		showPage(1);
	}
}

/* the titles of the lines with the numbers */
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

/* puts the texts for a compile into the window, when they are not there yet */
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

/* between two files: the first line says again that the files are checked, and what belongs to one file is taken away */
void showCheckText(REGISTER_20 int purpose)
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

/* the name of the file that is made now, and empty places for its numbers */
void showCurrentFile(char *name)
{
	char text[FILE_WIDTH + 2];

	lastTold = -1;
#ifndef TC101
	STATUS_FILE_CHANGED = 0;
#endif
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

/* says how it has ended, waits for a key and closes the window. Returns what the IDE does next: CAN_RUN, the program can be started (no key
   then); ORDER_QUIT in batch mode (no key either); DONE after Esc; PART_MESSAGES after a plain key; or the order that the key is, and
   with messages their window opens for it too */
int closeProgress(int state)
{
	register int next;
	register char *text = endedWell;

	if (state == INTERRUPTED) text = endedByBreak;
	else if (state == BROKEN_OFF) text = endedByFatal;
	else if (state == COMPILED) {
		if (mistakesMade) text = endedWithErrors;
		else if (messagesMade) text = endedWithWarnings;
	} else if (stopAfter <= STOP_AT_ERRORS && mistakesMade) text = endedWithErrors;
	/* match: the casts; without them there is an OR more */
	else if (stopAfter == STOP_AT_WARNINGS && (int)messagesMade - (int)mistakesMade) text = endedWithWarnings;
	else if (stopAfter <= STOP_AT_FATAL && mistakesMade) text = endedByFatal;
	else if (stopAfter == STOP_BEFORE_LINK) text = endedBeforeLink;
	showEnd(text);
	if (state == TO_RUN && mayLink && !mistakesMade) next = CAN_RUN;
	else {
		next = ORDER_QUIT;
		if (!batchMode) {
			statusText = statusForState();
			helpNumber = HC_PROGRESS_WINDOW;
			next = keyOf(READ_KEY());
			if (next == ESCAPE) next = DONE;
			else if (next >= -1) next = PART_MESSAGES;
		}
	}
	dropOpenBox(STATUS_WINDOW);
	goToFirstFileMessage();
	drawMessages();
	if (next != DONE && next != ORDER_QUIT) {
		if (next < 0 && messagesMade) openMessages();
		if (next == PART_MESSAGES) {
			if (messagesMade) {
				openMessages();
				next = PART_MESSAGES;
			} else next = DONE;
		}
	}
	return next;
}

/* the window as it is while the linker works on PROGRAM. In 3.0 also for the librarian: NEXT is afterCompiling */
#ifdef BC30
void showLinkerTitles(char *program, int next)
#else
void showLinkerTitles(char *program)
#endif
{
	usePage(boxes[STATUS_WINDOW].page);
#ifdef BC30
	if (next == RUN_LIBRARIAN) setTitle(buildingTitle, boxes[STATUS_WINDOW].colours[TITLE_COLOUR]);
	else setTitle(linkingTitle, boxes[STATUS_WINDOW].colours[TITLE_COLOUR]);
#else
	setTitle(linkingTitle, boxes[STATUS_WINDOW].colours[TITLE_COLOUR]);
#endif
	if (!progressReady) showFrame();
	showCurrentFile(program);
#ifdef BC30
	if (next == RUN_LIBRARIAN) {
		writeAt(TITLE_COLUMN, MAIN_FILE_LINE, libraryFileTitle);
		writeAt(TITLE_COLUMN, FILE_LINE, addingFile);
		writeAt(SUM_COLUMN, COLUMNS_LINE, compileColumns);
	} else {
		writeAt(TITLE_COLUMN, MAIN_FILE_LINE, exeFileTitle);
		writeAt(TITLE_COLUMN, FILE_LINE, linkingFile);
		writeAt(SUM_COLUMN, COLUMNS_LINE, linkColumns);
		writeAt(THIS_COLUMN, LINES_LINE, firstPass);
	}
#else
	writeAt(TITLE_COLUMN, MAIN_FILE_LINE, exeFileTitle);
	writeAt(TITLE_COLUMN, FILE_LINE, linkingFile);
	writeAt(SUM_COLUMN, COLUMNS_LINE, linkColumns);
	writeAt(THIS_COLUMN, LINES_LINE, firstPass);
#endif
	progressReady = linking = 1;
	linkPass = 1;
}

#ifndef TC101
/* a step behind the link, by another program: the window gets its title */
void beginStep(char *title)
{
	usePage(boxes[STATUS_WINDOW].page);
	setTitle(title, boxes[STATUS_WINDOW].colours[TITLE_COLOUR]);
	if (!progressReady) showFrame();
	progressReady = 1;
}

/* empties the two lines with the names of files */
void clearStepLines(void)
{
	writeAt(TITLE_COLUMN, MAIN_FILE_LINE, "");
	clearTail();
	writeAt(TITLE_COLUMN, FILE_LINE, "");
	clearTail();
}
#endif

/* nothing had to be made: "PROGRAM is up to date" */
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
void CHECK_CTRL_BREAK(void)
{
	if (breakPressed()) {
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

/* draws the text of the dialog File|Get info: a control of it has this function */
void drawInfo(void far *control, int event)
{
	register char *state;
	unsigned long room;
	char line[80];
	char text[80];
	register int length;

	copyText(line, directoryInfo);
	currentDirectory(0, text);
	if ((length = STRING_LENGTH(text)) > 3) text[length - 1] = 0;
	joinText(line, text);
	writeAt(LEFT_INFO, 2, line);

	copyText(line, fileInfo);
	splitName(whichFile(EDITED_WINDOW));
	shortenDirectory(42);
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
	if (exitCode != NOT_ENDED) unsignedText(exitCode, text);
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
	unsignedLongText(totalRunTime / 1000, text);
	joinText(line, text);
	joinText(line, ".");
	unsignedLongText(totalRunTime / 100 % 10, text);
	joinText(line, text);
	joinText(line, " ms");
	writeAt(LEFT_INFO, 10, line);
	copyText(line, "Last step time: ");
	unsignedLongText(lastTime / 1000, text);
	joinText(line, text);
	joinText(line, ".");
	unsignedLongText(lastTime / 100 % 10, text);
	joinText(line, text);
	joinText(line, " ms");
	writeAt(RIGHT_INFO, 10, line);
}
