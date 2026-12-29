/* INSTALL.H: what the installers' own files share. TDINST.EXE and TFINST.EXE are made from the same sources, TFINST.EXE with
   PROFILER defined; the settings themselves are described in CONFIG.H of ../../td/src/include */
#ifndef INSTALL_H
#define INSTALL_H

#include "CONFIG.H"

/* ---- the settings. The first variable of each block has the block's name in CONFIG.H's words */
extern generalOptions desktopSettings;		/* CR_GENERAL */
extern switchOptions switchSettings;		/* CR_SWITCHES */
extern displayOptions displaySettings;		/* CR_DISPLAY */
extern historyOptions historySettings;		/* CR_HISTORY */

/* ---- COLOURS.C: "Customize" of the menu Colors */
void far openExamples(int kind);	/* two windows in the colours of windows of that KIND, one of them the current one */
void far openDialogExample(void);
void far showTextExample(void);		/* these show the text in the examples; they are different for each kind */
void far showDataExample(void);
void far showCodeExample(void);
#ifndef PROFILER
void far showOtherExample(void);
#endif
void far closeExamples(void);
void far closeDialogExample(void);
int far customizeColours(void);
extern char noMenuExample;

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
extern int configurationFile;		/* or -1 */
extern palette shownPalette;		/* a copy of the palette in use, with the changes of COLOURS.C */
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
extern char *exeName;
#endif
