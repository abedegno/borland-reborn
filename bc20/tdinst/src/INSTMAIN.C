/* target: seg007_0008 */
/* opts: -mm -O -d -Z */
/* opts30: -mm -O -Z -d -B */
/* INSTMAIN.C: the start of the installers, and functions with nothing in them in place of those of the debugger that the shared sources call */
#ifdef BC30
#include "PROGRAM.H"
/* Most of these stand for variables of the debugger. BCC 3.0 gives variables their addresses in the reverse of the order in which a file
   first declares them, so they come before the other headers. The unused ones have other names in the debugger, or none that is known */
struct regs regsOfDebuggee;
struct menu *menuBar;
int helpId;
char helpActive;
char messageShown;
static char unusedByLink;
char linkOpen;
char kindOfPalette;
char forWindows;			/* the option -w: change the program for Windows and its configuration file */
char runningShell;
static char unusedByShell;
char mustSavePalette;
char menuModifyItem[100];
static char unusedByItem[6];
struct window *moduleWhenTiled;
char newShiftKeys;
#endif
#include <io.h>
#include <dos.h>
#include "INSTALL.H"
#include "MENUS.H"
#include "SCREEN.H"
#include "MEMORY.H"
#include "FILES.H"
#include "LISTS.H"
#include "KEYS.H"
#include "VECTORS.H"
#include "STARTUP.H"
#include "TOOLS.H"
#include "TEXTS.H"
#include "PROGRAM.H"
#include "COMMANDS.H"
#include "WATCHES.H"

void far exit(int code);
extern handler oldKeyboard;		/* INSTMENU.C */

unsigned _stklen = 0x9000;
static char unusedText[] = "";
static char usage[] =
	"\n"
	"\n"
#ifdef PROFILER
	"Syntax: TFINST [options] [exefile]\n"
#else
#ifdef TDWINST
	"Syntax: TDWINST [options] [exefile]\n"
#else
	"Syntax: TDINST [options] [exefile]\n"
#endif
#endif
	"\n"
	"-c<file>     Configuration file\n"
	"-h,-?        Display this help screen\n"
#ifdef PROFILER
	"-p           Enable mouse\n"
#ifdef BC30
	"-w           Configure TPROFW\n"
#endif
#else
	"-p           Use mouse\n"
#ifndef TDWINST
	"-w           Configure TDW\n"
#endif
#endif
;

/* by chosenMode less 1. bug: MODE_LCD has no element, and gets pressedScanCode, which is 0: PALETTE_MONO (read) */
static char paletteOfMode[] = { PALETTE_COLOUR, PALETTE_GREY, PALETTE_MONO };
char pressedScanCode = 0;

/* Variables of the debugger that the shared sources look at. Here they stay 0. Those that are called unused are only known by their places */
#ifndef BC30
#ifndef PROFILER
char menuModifyItem[100];
#endif
struct regs regsOfDebuggee;
char messageShown;
char newShiftKeys;
char kindOfPalette;
char mustSavePalette;
static int twoUnused;
int helpId;
#ifndef PROFILER
char forWindows;			/* the option -w: change TDW.EXE and its configuration file */
static char filler;
#endif
menu *menuBar;
static int spareWord;
window *moduleWhenTiled;
char linkOpen;
char helpActive;
static char areUnused[4];
char runningShell;
static char unusedFlag[2];
#endif

/* the top line of the screen, where the debugger has its menu line, has the name of the program */
void far drawTopLine(void)
{
	int *cells;
	rectangle area;
	int width;
	int colour;
	int *to;
	char *from;

	area = ownScreen;
	width = widthOf(&area);
	colour = colourSets[SET_DIALOG].text | colourSets[SET_DIALOG].background;
	from = programTitle;
	area.bottom = area.top;
#ifdef BC30
	to = cells = newZeroed(width * 2);
	if (to != 0) {
#else
	if ((to = cells = newZeroed(width * 2)) != 0) {
#endif
		fillWords(to, (colour << 8) + ' ', width);
		for (; *from; from++, to++)
			*to = (unsigned char)*from + (colour << 8);
		drawPart(cells, &area);
		dispose(cells);
	}
}

static void near pascal setSwitch(char *flag, char c)
{
	if (c == '-')
		*flag = 0;
	else
		*flag = 1;
}

void far readOption(char *option)
{
	char *rest = option + 2;

	switch (option[1]) {
	case 'c':
	case 'C':
		nameConfigurationFile(rest);
		break;
	case 'p':
	case 'P':
		setSwitch(&useMouse, *rest);
		break;
	case '?':
	case 'h':
	case 'H':
		printf(programTitle);
		write(1, usage, sizeof(usage));
		restoreScreens();
		exit(0);
#if !defined(PROFILER) && !defined(TDWINST)
	case 'w':
	case 'W':
		forWindows++;
		exeName = "tdw.exe";
		strcpy(settingsMark, tdwSettingsMark);
		nameConfigurationFile("tdconfig.tdw");
		SWITCHES.windowsProgram = 1;
		SWITCHES.saveGraphics = 1;
		break;
#endif
#if defined(BC30) && defined(PROFILER)
	case 'w':
	case 'W':
		forWindows++;
		exeName = "tprofw.exe";
		strcpy(settingsMark, tdwSettingsMark);
		nameConfigurationFile("tfconfig.tfw");
		SWITCHES.windowsProgram = 1;
		SWITCHES.saveGraphics = 1;
		break;
#endif
#ifdef BC30
	default:
		break;
#endif
	}
}

void main(int argc, char **argv)
{
	installVectors();
#ifdef BC30
	initScreen();
	kindOfPalette = ownColours();
#else
	kindOfPalette = initScreen();
#endif
	nameConfigurationFile(0);
#ifdef TDWINST				/* what -w does in TDINST */
	forWindows++;
	exeName = "tdw.exe";
	nameConfigurationFile("tdconfig.tdw");
	SWITCHES.windowsProgram = 1;
	SWITCHES.saveGraphics = 1;
#endif
	while (--argc && (**++argv == '-' || **argv == '/'))
		readOption(*argv);
	if (argc > 0) {
		exeName = newZeroed(strlen(*argv) + 5);
		strcpy(exeName, *argv);
		changeExt(exeName, ".exe");
	}
#ifndef PROFILER
	sprintf(menuModifyItem, "Modify %s", exeName);
#endif
#if defined(BC30) && defined(PROFILER)
	sprintf(menuModifyItem, "Modify %s", exeName);
#endif
	findSettings();
	loadInitialSetup(0);
	if (GENERAL.chosenMode)
		kindOfPalette = paletteOfMode[GENERAL.chosenMode - 1];
	else if (SWITCHES.displayMode == DISPLAY_TWO) {
		if (kindOfPalette == PALETTE_GREY)
			kindOfPalette = PALETTE_COLOUR;
		else
			kindOfPalette = PALETTE_MONO;
	}
	usePalette(kindOfPalette);
	beginOwnScreen();
	clearDesktop();
	startSavedAreas();
	startFarBlocks();
	startWindows();
	takeScreenBack();
	redraw = 1;
	placeCursor(&origin);
	runInstaller();
}

/* ---- the functions with nothing in them */
void far unusedCall1(void)
{
}

void far pascal showHelp(int back)
{
}

int far pascal lookUpMenu(int key)
{
	return -1;
}

int far menuBefore(void)
{
}

int far nextMainMenu(void)
{
}

void far pascal chooseMenu(int n)
{
}

int far mainMenuNumber(void)
{
}

int far pascal takeHotKey(int key)
{
	return 0;
}

int far kindOfHotKey(void)
{
	return 0;
}

void far pascal doHotKey(place *at)
{
}

void far showAbout(void)
{
}

int far showStatus(void)
{
}

int far taskCount(void)
{
	return 0;
}

int far toggleBreakpointAtCursor(void)
{
	return 0;
}

int far writesToScreen(void)
{
	return 1;
}

int far pascal unusedAnswer(int n)		/* nothing calls the functions with unused in their names */
{
	return 0;
}

#ifdef PROFILER
void far _loadds hintText(char far *to, int n)
{
}
#endif

void far forgetClosed(void)
{
}

void far pascal resizeWatches(rectangle *screen)
{
}

void far pascal recordLine(char *text)
{
}

#ifdef PROFILER
void far unusedCall(int n)
{
}
#else
void far unusedCall(void)
{
}
#endif

void far unusedCall2(void)
{
}

int far pascal unusedAnswer2(int n)
{
	return 0;
}

int far pascal isNameCharacter(char c)
{
}

#ifndef PROFILER
void far _loadds hintText(char far *to, int n)
{
}
#endif

/* ---- the key that is to interrupt the program */
#define PIC		20h			/* the interrupt controller */
#define END_OF_INTERRUPT 20h
#define KEYBOARD_DATA	60h
#define KEYBOARD_CONTROL 61h

static void near endKey(void)
{
	asm	mov	al, END_OF_INTERRUPT	/* end of the interrupt */
	asm	out	PIC, al
	asm	in	al, KEYBOARD_CONTROL			/* tell the keyboard that the key was read */
	asm	mov	ah, al
	asm	or	al, 80h
	asm	out	KEYBOARD_CONTROL, al
	asm	mov	al, ah
	asm	out	KEYBOARD_CONTROL, al
}

/* INT 9 while askInterruptKey() waits. The first key that is pressed and is not a shift key goes into pressedScanCode and newShiftKeys, and
   Enter is put into waitingKey, which closes the message. All others go on to the handler before, whose address is put on the stack
   for that */
void far readInterruptKey(void)
{
	asm	sub	sp, 6
	asm	push	ax
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	push	bp
	asm	mov	bp, sp
	asm	mov	ax, [bp + 16]			/* the flags */
	asm	mov	[bp + 10], ax
	asm	mov	ax, word ptr DGROUP:oldKeyboard
	asm	mov	[bp + 6], ax
	asm	mov	ax, word ptr DGROUP:oldKeyboard + 2
	asm	mov	[bp + 8], ax
	asm	pop	bp
	asm	cmp	DGROUP:pressedScanCode, 0
	asm	jne	other
	asm	in	al, KEYBOARD_DATA
	asm	test	al, 80h				/* released */
	asm	jne	other
	asm	cmp	al, 2Ah				/* the left Shift key */
	asm	je	other
	asm	cmp	al, 0E0h			/* before the keys that only the bigger keyboard has */
	asm	je	other
	asm	cmp	al, 36h				/* the right Shift key */
	asm	je	other
	asm	cmp	al, 38h				/* Alt */
	asm	je	other
	asm	cmp	al, 1Dh				/* Ctrl */
	asm	je	other
	asm	mov	DGROUP:pressedScanCode, al
	asm	mov	ax, 40h
	asm	push	es
	asm	mov	es, ax
	asm	mov	al, es:[17h]			/* the BIOS's shift flags */
	asm	and	al, 0Fh
	asm	mov	DGROUP:newShiftKeys, al
	asm	mov	word ptr DGROUP:waitingKey, 1C0Dh	/* K_ENTER */
	asm	pop	es
	endKey();
	asm	pop	ds
	asm	pop	ax
	asm	add	sp, 6
	asm	iret
other:
	asm	pop	ds
	asm	pop	ax
	asm	iret					/* to the handler before; the flags are for its own iret */
}

handler far programVectorOf(int number)
{
	return *(handler far *)MK_FP(0, number * 4);
}
