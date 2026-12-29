/* INSTALL.H: what the installers' own files share. TDINST.EXE and TFINST.EXE are made from the same sources, TFINST.EXE with
   PROFILER defined; the settings themselves are described in CONFIG.H of ../../td/src/include */
#ifndef INSTALL_H
#define INSTALL_H

#include "CONFIG.H"


/* ---- COLOURS.C: "Customize" of the menu Colors */
void far openExamples(int kind);	/* two windows in the colours of windows of that KIND, one of them the current one */
void far openDialogExample(void);	/* what draws the examples is declared in INSTMENU.C: COLOURS.C takes the address
					   of these functions, and with a declaration here the code would be another */
void far closeExamples(void);
void far closeDialogExample(void);
int far customizeColours(void);
extern char inWindowsMenu;

/* the kinds, which are the numbers of the sets in a palette */
#define KIND_SCREEN	0
#define KIND_DIALOG	1
#define KIND_TEXT	2
#define KIND_DATA	3
#define KIND_CODE	4
#define KIND_OTHER	5
#define KIND_MENU	6

/* ---- INSTMENU.C: the menus and dialogs */
void far runInstaller(void);
void far pascal addSourceDirectory(char *name);
void far pascal setEditor(char *command);
void far rememberSettings(void);	/* nothing has changed since now */
extern palette ownPalettes[3];	/* those that are changed and written. The settings of TOOLS.C, as the debugger has them, have palettes, too,
				   but nothing here uses those */
extern int openedConfiguration;		/* or -1 */
extern palette workingPalette;		/* a copy of the palette in use, with the changes of COLOURS.C */
extern char paletteStale;		/* nothing sets it */

/* ---- INSTCONF.C: the configuration file */
void far usePalette(int n);		/* PALETTE_ */
extern char fileName[];
extern char *layout;			/* the records of the windows, which are only kept for the new file; or 0 */
extern int layoutLength;

/* ---- INSTEXE.C: the settings in the .EXE file */
void far findSettings(void);
void far readSettings(void);
int far writeSettings(void);

/* ---- INSTMAIN.C */
extern unsigned char paletteInUse;	/* PALETTE_: what the screen can show */
extern char exeText[];			/* "Modify td.exe" */

/* ---- INSTTEXT.C */
extern char *exeName;			/* the program whose settings are changed */

/* numbers in messages[]. 0 and 1 are used by the shared files, 5, and 7 to 14, by nothing: the dialogs took over what they asked */
#define ASK_LEAVE	2		/* "Configuration not saved. Quit?" */
#define NO_EXE_FILE	3		/* "Can't find TD.EXE, configuration not saved" */
#define PRESS_PATTERN	4		/* "Press key for background character" */
#define PRESS_INTERRUPT	6		/* "Press key combination for program interrupt, ESC to cancel" */
#define ENTER_FILE_NAME	15		/* "Enter configuration file name" */

void far redrawMenus(void);		/* MENUS.C */

#endif
