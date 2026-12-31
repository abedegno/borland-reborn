/* tprof: ovr070 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr078 */
/* tprofw bc30: seg008_094A */
/* PRINT.C: prints what the profiler has found: all its open windows, or the modules with their counts. It goes to the printer or
   into a file. Every page has a head of three lines */
#include <dos.h>
#include <io.h>
#include <time.h>
#include "ACTIVITY.H"
#include "AREAWIN.H"
#include "ASK.H"
#include "CALLWIN.H"
#include "CONFIG.H"
#ifdef BC30
#include "COVERAGE.H"
#endif
#include "DIALOG.H"
#include "GETINFO.H"
#include "HINTTEXT.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "OVERWIN.H"
#include "PRINT.H"
#include "PROFWIN.H"
#include "PROGRAM.H"
#include "SRCWIN.H"
#include "STRINGS.H"
#include "TEXTS.H"

#ifdef BC30
extern int errno;
#endif
/* what is needed of STDIO.H, which declares sprintf() otherwise than CLIB.H */
#ifdef TDW
typedef struct {
	int level;
	unsigned flags;
	char fd;			/* the rest is not needed here */
} FILE;
int _close(int file);			/* DOS alone, without the library */
int far pascal GetProfileString(char far *section, char far *key, char far *preset, char far *to, int size);
#else
typedef struct file FILE;
#endif
#define EOF	(-1)
FILE *fopen(char *name, char *mode);
int fclose(FILE *f);
int fputs(char *s, FILE *f);
int fprintf(FILE *f, char *format, ...);
void setbuf(FILE *f, char *buffer);

/* numbers in errors[] and headings[] */
#define PRINTER_NOT_READY	37	/* "Can't open printer" */
#define CANNOT_OPEN_FILE	38	/* "Can't open file %s" */
#define NO_FILE_NAME		39	/* "No file name was given" */
#define PRINT_FILE_NAME		BY_VERSION(19, 20)	/* "Enter file name to write to" */

int printFailed;
FILE *printTo;
list *typedFiles;
int pageLine;			/* on this page */
char *printedTime;
char *printName;			/* the name, or 0 */

/* by printsGraphics */
char printedTimeBars[] = { '*', '=' };
char printedBars[] = { '+', 0x16 };
char printedLines[] = { '|', 0xB3 };

int far wantAppend(window *w);
int far wantsReplace(window *w);
int far wantsCancel(window *w);
extern menuItem MENU_FAR fileExistsItems[];
menu MENU_FAR fileExistsMenu = { fileExistsItems, 0, 0, 0, ML_LOCAL, 0 };
menuItem MENU_FAR fileExistsItems[] = {
	{ "Append", 'A', wantAppend, 0, 0, BY_VERSION(208, 215), 0, 0, MI_CLOSES, HT_FILE_APPEND },
	{ "Overwrite", 'O', wantsReplace, 0, 0, BY_VERSION(209, 216), 0, 0, MI_CLOSES, HT_FILE_OVERWRITE },
	{ "Cancel", 'C', wantsCancel, 0, 0, BY_VERSION(210, 217), 0, 0, MI_CLOSES, HT_FILE_CANCEL },
	{ 0 }
};
#define APPEND		2		/* what the menu gives. 0: Cancel */
#define OVERWRITE	1

int paperWidth = 80;
int paperLength = 66;
#define MOST		256		/* of both */
char toPrinter = 1;			/* 0: into printName */

int far wantAppend(window *w)
{
	return APPEND;
}

int far wantsReplace(window *w)
{
	return OVERWRITE;
}

int far wantsCancel(window *w)
{
	return 0;
}

/* not 0: the printer does not answer, or has an error. PORT is 1 for LPT1, and 0 for something that is no printer.
   bug of 2.0's (read, not run): DX, the number of the printer, is not set; it is what the caller has left there */
#define INT_PRINTER	0x17
#define PRINTER_STATUS	2		/* in AH: gives the status there */
#define PRINTER_BAD	0x09		/* its bits for an error and for a printer that does not answer */
#ifdef BC30
static int near printerFails(int port)
{
	if (port == 0)
		return 0;
	_DX = port - 1;
#else
static int near printerFails(void)
{
#endif
	_AH = PRINTER_STATUS;
	geninterrupt(INT_PRINTER);
	return _AH & PRINTER_BAD;
}

/* all windows that are open */
static void near printAll(void)
{
	window *w;

	setState(STATE_WAIT);
	printLine("Program: %s", programPath());
	printLine("");
#ifdef BC30
	if (profileMode == MODE_COVERAGE) {
		if (!printFailed && (w = findKind(W_COVERAGE)) != 0)
			printCoverage(w);
	} else {
#endif
	if (!printFailed && (w = findKind(W_PROFILE)) != 0)
		printTheWindow(w);
	if (!printFailed && (w = findKind(W_CALLERS)) != 0)
		printCallers(w);
#ifndef TDW
	if (!printFailed && (w = findKind(W_FILES)) != 0)
		printFiles(w);
	if (!printFailed && (w = findKind(W_INTERRUPTS)) != 0)
		printInterrupts(w);
	if (!printFailed && (w = findKind(W_OVERLAYS)) != 0)
		printOverlays(w);
#endif
	if (!printFailed && (w = findKind(W_AREAS)) != 0)
		printAreaList(w);
#ifdef BC30
	}
#endif
	endPrinting();
}

#ifdef BC30
/* a full disk is seen by errno too, for fputs() only fills the buffer */
static void far WRITE(char *text)
{
	if (!printFailed) {
		errno = 0;
		printFailed = fputs(text, printTo) == EOF;
		if (!printFailed)
			printFailed = errno != 0;
	}
}
#else
#define WRITE(text)	(printFailed = fputs(text, printTo) == EOF)
#endif

/* ends the line, and at the end of a page begins the next one */
static void near newLine(void)
{
	if (paperLength - 2 <= pageLine) {
		while (pageLine < paperLength && !printFailed) {
			WRITE("\n");
			pageLine++;
		}
		pageLine = 0;
		while (pageLine < 1 && !printFailed)
			newLine();
		if (!printFailed)
			printFailed = fprintf(printTo, "%s %s  %s", productText, versionText, printedTime) == EOF;
		if (!printFailed)
			newLine();
	}
#ifndef BC30
	if (!printFailed)
#endif
		WRITE("\n");
	pageLine++;
}

/* bug (read, not run): a longer text than that goes over the end of LINE; the names of an area's callers can be that long */
void far printLine(char *format, ...)
{
#ifdef BC30				/* match: the order of the variables */
	int length;
	char *arguments;
	char line[PRINTED_LINE];
#else
	char line[PRINTED_LINE];
	register char *arguments;	/* match: register */
	int length;
#endif

	if (!printFailed) {
		vsprintf(line, format, arguments = (char *)&format + sizeof(format));
		if ((length = strlen(line)) != 0) {
			if (length > paperWidth)
				line[paperWidth] = 0;
			WRITE(line);
		}
#ifndef BC30
		if (!printFailed)
#endif
			newLine();
	}
}

void far putALine(char *line)
{
	if (pageLine > paperLength)
		newLine();
	if (strlen(line) > paperWidth)
		line[paperWidth] = 0;
	WRITE(line);
#ifndef BC30
	if (!printFailed)
#endif
		newLine();
}

int far paperWide(void)
{
	return paperWidth;
}

/* bug (read, not run): when the printer does not take the form feed, `printer' stays open. For Windows its handle is closed, but the
   library still counts the FILE as open */
void far endPrinting(void)
{
	if (toPrinter)
		WRITE("\f");
#ifdef TDW
	if (toPrinter && printFailed) {
		showMessage(&errors[PRINTER_NOT_READY]);
		_close(printTo->fd);
	} else
#else
	if (!toPrinter || !printFailed)
#endif
		fclose(printTo);
}

int far openPrinter(void)
{
	int how;
#ifdef BC30
	int port;
	char name[128];
#endif

	if (toPrinter) {
#ifdef BC30
#ifdef TDW
		/* the usual printer of Windows, as "name,driver,LPT1:": its end is the port */
		GetProfileString("windows", "device", "LPT1:", name, sizeof(name));
		strcpy(name, name + (strlen(name) - 5));
		if (strnicmp(name, "COM", 3) == 0)
			port = 0;
		else
			port = name[3] - '0';
		name[strlen(name) - 1] = 0;		/* without the colon */
#else
		strcpy(name, "prn");
		port = 1;
#endif
		if (printerFails(port) || (printTo = fopen(name, "w")) == 0) {
#else
		if (printerFails() || (printTo = fopen("prn", "w")) == 0) {
#endif
			showMessage(&errors[PRINTER_NOT_READY]);
			return 0;
		}
		setbuf(printTo, 0);
	} else {
		if (!printName || !*printName)
			return 0;
		if (access(printName, 0) == 0)
			how = runMenu(&fileExistsMenu);
		else
			how = OVERWRITE;
		if (how) {
			if (how == OVERWRITE)
				printTo = fopen(printName, "w");
			else
				printTo = fopen(printName, "a");
			if (printTo == 0) {
				showMessage(&errors[CANNOT_OPEN_FILE], printName);
				return 0;
			}
		} else
			return 0;
	}
	newLine();
	return 1;
}

static int near pascal print(int modules)
{
	time_t now;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else {
		time(&now);
		printedTime = ctime(&now);
		printedTime[24] = 0;		/* without the end of the line that ctime() writes */
		printFailed = 0;
		pageLine = MOST + 1;		/* more than any page has, so that a new one begins */
		if (modules)
			return chooseModuleList();
		if (openPrinter())
			printAll();
		return 1;
	}
	return 0;
}

int far printWindows(window *w)
{
	return print(0);
}

int far printAllModules(window *w)
{
	return print(1);
}

/* bug (read, not run): printName still has the name that is disposed of here. choosePrintToFile() and the dialog dispose of
   it once more, and the dialog shows it */
int far choosePrn(window *w)
{
	toPrinter = 1;
	dispose(printName);
	return 1;
}

int far choosePrintToFile(window *w)
{
	char *name;

	name = chooseFileName(&headings[PRINT_FILE_NAME], 0, 0, &typedFiles);
	if (name && *name) {
		toPrinter = 0;
		dispose(printName);
		printName = name;
		return 1;
	}
	return 0;
}

char * far columnsAsText(void)
{
	sprintf(scratch, "%2d", paperWidth);
	return scratch;
}

char * far pageLengthText(void)
{
	sprintf(scratch, "%2d", paperLength);
	return scratch;
}

char * far printerOrFileText(void)
{
	if (toPrinter)
		return "Printer";
	strcpy(scratch, printName);
	shortenText(scratch, 15);
	return scratch;
}

/* ---- the dialog */

#define ITEM_OK		9
extern dialogItem printOptionItems[];
dialog printDialog = { { 0, 0 }, { 45, 12 }, 1, 0, 0, ITEM_OK, "Printing options", printOptionItems };
dialogItem printOptionItems[] = {
	{ DI_INPUT, { 2, 0 }, { 29, 1 }, DF_STOP | DF_GROUP, "Width", 'W', INPUT_OF(0, PASTE_ANY), BY_VERSION(80, 83), HT_PRINT_WIDTH },
	{ DI_INPUT, { 2, 3 }, { 29, 1 }, DF_STOP | DF_GROUP, "Height", 'H', INPUT_OF(0, PASTE_ANY), BY_VERSION(81, 84), HT_PRINT_HEIGHT },
	{ DI_TEXT, { 1, 5 }, { 14, 2 }, BOX },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Printer", 'P', { 0, 0 }, BY_VERSION(78, 81), HT_PRINT_TO },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "File", 'F', { 0, 0 }, BY_VERSION(78, 81), HT_PRINT_TO },
	{ DI_INPUT, { 2, 9 }, { 29, 1 }, DF_STOP | DF_GROUP, "Destination File", 'D', INPUT_OF(0, PASTE_ANY), BY_VERSION(78, 436),
		BY_VERSION(HT_PRINT_TO, HT_PRINT_FILE_NAME) },
	{ DI_TEXT, { 17, 5 }, { 15, 2 }, BOX },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Graphics", 'G', { 0, 0 }, BY_VERSION(79, 82), HT_PRINT_GRAPHICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "ASCII", 'A', { 0, 0 }, BY_VERSION(79, 82), HT_PRINT_GRAPHICS },
	{ DI_BUTTON, { 35, 1 }, { 6, 0 }, DF_AT_START | DF_STOP | DF_GROUP | DF_DEFAULT, okText, BY_VERSION('k', 'K'), { 0, 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 35, 4 }, { 6, 0 }, DF_STOP | DF_GROUP | DF_CANCEL, cancelText, 0, { 0, 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 35, 6 }, { 6, 0 }, DF_STOP | DF_GROUP | DF_HELP, helpTitle, 0, { 0, 0 }, BY_VERSION(368, 375), HT_HELP },
	{ DI_END }
};
#define ITEM_WIDTH	0
#define ITEM_LENGTH	1
#define ITEM_PRINTER	3
#define ITEM_TO_FILE	4
#define ITEM_FILE	5
#define ITEM_GRAPHICS	7

#define LEAST_WIDTH	32
#define LEAST_LENGTH	8
#define HELP_WIDTH_RANGE	BY_VERSION(0, 407)	/* numbers of help texts */
#define HELP_LENGTH_RANGE	BY_VERSION(0, 408)

int far printingOptionsDialog(dialog *d, int item, int event, void *context, int key)
{
	int width, length;
	int printerChosen, graphics;
	char *text;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_GRAPHICS, 1 - printsGraphics);
		selectRadioButton(d, ITEM_PRINTER, 1 - toPrinter);
		setInputString(d, ITEM_FILE, printName ? printName : noText, toPrinter ? DF_HIDDEN : 0);
		enterNumber(d, ITEM_WIDTH, paperWidth);
		enterNumber(d, ITEM_LENGTH, paperLength);
		break;
	case DE_CHANGED:
		switch (item) {
		case ITEM_PRINTER:
			setItemOff(d, ITEM_FILE);
			break;
		case ITEM_TO_FILE:
			refreshItem(d, ITEM_FILE);
		}
		break;
	case DE_DONE:
		if (item == ITEM_OK) {
			width = inputNumber(d, ITEM_WIDTH);
			if (width < LEAST_WIDTH || width > MOST) {
				outOfRange(LEAST_WIDTH, MOST, HELP_WIDTH_RANGE);
				return ITEM_WIDTH + 1;
			}
			length = inputNumber(d, ITEM_LENGTH);
			if (length < LEAST_LENGTH || length > MOST) {
				outOfRange(LEAST_LENGTH, MOST, HELP_LENGTH_RANGE);
				return ITEM_LENGTH + 1;
			}
			graphics = 1 - whichIsOn(d, ITEM_GRAPHICS);
			if ((printerChosen = 1 - whichIsOn(d, ITEM_PRINTER)) == 0) {
				if ((text = itemText(d, ITEM_FILE)) != 0 && *text) {
					dispose(printName);
					printName = text;
				} else {
					dispose(text);
					showMessage(&errors[NO_FILE_NAME]);
					return ITEM_FILE + 1;
				}
			}
			paperWidth = width;
			paperLength = length;
			printsGraphics = graphics;
			toPrinter = printerChosen;
		}
		break;
	}
	return 0;
}

int far askPrinterOptions(window *w)
{
	return runDialogBox(&printDialog, (dialogHandler)printingOptionsDialog, 0);
}
