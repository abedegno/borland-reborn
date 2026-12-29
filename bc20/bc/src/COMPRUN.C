/* target: ovr125 */
/* opts: -mm -p -Y -O -Z -d -y -DIDE */
/* COMPRUN.C: the window with the progress of a compile or a link: the file, the lines, the warnings and
   errors, and the memory that is left.

   The compiler and the linker call STOP_COMPILING again and again: for each line, and for each message.
   There Ctrl-Break is looked at too. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "IDE.H"
#include "HEAPPOOL.H"
#include "SCREEN.H"
#include "IDEWIN.H"
#include "FILENAME.H"
#include "LINKER.H"
#include "MESSAGE.H"
#include "COMPRUN.H"
#include "PROGRESS.H"
#include "TEXTS.H"
#include "IDETEXT.H"
#include "VECTORS.H"
#include "SHORTNAM.H"

extern unsigned CURRENT_FILE_NAME, DIAGNOSTIC_COUNT;
extern long HEAP_RESERVE_BYTES;
/* its offset in the linker's texts; the segment moves, so linkText is asked for it */
#define linkModuleAt	(*(unsigned *)&linkModule)

extern void USER_BREAK(void);
extern void stopLinker(void);			/* 157A:B41E */
extern long ROOM_LEFT(void);
extern int IN_EDITOR(char far *name);
extern void unsignedText(unsigned number, char far *to);	/* 0C06:00B6 */
extern void unsignedLongText(unsigned long number, char far *to);	/* 0C06:0080 */

static int swappingShown = 0;
static int roomShown = 0;		/* in kilobytes */
static char swapping[] = "Swapping...";

/* the rest of a longer name that stood there before */
static void near clearRest(void)
{
	writeWithOptions(0, 0, blankLine, WRITE_CUT | WRITE_STAY);
}

void showStatusWindow(void)
{
	if (boxes[STATUS_WINDOW].page == NO_PAGE) {
		openSimpleWindow(STATUS_WINDOW);
		showHint(breakHint);
		showPage(1);
	} else {
		usePage(boxes[STATUS_WINDOW].page);
		raisePage(1);
	}
}

void showRoom(void)
{
	long room;
	char text[20];
	int kilo;

	room = ROOM_LEFT();
	if (!linking) room -= HEAP_RESERVE_BYTES;
	if ((kilo = (int)(room >> 10)) != roomShown) {
		if (room > 0) {
			swappingShown = 0;
			unsignedText(kilo, text);
			joinText(text, kilobytes);
			writeAt(SUM_COLUMN, ROOM_LINE, text);
		} else if (!swappingShown) {
			swappingShown = 1;
			copyText(text, swapping);
			writeInColour(SUM_COLUMN, ROOM_LINE, text, boxes[STATUS_WINDOW].colours[TEXT_COLOUR] | BLINKING);
		}
		roomShown = kilo;
	}
}

void updateStatusWindow(int pass, int withMessages)
{
	char number[20];
	char text[80];
	char path[80];

	if (breakPressed()) {
		mayLink = 0;
		if (linking) stopLinker();
		else USER_BREAK();
	}
	showStatusWindow();
	showRoom();
	if (STATUS_FILE_CHANGED) {
		STATUS_FILE_CHANGED = 0;
		if (!linking) {
			if (CURRENT_FILE_NAME) {
				if (!*CURRENT_FILE_POOL) return;
				STRING_COPY(path, ADDRESS(*CURRENT_FILE_POOL, CURRENT_FILE_NAME));
				if (IN_EDITOR(path)) {
					splitPath(path, 0, 0, pathName, pathSuffix);
					joinText(joinText(copyText(text, fromEditor), pathName), pathSuffix);
				} else shortPath(path, text, FILE_WIDTH);
				writeAt(FILE_COLUMN, FILE_LINE, text);
				clearRest();
			}
		} else if (linkModuleAt) {
			STRING_COPY(path, ADDRESS((unsigned)*linkText, linkModuleAt));
			shortPath(path, text, FILE_WIDTH);
			writeAt(FILE_COLUMN, FILE_LINE, text);
			clearRest();
			if (linkPass == 1 && pass == 2) {
				linkPass = pass;
				writeAt(THIS_COLUMN, LINES_LINE, secondPass);
			}
		}
	}
	if (!linking) {
		unsignedText(LINES_COMPILED, number);
		writeAt(THIS_COLUMN, LINES_LINE, number);
		unsignedLongText(linesDone + LINES_COMPILED, number);
		writeAt(SUM_COLUMN, LINES_LINE, number);
	}
	if (withMessages) {
		lastTold = DIAGNOSTIC_COUNT;
		unsignedText(messagesMade - mistakesMade + (DIAGNOSTIC_COUNT - ERROR_TOTAL), number);
		writeAt(SUM_COLUMN, WARNINGS_LINE, number);
		unsignedText(DIAGNOSTIC_COUNT - ERROR_TOTAL, number);
		writeAt(THIS_COLUMN, WARNINGS_LINE, number);
		unsignedText(mistakesMade + ERROR_TOTAL, number);
		writeAt(SUM_COLUMN, ERRORS_LINE, number);
		unsignedText(ERROR_TOTAL, number);
		writeAt(THIS_COLUMN, ERRORS_LINE, number);
	}
}

/* pass: of the linker; 0 for the compiler */
void STOP_COMPILING(int pass)
{
	updateStatusWindow(pass, DIAGNOSTIC_COUNT != lastTold ? 1 : 0);
}
