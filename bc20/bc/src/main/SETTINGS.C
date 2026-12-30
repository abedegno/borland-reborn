/* target: seg007 */
/* opts: -mm -p -Y -O -Z -d -y */
/* SETTINGS.C: what the files of the IDE consist of. The configuration file, the project file and the desktop file (PROJFILE.H) have a title, a
   mark, a version and sections; here are these, the options that two of the sections hold, and the options of the environment that are in no
   other file. PRJCFG has the same data for its part (bc20/prjcfg, PRJDATA.C), and BCINST changes the options in BC.EXE by the
   same numbers. A file without code */
#include "RTL.H"
#include "SCREEN.H"
#include "IDEWIN.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "OPTIONS.H"
#include "WARNINGS.H"
#include "MOUSE.H"
#include "MENUS.H"
#include "PROJECT.H"
#include "PROJFILE.H"
#include "PROJDATE.H"
#include "TRANSFER.H"
#include "COLOURS.H"
#include "EDBUFFER.H"

/* the compiler's options that no dialog has */
extern unsigned char OPTION_BLOCK;
extern unsigned char NEAR_HELPER_CALLS;
extern unsigned char OPTION_ERROR_LIMIT;
extern unsigned char OPTION_WARNING_LIMIT;
extern signed char NAME_LIMIT[];			/* the two bytes behind it are not known */
extern unsigned char OPTION_NO_AUTODEPEND;
extern unsigned char COMPILER_MODE;
extern unsigned char OPTION_COMPILE_VIA_ASM;
extern unsigned char OPTION_FLAGS;
extern unsigned int FAR_DATA_THRESHOLD;

extern unsigned char far EDITORKEYS[];			/* EDITKEYS.ASM */

#ifdef TC101
extern unsigned char OPTION_OVERLAY_CODE, OPTION_DS_NOT_SS;

char outputKind = 0;			/* 1: with overlays */
#endif

/* the version of the program, with a mark that a program can look for */
struct {
	char mark[6];
	char build[2];
	int version;
	char name[4];
#ifdef TC101
} madeBy = { { '$', '*', '$', '*', '$', '*' }, { 1, 61 }, 0x206, "IDE" };
#else
} madeBy = { { '$', '*', '$', '*', '$', '*' }, { 3, 38 }, 0x300, "IDE" };
#endif

/* how the files begin */
char fileMark[] = "\1\r\x12\x17\1\x1a";
#ifdef TC101
int projectVersion = 0x700;
#else
int projectVersion = 0x701;
#endif
char projectFileTitle[] = "Turbo C Project File \x1a";
int contextVersion = 0x900;
char contextTitle[] = "Turbo C Context File \x1a";
#ifdef TC101
int configVersion = 0xA00;
#else
int configVersion = 0xB00;
#endif
char configTitle[] = "Turbo C Configuration File \x1a";

/* for BCINST: the version of what follows, and from the address of tablePlace here and in the file it knows where DGROUP is there; then the
   place of the list of sections */
#ifdef TC101
int tableVersion = 0x800;
#else
int tableVersion = 0x900;
#endif
void far *tablePlace = &tablePlace;
struct section *sectionTable = sections;

#ifdef TC101
char versionText[] = " Version 1.01";
#else
char versionText[] = " Version 2.0 ";
#endif

/* options of the environment */
int screenMode = 0xFF;			/* ANY_MODE of STARTUP.C */
int snowOption = 2;
int screenSize = 25;
int dispatchInterrupt = 0x18;		/* not an option, and not of the floating point emulator: the vector through which the compiler
					   part calls its near routines, an INT and a byte (C0_INT_DISPATCH_HANDLER) */
int autoSaveDesktop = 1;
int autoSaveProject = 1;
#ifndef TC101
int saveHistories = 1;
int saveClipboard = 1;
int saveWatches = 0;
int saveBreakpoints = 0;
#endif

/* the memory for swapping; -1: all there is */
int memoryForEms = -1;
int extendedReserve = -1;
int extendedSize = -1;

#ifndef TC101
int unusedKind = 0x8000;		/* nobody uses it */
int prologKind = PROLOG_DOS;
int outputKind = OUTPUT_DOS;
int importLibraryKind = LIBRARY_FROM_DLL;
int assumeSsIsDs = SS_BY_MODEL;
char sourceDirectories[127] = "";		/* directories in which the debugger looks for a source file: from a switch, and option 326 */
#endif

/* the options of the configuration file. Behind a number the size in the file */
struct option environmentOptions[] = {
	{ 401, 2, &autoSaveFiles },
	{ 402, 2, &createBackups },
	{ 405, 1, &tabSize },
	{ 406, 2, &autoSaveEnvironment },
	{ 407, 2, &screenSize },
	{ 408, 2, &buttonsSwapped },
	{ 409, 2, &doubleClickTime },
#ifdef TC101
	{ 410, 2, &shortMenus },
#endif
	{ 412, 4, tabSizeText },
	{ 413, 2, &snowOption },
	{ 415, 2, &screenMode },
	{ 416, 2, &textFlags },
	{ 417, 2, &rightButtonDoes },
	{ 418, 2, &autoSaveDesktop },
	{ 419, 2, &findFlags },
	{ 420, 2, &autoSaveProject },
	{ 421, 1, &messageTracking },
#ifndef TC101
	{ 422, 2, &saveHistories },
	{ 423, 2, &saveClipboard },
	{ 424, 2, &saveWatches },
	{ 425, 2, &saveBreakpoints },
#endif
	{ END_OF_LIST, 0, 0 }
};

/* the options of the project file */
struct option projectOptions[] = {
	{ 201, 2, &stopAfter },
	{ 202, 2, &keepOldMessages },
	{ 203, 2, &checkAutoDependencies },
	{ 204, 2, &displaySwapping },
	{ 205, 2, &debugInfo },
	{ 206, 2, &linkGraphics },
	{ 207, 2, &memoryForEms },
	{ 208, 2, &extendedReserve },
	{ 209, 2, &extendedSize },
	{ 210, 2, &inspectInherited },
	{ 211, 2, &inspectMethods },
	{ 212, 2, &inspectNumbers },
	{ 214, 2, &heapSize },
#ifndef TC101
	{ 215, 2, &importLibraryKind },
#endif
	{ 241, 1, &mapFileKind },
	{ 242, 1, &linkInitSegments },
	{ 243, 1, &linkDefaultLibraries },
	{ 244, 1, &linkCaseSensitive },
	{ 245, 1, &linkWarnDuplicates },
#ifdef TC101
	{ 246, 1, &outputKind },
#else
	{ 246, 2, &outputKind },
#endif
	{ 247, 1, &linkWarnNoStack },
#ifndef TC101
	{ 248, 1, &linkPackCode },
	{ 249, 1, &linkCaseExports },
	{ 250, 2, &codePackSize },
	{ 1200, 2, &segmentAlign },
#endif
	{ 251, 1, &OPTION_BLOCK },
	{ 252, 1, &OPTION_MEMORY_MODEL },
	{ 253, 1, &OPTION_TARGET_CPU },
	{ 254, 1, &NEAR_HELPER_CALLS },
	{ 255, 1, &BCC_PACK_FLAG },
	{ 256, 1, &OPTION_FLOAT_MODE },
	{ 257, 1, &OPTION_FAST_FLOAT },
	{ 259, 1, &LANGUAGE_MODE },
	{ 260, 1, &UNSIGNED_CHAR },
	{ 261, 1, &COMMENT_NESTED },
	{ 262, 1, &warningsOn },
	{ 263, 1, &OPTION_ERROR_LIMIT },
	{ 264, 1, &OPTION_WARNING_LIMIT },
	{ 265, 1, NAME_LIMIT },
	{ 266, 1, NAME_LIMIT + 1 },
	{ 267, 1, NAME_LIMIT + 2 },
	{ 268, 1, &OPTION_NO_AUTODEPEND },
	{ 269, 1, &OPTION_STACK_CHECK },
	{ 270, 1, &OPTION_SOURCE_DEBUG },
	{ 271, 1, &OPTION_LINE_NUMBERS },
	{ 272, 1, &OPTION_OPTIMIZE_SPEED },
	{ 273, 1, &OPTIMIZE_ENABLED },
	{ 274, 1, &OPTION_SUPPRESS_RELOADS },
	{ 275, 1, &OPTION_CALLING_CONVENTION },
	{ 276, 1, &OPTION_STANDARD_FRAME },
	{ 277, 1, &OPTION_REGISTER_VARS },
	{ 278, 1, &OPTION_MERGE_STRINGS },
#ifdef TC101
	{ 279, 1, &OPTION_OVERLAY_CODE },
#else
	{ 279, 2, &prologKind },
#endif
	{ 280, 1, &HUGE_PTR_AHSHIFT_MODE },
#ifdef TC101
	{ 281, 1, &OPTION_DS_NOT_SS },
#else
	{ 281, 2, &assumeSsIsDs },
#endif
	{ 282, 1, &COMPILER_MODE },
	{ 283, 1, &OPTION_COMPILE_VIA_ASM },
	{ 284, 1, &OPTION_UNDERSCORES },
	{ 285, 1, &OPTION_FLAGS },
	{ 286, 1, &VTABLE_MODE },
	{ 287, 1, &OPTION_ENUMS_AS_INT },
	{ 288, 1, &OPTION_EXPAND_INLINES },
#ifndef TC101
	{ 290, 1, &PCH_OPTION_MODE },
	{ 291, 1, &OPTION_FLAG },
	{ 292, 1, &OPTION_COMDEFS },
	{ 293, 1, &OPTION_AUTO_FAR_DATA },
	{ 294, 2, &FAR_DATA_THRESHOLD },
	{ 295, 0, 0 },
#endif
	{ 299, 2, &alwaysCpp },
	{ 601, 1, WARNING(WARN_ATT) },
	{ 619, 1, WARNING(WARN_BBF) },
	{ 602, 1, WARNING(WARN_BDF) },
	{ 603, 1, WARNING(WARN_BEI) },
	{ 604, 1, WARNING(WARN_SCP) },
	{ 605, 1, WARNING(WARN_LIN) },
	{ 606, 1, WARNING(WARN_LVC) },
	{ 607, 1, WARNING(WARN_LVC2) },
	{ 608, 1, WARNING(WARN_LVC3) },
	{ 609, 1, WARNING(WARN_LVC4) },
	{ 610, 1, WARNING(WARN_RET) },
	{ 611, 1, WARNING(WARN_NCI) },
	{ 612, 1, WARNING(WARN_INL) },
	{ 613, 1, WARNING(WARN_OBI) },
	{ 614, 1, WARNING(WARN_OFP) },
	{ 615, 1, WARNING(WARN_OVL) },
	{ 616, 1, WARNING(WARN_PIN) },
	{ 617, 1, WARNING(WARN_OMF) },
	{ 620, 1, WARNING(WARN_DCL) },
	{ 621, 1, WARNING(WARN_AMB) },
	{ 622, 1, WARNING(WARN_AMP) },
	{ 623, 1, WARNING(WARN_PAR) },
	{ 624, 1, WARNING(WARN_ASC) },
	{ 625, 1, WARNING(WARN_ASM) },
	{ 626, 1, WARNING(WARN_BGT) },
	{ 627, 1, WARNING(WARN_PRO) },
	{ 628, 1, WARNING(WARN_PRO2) },
	{ 629, 1, WARNING(WARN_CLN) },
	{ 630, 1, WARNING(WARN_CPT) },
	{ 631, 1, WARNING(WARN_DEF) },
	{ 632, 1, WARNING(WARN_RNG) },
	{ 633, 1, WARNING(WARN_DUP) },
	{ 634, 1, WARNING(WARN_PIA) },
	{ 635, 1, WARNING(WARN_RVL) },
	{ 636, 1, WARNING(WARN_SIG) },
	{ 654, 1, WARNING(WARN_NOD) },
	{ 637, 1, WARNING(WARN_EFF) },
	{ 638, 1, WARNING(WARN_AUS) },
	{ 639, 1, WARNING(WARN_ILL) },
	{ 640, 1, WARNING(WARN_SUS) },
	{ 641, 1, WARNING(WARN_RCH) },
	{ 642, 1, WARNING(WARN_RPT) },
	{ 643, 1, WARNING(WARN_STV) },
	{ 644, 1, WARNING(WARN_VRT) },
	{ 645, 1, WARNING(WARN_BIG) },
	{ 646, 1, WARNING(WARN_UCP) },
	{ 647, 1, WARNING(WARN_USE) },
	{ 648, 1, WARNING(WARN_ZDI) },
	{ 649, 1, WARNING(WARN_BCS) },
	{ 650, 1, WARNING(WARN_STU) },
	{ 651, 1, WARNING(WARN_EXT) },
	{ 652, 1, WARNING(WARN_BFS) },
	{ 653, 1, WARNING(WARN_DPU) },
	{ 655, 1, WARNING(WARN_FDT) },
	{ 656, 1, WARNING(WARN_EAS) },
	{ 657, 1, WARNING(WARN_HID) },
	{ 658, 1, WARNING(WARN_NCF) },
#ifndef TC101
	{ 659, 1, WARNING(WARN_IAS) },
#endif
	{ 301, 68, outputDirectory },
	{ 302, 128, includeDirectories },
	{ 303, 128, libraryDirectories },
	{ 304, 4, identifierText },
	{ 305, 5, errorsText },
	{ 306, 5, warningsText },
	{ 307, 127, definesText },
	{ 308, 30, codeSegmentName },
	{ 309, 30, codeGroupName },
	{ 310, 30, codeClassName },
	{ 311, 30, dataSegmentName },
	{ 312, 30, dataGroupName },
	{ 313, 30, dataClassName },
	{ 314, 30, bssSegmentName },
	{ 315, 30, bssGroupName },
	{ 316, 30, bssClassName },
#ifndef TC101
	{ 317, 30, farSegmentName },
	{ 318, 30, farGroupName },
	{ 319, 30, farClassName },
#endif
	{ 320, 128, programArguments },
#ifndef TC101
	{ 324, 8, farThresholdText },
	{ 325, 8, codePackSizeText },
	{ 326, 127, sourceDirectories },
#endif
	{ 323, 5, dottedExtension },
	{ END_OF_LIST, 0, 0 }
};

/* the sections of the three files, each list with its end. The number 0 for the size: it is found when the file is written */
struct section sections[] = {
	/* the configuration file */
	{ IDE_OPTIONS, 0, environmentOptions },
	{ EDITOR_KEYS, 0, EDITORKEYS },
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
#ifndef TC101
	{ 124, 0, &watchExpressionField },
	{ 125, 0, &conditionField },
#endif
	{ CLOSED_WINDOWS, 0, 0 },
	{ DESKTOP_WINDOWS, 0, 0 },
	{ CLIPBOARD_TEXT, 0, 0 },
#ifndef TC101
	{ WATCH_TEXTS, 0, 0 },
	{ WATCH_LIST, 0, 0 },
	{ BREAKPOINT_LIST, 0, 0 },
#endif
	{ END_OF_LIST, 0, 0 }
};
