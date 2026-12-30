/* INSTALL.H: what the installers' own files share. TDINST.EXE and TFINST.EXE are made from the same sources, TFINST.EXE with
   PROFILER defined; the settings themselves are described in CONFIG.H of ../../td/src/include */
#ifndef INSTALL_H
#define INSTALL_H

#include "CONFIG.H"


extern char settingsMark[], tdwSettingsMark[];	/* TOOLS.C */

/* ---- COLOURS.C: "Customize" of the menu Colors */
void far openExamples(int kind);	/* two windows in the colours of windows of that KIND, one of them the current one */
void far openDialogExample(void);	/* what draws the examples is declared in INSTMENU.C: COLOURS.C takes the address
					   of these functions, and with a declaration here the code would be another */
void far closeExamples(void);
void far closeDialogExample(void);
int far customizeColours(void);

/* ---- the settings, block by block: the variables of TOOLS.C as bytes without a sign, which the installers use them as */
typedef struct {
	unsigned char desktopCharacter, interruptKey, controlKeys, useEms, soundOn, literalKeys, nameCase, historyLength, allowSnow, tiled,
		watchLines, logLength;
	unsigned shellSwapSize;
	unsigned char chosenMode, interruptShifts, noNmi,
#ifdef BC30
		internationalSupport;
#else
		unused;
#endif
} generalBytes;
typedef struct {
	unsigned char displayMode, startAtEntry, saveGraphics, allowPspSwitch, fewLines, useRemote, remoteSpeed, remotePort, ignoreCase,
		useMouse, symbolMemory, windowsProgram, unused, allowKeyLog;
} switchBytes;
typedef struct {
#ifdef PROFILER
	unsigned char collectingOff, tabSize, screenSwapping, manyLines, profileMode;
	int ticksPerSecond;
#ifdef BC30
	unsigned char unused, printsGraphics;
#else
	unsigned char unused[2], printsGraphics;
#endif
#else
#ifdef BC30
	unsigned char chosenLanguage, tabSize, screenSwapping, manyLines, integerFormat, unused1;
	int usualLength;
	unsigned char realDigits;
#else
	unsigned char chosenLanguage, tabSize, screenSwapping, manyLines, integerFormat, unused1, usualLength, realDigits, unused2;
#endif
#endif
} displayBytes;
#define GENERAL		(*(generalBytes *)&desktopCharacter)
#define SWITCHES	(*(switchBytes *)&displayMode)
#define GENERAL_OPTIONS	(*(generalOptions *)&desktopCharacter)	/* and whole, as the configuration file has them */
#define SWITCH_OPTIONS	(*(switchOptions *)&displayMode)
#ifdef PROFILER
#define DISPLAY		(*(displayBytes *)&collectingOff)
#define DISPLAY_OPTIONS	(*(displayOptions *)&collectingOff)
#define HISTORY_OPTIONS	(*(historyOptions *)&nameWidth)
#else
#define DISPLAY		(*(displayBytes *)&chosenLanguage)
#define DISPLAY_OPTIONS	(*(displayOptions *)&chosenLanguage)
#define HISTORY_OPTIONS	(*(historyOptions *)&recordAll)
#endif

/* values of chosenMode (SCRNINIT.C) */
#define MODE_FOUND_OUT	0
#define MODE_COLOUR	1
#define MODE_GREY	2
#define MODE_MONOCHROME	3
#define MODE_LCD	4

/* the kinds of windows are the numbers of the sets in a palette: SET_ in WINDOWS.H */

#ifdef BC30
extern char forWindows;			/* INSTMAIN.C: the option -w: the settings are those of TDW or TPROFW */
#endif

/* ---- INSTMENU.C: the menus and dialogs */
void far runInstaller(void);
void far pascal addSourceDirectory(char *name);
void far pascal setEditor(char *command);
void far rememberSettings(void);	/* nothing has changed since now */
extern palette ownPalettes[3];	/* those that are changed and written. The settings of TOOLS.C, as the debugger has them, have palettes, too,
				   but nothing here uses those */

/* ---- INSTCONF.C: the configuration file */
void far usePalette(int n);		/* PALETTE_ */
extern char *layout;			/* the records of the windows, which are only kept for the new file; or 0 */
extern int layoutSize;
extern char nameOfConfiguration[];

/* ---- INSTEXE.C: the settings in the .EXE file */
void far findSettings(void);
void far readSettings(void);
int far writeSettings(void);

/* ---- INSTMAIN.C */
extern char kindOfPalette;	/* PALETTE_: what the screen can show */
extern char menuModifyItem[];			/* "Modify td.exe" */

extern char newShiftKeys;		/* SHIFT_: what the keyboard's handler found, while the user presses the key that is to interrupt */
extern char pressedScanCode;
void far readInterruptKey(void);	/* the handler */
void interrupt (far * far programVectorOf(int number))();

/* ---- INSTTEXT.C */
extern char programTitle[];		/* "Turbo Debugger Installation V2.51 ..." */
extern char configurationText[];	/* the beginning of the file */
extern char *exeName;			/* the program whose settings are changed */

/* numbers in messages[]. 0 and 1 are used by the shared files, 5, and 7 to 14, by nothing: the dialogs took over what they asked.
   3.0 has one more, and the numbers behind it are bigger by one */
#define ASK_LEAVE	2		/* "Configuration not saved. Quit?" */
#define NO_EXE_FILE	3		/* "Can't find TD.EXE, configuration not saved" */
#ifdef BC30
#define NOT_SAVED	4		/* "Error saving configuration" */
#define PRESS_PATTERN	5		/* "Press key for background character" */
#define PRESS_INTERRUPT	7		/* "Press key combination for program interrupt, ESC to cancel" */
#define ENTER_FILE_NAME	16		/* "Enter configuration file name" */
#else
#define PRESS_PATTERN	4		/* "Press key for background character" */
#define PRESS_INTERRUPT	6		/* "Press key combination for program interrupt, ESC to cancel" */
#define ENTER_FILE_NAME	15		/* "Enter configuration file name" */
#endif

void far redrawMenus(void);		/* MENUS.C */

#endif
