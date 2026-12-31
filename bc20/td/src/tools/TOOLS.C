/* target: seg021 */
/* tprof: seg043 */
/* tdw: seg004_0000 */
/* td286: seg017 */
/* td286 bc30: seg018 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg050 */
/* tdw bc30: seg005_0000 */
/* tprofw bc30: seg006_0000 */
/* td bc30: seg021 */
/* TOOLS.C: characters, services of DOS, the end of the program after an error, and what else has no better place */
#include <stdarg.h>
#include <dir.h>
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <process.h>
#if defined(BC30) && defined(TDW) && !defined(PROFILER)		/* match: before TOOLS.H, for the order of the variables */
#include "WINDOWS.H"
#include "WINDEBUG.H"
#endif
#include "MESSAGES.H"
#include "VIDEO.H"
#include "MOUSE.H"
#include "FILES.H"
#include "TASKS.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "LOGWIN.H"
#include "SYMLOAD.H"
#include "WINPROG.H"
#include "REMOTE.H"
#include "MSGWIN.H"
#include "HWBREAK.H"
#include "TOOLS.H"
#include "CONFIG.H"
#if defined(BC30) && !defined(INSTALLER)
#include "PROTECT.H"
#endif
#ifdef TDW
#include "WINSELF.H"
#endif
#if defined(PROFILER) && !defined(INSTALLER)
#include "TIMER.H"
#ifdef BC30
#include "AREALIST.H"
#endif
#endif

/* knows Windows programs, too: Turbo Profiler does from 3.0 on */
#if !defined(INSTALLER) && !defined(TD286)
#if !defined(PROFILER) || defined(BC30)
#define FOR_WINDOWS
#if defined(BC30) && !defined(TDW)
#define ASKS_WINDOWS			/* TD.EXE has the Windows of the other machine convert characters */
#include "NETBIOS.H"
#endif
#endif
#endif

#define ESC		27
#define DOS_PRINT	9		/* functions of DOS */
#define DOS_VERSION	0x30

/* ---- the library's; its own headers do not go with TD.H */
int far vprintf(char *format, va_list args);
/* the debugger has its own of this one (VECTORS.C) */
void far setvect(int number, void interrupt (far *handler)());

/* what the country's rules need. Its own table of DOS for capitals and for the alphabet is there from DOS 3.3 on */
#ifndef TDW
#if defined(BC30) && !defined(INSTALLER)
static char capitalsKnown = 0;		/* capitalOf[] is filled */
static char smallKnown = 0;		/* the same for smallOf[], which always is */
static char orderKnown = 0;		/* sortPlaceOf[] is filled */
/* the small letter of each character. Above 7Fh DOS has no table for them: the accented ones are those of code page 437, except that some
   have lost their accent, and signs that are no letters are not the same everywhere (inferred: a table made for a font of Windows) */
static unsigned char smallOf[256] = {
	0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x0F,
	0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x1A, 0x1B, 0x1C, 0x1D, 0x1E, 0x1F,
	0x20, 0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29, 0x2A, 0x2B, 0x2C, 0x2D, 0x2E, 0x2F,
	'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 0x3A, 0x3B, 0x3C, 0x3D, 0x3E, 0x3F,
	0x40, 'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o',
	'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z', 0x5B, 0x5C, 0x5D, 0x5E, 0x5F,
	0x60, 'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o',
	'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z', 0x7B, 0x7C, 0x7D, 0x7E, 0x7F,
	0x87, 0x81, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89, 0x8A, 0x8B, 0x8C, 0x8D, 0x84, 0x86,
	0x82, 0x91, 0x91, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x94, 0x81, 0x9B, 0x9C, 0x9D, 'p', 'f',
	0xA0, 0xA1, 0xA2, 0xA3, 0xA4, 0xA4, 0xA6, 0xA7, 0xA8, 0x5F, 0xAA, 0xAB, 0xAC, 0xAD, 0xAE, 0xAF,
	0x5F, 0x5F, 0x5F, 0xDD, 0xDD, 0xDD, 0xDD, 0x2B, 0x2B, 0xDD, 0xDD, 0x2B, 0x2B, 0x2B, 0x2B, 0x2B,
	0x2B, 0x2D, 0x2D, 0x2B, 0x2D, 0x2B, 0xDD, 0xDD, 0x2B, 0x2B, 0x2D, 0x2D, 0xDD, 0x2D, 0x2B, 0x2D,
	0x2D, 0x2D, 0x2D, 0x2B, 0x2B, 0x2B, 0x2B, 0x2B, 0x2B, 0x2B, 0x2B, 0x5F, 0x5F, 0xDD, 0x5F, 0x5F,
	0x5F, 0xE1, 0x5F, 0x14, 0x5F, 0x5F, 0xE6, 0x5F, 0x5F, 0x5F, 0x5F, 0x5F, 0x5F, 0x5F, 0x5F, 0x5F,
	0x5F, 0xF1, 0x5F, 0x5F, 0x5F, 0x5F, 0x5F, 0x5F, 0xF8, 0xFA, 0xFA, 0x5F, 'n', 0xFD, 0x22, 0x5F
};
#ifdef ASKS_WINDOWS
static char oemKnown = 0;		/* oemOf[] is filled */
static char ansiKnown = 0;		/* ansiOf[] is filled */
#endif
#endif
#endif

/* ---- the settings that TDINST changes in TD.EXE itself; it finds them by the mark. CONFIG.H tells more.
   They are of this source, because diskErrors[] follows them at an odd address */
#if defined(INSTALLER) && !defined(TDWINST)
char tdwSettingsMark[] = { 1, 2, 'c', 'w', '&', 'r', 'w', 4, 1, 0 };	/* of TDW.EXE; TDINST -w puts it into settingsMark */
#endif
#if defined(TDW) || defined(TDWINST)
char settingsMark[] = { 1, 2, 'c', 'w', '&', 'r', 'w', 4, 1, 0 };
#else
char settingsMark[] = { 1, 2, 'c', 'w', '&', 'r', 'w', 3, 1, 0 };
#endif

/* the general options (generalOptions) */
unsigned char desktopCharacter = 0xB0;
char interruptKey = 0x46;		/* scan code: Break */
char ctrlShortcuts = 1;			/* Ctrl and a letter choose from the local menu */
char useEms = 1;
char soundOn = 0;
char waitAfterMessage = 0;
unsigned char nameCase = 0;		/* CASE_EXACT */
unsigned char historyLength = 10;
unsigned char allowSnow = 0;
unsigned char tiled = 0;
unsigned char watchLines = 6;
unsigned char logLength = 50;
unsigned shellSwapSize = 0x2000;
unsigned char chosenMode = 0;		/* find it out */
char interruptShifts = 4;		/* Ctrl */
unsigned char noNmi = 1;
#ifdef BC30
char internationalSupport = 0;
#else
char unusedOption1 = 0;
#endif

/* the options of the command line (switchOptions) */
char displayMode = DISPLAY_SWAP;
unsigned char startAtEntry = 0;
#ifdef TDW
unsigned char saveGraphics = 1;
#else
unsigned char saveGraphics = 0;
#endif
unsigned char allowPspSwitch = 1;
unsigned char fewLines = 0;
#if defined(BC30) && !defined(TD286)
unsigned char useRemote = 0;
#else
char useRemote = 0;
#endif
unsigned char remoteSpeed = 3;
unsigned char remotePort = 0;
char ignoreCase = 0;
char useMouse = 1;
unsigned char symbolMemory = 0;
#ifdef TDW
unsigned char windowsProgram = 1;
#else
unsigned char windowsProgram = 0;
#endif
char unusedOption2 = 0;
char allowKeyLog = 0;

/* the display options (displayOptions) */
#ifdef PROFILER
unsigned char collectingOff = 0;
unsigned char tabSize = 8;
char screenSwapping = SWAP_ALWAYS;
unsigned char manyLines = 0;
unsigned char profileMode = MODE_ACTIVE;
int ticksPerSecond = 100;
#ifdef BC30
char unusedOption3 = 0;
#else
char unusedOption3[2] = { 0 };
#endif
unsigned char printsGraphics = 0;

unsigned nameWidth = 16;		/* columns for the name of an area */
#else
char chosenLanguage = 0;		/* that of the module */
unsigned char tabSize = 8;
char screenSwapping = SWAP_SMART;
unsigned char manyLines = 0;
unsigned char integerFormat = 2;	/* both */
char unusedOption3 = 0;
#ifdef BC30
int usualLength = 5;
unsigned char realDigits = 6;
#else
unsigned char usualLength = 5;
unsigned char realDigits = 6;
char unusedOption4 = 0;
#endif

int recordAll = 0;			/* the history: "Full history" */
#endif
#ifdef BC30
char localName[NETWORK_NAME + 1] = "LOCAL";	/* for the remote link over a network */
char remoteName[NETWORK_NAME + 1] = "REMOTE";
#ifndef PROFILER
char owlMessages = 0;			/* "OWL window messages" */
#endif
#else
int unusedHistory[30] = { 0 };
#endif

/* the colours: for monochrome, for black and white, for colours; one set for each kind of window, and one for menus */
palette palettes[3] = {
	{
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#ifdef BC30
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#else
		{ 0x07, 0x70, 0x07, 0x07, 0x0F, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#endif
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x01, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x01, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x01 }
	},
	{
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#ifdef BC30
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#else
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x70, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#endif
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#ifdef BC30
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x07, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x01 }
#else
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x70, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x01 }
#endif
	},
	{
		{ 0x0F, 0x01, 0x02, 0x07, 0, 0x07, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x08, 0x0E, 0x01, 0x0E, 0x0F, 0x70, 0x20, 0x10, 0x30, 0x20, 0x40, 0, 0x0A, 0x0B, 0x0B, 0x02, 0, 0 },
		{ 0x0F, 0x0F, 0x0E, 0x07, 0, 0x03, 0x04, 0x0F, 0x10, 0x70, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x01, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x01, 0x04, 0x0F, 0x30, 0x10, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x08, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x08, 0, 0x01, 0x04, 0x0F, 0x70, 0x20, 0x10, 0x30, 0x20, 0x40, 0, 0x0A, 0x0B, 0x0B, 0x02, 0, 0 }
	}
};

/* the directories and the editor. The second byte is 1, which nothing explains */
char sourcePath[81] = { 0, 1 };
char unusedOption5[2] = { 0 };
char searchDirectory[82] = { 0, 1 };
char editor[82] = { 0, 1 };

/* the keys of all macros together, each macro with a 0 behind it (KEYS.C) */
int macroKeys[256] = { 0, 1 };

static char *diskErrors[] = {
	"Disk error on drive %c - Retry? (Y/N)",
	"Device error - Retry? (Y/N)"
};
static windowType errorWindow = { 0, SET_DIALOG, WB_SINGLE };
#ifndef TDW
char runOption[] = "/c ";		/* COMMAND.COM is to run one command */
int numberedCallInt = 0x18;		/* the interrupt that numberedCall() serves */
#endif

#if !defined(INSTALLER) && !defined(TDW) && !defined(TD286)
/* where DOS keeps the segment of the first memory block: the offset in its data, for each version */
static struct dosVersion {
	unsigned version;		/* the major one is in the low byte */
	unsigned firstBlock;
} dosVersions[] = {
	{ 0x0002, 0x10C }, { 0x0B02, 0xEC }, { 0x0A02, 0xF8 },
	{ 0x0003, 0x12A }, { 0x0A03, 0x24 }, { 0x1403, 0x24 }, { 0x1E03, 0x24 }, { 0x1F03, 0x24 },
	{ 0x0004, 0x24 },
#ifdef BC30
	{ 0x0005, 0x24 },
#endif
	{ 0 }
};
#endif
#ifdef FOR_WINDOWS
static list *dlls = 0;			/* names: see rememberDlls() */
static char *line = 0;			/* a line of remoteConsole(), and where it ends */
static char *lineEnd = 0;
#endif

#ifndef TDW
/* a block of DOS's memory */
struct block {
	char mark;			/* 'M', and 'Z' for the last one */
	unsigned owner;			/* a PSP */
	unsigned size;			/* in paragraphs, without this one */
	char unused[11];
};
#define DOS_OWNS	8		/* as owner: DOS itself */
#endif

/* match: the compiler of 2.0 puts these in the order of a sum over their names, that of 3.0 in the reverse of the order here */
#ifdef TD286				/* another sum there */
#define sizeOfElement	oneSize
#define compareElements	orderItems
#define oldCall		oldInterrupt
#endif
char errorBoxRuns;			/* askRetry() runs */
colourSet *colourSets;
#if defined(TDW) || defined(BC30)
colourSet *secondColours;
#endif
#if !defined(TD286) && !(defined(TDW) && defined(PROFILER))	/* there DLLS.C has it */
char ctrlBreakHit;
#endif
#ifndef TDW
#if defined(BC30) && !defined(INSTALLER)
unsigned char capitalOf[256];
unsigned char sortPlaceOf[256];
#ifndef TD286
static struct {				/* what DOS tells about a table of the country */
	char kind;			/* the number that was asked for */
	char far *table;		/* a word with its length comes first */
} countryTable;
#endif
#ifdef ASKS_WINDOWS
static unsigned char oemOf[256];	/* each character of Windows in the character set of DOS */
static unsigned char ansiOf[256];	/* and the reverse */
#endif
#endif
#endif
#ifndef TDW
static void interrupt (far *oldCall)();	/* the handler of numberedCallInt before useNumberedCalls() */
char hasNumberedCalls;			/* start-up code has a table for numberedCall() */
#endif
static unsigned sizeOfElement;		/* for quickSort() */
static int (far *compareElements)(void *a, void *b);
#ifdef FOR_WINDOWS
static char isKnown;			/* for compareSegment() */
#endif

/* ---- files, and the end of the debugger */

/* date and time of a file, as DOS has them */
long far pascal fileTime(char *name)
{
	long time;
	int file;

	file = open(name, O_RDONLY);
	getftime(file, (struct ftime *)&time);
	close(file);
	return time;
}

/* copy N characters with blanks for zeros, and end them with a 0 */
void far pascal printable(char *to, char *from, int n)
{
	while (n--) {
		*to = *from ? *from : ' ';
		to++;
		from++;
	}
	*to = 0;
}

/* the screens and the interrupts are again as the debugger has found them */
void far restoreScreens(void)
{
	freeScreens();
#if defined(PROFILER) && !defined(INSTALLER)
	useTimerForBios();
#endif
	dropPalettes();
#if !defined(TDW) && !defined(TD286)
	restoreStartVectors();
#endif
}

/* undo all that the debugger has done to the computer */
void far cleanUp(void)
{
#ifndef INSTALLER
#ifndef PROFILER
	dropProgram();
#endif
	forgetSymbols();
	forgetLastFound();
	unloadProgram();
	closeFiles();
#ifndef PROFILER
	closeLog();
#if !defined(TDW) && !defined(TD286)
	restoreEmulatorVectors();
#endif
#endif
	freeSymbolsEms();
#ifndef PROFILER
	freeHistoryEms();
#endif
	freeSavedAreasEms();
#ifndef PROFILER
	closeDriver();
	closeKeyLog();
#endif
#if !defined(TDW) && !(defined(TD286) && defined(BC30))
	if (linkOpen) {
		breakSession();
#ifdef ASKS_WINDOWS
		if (netOpen) {
			endSession();
			deleteName(localName);
		}
#endif
		closeLink();
	}
#endif
#endif
	restoreStartMouse();
#ifndef BC30
	showState();
#endif
	if (!programShown) {
#ifdef BC30
		showState();
#endif
#ifdef TDW
		if (displayMode == DISPLAY_TWO) {
			hidePointer();
			clearOwnScreen();
		}
		showProgramScreen();
		programShown = 1;
#else
		clearOwnScreen();
		moveCursor(&origin);
		showStartScreen();
#endif
	}
	restoreScreens();
#if !defined(INSTALLER) && !(defined(TDW) && defined(BC30))
	allowNmi();
#endif
}

/* end the program with a message */
void far fatal(char *format, ...)
{
	va_list args;
#ifdef TDW
	char text[128];
#endif

	cleanUp();
	args = _va_ptr;
#ifdef TDW
	vsprintf(text, format, args);
	leaveWindows();
	warnInWindow(text);
#else
	vprintf(format, args);
#endif
#ifdef INSTALLER
	exit(1);
#else
#if !defined(TDW) && !defined(TD286)
	__OvrExit();
#endif
	quit(1);
#endif
}

int far pascal isLetter(char c)
{
	return c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z';
}

int far pascal isDigit(char c)
{
	return c >= '0' && c <= '9';
}

/* wait for y (1), n (0) or Esc (-1) */
int far askYesOrNo(void)
{
#if !defined(PROFILER) && !defined(INSTALLER)
	char hooked;
#endif
	int answer = 0, key;

#if !defined(PROFILER) && !defined(INSTALLER)
	hooked = hookKeyboard;
	hookKeyboard = 0;
#endif
	for (;;) {
#ifdef BC30
		do
			;
		while (biosKey(KEY_WAITS) == 0);
#else
		while (biosKey(KEY_WAITS) == 0)
			;
#endif
		if ((key = (char)biosKey(0)) == ESC) {
			answer = -1;
			break;
		}
		if (key == 'y' || key == 'Y') {
			answer = 1;
			break;
		}
		if (key == 'n' || key == 'N') {
			answer = 0;
			break;
		}
	}
#if !defined(PROFILER) && !defined(INSTALLER)
	hookKeyboard = hooked;
#endif
	return answer;
}

/* DOS's critical error. AX is the one of INT 24h: the drive in AL, and AH's top bit when it is not a disk.
   Comes back with 1 to try again; otherwise the DOS call fails */
int far askRetry(int ax)
{
	int answer;
	int device = 0;

	errorBoxRuns = 1;
	if (ax < 0)
		device = 1;
	if (programShown) {
		char text[82];

		sprintf(text, diskErrors[device], ax + 'A' & 0xFF);
		strcat(text, "$");
		bdosptr(DOS_PRINT, text, 0);
		answer = askYesOrNo();
		bdosptr(DOS_PRINT, "\r\n$", 0);
	} else {
		rectangle box;
		place at;
		window *w;

		sprintf(scratch, diskErrors[device], ax + 'A' & 0xFF);
		getPlace(&at);
		answer = 0;
		FIRST(&box) = WHOLE(origin);
		box.right = strlen(scratch) + 5;
		box.bottom = 4;
		FIRST(&box) += WHOLE(at) + CELL(1, 1);
		LAST(&box) += WHOLE(at) + CELL(1, 1);
		if ((w = buildWindow(&box, &errorWindow)) != 0) {
			place where;

			where.column = 2;
			where.row = 1;
			putText(w, &where, scratch);
			showWindow(w);
			answer = askYesOrNo() ? 1 : 2;
			disposeWindow(w);
		}
	}
	errorBoxRuns = 0;
	if (answer != 1)
		failDosCall(2);
	return 1;
}

/* INT 1Bh, Ctrl-Break */
void interrupt breakHandler(void)
{
	ctrlBreakHit = 1;
#ifdef BC30
	*(char far *)MK_FP(0, 0x471) &= 0x7F;
#else
#ifdef TD286
	*(char far *)MK_FP(0, 0x471) &= 0x7F;		/* bug (read, not run): in protected mode 0 is no segment, and no selector either */
#else
	pokeb(0, 0x471, peekb(0, 0x471) & 0x7F);
#endif
#endif
}

/* for ctrlbrk(): INT 23h goes on with the program */
int far keepRunning(void)
{
	return 1;
}

#ifndef TDW
/* COMMAND.COM, for one command or, with 0, until EXIT; -1 when it cannot be started */
int far runShell(char *command)
{
	char *shell;

	if (monitorRuns) {
		_BX = MONITOR_SHELL;
		_DX = (unsigned)command;
		geninterrupt(MONITOR);
	} else {
		if ((shell = getenv("COMSPEC")) != 0) {
			char *option;

			if (command == 0)
				option = 0;
			else
				option = runOption;
			return spawnl(P_WAIT, shell, shell, option, command, 0);
		}
		return -1;
	}
}

/* INT 18h, n: a far call to routine n of a table that lies before CS:3F8h in the start-up module. In this TD.EXE the place
   is full of NOPs, so hasNumberedCalls stays 0 (STARTUP.C looks) and these two do nothing */
void far useNumberedCalls(void)
{
	if (hasNumberedCalls) {
		oldCall = vectorOf(numberedCallInt);
		setvect(numberedCallInt, (void interrupt (*)())numberedCall);
	}
}

void far dropNumberedCalls(void)
{
	if (hasNumberedCalls)
		setvect(numberedCallInt, oldCall);
}
#endif

void far pascal setSearchDirectory(char *name)
{
	dropBackslash(name);
	strcpy(searchDirectory, name);
}

#if !defined(INSTALLER) && !defined(TDW) && !defined(TD286)
/* where this version of DOS keeps the segment of its first memory block; 0 when that is not known */
static unsigned near firstBlockAt(void)
{
	unsigned version;
	struct dosVersion *v;

	version = bdos(DOS_VERSION, 0, 0);
	for (v = dosVersions; v->version; v++)
		if (v->version == version)
			return v->firstBlock;
	return 0;
}

static void near pascal readBlockHead(struct block *to, unsigned segment)
{
	address from;

	from.segment = segment;
	from.offset = 0;
	readBlock(to, &from, sizeof *to);
}

/* free the memory that the program has left behind: DOS's list of blocks is read from its start */
void far freeLostMemory(void)
{
	unsigned first;
#ifdef BC30
	struct block b;
	int afterOurs;
	unsigned at;
#else
	unsigned at;
	struct block b;
	int afterOurs;
#endif
	unsigned segment;

	at = firstBlockAt();
	if (!linkOpen && at != 0) {
		first = segment = wordAt(wordAt(0, 0xC3), at);
		readBlockHead(&b, segment);
		if (b.mark != 'M' || b.owner != DOS_OWNS)
			return;
again:
		afterOurs = 0;
		for (;;) {
			if (b.mark != 'M' && b.mark != 'Z')
				return;
			if (b.owner) {
				if (b.owner == ourPsp)
					afterOurs = 1;
				else if (afterOurs || monitorRuns) {
					if (b.owner == programPsp || b.owner == pspNow) {
						if (freemem(segment + 1) == -1)
							return;
						readBlockHead(&b, segment = first);
						goto again;
					}
				}
			}
#ifdef BC30
			if (b.mark != 'Z')
				readBlockHead(&b, segment += b.size + 1);
			else
				return;
#else
			if (b.mark == 'Z')
				return;
			readBlockHead(&b, segment += b.size + 1);
#endif
		}
	}
}

#endif
int far pascal isHexValue(char c)
{
	return c >= 0 && c <= 15;
}

/* the value of a hexadecimal digit, or -1 */
int far pascal hexValue(char c)
{
	if (c >= '0' && c <= '9')
		c -= '0';
	else if (c >= 'a' && c <= 'f')
		c -= 'a' - 10;
	else if (c >= 'A' && c <= 'F')
		c -= 'A' - 10;
	else
		c = -1;
	return c;
}

int far upperCase(int c)
{
	return c >= 'a' && c <= 'z' ? c - ('a' - 'A') : c;
}

/* ---- the sort of Borland's library (QSORT.C), with other names */

static void far pascal exchange(char *a, char *b)
{
	int n;
	int c;

	for (n = sizeOfElement; n > 0; n--, a++, b++) {
		c = *a;
		*a = *b;
		*b = c;
	}
}

static void near pascal sortPart(char *first, unsigned n)
{
	char *left;
	char *right;
	unsigned below;

again:
#ifdef BC30
	if (n <= 2) {
#else
	if (n < 2) {
#endif
		if (n == 2) {			/* never before 3.0: two elements went the long way, which sorts them as well */
			if (compareElements(first, right = first + sizeOfElement) > 0)
				exchange(first, right);
		}
		return;
	}
	right = (n - 1) * sizeOfElement + first;
	left = (n >> 1) * sizeOfElement + first;
	if (compareElements(left, right) > 0)
		exchange(left, right);
	if (compareElements(left, first) > 0)
		exchange(left, first);
	else if (compareElements(first, right) > 0)
		exchange(first, right);
	if (n == 3) {
		exchange(first, left);
		return;
	}
	left = first + sizeOfElement;
	do {
		while (compareElements(left, first) < 0)
			if (left < right)
				left += sizeOfElement;
			else
				goto stop;
		while (left < right)
			if (compareElements(first, right) <= 0)
				right -= sizeOfElement;
			else {
				exchange(left, right);
				left += sizeOfElement;
				right -= sizeOfElement;
				break;
			}
	} while (left < right);
stop:
	if (compareElements(left, first) < 0)
		exchange(left, first);
	below = (left - first) / sizeOfElement;
	if ((n -= below) != 0)
		sortPart(left, n);
	n = below;
	goto again;
}

void far pascal quickSort(void *array, int count, int size, int (far *compare)(void *a, void *b))
{
	if ((sizeOfElement = size) != 0) {
		compareElements = compare;
		sortPart(array, count);
	}
}

#ifndef INSTALLER
#if defined(FOR_WINDOWS) || defined(BC30)
/* ---- Windows programs: for TD.EXE they run on the other machine under WREMOTE, for TDW.EXE in the same Windows */

#ifndef TDW
/* the same as isWindows(), but says so when it is not */
int far debugsWindows(void)
{
	if (windowsProgram && linkOpen)
		return 1;
	showMessage(&messages[NO_WINDOWS_PROGRAM]);
	return 0;
}
#endif
#endif
#endif
#ifdef FOR_WINDOWS

/* the place that a module had in rememberDlls(), or 0 */
int far dllNumber(char *name)
{
	int i;

	name = nameIn(name);
	for (i = 1; listCount(dlls) >= i; i++)
		if (stricmp(name, listItem(dlls, i)) == 0)
			return i;
	return 0;
}

/* before the program is loaded again: keep the names of its modules, and have the breakpoints, or Turbo Profiler's areas, name segments
   by number */
void far rememberDlls(void)
{
	char *name;
	int i;

	if (isWindows()) {
		dlls = newList(0);
		for (i = 1; (name = dllName(i)) != 0; i++)
			addItem(dlls, copyText(nameIn(name)));
#ifdef PROFILER
		forEachSegment(areasMoved, 0);
#else
		forEachSegment(breakpointsMoved, 0);
		forEachSegment(messageBreaksMoved, 0);
#endif
	}
}

/* and back after that */
void far forgetDlls(void)
{
	if (isWindows()) {
#ifdef PROFILER
		forEachSegment(areasMoved, 1);
#else
		forEachSegment(breakpointsMoved, 1);
		forEachSegment(messageBreaksMoved, 1);
#endif
		disposeListAndItems(dlls);
		dlls = 0;
	}
}

int far isWindows(void)
{
#ifdef TDW
	return 1;
#else
	return windowsProgram && linkOpen;
#endif
}

/* for forEachSegment() */
void far compareSegment(int segment, int number, int wanted)
{
	if (segment == wanted)
		isKnown++;
}

/* does the segment belong to the Windows program, to one of the modules that forEachSegment() visits, and not to Windows? */
int far isLoadedSegment(int segment)
{
	isKnown = 0;
	forEachSegment(compareSegment, segment);
	return isKnown;
}

/* may the program go on, or be loaded anew or left for another? Asks when Ctrl-Alt-Sysreq has stopped it outside its own
   segments, somewhere within Windows */
int far mayLeaveWindows(void)
{
#ifdef BC30
	return !isWindows() || !stoppedBySysreq || isLoadedSegment(programCs) && stoppedBySysreq != 2
	    || askQuestion(&messages[SYSREQ_DANGER]);
#else
	return !isWindows() || !stoppedBySysreq || isLoadedSegment(programCs) || askQuestion(&messages[SYSREQ_DANGER]);
#endif
}

/* what remoteConsole() has gathered goes to the Log window as one line. Turbo Profiler has no such window and forgets it */
static void near logLine(void)
{
	if (lineEnd > line) {
		*lineEnd = 0;
#ifndef PROFILER
		reportLog(line);
		showNewestLine();
		redrawOrShow();
#endif
		lineEnd = line;
	}
}

#define LINE	80

/* what the Windows program sends to the console: 0 a text, which goes to the log line by line (TD.EXE has it in the reply,
   TDW.EXE at eventSegment:eventOffset); 1 a key is wanted, and is the result.
   bug (read, not run): with 0 the result is not set.
   bug (read, not run): Turbo Profiler does not copy the text, and goes through what happens to be in text[].
   bug (read, not run): in TDW.EXE of 2.0 a text of 80 characters or more overruns text[]: farStrcpy() copies up to the 0 */
int far remoteConsole(int what)
{
#if defined(TDW) && defined(BC30)
	int key;
	char c;
	char far *from;
	char text[80];
	char *p;
	int length;
#else
	char text[80];
	char *p;
	int key;
	char c;
#endif

	switch (what) {
	case 0:
#ifdef TDW
#ifdef BC30
		from = MK_FP(eventSegment, eventOffset);
		length = smaller(farStrlen(from), sizeof(text) - 1);
		farMemmove(text, from, length);
		text[length] = 0;
#else
		farStrcpy(text, MK_FP(eventSegment, eventOffset));
#endif
#else
#ifndef PROFILER
		strcpy(text, reply.data + 14);
#endif
#endif
		if (line == 0)
			line = lineEnd = newZeroed(LINE);
		for (p = text; (c = *p) != 0; p++)
#ifdef BC30
		{
			if (c == '\r' || line + LINE - 1 <= lineEnd)
				logLine();
			if (c >= ' ')
				*lineEnd++ = c;
		}
#else
			if (c == '\r')
				logLine();
			else if (c >= ' ' && line + LINE - 1 > lineEnd)
				*lineEnd++ = c;
#endif
		break;
	case 1:
		logLine();
#ifdef TDW
		comeFromProgram();
		takeScreenBack();
#endif
#ifndef PROFILER
		showNewestLine();
#endif
		redrawOrShow();
		key = biosKey(0);
#ifdef TDW
		giveScreen();
		goToProgram();
#endif
		break;
	}
	return key;
}
#endif
#ifndef TDW
#if defined(BC30) && !defined(INSTALLER)

/* ---- texts by the rules of the country, as functions of Windows do it. -1 is their answer, too */

#ifdef ASKS_WINDOWS
/* gets a table of 256 bytes from the other machine, in two halves */
#define HALF_TABLE	128
#define fetchTable(what, to) \
	send.length = 2; \
	send.data[0] = what; \
	send.data[1] = 1; \
	transmitWholePacket(); \
	waitReplyInOneSecond(); \
	movmem(reply.data, to, HALF_TABLE); \
	send.length = 2; \
	send.data[0] = what; \
	send.data[1] = 2; \
	transmitWholePacket(); \
	waitReplyInOneSecond(); \
	movmem(reply.data, to + HALF_TABLE, HALF_TABLE)
#endif

int far pascal ansiToOem(char *from, char *to)
{
#ifdef ASKS_WINDOWS
	if (internationalSupport && isWindows()) {
		if (!oemKnown) {
			fetchTable(R_OEM_TABLE, oemOf);
			oemKnown = 1;
		}
		while (*from) {
			*to = oemOf[(unsigned char)*from];
			from++;
			to++;
		}
		*to = 0;
	} else
#endif
	if (to != from)
		strcpy(to, from);
	return -1;
}

int far pascal oemToAnsi(char *from, char *to)
{
#ifdef ASKS_WINDOWS
	if (internationalSupport && isWindows()) {
		if (!ansiKnown) {
			fetchTable(R_ANSI_TABLE, ansiOf);
			ansiKnown = 1;
		}
		while (*from) {
			*to = ansiOf[(unsigned char)*from];
			from++;
			to++;
		}
		*to = 0;
	} else
#endif
	if (to != from)
		strcpy(to, from);
	return -1;
}

#define HAS_TABLES	(_osmajor >= 4 || _osmajor == 3 && _osminor >= 3)	/* DOS can tell them */
#ifndef TD286
#define DOS_COUNTRY_TABLE	0x6500	/* and the number of the table */
#define CAPITAL_TABLE	4		/* the one for names of files; it has the characters from 80h on */
#define SORT_TABLE	6
/* gets the address of a table for the country and the code page of now */
#define askForTable(number) \
	_ES = _DS; \
	_AX = DOS_COUNTRY_TABLE + number; \
	_BX = -1; \
	_CX = sizeof countryTable; \
	_DX = -1; \
	_DI = (unsigned)&countryTable; \
	geninterrupt(0x21)
#endif

/* make capitals of the text S; and S */
char far * far pascal ansiUpper(char *s)
{
	int i;
	unsigned char *p;

	if (internationalSupport) {
		if (!capitalsKnown) {
#ifdef ASKS_WINDOWS
			if (isWindows()) {
				fetchTable(R_CAPITAL_TABLE, capitalOf);
			} else
#endif
			if (HAS_TABLES) {
				for (i = 0; i < 128; i++)
					if (i >= 'a' && i <= 'z')
						capitalOf[i] = i + 'A' - 'a';
					else
						capitalOf[i] = i;
#ifdef TD286
				fillCapitalTable();
#else
				askForTable(CAPITAL_TABLE);
				_fmemcpy(capitalOf + 128, countryTable.table + 2, 128);
#endif
			} else
				for (i = 0; i < 256; i++)
					if (i >= 'a' && i <= 'z')
						capitalOf[i] = i + 'A' - 'a';
					else
						capitalOf[i] = i;
			capitalsKnown = 1;
		}
		for (p = s; *p; p++)
			*p = capitalOf[*p];
	} else
		toCapitals(s);
	return s;
}

char far * far pascal ansiLower(char *s)
{
	unsigned char *p;

	if (internationalSupport) {
		if (!smallKnown) {
#ifdef ASKS_WINDOWS
			if (isWindows()) {
				fetchTable(R_SMALL_TABLE, smallOf);
			}
#endif
			smallKnown = 1;
		}
		for (p = s; *p; p++)
			*p = smallOf[*p];
	} else
		lowerCase(s);
	return s;
}

/* compare as strcmp(), but by the country's alphabet; where two characters have one place in it, their numbers decide */
int far pascal compareTexts(char *a, char *b)
{
	char first[82];
	char second[82];
	unsigned char x;
	unsigned char y;
	char none[2];
	int i;
	unsigned char *p;
	unsigned char *q;

	strcpy(first, a);
	strcpy(second, b);
	if (internationalSupport) {
#ifdef ASKS_WINDOWS
		if (isWindows()) {
			/* bug (read, not run): with 13 characters or more the second text covers the end of the first */
			send.length = 1 + 2 * COMPARED;
			send.data[0] = R_COMPARE;
			strcpy(send.data + 1, first);
			strcpy(send.data + 1 + COMPARED, second);
			transmitWholePacket();
			waitReplyInOneSecond();
			return *(int *)reply.data;
		}
#endif
		if (!capitalsKnown) {
			none[0] = 0;
			ansiUpper(none);		/* fills its table */
		}
		if (!orderKnown) {
			if (HAS_TABLES) {
#ifdef TD286
				fillSortOrder();
#else
				askForTable(SORT_TABLE);
				_fmemcpy(sortPlaceOf, countryTable.table + 2, 256);
#endif
			} else
				for (i = 0; i < 256; i++)
					sortPlaceOf[i] = i;
			orderKnown = 1;
		}
		p = first;
		q = second;
		do {
			x = *p++;
			y = *q++;
			if (!x && y || sortPlaceOf[x] < sortPlaceOf[y] || sortPlaceOf[x] == sortPlaceOf[y] && x < y)
				return -1;
			if (x && !y || sortPlaceOf[x] > sortPlaceOf[y] || sortPlaceOf[x] == sortPlaceOf[y] && x > y)
				return 1;
		} while (x || y);
		return 0;
	}
	return strcmp(first, second);
}
#endif
#endif
#if defined(TDW) && defined(BC30)

/* ---- texts by the rules of the country: Windows knows them */

/* the names of these two are the wrong way round (read, not run): Windows' function that the first one calls is OemToAnsi(), and the
   callers want just that: they give it names of files as DOS has them */
int far pascal ansiToOem(char *from, char *to)
{
	if (internationalSupport && isWindows())
		return OemToAnsi(from, to);
	if (to != from)
		strcpy(to, from);
	return -1;
}

int far pascal oemToAnsi(char *from, char *to)
{
	if (internationalSupport && isWindows())
		return AnsiToOem(from, to);
	if (to != from)
		strcpy(to, from);
	return -1;
}

/* make capitals of the text S; and S */
char far * far pascal ansiUpper(char *s)
{
	if (internationalSupport)
		return AnsiUpper(s);
	toCapitals(s);
	return s;
}

char far * far pascal ansiLower(char *s)
{
	if (internationalSupport)
		return AnsiLower(s);
	lowerCase(s);
	return s;
}

/* compare as strcmp(), but by the country's alphabet */
int far pascal compareTexts(char *a, char *b)
{
	char first[82];
	char second[82];

	strcpy(first, a);
	strcpy(second, b);
	if (internationalSupport)
		return lstrcmp(first, second);
	return strcmp(first, second);
}
#endif
