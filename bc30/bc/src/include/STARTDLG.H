/* STARTDLG.H: the dialog Options|Environment|Startup (STARTDLG.C), which is new in 3.0 */
#ifndef STARTDLG_H
#define STARTDLG_H
#include "DIALOG.H"

/* what the configuration file keeps */
extern int memoryForEms;		/* pages of 16 KB, or NO_LIMIT */
extern int extendedSize;		/* KB, or NO_LIMIT */
#define NO_LIMIT	(-1)		/* the field is empty */
extern char far swapDriveText[];	/* a letter, or empty */
extern char far emsText[], far extendedText[];	/* the fields for the two numbers */

/* the variables of the dialog; useStartupOptions() copies them to the ones that the program uses */
extern int startupPalette, startupDual, startupSnow;
extern int startupMode;
extern int snowOption;			/* as in waitForRetrace() */
extern int screenMode;			/* the video mode that the user wants, or ANY_MODE */
#define ANY_MODE	0xFF

extern int checkExtendedMemory(void far *field, int key, int event);
extern int checkEmsMemory(void far *field, int key, int event);
extern int checkSwapDrive(void far *field, int key, int event);
extern void useStartupOptions(void);

extern dialog far startupDialog;	/* STRTDLG.C */

#endif
