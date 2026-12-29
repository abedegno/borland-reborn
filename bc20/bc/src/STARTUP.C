/* target: ovr163 */
/* opts: -mm -p -Y -O -Z -d -y */
/* STARTUP.C: brings up the IDE: the screen, the project, the files of the command line; the dialog About; and the end when there is not
   enough memory to begin */
#include <dir.h>
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "FILES.H"
#include "NOTICE.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "VIDEO.H"
#include "COLOURS.H"
#include "SCREEN.H"
#include "IDEWIN.H"
#include "IDEMEM.H"
#include "EDITOR.H"
#include "COMMANDS.H"
#include "OPTIONS.H"
#include "PROJECT.H"
#include "MESSAGE.H"
#include "DIALOGS.H"
#include "DLGTOOLS.H"
#include "DLGFUNCS.H"
#include "TEXTS.H"
#include "IDETEXT.H"
#include "IDEMAIN.H"
#include "VECTORS.H"

extern void cdecl C0_TERMINATE(int);
extern void restoreErrorHandler(void);		/* 0496:050D */
extern int lcdColours;				/* DS:9A86 */
extern char dottedExtension[];			/* DS:220E */
extern int screenMode;				/* DS:009C: the video mode that the user wants, or ANY_MODE */
#define ANY_MODE	0xFF
extern char anyProjectLoaded;				/* DS:8D8C: from the configuration (inferred) */
extern int runFileDialog(char *name, int unused, char *pattern, dialog far *which);	/* 11EC:1C3F: -1 for Cancel */
extern int loadProjectByName(char *name);		/* 11A7:190C: a command */
extern int commandCloseProject(void);		/* 11A7:1961 */
extern void applyNewValues(void);		/* 11A7:12AB */
extern int readConfigurationFromFile(void);		/* 11A7:13CA: 0 when there is no file */
extern void newFileName(char far *to);		/* 11FA:01B7: NONAME00.CPP */
extern void openOutputEditor(void);		/* 11F4:0C29 */
extern void makeBreakpoints(void);
extern void readTransfers(void);		/* 12AB:0300 */
extern int beginWatches(void);			/* 12BE:00B8 */
extern void drawDesktop(void);			/* 0C25:0A12 */

static int showNames;		/* the second page of the dialog About */

static int secondChosen = 0;

static void near setVideoMode(int mode)
{
	*(int far *)(biosData + BD_EQUIPMENT) ^= 0x10;
	_BX = (char)mode;
	_AX = ideScreen.adapter & VA_VIDEO7 ? VIDEO7_SET_MODE : _BX;
	VIDEO_CALL();
}

/* Finds out which mode the IDE takes. 0: another adapter is now in use, and all must be looked at again */
static int near chooseMode(void)
{
	getScreenState(&ideScreen);
	ideScreen.realMode = ideScreen.mode;
	_CL = ideScreen.computer;
	if (ideScreen.adapter & VA_CGA && (_CL == 0x10 || _CL == 0x20)) ideScreen.colours = GREY_COLOURS;
	else if (!(ideScreen.adapter & VA_MDA) && lcdColours) ideScreen.colours = GREY_COLOURS;
	_CH = ideScreen.colours;
	_DL = ideScreen.realMode;
	_DH = ideScreen.modeRegister;
	switch (_DL) {
		case GREY_MODE:
		case COLOUR_MODE:
		case MONO_MODE:
			break;
		default:
			_DL = COLOUR_MODE;
			_DH = 0x29;
			if (_CH == NO_COLOURS) _DL = MONO_MODE;
			else if (_CH == GREY_COLOURS) {
				_DL = GREY_MODE;
				_DH = 0x2D;
			}
	}
	ideScreen.realMode = _DL;
	ideScreen.modeRegister = _DH;
	ideScreen.palette = ideScreen.pageStart = ideScreen.page = 0;
	ideScreen.columns = 80;
	if (dualMonitor && ideScreen.otherAdapter) {
		if (!secondChosen) {
			screenMode = ideScreen.realMode == MONO_MODE ? COLOUR_MODE : MONO_MODE;
			secondChosen = 1;
		}
	} else dualMonitor = 0;
	if (screenMode != ANY_MODE) {
		if (screenMode == MONO_MODE) {
			if (ideScreen.otherMonitor & 1) {
				setVideoMode(screenMode);
				return 0;
			}
		} else if (!(ideScreen.monitor & 1)) {
			ideScreen.realMode = screenMode;
			_AL = ALL_COLOURS;	/* match: a variable, or a ?:, is not kept in AL */
			if (screenMode == GREY_MODE) _AL = GREY_COLOURS;
			ideScreen.colours = _AL;
		} else if (ideScreen.otherAdapter && !(ideScreen.otherMonitor & 1)) {
			setVideoMode(screenMode);
			return 0;
		}
	}
	return 1;
}

static void near startVideo(void)
{
	getScreenState(&originalScreen);
	while (!chooseMode());
}

/* code 1: there is not enough memory to start, and little to take back */
void leaveForGood(register int code)
{
	if (code == 1) {
		writeText(notEnoughMemory);
		writeText("\n");
		releaseBreak(1);
		restoreErrorHandler();
		switchInt9();
		restoreEmulatorVector();
		C0_TERMINATE(1);
	}
	endIde(code);
}

int commandAbout(void)
{
	showNames = 0;
	runDialog(&aboutDialog);
	return DONE;
}

#define NAMES_LETTER	'I'		/* Alt-I shows more text */
#define NAMES_SCAN_CODE	0x1700

void drawAbout(void far *control, register int event)
{
	watchLetter(NAMES_LETTER);
	if (showNames) {
		(*controlDraws[CK_TEXT])(((ownControl far *)farAddress(control))->data, event);
		(*controlDraws[CK_TEXT])((caption far *)((ownControl far *)farAddress(control))->data + 1, event);
	}
}

int letterInAbout(void far *control, char key)
{
	if (key == NAMES_LETTER && (lastKey->key & 0xFF00) == NAMES_SCAN_CODE) {
		showNames = 1;
		redrawDialog();
	}
	return 0;
}

/* 1 when the file is in an editor */
static char near openFile(register char *name)
{
	char tracking;
	int opened;
	register int parts;

	parts = completeName(name, 0, 0, 0);
	if (!(parts & HAS_EXTENSION)) joinText(name, dottedExtension);
	if (!(parts & IS_COMPLETE)) {
		showFatal(invalidDirectory, 0L);
		return 0;
	}
	if ((parts & HAS_WILDCARD) && runFileDialog(name, 0, dottedExtension, &openFileDialog) == -1) return 0;
	tracking = messageTracking;
	messageTracking = 0;
	opened = openInEditor(name);
	messageTracking = tracking;
	return opened;
}

/* the files of the command line; without any, and without a project, a new file */
static int near openFirstFiles(register int command)
{
	unsigned size;
	int opened = 0;
	char name[80];
	register int at;

	if (commandArguments) {
		size = blockSize(commandArguments);
		at = 0;
		while (at < (int)size) {
			at = STRING_LENGTH(STRING_COPY(name, farAddress(ADDRESS(commandArguments, (unsigned)at)))) + at + 1;
			if ((opened += openFile(name)) != 0) command = 1;
		}
		freeHandle(commandArguments);
	}
	if (!opened && command == -1) {
		newFileName(name);
		openFile(name);
	}
	return command;
}

/* the project of the command line, or the only one in the directory */
static int near openFirstProject(void)
{
	void far *dta;
	char pattern[80];
	struct ffblk found;
	register int command;

	disabledCommands |= 0xE0000L;
	GET_DTA(&dta);
	SET_DTA(&found);
	if (givenFile[0]) {
		command = loadProjectByName(givenFile);
		givenFile[0] = 0;
	} else {
		STRING_COPY(pattern, "*.PRJ");
		if (FIND_FILE(pattern, 0, 0) == 0 && FIND_FILE(pattern, 1, 0) != 0) {
			FIND_FILE(pattern, 0, 0);
			command = loadProjectByName(found.ff_name);
		} else command = commandCloseProject();
	}
	applyNewValues();
	SET_DTA(dta);
	return command;
}

/* gives the first command */
int startDesktop(void)
{
	int configured;
	register int command;

	startVideo();
	configured = readConfigurationFromFile();
	setColours(ideScreen.colours);
	prepareMessageText();
	if (!takeScreenRoom() || !beginWatches() || !initMouse()) leaveForGood(1);
	POOL_INIT((unsigned far *)&windowSeg, 0);
	clearHiddenCells();
	applyNewValues();
	ideScreen.rows = screenSize;
	if (ideScreen.adapter & VA_NEWER) {
		_AL = screenSize;	/* match: screenSize - 1 is a DEC */
		_AL -= 1;
		ideScreen.lastRow = _AL;
	}
	showIdeScreen();
	RTL_MEMMOVE(&userScreen, &originalScreen, sizeof(videoState));
	saveMouse(usersMouse);
	saveMouse(ideMouse);
	drawDesktop();
	startMouse();
	openOutputEditor();
	makeBreakpoints();
	activeWindow = NO_WINDOW;
	if ((command = openFirstFiles(openFirstProject())) == -1 && !configured && !batchMode && !(int)anyProjectLoaded) {
		readTransfers();
		command = commandAbout();
	} else readTransfers();
	return command;
}
