/* in 3.0: 76 at 0056 */
/* and in 3.0: 106 at 0000 */
/* SETTINGS.C: what the files of the IDE consist of, and the options with the values of a new project. 2.0 had them in three files, SETTINGS.C,
   LINKOPTS.C and OPTVALUE.C; here they stand in one. The configuration file, the project file and the desktop file (PROJFILE.H) have a title, a
   mark, a version and sections. The list of the options in the project file is in PROJOPTS.C. A file without code */
#include "NAMES30.H"
#include "RTL.H"
#include "SCREEN.H"
#include "IDEWIN.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "DLGVARS.H"
#include "OPTIONS.H"
#include "MOUSE.H"
#include "MENUS.H"
#include "KEYS.H"
#include "PROJECT.H"
#include "PROJFILE.H"
#include "PROJDATE.H"
#include "TRANSFER.H"
#include "COLOURS.H"
#include "EDBUFFER.H"
#include "HELPFILE.H"
#include "STATLINE.H"
#include "STARTDLG.H"

extern struct option far projectOptions[];		/* PROJOPTS.C */

/* the version of the program, with a mark that a program can look for */
struct {
	char mark[6];
	char build[2];
	int version;
	char name[4];
} madeBy = { { '$', '*', '$', '*', '$', '*' }, { 8, 26 }, 0x400, "IDE" };

/* how the files begin */
char fileMark[] = "\1\r\x12\x17\1\x1a";
int projectVersion = 0x701;
char projectFileTitle[] = "Turbo C Project File \x1a";
int contextVersion = 0xA00;
char contextTitle[] = "Turbo C Context File \x1a";
int configVersion = 0xC00;
char configTitle[] = "Turbo C Configuration File \x1a";

/* for a program that changes BC.EXE, as INSTALL does (inferred): the version of what follows; from tablePlace, which is its own offset, it knows
   where the data segment is in the file; then the places of the two directories */
int tableVersion = 0xA00;
void near *tablePlace = (void near *)&tablePlace;
char near *includePlace = (char near *)includeDirectories;
char near *libraryPlace = (char near *)libraryDirectories;

char versionText[] = " Version 3.0 ";

/* the screen */
int screenMode = 0xFF;			/* ANY_MODE of STARTUP.C */
int snowOption = 2;
int screenSize = 25;
int dispatchInterrupt = 0x18;		/* not an option: the vector through which the compiler part calls its near routines
					   (C0_INT_DISPATCH_HANDLER) */
int autoSaveDesktop = 1;
int autoSaveProject = 1;
int alternateKeys = 1;
int commandSet = COMMANDS_NATIVE;

/* Options|Linker|Libraries */
int linkGraphics = 0;
int linkTurboVision = 0;
int linkObjectWindows = LIBRARY_NONE;
int linkClassLibrary = LIBRARY_NONE;
int linkRunTime = LIBRARY_STATIC;

int checkAutoDependencies = 1;
int stopAfter = STOP_AT_ERRORS;
int alwaysCpp = 0;
int autoSaveFiles = 0;
int autoSaveEnvironment = 1;
int createBackups = 1;
int tracking = 2;
int keepOldMessages = 0;
int displaySwapping = 1;

/* the fields of dialogs: numbers as text */
char unusedMemoryText[8] = "";
char emsText[8] = "";
char extendedText[8] = "2000";
char unusedMemoryText2[8] = "1024";
int debugInfo = 0;
char identifierText[4] = "32";
char errorsText[5] = "25";
char warningsText[5] = "100";

/* the names of segments, groups and classes; "*" is the compiler's own name */
char SEGMENT_NAME_BOXES[SEGMENT_NAMES][30] = { "*", "*", "*", "*", "*", "*", "*", "*", "*", "*", "*", "*" };

char definesText[127] = "";
char tabSizeText[4] = "8";
char includeDirectories[128] = "C:\\BORLANDC\\INCLUDE";
char outputDirectory[68] = "";
char libraryDirectories[128] = "C:\\BORLANDC\\LIB";
char programArguments[128] = "";
char farThresholdText[8] = "32767";
char codePackSizeText[8] = "4096";
char segmentAlignText[8] = "512";
char heapSizeText[20] = "64";
char pageSizeText[20] = "16";		/* of a library */
int extendedDictionary = 0;

/* Options|Environment|Desktop */
int saveHistories = 1;
int saveClipboard = 0;
int saveWatches = 0;
int saveBreakpoints = 0;
int saveOpenWindows = 1;
int saveClosedWindows = 1;

/* Options|Environment|Startup: the drive and the memory for swapping; -1: all there is */
char swapDriveText[3] = "";
int memoryForEms = -1;
int extendedReserve = -1;
int extendedSize = 2000;
int unusedSize = 0;

/* What the IDE tells the linker. The linker copies these 38 bytes to its own options (bc30/tlink/src/core/IDEHOST.ASM); their order is that of its
   variables */
int LINK_PARAMETERS = 3;		/* the version of this block */
char mapFileKind = 0;
char linkLines = 0;
char linkCaseSensitive = 1;
char linkInitSegments = 0;
char linkWarnDuplicates = 0;
char linkDefaultLibraries = 0;
char linkForDebug = 0;
char link32Bit = 0;
char linkPackCode = 0;
char linkCaseExports = 0;
char linkPlatform = 0;
char linkFileKind = 0;
char linkWarnNoStack = 0;
char commonSubexpressions;		/* of the dialog Optimizations; the only one here without a value */
char linkUnknown[2] = { 0, 0 };		/* the linker does not look at them */
char linkOldDebugFormat = 0;
long linkImageLimit = 0;
int far *linkText = 0;
int linkObjects = 0;
int linkOutput = 0;
int linkMap = 0;
int linkLibraries = 0;
int linkDefinition = 0;
int linkLibraryPaths = 0;
unsigned codePackSize = 8192;
unsigned segmentAlign = 512;
int compressDebugInfo = 0;

long prologKind = PROLOG_DOS;
long outputKind = OUTPUT_DOS;
int afterCompiling = RUN_LINKER;
int importLibraryKind = LIBRARY_FROM_DLL;
int assumeSsIsDs = SS_BY_MODEL;
char sourceDirectories[127] = "";		/* directories in which the debugger looks for a source file: from a switch, and option 326 */
char far unusedText[127] = "";			/* option 321 of the project file */
char dottedExtension[1] = { '.' };		/* the next one is its end */
char defaultExtension[4] = "CPP";
int activeHelpFile = 0;
int spareSetting = -31;			/* nobody uses it */

/* the options of the configuration file. Behind a number the size in the file. main() reads the first seven by itself (CONFIG.C) */
struct option environmentOptions[] = {
	{ 413, 2, &startupSnow },
	{ 415, 2, &startupMode },
	{ 426, 2, &startupDual },
	{ 427, 2, &startupPalette },
	{ 3020, 3, swapDriveText },
	{ 209, 2, &extendedSize },
	{ 207, 2, &memoryForEms },
	{ 428, 0, 0 },
	{ 401, 2, &autoSaveFiles },
	{ 402, 2, &createBackups },
	{ 405, 1, &tabSize },
	{ 406, 2, &autoSaveEnvironment },
	{ 407, 2, &screenSize },
	{ 408, 2, &buttonsSwapped },
	{ 409, 2, &doubleClickTime },
	{ 410, 2, &commandSet },
	{ 412, 4, tabSizeText },
	{ 416, 2, &textFlags },
	{ 417, 2, &rightButtonDoes },
	{ 429, 2, &spareSetting },
	{ 418, 2, &autoSaveDesktop },
	{ 419, 2, &findFlags },
	{ 420, 2, &autoSaveProject },
	{ 421, 1, &messageTracking },
	{ 422, 2, &saveHistories },
	{ 423, 2, &saveClipboard },
	{ 424, 2, &saveWatches },
	{ 425, 2, &saveBreakpoints },
	{ 3002, 2, &saveOpenWindows },
	{ 3003, 2, &saveClosedWindows },
	{ SPARE_BLOCK, 0, &spareBlock },
	{ END_OF_LIST, 0, 0 }
};

/* the sections of the three files, each list with its end. The number 0 for the size: it is found when the file is written */
struct section sections[] = {
	/* the configuration file */
	{ IDE_OPTIONS, 0, environmentOptions },
	{ EDITOR_KEYS, 0, alternateEditorKeys },
	{ CUA_KEYS, 0, cuaEditorKeys },
	{ COLOUR_TABLES, 0, colourTables },
	{ END_OF_LIST, 0, 0 },

	/* the project file */
	{ PROJECT_OPTIONS, 0, projectOptions },
	{ PROJECT_DATE, 0, &projectChanged },
	{ TRANSFER_ITEMS, 0, transferPrograms },
	{ PROJECT_NOTES, 0, 0 },
	{ PROJECT_ITEMS, 0, &projectItems },
	{ PROJECT_FILES, 0, &knownFiles },
	{ PROJECT_TEXTS, 0, &itemTexts },
	{ END_OF_LIST, 0, 0 },

	/* the desktop file */
	{ WINDOWS_OF_FILES, 0, &desktopWindows },
	{ 101, 0, &nameField },
	{ 118, 0, &argumentsField },
	{ 119, 0, &enterProgramParametersField },
	{ 120, 0, &textToFindField },
	{ 121, 0, &newTextField },
	{ 122, 0, &addItemNameField },
	{ 123, 0, &commandLineOptionsField },
	{ 124, 0, &watchExpressionField },
	{ 125, 0, &conditionField },
	{ SPARE_SECTION, 0, &spareSection },
	{ CLOSED_WINDOWS, 0, 0 },
	{ DESKTOP_WINDOWS, 0, 0 },
	{ CLIPBOARD_TEXT, 0, 0 },
	{ WATCH_TEXTS, 0, 0 },
	{ WATCH_LIST, 0, 0 },
	{ BREAKPOINT_LIST, 0, 0 },
	{ END_OF_LIST, 0, 0 }
};
