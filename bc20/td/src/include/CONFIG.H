/* CONFIG.H: the configuration: its variables, its file (CONFFILE.C, ovr127, and CONFIG.C, ovr128), the menus and dialogs that change it
   (OPTIONS.C, ovr131, and SAVEOPTS.C, ovr130), and the command line (CMDLINE.C, ovr126) */
#ifndef CONFIG_H
#define CONFIG_H

#include "DIALOG.H"

/* ---- the configuration. It is a row of variables at 2D20h to 3037h of DGROUP, which TDINST changes in TD.EXE itself:
   it finds them by the mark "cw&rw", 3, 1 in front of them (2D18h). A configuration file has the same blocks. The
   structures here say what is in a block; the variables have names of their own, which the other files use.
   TDINST's words for a setting are in quotation marks */

typedef struct {				/* CR_GENERAL: 2D20h */
	unsigned char desktopCharacter;		/* what the desktop is filled with; B0h */
	char interruptKey;			/* 2D21h: scan code of the key that stops the program; 46h: Break */
	char controlKeys;			/* 2D22h: "Control key shortcuts": Ctrl and a letter for the local menus */
	char useEms;				/* 2D23h */
	char soundOn;				/* 2D24h: "Beep on error" */
	char literalKeys;			/* 2D25h: saved, set and restored around some questions, and used nowhere */
	unsigned char nameCase;			/* 2D26h: "Ignore symbol case": 0 when small and capital letters differ */
	unsigned char historyLength;		/* 2D27h: "History list length": lines that the history of an input box keeps; 10 */
	unsigned char allowSnow;		/* 2D28h: "Fast screen update" */
	char tiled;				/* 2D29h: Module and Watches window share the screen; no setting, but in the block */
	unsigned char watchLines;		/* 2D2Ah: "Max tiled watch": lines of a tiled Watches window; 6 */
	unsigned char logLength;		/* 2D2Bh: "Log list length"; 50 */
	unsigned shellSwapSize;			/* 2D2Ch: "DOS shell swap size", in paragraphs; 0 swaps all; 2000h */
	unsigned char chosenMode;		/* 2D2Eh: the video adapter: 0 to find out, or one of SCRNINIT.C's modes[] */
	char interruptShifts;			/* 2D2Fh: the shift keys that go with interruptKey; 4: Ctrl */
	char noNmi;				/* 2D30h: "NMI intercept" */
	char unused;				/* 2D31h */
} generalOptions;

typedef struct {				/* CR_SWITCHES: 2D32h: what the command line can set, too */
	unsigned char displayMode;		/* DISPLAY_: -do, -dp, -ds */
	char startAtEntry;			/* 2D33h: -l */
	unsigned char saveGraphics;		/* 2D34h: -vg */
	unsigned char allowPspSwitch;		/* 2D35h: -i: "Change process ID"; on */
	unsigned char fewLines;			/* 2D36h: -vn */
	char useRemote;				/* 2D37h: -r */
	unsigned char remoteSpeed;		/* 2D38h: -rs less 1; 3 */
	unsigned char remotePort;		/* 2D39h: -rp less 1; 0: COM1 */
	char ignoreCase;			/* 2D3Ah: -sc */
	char useMouse;				/* 2D3Bh: -p; on */
	unsigned char symbolMemory;		/* 2D3Ch: -sm: KB */
	unsigned char windowsProgram;		/* 2D3Dh: -w */
	char unused;				/* 2D3Eh */
	char allowKeyLog;			/* 2D3Fh: -k */
} switchOptions;

#ifdef PROFILER
typedef struct {				/* CR_DISPLAY: 5F5Ah: what the menus and the display options of the profiler set */
	unsigned char collectingOff;
	unsigned char tabSize;			/* 5F5Bh */
	char screenSwapping;			/* 5F5Ch */
	unsigned char manyLines;		/* 5F5Dh */
	unsigned char profileMode;		/* 5F5Eh */
	int ticksPerSecond;			/* 5F5Fh */
	char unused[2];
	char printsGraphics;			/* 5F63h */
} displayOptions;

typedef struct {				/* CR_HISTORY: 5F64h: it has its number from Turbo Debugger, but there is no history */
	int nameWidth;
	int unused[30];
} historyOptions;
#else
typedef struct {				/* CR_DISPLAY: 2D40h: Language and Display options of the Options menu */
	char chosenLanguage;			/* 0: that of the module, or LANGUAGE_ */
	unsigned char tabSize;			/* 2D41h: "Tab size": seg004_0F6D fills up to its multiples; scroll bars move by it, too. 8 */
	char screenSwapping;			/* 2D42h: SWAP_ */
	unsigned char manyLines;		/* 2D43h: 43 or 50 lines */
	unsigned char integerFormat;		/* 2D44h: 0 hexadecimal, 1 decimal, 2 both */
	char unused1;				/* 2D45h */
	unsigned char usualLength;		/* 2D46h: "Range inspect": elements to show; 5 */
	unsigned char realDigits;		/* 2D47h: "Floating precision"; 6 */
	char unused2;				/* 2D48h */
} displayOptions;

typedef struct {				/* CR_HISTORY: 2D49h */
	int recordAll;				/* "Full history" of the History window */
	int unused[30];
} historyOptions;
#endif

#define COLOUR_SETS	7			/* one for each kind of window, and one for menus */
typedef colourSet palette[COLOUR_SETS];		/* CR_COLOURS and the next two */

extern unsigned shellSwapSize;
extern unsigned char chosenMode;
extern char interruptKey, interruptShifts;
extern unsigned char saveGraphics, fewLines;
extern unsigned char remoteSpeed, remotePort;
extern char ignoreCase, useMouse;
extern unsigned char symbolMemory;
extern char allowKeyLog;
extern char chosenLanguage;
extern unsigned char manyLines;
extern int recordAll;
#ifdef PROFILER
extern unsigned char collectingOff;	/* 5F5Ah: nothing is counted now; areas switch it (ACTION_) */
extern unsigned char profileMode;	/* 5F5Eh */
#define MODE_ACTIVE	0		/* a breakpoint at each area, and the time between them is measured */
#define MODE_PASSIVE	1		/* the timer interrupts the program, and the area that it is in gets the tick */
#define MODE_COVERAGE	2		/* only which areas are reached (inferred: INTCOUNT.C counts nothing then) */
extern int ticksPerSecond;		/* 5F5Fh: for MODE_PASSIVE */
extern unsigned char printsGraphics;	/* 5F63h: 1: the printer has the characters of the IBM PC */
extern unsigned nameWidth;		/* 5F64h: columns for the name of an area */
#endif
extern palette palettes[3];			/* 2D87h: for monochrome, for black and white, for colours */
#define PALETTE_MONO	0
#define PALETTE_GREY	1
#define PALETTE_COLOUR	2
extern char sourcePath[81];			/* 2F40h: 83 bytes */
extern char editor[];				/* 2FE5h: 82 bytes: the command that starts the editor */

/* ---- the configuration file, TDCONFIG.TD.
   It begins with the text configurationText, whose last character is a Ctrl-Z, so that TYPE stops there; the mark "cw&rw";
   a byte 1, which has to be 1; and another byte 1, which is not looked at. Then come records, each with this header and
   LENGTH bytes. A record that is not known is skipped. When a block is longer than the program expects, the rest is
   skipped, and when it is shorter only its beginning is replaced, so that files of other versions can be read */
typedef struct {
	unsigned id;					/* CR_ */
	int length;
} recordHeader;
#define CR_COLOURS	0			/* a palette: this one is palettes[0], ... */
#define CR_COLOURS1	1
#define CR_COLOURS2	2
#define CR_OPTIONS	3			/* empty: options follow, up to CR_OPTIONS_END */
#define CR_DIRECTORY	5			/* a source directory, without a 0 at its end. There may be many */
#define CR_EDITOR	6			/* text */
#define CR_SEARCH_DIR	7			/* text: "Turbo directory" */
#define CR_MACROS	8			/* the table of keyboard macros (KEYS.C) */
#define CR_MACRO_KEYS	9			/* their keys */
#define CR_OPTIONS_END	10
#define CR_GENERAL	11			/* generalOptions */
#define CR_SWITCHES	12			/* switchOptions */
#define CR_DISPLAY	13			/* displayOptions */
#define CR_HISTORY	14			/* historyOptions */
#define CR_LAYOUT	0x1000			/* empty: windows follow, up to CR_LAYOUT_END */
#define CR_MANY_LINES	0x1001			/* a byte: 43 or 50 lines */
#define CR_KIND		0x1002			/* a word: W_ */
#define CR_FRAME	0x1003			/* a rectangle: the window's frame, not zoomed */
#define CR_PANE		0x1004			/* a byte: the number of its current pane */
#define CR_CPU_MODE	0x1005			/* a word: how a CPU window shows source lines and instructions */
#define CR_FILE		0x1008			/* text: the name of the file in a File window */
#define CR_WINDOW	0x1009			/* empty: a window follows, up to CR_WINDOW_END */
#define CR_WINDOW_END	0x100A
#define CR_PLACE	0x100B			/* a sourcePlace: what a Module window shows */
#define CR_ZOOMED	0x100C			/* empty, as all that follow */
#define CR_LAYOUT_END	0x100D
#define CR_LONG_REGISTERS 0x100E		/* a CPU or Registers window shows the registers of a 386 */
#define CR_ICON		0x100F
#define CR_CURRENT	0x1010			/* it is the current window */
#define CR_END		0xFFFF
#define TEXT_LIMIT	81			/* bytes of a text that are read */

/* CONFFILE.C (ovr127). All but readHeader() answer 1 when it went well, else 0 */
int far pascal readRecordFromFile(int file, int length, void *to);
int far pascal skipRecord(int file, int length);
int far pascal writeRecordToFile(int file, int id, int length, void *from);
int far pascal findMark(int file);		/* behind the mark, or 0 when the file is no configuration */
int far pascal putStart(int file, char *title);
unsigned far pascal readHeader(int file, int *length);	/* the id */

/* CONFIG.C (ovr128) */
void far pascal nameConfigurationFile(char *name);	/* the one to use from now on; 0: "tdconfig.td" */
int far pascal loadInitialSetup(int colours);	/* reads it at the start; COLOURS is a PALETTE_. 0: it was not found */
char * far askForFileToSave(void);		/* asks for its name: a new block, or 0. Nothing here calls it */
char * far pickExistingConfiguration(void);	/* the same; there must be such a file */
int far restoreConfiguration(void);		/* "Restore options" of the Options menu */
int far storePathName(char *name, int file);	/* a CR_DIRECTORY; for forEach() */

/* what is wanted of a configuration, and what was found in it. The first three are SAVE_ in another order */
#define LOAD_OPTIONS	1
#define LOAD_DIRECTORIES 2
#define LOAD_MACROS	4
#define LOAD_LAYOUT	8
#define LOAD_SWITCHES	0x10			/* switchOptions and displayOptions, without the other options */
#define LOAD_COLOURS	0x20

int far saveConfiguration(char *name, int what);	/* ovr128_0BF4: SAVE_; it disposes of NAME; 0 when it failed */
char * far configurationName(void);			/* ovr128_0EBC */
#define SAVE_OPTIONS	1
#define SAVE_MACROS	2
#define SAVE_LAYOUT	4
int far askSaveConfiguration(void);		/* asks what to save, and in which file */
int far pascal loadWindowsFromFile(char *name);	/* only the windows from a configuration file; 0 for the one in use */

/* ---- a few options (OPTIONS.C, ovr131) */
int far languageAnswer(dialog *d, int item, int event);
void far askArguments(void);
#ifdef PROFILER
int far toggleCollecting(void);		/* "Accumulation": switches collectingOff */
char * far collectingSetting(void);	/* and its text */
#endif
int far askSourcePath(void);
int far buttonForChosenLanguage(void);
int far selectExpressionLanguage(void);
char * far integerFormatSetting(void);
char * far screenSwappingName(void);
void far pascal useSourceDirectories(char *names);
extern char hexText[], bothText[], cText[], pascalText[], assemblerText[], okText[], cancelText[];
extern char useRemote;			/* 2D37h: option -r */
extern unsigned char allowPspSwitch;		/* 2D35h: the option -i (inferred) */
extern colourSet *secondColours;

/* CMDLINE.C (ovr126) */
void far runDebugger(int argc, char **argv);
void far setOption(char *option);
void far earlySwitch(char *option);
extern char savePalette;
extern char configurationRead;

#endif
