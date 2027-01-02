/* target: ovr163 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 32 at 0000 */
/* opts in 3.0: -y */
/* STARTUP.C: brings up the IDE: the screen, the project, the files of the command line; the dialog About; and the end when there is not
   enough memory to begin */
#include <dir.h>
#include <dos.h>
#include "VERSION.H"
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
#include "ENABLE.H"
#include "OPTIONS.H"
#include "PROJECT.H"
#include "MESSAGE.H"
#include "DIALOGS.H"
#include "DIALOG.H"
#include "FILEBOX.H"
#include "DLGFUNCS.H"
#include "TEXTS.H"
#include "IDETEXT.H"
#include "IDEMAIN.H"
#include "VECTORS.H"
#include "WATCH.H"
#include "EDBUFFER.H"
#include "COMPILER.H"
#include "ERRORBOX.H"
#include "PROJFILE.H"
#include "MENUCMDS.H"
#include "MENUS.H"
#include "BREAKS.H"
#include "TRANSFER.H"

#ifdef BC30
extern void connectProgram(void);		/* the way from a program in real mode to the debugger (inferred) */
#endif

extern int screenMode;				/* the video mode that the user wants, or ANY_MODE */
#define ANY_MODE	0xFF

static int creditsShown;	/* the second page of the dialog About */
int lcdColours;			/* the switch /L: grey instead of colours */

static int secondChosen = 0;

/* makes the other adapter the one in use, by the bit of the BIOS's equipment word that says colour or monochrome, and sets MODE on it */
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
	ideScreen.columns = SCREEN_COLUMNS;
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

/* keeps the state of the screen as it was found, and chooses the IDE's mode */
static void near startVideo(void)
{
	getScreenState(&originalScreen);
	while (!chooseMode());
}

/* code 1: there is not enough memory to start, and little to take back */
void leaveForGood(REGISTER_20 int code)
{
	if (code == 1) {
		writeText(notEnoughMemory);
		writeText("\n");
		releaseBreak(1);
		restoreErrorHandler();
		switchInt9();
		restoreDispatchVector();
		C0_TERMINATE(1);
	}
	endIde(code);
}

int commandAbout(void)
{
	creditsShown = 0;
	showDialog(&aboutDialog);
	return DONE;
}

#define NAMES_LETTER	'I'		/* Alt-I shows more text */
#define NAMES_SCAN_CODE	0x1700

/* the control of the dialog About that draws itself: its two texts appear only after Alt-I */
#ifdef BC30
#define GROUP_LINES	4		/* between the line of the names and the title over them */
#define GROUP_MIDDLE	13
#define GROUP_PAUSE	500		/* milliseconds */
/* In 3.0 the names roll through the window, one after the other; the second text of the control has them with a ~ behind each. A key ends it: then
   only empty lines follow, which move the last names out */
void drawAbout(void far *control, int event)
{
	char far *name;
	char far *end;
	caption far *names;
	unsigned before;
	int column, left, row;
	char text[2048];
	char line[26];
	register int stopped;

	addLetter(NAMES_LETTER);
	if (creditsShown) {
		before = usePage(OF(((dialog far *)farAddress(theDialog))->record, page));
		names = ((ownControl far *)farAddress(control))->data;
		left = names->column;
		row = names->row;
		STRING_COPY(text, names->text);
		name = text;
		end = name;
		stopped = 0;
		while (end != 0) {
			end = findCharacter(name, '~');
			if (end != 0) {
				*end = 0;
				STRING_COPY(line, name);
				*end = '~';
				name = end + 1;
				rollPart(row, row + GROUP_LINES, 0);
				column = left + (GROUP_MIDDLE - (STRING_LENGTH(line) >> 1));
				writeAt(column, row + GROUP_LINES, line);
				pause(GROUP_PAUSE);
				if (!stopped && peekInput()) {
					name = "~~~~~";
					stopped = 1;
				}
			}
		}
		usePage(before);
	}
}
#else
void drawAbout(void far *control, REGISTER_20 int event)
{
	addLetter(NAMES_LETTER);
	if (creditsShown) {
		(*controlDraws[CK_TEXT])(((ownControl far *)farAddress(control))->data, event);
		(*controlDraws[CK_TEXT])((caption far *)((ownControl far *)farAddress(control))->data + 1, event);
	}
}
#endif

int letterInAbout(void far *control, char key)
{
	if (key == NAMES_LETTER && (lastKey->key & 0xFF00) == NAMES_SCAN_CODE) {
		creditsShown = 1;
		paintControls();
#ifdef BC30
		creditsShown = 0;
		paintControls();
#endif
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
#ifdef BC30
static int near openFirstFiles(int command, int *opened)
{
	unsigned size;
#define OPENED	*opened
#else
#define OPENED	opened
static int near openFirstFiles(REGISTER_20 int command)
{
	unsigned size;
	REGISTER_101 int opened = 0;
#endif
	char name[PATH_SIZE];
	register int at;

#ifdef BC30
	*opened = 0;
#endif
	if (commandArguments) {
		size = blockSize(commandArguments);
		at = 0;
		while (at < (int)size) {
			at = STRING_LENGTH(STRING_COPY(name, farAddress(ADDRESS(commandArguments, (unsigned)at)))) + at + 1;
			if ((OPENED += openFile(name)) != 0) command = 1;
		}
		freeHandle(commandArguments);
	}
#ifdef BC30
	if (!*opened && !(int)desktopRead) {
#else
	if (!opened && command == -1) {
#endif
		newNoName(name);
		openFile(name);
	}
	return command;
}

/* the project of the command line, or the only one in the directory */
static int near openFirstProject(void)
{
	void far *dta;
	char pattern[PATH_SIZE];
	struct ffblk found;
	register int command;

	disabledCommands |= COMMAND_BIT(CB_ADD_ITEM) | COMMAND_BIT(CB_DELETE_ITEM) | COMMAND_BIT(CB_INCLUDES);
	GET_DTA(&dta);
	SET_DTA(&found);
	if (givenFile[0]) {
#ifdef BC30
		noNameChosen = 0;
#endif
		command = loadProjectByName(givenFile);
		givenFile[0] = 0;
#ifdef BC30
		if (noNameChosen) {
			command = commandCloseProject();
			(void)0;
		} else (void)0;			/* match: without the two the compiler leaves out a jump to a jump */
#endif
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
#ifdef BC30
int startDesktop(void)
{
	int command, configured, opened;

	startVideo();
	configured = readConfigurationFromFile();
	switch (commandSet) {
		case COMMANDS_CUA:
			keyMap = cuaMeanings;
			useEditorKeys(cuaEditorKeys);
			setRightButton(rightButtonDoes);
			alternateKeys = 0;
			break;
		default:
			keyMap = alternateMeanings;
			useEditorKeys(alternateEditorKeys);
			setRightButton(rightButtonDoes);
			alternateKeys = 1;
	}
	setColours(ideScreen.colours);
	prepareMessageText();
	if (!takeScreenRoom() || !initWatches() || !initMouse()) leaveForGood(1);
	POOL_INIT((unsigned far *)&windowSegment, 0);
	findBiosAddresses();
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
	openClipboardText();
	makeBreakpoints();
	connectProgram();
	activeWindow = NO_WINDOW;
	command = openFirstFiles(openFirstProject(), &opened);
	if (!batchMode && !configured && !(int)anyProjectLoaded && !opened) {
		countInstalledPrograms();
		commandAbout();
	} else countInstalledPrograms();
	return command;
}
#else
int startDesktop(void)
{
	int configured;
	register int command;

	startVideo();
	configured = readConfigurationFromFile();
	setColours(ideScreen.colours);
	prepareMessageText();
	if (!takeScreenRoom() || !initWatches() || !initMouse()) leaveForGood(1);
	POOL_INIT((unsigned far *)&windowSegment, 0);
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
	openClipboardText();
	makeBreakpoints();
	activeWindow = NO_WINDOW;
	if ((command = openFirstFiles(openFirstProject())) == -1 && !configured && !batchMode && !(int)anyProjectLoaded) {
		countInstalledPrograms();
		command = commandAbout();
	} else countInstalledPrograms();
	return command;
}
#endif
