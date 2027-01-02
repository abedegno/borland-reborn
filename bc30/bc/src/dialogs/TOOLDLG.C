/* in 3.0: 80 at 0000 */
/* opts in 3.0: -mm -zRTOOLDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* TOOLDLG.C: dialogs of the Options menu for make, linker, librarian, debugger, names of segments and directories; the arguments of Run,
   Compile|Information, and Help|Active file */
#include "NAMES30.H"
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "DLGVARS.H"
#include "HELPFILE.H"
#include "IDEMAIN.H"
#include "LIBRARY.H"
#include "LINKER.H"
#include "OPTIONS.H"

/* ---- Options|Make */
static char breakMakeOnText[] = "Break Make On                ";
static char makeWarningsText[] = "~Warnings                ";
static char makeErrorsText[] = "~Errors                  ";
static char fatalErrorsText[] = "~Fatal errors            ";
static char allSourcesProcessedText[] = "~All sources processed   ";
static char afterCompilingText[] = "After Compiling              ";
static char stopText[] = "~Stop                    ";
static char runLinkerText[] = "~Run linker              ";
static char runLibrarianText[] = "Run ~librarian           ";
static char generateImportLibraryText[] = "Generate Import Library      ";
static char makeNoText[] = "~No                      ";
static char useDllFileExportsText[] = "~Use DLL file exports    ";
static char useDefFileExportsText[] = "Use ~DEF file exports    ";
static char checkAutoDependenciesText[] = "~Check auto-dependencies ";
static caption breakMakeOnTitle = { 3, 2, 0, breakMakeOnText };
static choice breakMakeOnChoices[] = {
	{ { 3, 3, 0, HC_BREAK_MAKE_ON, hintStopAtWarnings }, makeWarningsText, 0 },
	{ { 3, 4, 0, HC_BREAK_MAKE_ON, hintStopAtErrors }, makeErrorsText, 1 },
	{ { 3, 5, 0, HC_BREAK_MAKE_ON, hintStopAtFatalErrors }, fatalErrorsText, 2 },
	{ { 3, 6, 0, HC_BREAK_MAKE_ON, hintAllSourcesProcessed }, allSourcesProcessedText, 3 }
};
static radioGroup breakMakeOnGroup = { &stopAfter, 2, 4, breakMakeOnChoices, &breakMakeOnTitle };
static caption afterCompilingTitle = { 3, 8, 0, afterCompilingText };
static choice afterCompilingChoices[] = {
	{ { 3, 9, 0, HC_AFTER_COMPILING, hintStopCompiled }, stopText, 0 },
	{ { 3, 10, 0, HC_AFTER_COMPILING, hintRunLinker }, runLinkerText, 1 },
	{ { 3, 11, 0, HC_AFTER_COMPILING, hintRunLibrarian }, runLibrarianText, 2 }
};
static radioGroup afterCompilingGroup = { &afterCompiling, 2, 3, afterCompilingChoices, &afterCompilingTitle };
static caption generateImportLibraryTitle = { 3, 13, 0, generateImportLibraryText };
static choice generateImportLibraryChoices[] = {
	{ { 3, 14, 0, HC_GENERATE_IMPORT_LIBRARY, hintImportLibraryNone }, makeNoText, 0 },
	{ { 3, 15, 0, HC_GENERATE_IMPORT_LIBRARY, hintImportLibraryFromDll }, useDllFileExportsText, 1 },
	{ { 3, 16, 0, HC_GENERATE_IMPORT_LIBRARY, hintImportLibraryFromDef }, useDefFileExportsText, 2 }
};
static radioGroup generateImportLibraryGroup = { &importLibraryKind, 2, 3, generateImportLibraryChoices, &generateImportLibraryTitle };
static checkBox checkAutoDependenciesBox[] = {
	{ { 3, 18, 0, HC_CHECK_AUTO_DEPENDENCIES, hintCheckAutoDependencies }, checkAutoDependenciesText,
	  &checkAutoDependencies, 2, 1, 0, 0, 0, 0, 0 }
};
static button makeOk = { { 34, 9, 0, HC_OK, hintOk }, okText, pressedOk };
static button makeCancel = { { 34, 13, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button makeHelp = { { 34, 17, 0, HC_MAKE_HELP, hintDialogHelp }, helpText, pressHelp };
static control makeControls[] = {
	{ CK_RADIO, &breakMakeOnGroup },
	{ CK_RADIO, &afterCompilingGroup },
	{ CK_RADIO, &generateImportLibraryGroup },
	{ CK_CHECK, checkAutoDependenciesBox },
	{ CK_BUTTON, &makeOk },
	{ CK_BUTTON, &makeCancel },
	{ CK_BUTTON, &makeHelp }
};
static char makeWindowTitle[] = " Make ";
dialog makeDialog = { DIALOG_SHAPE(makeWindowTitle, 44, 19),
	&makeOk, 7, makeControls };

/* ---- Options|Linker */

static char mapFileText[] = "Map File              ";
static char offText[] = "O~ff              ";
static char segmentsText[] = "~Segments         ";
static char publicsText[] = "~Publics          ";
static char detailedText[] = "~Detailed         ";
static char outputText[] = "Output                ";
char standardDosExeText[] = "S~tandard DOS EXE ";
char overlaidDosExeText[] = "O~verlaid DOS EXE ";
char windowsExeText[] = "Windows E~XE      ";
char windowsDllText[] = "Wind~ows DLL      ";
static char optionsText[] = "Options                     ";
static char initializeSegmentsText[] = "~Initialize segments    ";
static char defaultLibrariesText[] = "Default ~libraries      ";
static char warnDuplicateSymbolsText[] = "~Warn duplicate symbols ";
static char noStackWarningText[] = "\"~No stack\" warning     ";
static char caseSensitiveLinkText[] = "~Case-sensitive link    ";
static char caseSensitiveExportsText[] = "Cas~e-sensitive exports ";
static char packCodeSegmentsText[] = "P~ack code segments     ";
static char compressDebugInfoText[] = "Comp~ress debug info    ";
static char linkerCodePackSizeText[] = "Code Pack Si~ze    ";
static char segmentAlignmentText[] = "Seg~ment Alignment ";
static choice mapFileChoices[] = {
	{ { 3, 3, 0, HC_MAP_FILE, hintMapOff }, offText, 0 },
	{ { 3, 4, 0, HC_MAP_FILE, hintMapSegments }, segmentsText, 1 },
	{ { 3, 5, 0, HC_MAP_FILE, hintMapPublics }, publicsText, 2 },
	{ { 3, 6, 0, HC_MAP_FILE, hintMapDetailed }, detailedText, 3 }
};
static caption mapFileTitle = { 3, 2, 0, mapFileText };
static radioGroup mapFileGroup = { &mapFileKind, 1, 4, mapFileChoices, &mapFileTitle };
static choice linkerOutputChoices[] = {
	{ { 3, 10, 0, HC_OUTPUT_DOS, hintOutputDos }, standardDosExeText, 0x8000L },
	{ { 3, 11, 0, HC_OUTPUT_DOS, hintOutputOverlaid }, overlaidDosExeText, 1 },
	{ { 3, 12, 0, HC_OUTPUT_DOS, hintOutputWindows }, windowsExeText, 0x700 },
	{ { 3, 13, 0, HC_OUTPUT_DOS, hintOutputWindowsDll }, windowsDllText, 0x4800 }
};
static caption linkerOutputTitle = { 3, 9, 0, outputText };
static radioGroup linkerOutputGroup = { &outputKind, 4, 4, linkerOutputChoices, &linkerOutputTitle };
static checkBox linkerBoxes[] = {
	{ { 27, 3, 0, HC_INITIALIZE_SEGMENTS, hintInitializeSegments }, initializeSegmentsText,
	  &linkInitSegments, 1, 1, 0, 7, 1, 7, 1 },
	{ { 27, 4, 0, HC_DEFAULT_LIBRARIES, hintDefaultLibraries }, defaultLibrariesText,
	  &linkDefaultLibraries, 1, 0, 1, 0, 2, 0, 2 },
	{ { 27, 5, 0, HC_PACK_CODE_SEGMENTS, hintPackCodeSegments }, packCodeSegmentsText,
	  &linkPackCode, 1, 1, 0, 1, 3, 1, 3 },
	{ { 27, 6, 0, HC_WARN_DUPLICATE_SYMBOLS, hintWarnDuplicateSymbols }, warnDuplicateSymbolsText,
	  &linkWarnDuplicates, 1, 1, 0, 2, 4, 2, 4 },
	{ { 27, 7, 0, HC_NO_STACK_WARNING, hintNoStackWarning }, noStackWarningText,
	  &linkWarnNoStack, 1, 0, 1, 3, 5, 3, 5 },
	{ { 27, 8, 0, HC_CASE_SENSITIVE_LINK, hintCaseSensitiveLink }, caseSensitiveLinkText,
	  &linkCaseSensitive, 1, 1, 0, 4, 6, 4, 6 },
	{ { 27, 9, 0, HC_CASE_SENSITIVE_EXPORTS, hintCaseSensitiveExports }, caseSensitiveExportsText,
	  &linkCaseExports, 1, 1, 0, 5, 7, 5, 7 },
	{ { 27, 10, 0, HC_COMPRESS_DEBUG_INFO, hintCompressDebugInfo }, compressDebugInfoText,
	  &compressDebugInfo, 2, 1, 0, 6, 0, 6, 0 }
};
static caption optionsTitle = { 27, 2, 0, optionsText };
static checkGroup linkerChecks = { 0, 8, linkerBoxes, &optionsTitle };
static caption codePackSizeTitle = { 27, 12, 0, linkerCodePackSizeText };
static inputField codePackSizeField = { { 46, 12, 9, HC_CODE_PACK_SIZE, hintCodePackSize },
	codePackSizeText, 7, 0, checkCodePackSize, 0, &codePackSizeTitle };
static caption segmentAlignmentTitle = { 27, 13, 0, segmentAlignmentText };
static inputField segmentAlignmentField = { { 46, 13, 9, HC_SEGMENT_ALIGNMENT, hintSegmentAlignment },
	segmentAlignText, 7, 0, checkSegmentAlignEntry, 0, &segmentAlignmentTitle };
static button linkerOk = { { 22, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button linkerCancel = { { 34, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button linkerHelp = { { 46, 15, 0, HC_LINKER_HELP, hintDialogHelp }, helpText, pressHelp };
static control linkerControls[] = {
	{ CK_RADIO, &mapFileGroup },
	{ CK_CHECKS, &linkerChecks },
	{ CK_RADIO, &linkerOutputGroup },
	{ CK_INPUT, &codePackSizeField },
	{ CK_INPUT, &segmentAlignmentField },
	{ CK_BUTTON, &linkerOk },
	{ CK_BUTTON, &linkerCancel },
	{ CK_BUTTON, &linkerHelp }
};
static char linkerWindowTitle[] = " Linker ";
dialog linkerDialog = { DIALOG_SHAPE(linkerWindowTitle, 56, 16),
	&linkerOk, 8, linkerControls, closeOptionsDialog };

/* ---- Options|Linker|Libraries */

static char librariesText[] = "Libraries             ";
static char graphicsLibraryText[] = "~Graphics library ";
static char turboVisionText[] = "Turbo ~Vision     ";
static char objectWindowsLibraryText[] = "ObjectWindows Library ";
static char objectWindowsNoneText[] = "N~one             ";
static char objectWindowsStaticText[] = "S~tatic           ";
static char objectWindowsDynamicText[] = "D~ynamic          ";
static char containerClassLibraryText[] = "Container Class Library    ";
static char noneText[] = "~None                  ";
static char staticText[] = "~Static                ";
static char dynamicText[] = "~Dynamic               ";
static char standardRunTimeLibrariesText[] = "Standard Run-time Libraries ";
static char runTimeNoneText[] = "Non~e                  ";
static char runTimeStaticText[] = "Stat~ic                ";
static char runTimeDynamicText[] = "Dyn~amic               ";
static checkBox librariesBoxes[] = {
	{ { 3, 3, 0, HC_GRAPHICS_LIBRARY, hintGraphicsLibrary }, graphicsLibraryText,
	  &linkGraphics, 2, 1, 0, 1, 1, 1, 1 },
	{ { 3, 4, 0, HC_TURBO_VISION, hintTurboVision }, turboVisionText,
	  &linkTurboVision, 2, 1, 0, 0, 0, 0, 0 }
};
static caption librariesTitle = { 3, 2, 0, librariesText };
static checkGroup librariesChecks = { 0, 2, librariesBoxes, &librariesTitle };
static caption containerClassLibraryTitle = { 27, 2, 0, containerClassLibraryText };
static choice containerClassLibraryChoices[] = {
	{ { 27, 3, 0, HC_LIBRARY_CLASS, hintClassLibraryNone }, noneText, 0 },
	{ { 27, 4, 0, HC_LIBRARY_CLASS, hintClassLibraryStatic }, staticText, 1 },
	{ { 27, 5, 0, HC_LIBRARY_CLASS, hintClassLibraryDynamic }, dynamicText, 2 }
};
static radioGroup containerClassLibraryGroup = { &linkClassLibrary, 2, 3, containerClassLibraryChoices, &containerClassLibraryTitle };
static caption objectWindowsLibraryTitle = { 3, 7, 0, objectWindowsLibraryText };
static choice objectWindowsLibraryChoices[] = {
	{ { 3, 8, 0, HC_LIBRARY_OBJECT_WINDOWS, hintObjectWindowsNone }, objectWindowsNoneText, 0 },
	{ { 3, 9, 0, HC_LIBRARY_OBJECT_WINDOWS, hintObjectWindowsStatic }, objectWindowsStaticText, 1 },
	{ { 3, 10, 0, HC_LIBRARY_OBJECT_WINDOWS, hintObjectWindowsDynamic }, objectWindowsDynamicText, 2 }
};
static radioGroup objectWindowsLibraryGroup = { &linkObjectWindows, 2, 3, objectWindowsLibraryChoices, &objectWindowsLibraryTitle };
static caption standardRunTimeLibrariesTitle = { 27, 7, 0, standardRunTimeLibrariesText };
static choice standardRunTimeLibrariesChoices[] = {
	{ { 27, 8, 0, HC_LIBRARY_RUN_TIME, hintRunTimeNone }, runTimeNoneText, 0 },
	{ { 27, 9, 0, HC_LIBRARY_RUN_TIME, hintRunTimeStatic }, runTimeStaticText, 1 },
	{ { 27, 10, 0, HC_LIBRARY_RUN_TIME, hintRunTimeDynamic }, runTimeDynamicText, 2 }
};
static radioGroup standardRunTimeLibrariesGroup = { &linkRunTime, 2, 3, standardRunTimeLibrariesChoices, &standardRunTimeLibrariesTitle };
static button librariesOk = { { 21, 12, 0, HC_OK, hintOk }, okText, pressedOk };
static button librariesCancel = { { 33, 12, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button librariesHelp = { { 45, 12, 0, HC_LINKER_HELP, hintDialogHelp }, helpText, pressHelp };
static control librariesControls[] = {
	{ CK_CHECKS, &librariesChecks },
	{ CK_RADIO, &containerClassLibraryGroup },
	{ CK_RADIO, &objectWindowsLibraryGroup },
	{ CK_RADIO, &standardRunTimeLibrariesGroup },
	{ CK_BUTTON, &librariesOk },
	{ CK_BUTTON, &librariesCancel },
	{ CK_BUTTON, &librariesHelp }
};
static char librariesWindowTitle[] = " Libraries ";
dialog librariesDialog = { DIALOG_SHAPE(librariesWindowTitle, 55, 13),
	&librariesOk, 7, librariesControls, closeOptionsDialog };

/* ---- Options|Librarian */

static char librarianOptionsText[] = "Options                          ";
static char generateListFileText[] = "~Generate list file          ";
static char caseSensitiveLibraryText[] = "~Case sensitive library      ";
static char purgeCommentRecordsText[] = "~Purge comment records       ";
static char createExtendedDictionaryText[] = "Create ~extended dictionary  ";
static char libraryPageSizeText[] = "~Library Page Size ";
static caption librarianOptionsTitle = { 3, 2, 0, librarianOptionsText };
static checkBox librarianBoxes[] = {
	{ { 3, 3, 0, HC_GENERATE_LIST_FILE, hintGenerateListFile }, generateListFileText,
	  &makeListing, 1, 1, 0, 3, 1, 3, 1 },
	{ { 3, 4, 0, HC_CASE_SENSITIVE_LIBRARY, hintCaseSensitiveLibrary }, caseSensitiveLibraryText,
	  &casesens, 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 5, 0, HC_PURGE_COMMENT_RECORDS, hintPurgeCommentRecords }, purgeCommentRecordsText,
	  &zeroflag, 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 6, 0, HC_CREATE_EXTENDED_DICTIONARY, hintCreateExtendedDictionary }, createExtendedDictionaryText,
	  &extendedDictionary, 2, 1, 0, 2, 0, 2, 0 }
};
static checkGroup librarianChecks = { 0, 4, librarianBoxes, &librarianOptionsTitle };
static caption libraryPageSizeTitle = { 3, 8, 0, libraryPageSizeText };
static inputField libraryPageSizeField = { { 22, 8, 7, HC_LIBRARY_PAGE_SIZE, hintLibraryPageSize },
	pageSizeText, 20, 0, checkPageSize, 0, &libraryPageSizeTitle };
static button librarianOk = { { 3, 10, 0, HC_OK, hintOk }, okText, pressedOk };
static button librarianCancel = { { 15, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button librarianHelp = { { 27, 10, 0, HC_LIBRARIES_HELP, hintDialogHelp }, helpText, pressHelp };
static control librarianControls[] = {
	{ CK_CHECKS, &librarianChecks },
	{ CK_INPUT, &libraryPageSizeField },
	{ CK_BUTTON, &librarianOk },
	{ CK_BUTTON, &librarianCancel },
	{ CK_BUTTON, &librarianHelp }
};
static char librarianWindowTitle[] = " Librarian Options ";
dialog librarianDialog = { DIALOG_SHAPE(librarianWindowTitle, 37, 11),
	&librarianOk, 5, librarianControls };

/* ---- Options|Debugger */

static char sourceDebuggingText[] = "Source Debugging";
static char onText[] = "~On         ";
static char standaloneText[] = "~Standalone ";
static char debuggerNoneText[] = "~None       ";
static char displaySwappingText[] = "Display Swapping";
static char debuggerDebuggerNoneText[] = "Non~e       ";
static char smartText[] = "Sma~rt      ";
static char debuggerAlwaysText[] = "~Always     ";
static char inspectorsText[] = "Inspectors          ";
static char showInheritedText[] = "Show ~inherited ";
static char showMethodsText[] = "Show ~methods   ";
static char showDecimalText[] = "Show ~decimal   ";
static char showHexText[] = "Show ~hex       ";
static char showBothText[] = "Show ~both      ";
static char programHeapSizeText[] = "~Program Heap Size   ";
static char kBytesText[] = "K bytes     ";
static caption sourceDebuggingTitle = { 3, 2, 0, sourceDebuggingText };
static choice sourceDebuggingChoices[] = {
	{ { 3, 3, 0, HC_SOURCE_DEBUGGING, hintDebugInfoOn }, onText, 0 },
	{ { 3, 4, 0, HC_SOURCE_DEBUGGING, hintDebugInfoStandalone }, standaloneText, 1 },
	{ { 3, 5, 0, HC_SOURCE_DEBUGGING, hintDebugInfoNone }, debuggerNoneText, 2 }
};
static radioGroup sourceDebuggingGroup = { &debugInfo, 2, 3, sourceDebuggingChoices, &sourceDebuggingTitle };
static caption displaySwappingTitle = { 3, 7, 0, displaySwappingText };
static choice displaySwappingChoices[] = {
	{ { 3, 8, 0, HC_DISPLAY_SWAPPING, hintSwapNone }, debuggerDebuggerNoneText, 0 },
	{ { 3, 9, 0, HC_DISPLAY_SWAPPING, hintSwapSmart }, smartText, 1 },
	{ { 3, 10, 0, HC_DISPLAY_SWAPPING, hintSwapAlways }, debuggerAlwaysText, 2 }
};
static radioGroup displaySwappingGroup = { &displaySwapping, 2, 3, displaySwappingChoices, &displaySwappingTitle };
static caption inspectorsTitle = { 22, 2, 0, inspectorsText };
static checkBox debuggerBoxes[] = {
	{ { 22, 3, 0, HC_SHOW_INHERITED, hintShowInherited }, showInheritedText,
	  &inspectInherited, 2, 1, 0, 1, 1, 1, 1 },
	{ { 22, 4, 0, HC_SHOW_METHODS, hintShowMethods }, showMethodsText,
	  &inspectMethods, 2, 1, 0, 0, 0, 0, 0 }
};
static checkGroup debuggerChecks = { 0, 2, debuggerBoxes, &inspectorsTitle };
static choice debuggerChoices[] = {
	{ { 22, 6, 0, HC_SHOW_DECIMAL, hintShowDecimal }, showDecimalText, 1 },
	{ { 22, 7, 0, HC_SHOW_DECIMAL, hintShowHex }, showHexText, 2 },
	{ { 22, 8, 0, HC_SHOW_DECIMAL, hintShowBoth }, showBothText, 3 }
};
static radioGroup debuggerGroup = { &inspectNumbers, 2, 3, debuggerChoices, 0 };
static caption programHeapSizeTitle = { 22, 10, 0, programHeapSizeText };
static inputField programHeapSizeField = { { 22, 11, 7, HC_PROGRAM_HEAP_SIZE, hintProgramHeapSize },
	heapSizeText, 20, 0, checkHeapSize, 0, &programHeapSizeTitle };
static caption kBytesTitle = { 30, 11, 13, kBytesText };
static button debuggerOk = { { 44, 3, 0, HC_OK, hintOk }, okText, pressedOk };
static button debuggerCancel = { { 44, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button debuggerHelp = { { 44, 9, 0, HC_DEBUGGER_HELP, hintDialogHelp }, helpText, pressHelp };
static control debuggerControls[] = {
	{ CK_RADIO, &sourceDebuggingGroup },
	{ CK_RADIO, &displaySwappingGroup },
	{ CK_CHECKS, &debuggerChecks },
	{ CK_RADIO, &debuggerGroup },
	{ CK_INPUT, &programHeapSizeField },
	{ CK_TEXT, &kBytesTitle },
	{ CK_BUTTON, &debuggerOk },
	{ CK_BUTTON, &debuggerCancel },
	{ CK_BUTTON, &debuggerHelp }
};
static char debuggerWindowTitle[] = " Debugger ";
dialog debuggerDialog = { DIALOG_SHAPE(debuggerWindowTitle, 54, 12),
	&debuggerOk, 9, debuggerControls };

/* ---- Options|Compiler|Names */

static char codeSegmentText[] = "Code ~Segment ";
static char codeGroupText[] = "Code ~Group   ";
static char codeClassText[] = "Code ~Class   ";
static char dataSegmentText[] = "~Data Segment ";
static char dataGroupText[] = "D~ata Group   ";
static char dataClassText[] = "Da~ta Class   ";
static char bssSegmentText[] = "~BSS Segment       ";
static char bssGroupText[] = "BSS G~roup         ";
static char bssClassText[] = "BSS C~lass         ";
static char farDataSegmentText[] = "Far Data Segme~nt  ";
static char farDataGroupText[] = "Far Data Grou~p    ";
static char farDataClassText[] = "~Far Data Class    ";
static caption codeSegmentTitle = { 3, 2, 0, codeSegmentText };
static inputField codeSegmentField = { { 16, 2, 16, HC_NAME_OF_SEGMENT, hintCodeSegment },
	codeSegmentName, 30, 0, 0, IF_CAPITALS, &codeSegmentTitle };
static caption codeGroupTitle = { 3, 4, 0, codeGroupText };
static inputField codeGroupField = { { 16, 4, 16, HC_CODE_GROUP, hintCodeGroup },
	codeGroupName, 30, 0, 0, IF_CAPITALS, &codeGroupTitle };
static caption codeClassTitle = { 3, 6, 0, codeClassText };
static inputField codeClassField = { { 16, 6, 16, HC_CODE_CLASS, hintCodeClass },
	codeClassName, 30, 0, 0, IF_CAPITALS, &codeClassTitle };
static caption dataSegmentTitle = { 3, 8, 0, dataSegmentText };
static inputField dataSegmentField = { { 16, 8, 16, HC_DATA_SEGMENT, hintDataSegment },
	dataSegmentName, 30, 0, 0, IF_CAPITALS, &dataSegmentTitle };
static caption dataGroupTitle = { 3, 10, 0, dataGroupText };
static inputField dataGroupField = { { 16, 10, 16, HC_DATA_GROUP, hintDataGroup },
	dataGroupName, 30, 0, 0, IF_CAPITALS, &dataGroupTitle };
static caption dataClassTitle = { 3, 12, 0, dataClassText };
static inputField dataClassField = { { 16, 12, 16, HC_DATA_CLASS, hintDataClass },
	dataClassName, 30, 0, 0, IF_CAPITALS, &dataClassTitle };
static caption bssSegmentTitle = { 34, 2, 0, bssSegmentText };
static inputField bssSegmentField = { { 51, 2, 16, HC_BSS_SEGMENT, hintBssSegment },
	bssSegmentName, 30, 0, 0, IF_CAPITALS, &bssSegmentTitle };
static caption bssGroupTitle = { 34, 4, 0, bssGroupText };
static inputField bssGroupField = { { 51, 4, 16, HC_BSS_GROUP, hintBssGroup },
	bssGroupName, 30, 0, 0, IF_CAPITALS, &bssGroupTitle };
static caption bssClassTitle = { 34, 6, 0, bssClassText };
static inputField bssClassField = { { 51, 6, 16, HC_BSS_CLASS, hintBssClass },
	bssClassName, 30, 0, 0, IF_CAPITALS, &bssClassTitle };
static caption farDataSegmentTitle = { 34, 8, 0, farDataSegmentText };
static inputField farDataSegmentField = { { 51, 8, 16, HC_FAR_DATA_SEGMENT, hintFarDataSegment },
	farSegmentName, 30, 0, 0, IF_CAPITALS, &farDataSegmentTitle };
static caption farDataGroupTitle = { 34, 10, 0, farDataGroupText };
static inputField farDataGroupField = { { 51, 10, 16, HC_FAR_DATA_GROUP, hintFarDataGroup },
	farGroupName, 30, 0, 0, IF_CAPITALS, &farDataGroupTitle };
static caption farDataClassTitle = { 34, 12, 0, farDataClassText };
static inputField farDataClassField = { { 51, 12, 16, HC_FAR_DATA_CLASS, hintFarDataClass },
	farClassName, 30, 0, 0, IF_CAPITALS, &farDataClassTitle };
static button namesOk = { { 34, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button namesCancel = { { 46, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button namesHelp = { { 58, 14, 0, HC_NAMES_HELP, hintDialogHelp }, helpText, pressHelp };
static control namesControls[] = {
	{ CK_INPUT, &codeSegmentField },
	{ CK_INPUT, &codeGroupField },
	{ CK_INPUT, &codeClassField },
	{ CK_INPUT, &dataSegmentField },
	{ CK_INPUT, &dataGroupField },
	{ CK_INPUT, &dataClassField },
	{ CK_INPUT, &bssSegmentField },
	{ CK_INPUT, &bssGroupField },
	{ CK_INPUT, &bssClassField },
	{ CK_INPUT, &farDataSegmentField },
	{ CK_INPUT, &farDataGroupField },
	{ CK_INPUT, &farDataClassField },
	{ CK_BUTTON, &namesOk },
	{ CK_BUTTON, &namesCancel },
	{ CK_BUTTON, &namesHelp }
};
static char namesWindowTitle[] = " Segment Names ";
dialog namesDialog = { DIALOG_SHAPE(namesWindowTitle, 68, 15),
	&namesOk, 15, namesControls };

/* ---- Options|Directories */

static char includeDirectoriesText[] = "~Include Directories                                  ";
static char libraryDirectoriesText[] = "~Library Directories                                  ";
static char outputDirectoryText[] = "~Output Directory                                     ";
static char sourceDirectoriesText[] = "~Source Directories                                   ";
static caption includeDirectoriesTitle = { 3, 2, 0, includeDirectoriesText };
static inputField includeDirectoriesField = { { 3, 3, 53, HC_INCLUDE_DIRECTORIES, hintIncludeDirectories },
	includeDirectories, 128, 0, 0, IF_CAPITALS, &includeDirectoriesTitle };
static caption libraryDirectoriesTitle = { 3, 5, 0, libraryDirectoriesText };
static inputField libraryDirectoriesField = { { 3, 6, 53, HC_LIBRARY_DIRECTORIES, hintLibraryDirectories },
	libraryDirectories, 128, 0, 0, IF_CAPITALS, &libraryDirectoriesTitle };
static caption outputDirectoryTitle = { 3, 8, 0, outputDirectoryText };
static inputField outputDirectoryField = { { 3, 9, 53, HC_OUTPUT_DIRECTORY, hintOutputDirectory },
	outputDirectory, 68, 0, 0, IF_CAPITALS, &outputDirectoryTitle };
static caption sourceDirectoriesTitle = { 3, 11, 0, sourceDirectoriesText };
static inputField sourceDirectoriesField = { { 3, 12, 53, HC_SOURCE_DIRECTORIES, hintSourceDirectories },
	sourceDirectories, 127, 0, 0, IF_CAPITALS, &sourceDirectoriesTitle };
static button directoriesOk = { { 23, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button directoriesCancel = { { 35, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button directoriesHelp = { { 47, 14, 0, HC_DIRECTORIES_HELP, hintDialogHelp }, helpText, pressHelp };
static control directoriesControls[] = {
	{ CK_INPUT, &includeDirectoriesField },
	{ CK_INPUT, &libraryDirectoriesField },
	{ CK_INPUT, &outputDirectoryField },
	{ CK_INPUT, &sourceDirectoriesField },
	{ CK_BUTTON, &directoriesOk },
	{ CK_BUTTON, &directoriesCancel },
	{ CK_BUTTON, &directoriesHelp }
};
static char directoriesWindowTitle[] = " Directories ";
dialog directoriesDialog = { DIALOG_SHAPE(directoriesWindowTitle, 57, 15),
	&directoriesOk, 7, directoriesControls };

/* ---- Run|Arguments */

static char argumentsText[] = "~Arguments                                       ";
static caption argumentsTitle = { 3, 3, 0, argumentsText };
inputField argumentsField = { { 3, 4, 48, HC_PROGRAM_ARGUMENTS, hintProgramArguments },
	programArguments, 128, 2, 0, 0, &argumentsTitle };
static button argumentsOk = { { 22, 6, 0, HC_OK, hintOk }, okText, pressedOk };
static button argumentsCancel = { { 34, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button argumentsHelp = { { 45, 6, 0, HC_ARGUMENTS_HELP, hintDialogHelp }, helpText, pressHelp };
static control argumentsControls[] = {
	{ CK_INPUT, &argumentsField },
	{ CK_BUTTON, &argumentsOk },
	{ CK_BUTTON, &argumentsCancel },
	{ CK_BUTTON, &argumentsHelp }
};
static char argumentsWindowTitle[] = " Program Arguments ";
dialog argumentsDialog = { DIALOG_SHAPE(argumentsWindowTitle, 55, 7),
	&argumentsOk, 4, argumentsControls };

/* ---- Compile|Information */

static drawnControl informationDrawn = { drawInfo, 0 };
static button informationOk = { { 25, 12, 0, HC_OK, hintOk }, okText, pressedOk };
static button informationHelp = { { 45, 12, 0, HC_INFORMATION_HELP, hintDialogHelp }, helpText, pressHelp };
static control informationControls[] = {
	{ CK_DRAWN, &informationDrawn },
	{ CK_BUTTON, &informationOk },
	{ CK_BUTTON, &informationHelp }
};
static char informationWindowTitle[] = " Information ";
dialog informationDialog = { DIALOG_SHAPE(informationWindowTitle, 60, 13),
	&informationOk, 3, informationControls };

/* ---- Help|Active file */

static char ideCLanguageAndWindowsAPIText[] = "~IDE, C++ Language, and Windows API ";
static char objectWindowsAPIText[] = "~ObjectWindows API                  ";
static char turboVisionAPIText[] = "~Turbo Vision API                   ";
static choice helpFileChoices[] = {
	{ { 3, 2, 0, HC_HELP_FILE, hintHelpFileWindows }, ideCLanguageAndWindowsAPIText, 0 },
	{ { 3, 3, 0, HC_HELP_FILE, hintHelpFileObjectWindows }, objectWindowsAPIText, 1 },
	{ { 3, 4, 0, HC_HELP_FILE, hintHelpFileTurboVision }, turboVisionAPIText, 2 }
};
static radioGroup helpFileGroup = { &activeHelpFile, 2, 3, helpFileChoices, 0 };
static button helpFileOk = { { 12, 6, 0, HC_OK, hintOk }, okText, pressedOk };
static button helpFileCancel = { { 24, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button helpFileHelp = { { 35, 6, 0, HC_ACTIVE_FILE_HELP, hintDialogHelp }, helpText, pressHelp };
static control helpFileControls[] = {
	{ CK_RADIO, &helpFileGroup },
	{ CK_BUTTON, &helpFileOk },
	{ CK_BUTTON, &helpFileCancel },
	{ CK_BUTTON, &helpFileHelp }
};
static char helpFileWindowTitle[] = " Active Help File ";
dialog helpFileDialog = { DIALOG_SHAPE(helpFileWindowTitle, 45, 7),
	&helpFileOk, 4, helpFileControls };
