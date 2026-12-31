/* target: ovr163 */
/* tdw: seg016_0C2C */
/* td286: seg049 */
/* td286 bc30: seg051 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg017_0DAE */
/* td bc30: ovr170 */
/* GETINFO.C: "Get info", for a program of DOS and for one of Windows, "About", and "Change dir" */
#include <dir.h>
#include "ASK.H"
#include "HINTTEXT.H"
#include "FILES.H"
#include "RUN.H"
#include "HWBREAK.H"
#include "SYMBOLS.H"
#include "REMOTE.H"
#include "CONFIG.H"
#include "TEXTS.H"
#ifdef TDW
#include "WINSELF.H"
#endif
#include "HINTTEXT.H"

/* ---- "Get info". Both dialogs have the same width, which is that of the text for the program's state */

static char windowsClock;		/* what formatTime() gave when the line with the time was made; or CLOCK_NEW */
#ifndef TDW				/* there every program is one of Windows */
char clockShown;			/* the same in the other dialog */
#endif
#define CLOCK_NEW	(-1)

#define ITEM_PROGRAM	1		/* the same in both */
#define ITEM_STATE	3
#define LEAST_WIDTH	40
#define MOST_WIDTH	65
#define HELP_GET_INFO	BY_VERSION(382, 393)		/* number of a help text */
#define TITLES_WIDTH	12		/* what is not free for the program's name */

#ifndef TDW
extern dialogItem systemLines[];
dialog systemDialog = { { 0, 2 }, { 0, 20 }, 1, 0, 0, 22, "System information", systemLines };
dialogItem systemLines[] = {
	{ DI_LINE, { 1, 0 }, { 0, 0 }, INFO_LINE, "Program:" },
	{ DI_LINE, { 10, 0 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 1 }, { 0, 0 }, INFO_LINE, "Status :" },
	{ DI_LINE, { 10, 1 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 3 }, { 0, 0 }, INFO_LINE, "\xC4\xC4\xC4\xC4 Memory \xC4\xC4\xC4\xC4" },
	{ DI_LINE, { 1, 4 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 5 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 6 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 7 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 8 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 21, 3 }, { 0, 0 }, INFO_LINE, "\xC4\xC4\xC4\xC4\xC4\xC4\xC4 EMS \xC4\xC4\xC4\xC4\xC4\xC4" },
	{ DI_LINE, { 21, 4 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 21, 5 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 21, 6 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 21, 7 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 10 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 11 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 12 }, { 0, 0 }, INFO_LINE, "DOS version    : " },
	{ DI_LINE, { 18, 12 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 13 }, { 0, 0 }, INFO_LINE, "Breakpoints    : " },
	{ DI_LINE, { 18, 13 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 14 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_BUTTON, { 2, 16 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 16, 16 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, HELP_GET_INFO, HT_HELP },
	{ DI_END }
};
#define ITEM_MEMORY	5		/* five lines */
#define ITEM_EMS_TITLE	10
#define ITEM_EMS	11		/* four lines */
#define ITEM_INTERRUPTS	15		/* two lines */
#define ITEM_VERSION	18
#define ITEM_BREAKPOINTS 20
#define ITEM_TIME	21

/* the handler of the dialog for a program of DOS. The numbers are those of the moment when it opens; only the time goes on:
   formatTime() gives 1 and 0 in turn, and when its answer is another one, the line is written again */
int far infoAnswer(dialog *d, int item, int event)
{
	memoryInfo info;
	int width;
	char text[122];
	char *p;

	switch (event) {
		int n;		/* match: declared here it lies last on the stack, where TD286.EXE has it */

	case DE_PREPARE:
		clockShown = CLOCK_NEW;
#ifdef TD286
		getMemoryInfo(&info);
#else
		if (linkOpen)
			readMemoryInfo(&info);
		else
			getMemoryInfo(&info);
#endif
		stateText(text);
		width = strlen(text) + 10;
		clamp(&width, LEAST_WIDTH, MOST_WIDTH);
		d->size.column = width;
		strcpy(scratch, programPath());
		shortenText(scratch, width - TITLES_WIDTH);
		setItemString(d, ITEM_PROGRAM, scratch);
		setItemString(d, ITEM_STATE, text);
		setItemString(d, ITEM_MEMORY, "DOS      : %3dKb", info.dos);
		setItemString(d, ITEM_MEMORY + 1, "Debugger : %3dKb", info.debugger);
		setItemString(d, ITEM_MEMORY + 2, "Symbols  : %3dKb", info.symbols);
		setItemString(d, ITEM_MEMORY + 3, "Program  : %3dKb", info.program);
		setItemString(d, ITEM_MEMORY + 4, "Available: %3dKb", info.available);
		if (info.hasEms) {
			d->items[ITEM_EMS_TITLE].flags &= ~DF_ERASED;
			setItemString(d, ITEM_EMS, "DOS      : %5dKb", info.emsDos);
			setItemString(d, ITEM_EMS + 1, "Debugger : %5dKb", info.emsDebugger);
			setItemString(d, ITEM_EMS + 2, "Program  : %5dKb", info.emsProgram);
			setItemString(d, ITEM_EMS + 3, "Available: %5dKb", info.emsAvailable);
		} else
			d->items[ITEM_EMS_TITLE].flags |= DF_ERASED;
		n = 0;				/* lines of interrupts that were full */
		strcpy(scratch, "User interrupts: ");
		for (p = info.vectorChanged; programState != PS_ENDED && p < &info.vectorChanged[VECTORS]; p++)
			if (*p) {
				sprintf(scratch + strlen(scratch), "%2.2Xh ", p - info.vectorChanged);
				if (strlen(scratch) > width - 4) {
					if (n++ == 1)
						break;
					setItemString(d, ITEM_INTERRUPTS, scratch);
					scratch[0] = 0;
				}
			}
		if (n == 0) {
			setItemString(d, ITEM_INTERRUPTS, scratch);
			scratch[0] = 0;
		}
		setItemString(d, ITEM_INTERRUPTS + 1, scratch);
		setItemString(d, ITEM_BREAKPOINTS, info.hardware ? hardwareText : "Software");
		setItemString(d, ITEM_VERSION, "%d.%2.2d", info.dosVersion & 0xFF, (unsigned)info.dosVersion >> 8);
		return 1;
	case DE_DONE:
		return 0;
	case DE_IDLE:
		if ((n = formatTime(text)) == !clockShown || clockShown == CLOCK_NEW) {
			setItemString(d, ITEM_TIME, "%-30s", text);
			if (clockShown == CLOCK_NEW)
				clockShown = n;
			else
				clockShown = !clockShown;
			return GO_TO(ITEM_TIME);
		}
	}
	return 0;
}

#endif

extern dialogItem windowsLines[];
dialog windowsDialog = { { 0, 2 }, { 0, 20 }, 1, 0, 0, BY_VERSION(12, 14), "Windows system information", windowsLines };
dialogItem windowsLines[] = {
	{ DI_LINE, { 1, 0 }, { 0, 0 }, INFO_LINE, "Program:" },
	{ DI_LINE, { 10, 0 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 1 }, { 0, 0 }, INFO_LINE, "Status :" },
	{ DI_LINE, { 10, 1 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 3 }, { 0, 0 }, INFO_LINE, "\xC4\xC4\xC4\xC4 Global Memory \xC4\xC4\xC4\xC4" },
	{ DI_LINE, { 1, 5 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 6 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 7 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 8 }, { 0, 0 }, INFO_LINE, 0 },
#ifdef BC30
	{ DI_LINE, { 1, 10 }, { 0, 0 }, INFO_LINE, "Breakpoints    : " },
	{ DI_LINE, { 18, 10 }, { 0, 0 }, INFO_LINE, 0 },
#endif
	{ DI_LINE, { 1, 12 }, { 0, 0 }, INFO_LINE, "DOS version    : " },
	{ DI_LINE, { 18, 12 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 14 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_BUTTON, { 2, 16 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 16, 16 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, HELP_GET_INFO, HT_HELP },
	{ DI_END }
};
#define ITEM_GLOBAL_MEMORY	5	/* four lines */
#define ITEM_WINDOWS_BREAKPOINTS 10	/* since 3.0: Turbo Debugger uses the debug registers for a program of Windows, too */
#define ITEM_WINDOWS_DOS	BY_VERSION(10, 12)	/* the version of DOS under that Windows */
#define ITEM_WINDOWS_TIME	BY_VERSION(11, 13)

#ifndef TDW
/* what WREMOTE answers where TDREMOTE gives a memoryInfo */
typedef struct {
	int dosVersion;
	unsigned long banked, notBanked, largest;	/* bytes of global memory */
	char largeFrame;			/* how Windows uses expanded memory; both 0: not at all */
	char smallFrame;
} windowsMemory;
typedef union {
	memoryInfo dos;
	windowsMemory windows;
} anyMemory;
#endif

/* the same for a program of Windows, whose numbers come from WREMOTE on the other machine, or in Turbo Debugger for Windows from
   Windows itself (memoryInWindows()) */
int far windowsAnswer(dialog *d, int item, int event)
{
#ifdef TDW
	windowsMemory info;
#define ABOUT_WINDOWS	info
#else
	anyMemory info;
#define ABOUT_WINDOWS	info.windows
#endif
	int width;
	char text[122];

	switch (event) {
		int n;		/* match: declared here it lies last on the stack, where TD286.EXE has it */

	case DE_PREPARE:
		windowsClock = CLOCK_NEW;
#ifdef TDW
		memoryInWindows(&info);
#else
		readMemoryInfo(&info.dos);
#endif
		stateText(text);
		width = strlen(text) + 10;
		clamp(&width, LEAST_WIDTH, MOST_WIDTH);
		d->size.column = width;
		strcpy(scratch, programPath());
		shortenText(scratch, width - TITLES_WIDTH);
		setItemString(d, ITEM_PROGRAM, scratch);
		setItemString(d, ITEM_STATE, text);
		setItemString(d, ITEM_GLOBAL_MEMORY, "Mode       :%s",
			ABOUT_WINDOWS.largeFrame ? "Large frame" : ABOUT_WINDOWS.smallFrame ? "Small frame" : "    Non-EMS");
		setItemString(d, ITEM_GLOBAL_MEMORY + 1, "Banked     :     %5uKb", ABOUT_WINDOWS.banked >> 10);
		setItemString(d, ITEM_GLOBAL_MEMORY + 2, "Not banked :     %5uKb", ABOUT_WINDOWS.notBanked >> 10);
		setItemString(d, ITEM_GLOBAL_MEMORY + 3, "Largest    :     %5uKb", ABOUT_WINDOWS.largest >> 10);
#ifdef BC30
		setItemString(d, ITEM_WINDOWS_BREAKPOINTS, hasHardware ? hardwareText : "Software");
#endif
		setItemString(d, ITEM_WINDOWS_DOS, "%d.%2.2d", ABOUT_WINDOWS.dosVersion & 0xFF,
			(unsigned)ABOUT_WINDOWS.dosVersion >> 8);
		return 1;
	case DE_DONE:
		return 0;
	case DE_IDLE:
		if ((n = formatTime(text)) == !windowsClock || windowsClock == CLOCK_NEW) {
			setItemString(d, ITEM_WINDOWS_TIME, "%-30s", text);
			if (windowsClock == CLOCK_NEW)
				windowsClock = n;
			else
				windowsClock = !windowsClock;
			return GO_TO(ITEM_WINDOWS_TIME);
		}
	}
	return 0;
}

int far getInfo(void)
{
#ifdef TDW
	runDialogBox(&windowsDialog, (dialogHandler)windowsAnswer, 0);
#else
	if (windowsProgram && linkOpen)
		runDialogBox(&windowsDialog, (dialogHandler)windowsAnswer, 0);
	else
		runDialogBox(&systemDialog, (dialogHandler)infoAnswer, 0);
#endif
	return 1;
}

/* ---- "About" */

#ifdef TDW
char productText[] = "Turbo Debugger for Windows";
#else
#ifdef TD286
char productText[] = "Turbo Debugger 286";
#else
char productText[] = "Turbo Debugger ";
#endif
#endif
char versionText[] = BY_VERSION("Version 2.51", "Version 3.00");
char copyrightText[] = " Copyright (c) 1988,91";
char companyText[] = "Borland International";
char authorsText[] = "Written by Chris & Rich Williams";
extern dialogItem aboutItems[];
dialog aboutDialog = { { 20, 7 }, { 58, 16 }, 0, 0, 0, 5, 0, aboutItems };
dialogItem aboutItems[] = {
	{ DI_LINE, { 0, 1 }, { 0, 0 }, DF_CENTRED | INFO_LINE, productText },
	{ DI_LINE, { 0, 3 }, { 0, 0 }, DF_CENTRED | INFO_LINE, versionText },
	{ DI_LINE, { 0, 4 }, { 0, 0 }, DF_CENTRED | INFO_LINE, copyrightText },
	{ DI_LINE, { 0, 5 }, { 0, 0 }, DF_CENTRED | INFO_LINE, companyText },
	{ DI_LINE, { 0, 6 }, { 0, 0 }, DF_CENTRED | INFO_LINE, authorsText },
	{ DI_BUTTON, { 17, 7 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, 2, 0 },
	{ DI_END }
};
#define ITEM_AUTHORS	4

/* Alt-I shows who wrote it */
int far aboutBoxAnswer(dialog *d, int item, int event, void *context, int key)
{
	switch (event) {
	case DE_PREPARE:
		hideTheItem(d, ITEM_AUTHORS);
		break;
	case DE_KEY:
		if (key == K_ALT_I)
			refreshItem(d, ITEM_AUTHORS);
		break;
	}
	return 0;
}

void far showAbout(void)
{
	if (!boxShows)
		runDialogBox(&aboutDialog, (dialogHandler)aboutBoxAnswer, 0);
}

/* ---- "Change dir" */

list *directories = 0;			/* what was typed for "Change dir" */
#define ASK_DIRECTORY	31		/* headings: "Enter new directory" */

/* make NAME the current directory, and its drive the current one. 0 when it worked; the drive is the old one again otherwise */
int far changeToDirectory(char *name)
{
	char failed = 0;
	char oldDrive = getdisk();
	char onlyDrive = 0;

	dropBackslash(name);
	if (strlen(name) > 1 && name[1] == ':') {
		char drive;

		drive = name[0];
		onlyDrive = name[2] == 0;
		drive -= drive >= 'a' && drive <= 'z' ? 'a' : 'A';
		setdisk(drive);
		if (getdisk() != drive)
			failed = 1;
	}
	if (!failed && !onlyDrive)
		failed = chdir(name);
	if (failed)
		setdisk(oldDrive);
	return failed;
}

/* the command. It proposes the directory that is the current one */
int far askForDir(void)
{
	char *current;
	char *name;

	current = 0;
	currentPathName(&current);
	if ((name = editWithHistory(&headings[ASK_DIRECTORY], &directories, current
#ifdef BC30
			, PASTE_TEXT
#endif
			)) != 0) {
		if (changeToDirectory(name))
			showMessage(&errors[NO_SUCH_PATH]);
		dispose(name);
	}
	dispose(current);
	return 0;
}
