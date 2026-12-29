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
#include "FILENAME.H"
#include "LINKER.H"
#include "MESSAGE.H"
#include "COMPRUN.H"

/* where things stand in the window */
#define FILE_COLUMN	13
#define FILE_LINE	3
#define SUM_COLUMN	21		/* all files */
#define THIS_COLUMN	30		/* this file, or the pass of the linker */
#define LINES_LINE	6
#define WARNINGS_LINE	7
#define ERRORS_LINE	8
#define ROOM_LINE	10

#define FILE_WIDTH	26
#define BLINKING	0x80

#define STATUS_WINDOW	2		/* its number in the table of windows, DS:2AC4 */
extern unsigned char far *statusColours;	/* DS:2AE6: its entry there: colours */
extern unsigned statusPage;			/* DS:2AEE: and page, or NO_PAGE */
#define NO_PAGE		0xFFFF
extern unsigned openSimpleWindow(int number);	/* 12C5:0016 */
extern void showHint(char *text);		/* 115E:0000: in the window's last line */

extern unsigned CURRENT_FILE_NAME, DIAGNOSTIC_COUNT;
extern long HEAP_RESERVE_BYTES;
/* its offset in the linker's texts; the segment moves, so linkText is asked for it */
#define linkModuleAt	(*(unsigned *)&linkModule)

extern int CTRL_BREAK_PRESSED(void);
extern void USER_BREAK(void);
extern void stopLinker(void);			/* 157A:B41E */
extern long ROOM_LEFT(void);
extern int IN_EDITOR(char far *name);
extern void unsignedText(unsigned number, char far *to);	/* 0C06:00B6 */
extern void unsignedLongText(unsigned long number, char far *to);	/* 0C06:0080 */

extern char kilobytes[];		/* DS:0F53: "K          " */
extern char fromEditor[];		/* DS:0F5F: "EDITOR", an arrow */
extern char secondPass[];		/* DS:10C6: "PASS 2" */
extern char breakHint[];		/* DS:0F69: "Ctrl-Break to stop" */
extern char far blankLine[];		/* 12A6:0258 */

static int swappingShown = 0;
static int roomShown = 0;		/* in kilobytes */
static char swapping[] = "Swapping...";

/* the rest of a longer name that stood there before */
static void near clearRest(void)
{
	paintMark(0, 0, blankLine, 0x22);
}

void showStatusWindow(void)
{
	if (statusPage == NO_PAGE) {
		openSimpleWindow(STATUS_WINDOW);
		showHint(breakHint);
		showPage(1);
	} else {
		usePage(statusPage);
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
			writeInColour(SUM_COLUMN, ROOM_LINE, text, statusColours[3] | BLINKING);
		}
		roomShown = kilo;
	}
}

void updateStatusWindow(int pass, int withMessages)
{
	char number[20];
	char text[80];
	char path[80];

	if (CTRL_BREAK_PRESSED()) {
		notStopped = 0;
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
		diagnosticsShown = DIAGNOSTIC_COUNT;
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
	updateStatusWindow(pass, DIAGNOSTIC_COUNT != diagnosticsShown ? 1 : 0);
}
