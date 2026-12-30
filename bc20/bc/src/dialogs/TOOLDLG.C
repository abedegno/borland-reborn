/* target: ovr124 */
/* opts: -mm -p -Y -O -Z -d -y -zRTOOLDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* TOOLDLG.C: dialogs of the Options menu for make, linker, debugger, names of segments and directories; the arguments of Run, and
   File|Get info */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "OPTIONS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"

/* ---- Options|Make */
static char breakMakeOnText[] = "Break Make On                ";
static char makeWarningsText[] = "~Warnings                ";
static char makeErrorsText[] = "~Errors                  ";
static char fatalErrorsText[] = "~Fatal errors            ";
static char makeLinkText[] = "~Link                    ";
#ifndef TC101
static char generateImportLibraryText[] = "Generate Import Library      ";
static char makeNoText[] = "~No                      ";
static char useDllFileExportsText[] = "~Use DLL file exports    ";
static char useDefFileExportsText[] = "Use ~DEF file exports    ";
#endif
static char checkAutoDependenciesText[] = "~Check auto-dependencies ";
static caption breakMakeOnTitle = { 3, 2, 0, breakMakeOnText };
static choice breakMakeOnChoices[] = {
	{ { 3, 3, 0, HC_BREAK_MAKE_ON, hintStopAtWarnings }, makeWarningsText, STOP_AT_WARNINGS },
	{ { 3, 4, 0, HC_BREAK_MAKE_ON, hintStopAtErrors }, makeErrorsText, STOP_AT_ERRORS },
	{ { 3, 5, 0, HC_BREAK_MAKE_ON, hintStopAtFatalErrors }, fatalErrorsText, STOP_AT_FATAL },
	{ { 3, 6, 0, HC_BREAK_MAKE_ON, hintStopAtLinkErrors }, makeLinkText, STOP_BEFORE_LINK }
};
static radioGroup breakMakeOnGroup = { &stopAfter, 2, 4, breakMakeOnChoices, &breakMakeOnTitle };
#ifndef TC101
static caption generateImportLibraryTitle = { 3, 8, 0, generateImportLibraryText };
static choice generateImportLibraryChoices[] = {
	{ { 3, 9, 0, HC_GENERATE_IMPORT_LIBRARY, hintImportLibraryNone }, makeNoText, 0 },
	{ { 3, 10, 0, HC_GENERATE_IMPORT_LIBRARY, hintImportLibraryFromDll }, useDllFileExportsText, LIBRARY_FROM_DLL },
	{ { 3, 11, 0, HC_GENERATE_IMPORT_LIBRARY, hintImportLibraryFromDef }, useDefFileExportsText, LIBRARY_FROM_DEF }
};
static radioGroup generateImportLibraryGroup = { &importLibraryKind, 2, 3, generateImportLibraryChoices, &generateImportLibraryTitle };
#endif
#ifdef TC101
static checkBox makeBoxes[] = {
	{ { 3, 8, 0, HC_CHECK_AUTO_DEPENDENCIES, hintCheckAutoDependencies }, checkAutoDependenciesText,
#else
static checkBox makeBoxes[] = {
	{ { 3, 13, 0, HC_CHECK_AUTO_DEPENDENCIES, hintCheckAutoDependencies }, checkAutoDependenciesText,
#endif
	  &checkAutoDependencies, 2, 1, 0, 0, 0, 0, 0 }
};
#ifdef TC101
static button makeOk = { { 3, 10, 0, HC_OK, hintOk }, okText, pressedOk };
static button makeCancel = { { 15, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button makeHelp = { { 27, 10, 0, HC_MAKE_HELP, hintDialogHelp }, helpText, pressHelp };
#else
static button makeOk = { { 3, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button makeCancel = { { 15, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button makeHelp = { { 27, 15, 0, HC_MAKE_HELP, hintDialogHelp }, helpText, pressHelp };
#endif
static control makeControls[] = {
	{ CK_RADIO, &breakMakeOnGroup },
#ifndef TC101
	{ CK_RADIO, &generateImportLibraryGroup },
#endif
	{ CK_CHECK, makeBoxes },
	{ CK_BUTTON, &makeOk },
	{ CK_BUTTON, &makeCancel },
	{ CK_BUTTON, &makeHelp }
};

static char makeWindowTitle[] = " Make ";
#ifdef TC101
dialog makeDialog = { DIALOG_SHAPE(makeWindowTitle, 38, 11),
	&makeOk, 5, makeControls };
#else
dialog makeDialog = { DIALOG_SHAPE(makeWindowTitle, 38, 16),
	&makeOk, 6, makeControls };
#endif

/* ---- Options|Linker */
#ifdef TC101
static char mapFileText[] = "Map File      ";
static char offText[] = "O~ff      ";
static char segmentsText[] = "~Segments ";
static char publicsText[] = "~Publics  ";
static char detailedText[] = "~Detailed ";
static char initializeSegmentsText[] = "~Initialize segments    ";
static char defaultLibrariesText[] = "Default ~libraries      ";
static char graphicsLibraryText[] = "~Graphics library       ";
static char warnDuplicateSymbolsText[] = "~Warn duplicate symbols ";
static char noStackWarningText[] = "\"~No stack\" warning     ";
static char caseSensitiveLinkText[] = "~Case-sensitive link    ";
static char overlayEXEText[] = "~Overlay EXE            ";
static choice mapFileChoices[] = {
	{ { 3, 3, 0, HC_MAP_FILE, hintMapOff }, offText, 0 },
	{ { 3, 4, 0, HC_MAP_FILE, hintMapSegments }, segmentsText, 1 },
	{ { 3, 5, 0, HC_MAP_FILE, hintMapPublics }, publicsText, 2 },
	{ { 3, 6, 0, HC_MAP_FILE, hintMapDetailed }, detailedText, 3 }
};
static caption mapFileTitle = { 3, 2, 0, mapFileText };
static radioGroup mapFileGroup = { &mapFileKind, 1, 4, mapFileChoices, &mapFileTitle };
static checkBox linkerBoxes[] = {
	{ { 19, 2, 0, HC_INITIALIZE_SEGMENTS, hintInitializeSegments }, initializeSegmentsText,
	  &linkInitSegments, 1, 1, 0, 5, 1, 5, 1 },
	{ { 19, 3, 0, HC_DEFAULT_LIBRARIES, hintDefaultLibraries }, defaultLibrariesText,
	  &linkDefaultLibraries, 1, 0, 1, 0, 2, 0, 2 },
	{ { 19, 4, 0, HC_GRAPHICS_LIBRARY, hintGraphicsLibrary }, graphicsLibraryText,
	  &linkGraphics, 2, 1, 0, 1, 3, 1, 3 },
	{ { 19, 5, 0, HC_WARN_DUPLICATE_SYMBOLS, hintWarnDuplicateSymbols }, warnDuplicateSymbolsText,
	  &linkWarnDuplicates, 1, 1, 0, 2, 4, 2, 4 },
	{ { 19, 6, 0, HC_NO_STACK_WARNING, hintNoStackWarning }, noStackWarningText,
	  &linkWarnNoStack, 1, 0, 1, 3, 5, 3, 5 },
	{ { 19, 7, 0, HC_CASE_SENSITIVE_LINK, hintCaseSensitiveLink }, caseSensitiveLinkText,
	  &linkCaseSensitive, 1, 1, 0, 4, 6, 4, 6 },
	{ { 19, 8, 0, HC_OVERLAY_EXE, hintOverlayExe }, overlayEXEText,
	  &outputKind, 1, 1, 0, 5, 0, 5, 0 }
};
static checkGroup linkerChecks = { 0, 7, linkerBoxes, 0 };
static button linkerOk = { { 14, 10, 0, HC_OK, hintOk }, okText, pressedOk };
static button linkerCancel = { { 26, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button linkerHelp = { { 37, 10, 0, HC_LINKER_HELP, hintDialogHelp }, helpText, pressHelp };
static control linkerControls[] = {
	{ CK_RADIO, &mapFileGroup },
	{ CK_CHECKS, &linkerChecks },
	{ CK_BUTTON, &linkerOk },
	{ CK_BUTTON, &linkerCancel },
	{ CK_BUTTON, &linkerHelp }
};

static char linkerWindowTitle[] = " Linker ";
dialog linkerDialog = { DIALOG_SHAPE(linkerWindowTitle, 48, 11),
	&linkerOk, 5, linkerControls };
#else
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
static char graphicsLibraryText[] = "~Graphics library       ";
static char warnDuplicateSymbolsText[] = "~Warn duplicate symbols ";
static char noStackWarningText[] = "\"~No stack\" warning     ";
static char caseSensitiveLinkText[] = "~Case-sensitive link    ";
static char caseSensitiveExportsText[] = "Cas~e-sensitive exports ";
static char packCodeSegmentsText[] = "P~ack code segments     ";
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
static choice outputChoices[] = {
	{ { 3, 9, 0, HC_OUTPUT_DOS, hintOutputDos }, standardDosExeText, OUTPUT_DOS },
	{ { 3, 10, 0, HC_OUTPUT_OVERLAID, hintOutputOverlaid }, overlaidDosExeText, OUTPUT_OVERLAID },
	{ { 3, 11, 0, HC_OUTPUT_WINDOWS, hintOutputWindows }, windowsExeText, OUTPUT_WINDOWS },
	{ { 3, 12, 0, HC_OUTPUT_WINDOWS_DLL, hintOutputWindowsDll }, windowsDllText, OUTPUT_DLL }
};
static caption outputTitle = { 3, 8, 0, outputText };
static radioGroup outputGroup = { &outputKind, 2, 4, outputChoices, &outputTitle };
static checkBox linkerBoxes[] = {
	{ { 27, 3, 0, HC_INITIALIZE_SEGMENTS, hintInitializeSegments }, initializeSegmentsText,
	  &linkInitSegments, 1, 1, 0, 7, 1, 7, 1 },
	{ { 27, 4, 0, HC_DEFAULT_LIBRARIES, hintDefaultLibraries }, defaultLibrariesText,
	  &linkDefaultLibraries, 1, 0, 1, 0, 2, 0, 2 },
	{ { 27, 5, 0, HC_GRAPHICS_LIBRARY, hintGraphicsLibrary }, graphicsLibraryText,
	  &linkGraphics, 2, 1, 0, 1, 3, 1, 3 },
	{ { 27, 6, 0, HC_WARN_DUPLICATE_SYMBOLS, hintWarnDuplicateSymbols }, warnDuplicateSymbolsText,
	  &linkWarnDuplicates, 1, 1, 0, 2, 4, 2, 4 },
	{ { 27, 7, 0, HC_NO_STACK_WARNING, hintNoStackWarning }, noStackWarningText,
	  &linkWarnNoStack, 1, 0, 1, 3, 5, 3, 5 },
	{ { 27, 8, 0, HC_CASE_SENSITIVE_LINK, hintCaseSensitiveLink }, caseSensitiveLinkText,
	  &linkCaseSensitive, 1, 1, 0, 4, 6, 4, 6 },
	{ { 27, 9, 0, HC_CASE_SENSITIVE_EXPORTS, hintCaseSensitiveExports }, caseSensitiveExportsText,
	  &linkCaseExports, 1, 1, 0, 5, 7, 5, 7 },
	{ { 27, 10, 0, HC_PACK_CODE_SEGMENTS, hintPackCodeSegments }, packCodeSegmentsText,
	  &linkPackCode, 1, 1, 0, 6, 0, 6, 0 }
};
static caption optionsTitle = { 27, 2, 0, optionsText };
static checkGroup linkerChecks = { 0, 8, linkerBoxes, &optionsTitle };
static caption codePackSizeTitle = { 27, 12, 0, linkerCodePackSizeText };
static inputField codePackSizeField = { { 47, 12, 8, HC_CODE_PACK_SIZE, hintCodePackSize },
	codePackSizeText, 6, 0, checkCodePackSize, 0, &codePackSizeTitle };
static caption segmentAlignmentTitle = { 27, 13, 0, segmentAlignmentText };
static inputField segmentAlignmentField = { { 47, 13, 8, HC_SEGMENT_ALIGNMENT, hintSegmentAlignment },
	segmentAlignText, 6, 0, checkSegmentAlignEntry, 0, &segmentAlignmentTitle };
static button linkerOk = { { 23, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button linkerCancel = { { 35, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button linkerHelp = { { 46, 15, 0, HC_LINKER_HELP, hintDialogHelp }, helpText, pressHelp };
static control linkerControls[] = {
	{ CK_RADIO, &mapFileGroup },
	{ CK_CHECKS, &linkerChecks },
	{ CK_RADIO, &outputGroup },
	{ CK_INPUT, &codePackSizeField },
	{ CK_INPUT, &segmentAlignmentField },
	{ CK_BUTTON, &linkerOk },
	{ CK_BUTTON, &linkerCancel },
	{ CK_BUTTON, &linkerHelp }
};

static char linkerWindowTitle[] = " Linker ";
dialog linkerDialog = { DIALOG_SHAPE(linkerWindowTitle, 56, 16),
	&linkerOk, 8, linkerControls, closeOptionsDialog };
#endif

/* ---- Options|Debugger */
static char sourceDebuggingText[] = "Source Debugging";
static char onText[] = "~On         ";
static char standaloneText[] = "~Standalone ";
static char noneText[] = "~None       ";
static char displaySwappingText[] = "Display Swapping";
static char debuggerNoneText[] = "Non~e       ";
static char smartText[] = "Sma~rt      ";
static char alwaysText[] = "~Always     ";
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
	{ { 3, 5, 0, HC_SOURCE_DEBUGGING, hintDebugInfoNone }, noneText, 2 }
};
static radioGroup sourceDebuggingGroup = { &debugInfo, 2, 3, sourceDebuggingChoices, &sourceDebuggingTitle };
static caption displaySwappingTitle = { 3, 7, 0, displaySwappingText };
static choice displaySwappingChoices[] = {
	{ { 3, 8, 0, HC_DISPLAY_SWAPPING, hintSwapNone }, debuggerNoneText, 0 },
	{ { 3, 9, 0, HC_DISPLAY_SWAPPING, hintSwapSmart }, smartText, 1 },
	{ { 3, 10, 0, HC_DISPLAY_SWAPPING, hintSwapAlways }, alwaysText, 2 }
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
static choice showNumbersChoices[] = {
	{ { 22, 6, 0, HC_SHOW_DECIMAL, hintShowDecimal }, showDecimalText, 1 },
	{ { 22, 7, 0, HC_SHOW_DECIMAL, hintShowHex }, showHexText, 2 },
	{ { 22, 8, 0, HC_SHOW_DECIMAL, hintShowBoth }, showBothText, 3 }
};
static radioGroup showNumbersGroup = { &inspectNumbers, 2, 3, showNumbersChoices, 0 };
static caption programHeapSizeTitle = { 22, 10, 0, programHeapSizeText };
static inputField programHeapSizeField = { { 22, 11, 7, HC_PROGRAM_HEAP_SIZE, hintProgramHeapSize },
	heapSizeText, 20, 0, checkHeap, 0, &programHeapSizeTitle };
static caption kBytesTitle = { 30, 11, 13, kBytesText };
static button debuggerOk = { { 44, 3, 0, HC_OK, hintOk }, okText, pressedOk };
static button debuggerCancel = { { 44, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button debuggerHelp = { { 44, 9, 0, HC_DEBUGGER_HELP, hintDialogHelp }, helpText, pressHelp };
static control debuggerControls[] = {
	{ CK_RADIO, &sourceDebuggingGroup },
	{ CK_RADIO, &displaySwappingGroup },
	{ CK_CHECKS, &debuggerChecks },
	{ CK_RADIO, &showNumbersGroup },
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
#ifdef TC101
static char codeSegmentText[] = "Code ~Segment Name";
static char codeGroupText[] = "Code ~Group Name  ";
static char codeClassText[] = "Code ~Class Name  ";
static char dataSegmentText[] = "~Data Segment Name ";
static char dataGroupText[] = "D~ata Group Name  ";
static char dataClassText[] = "Da~ta Class Name  ";
static char bssSegmentText[] = "~BSS Segment Name  ";
static char bssGroupText[] = "BSS G~roup Name   ";
static char bssClassText[] = "BSS C~lass Name   ";
static caption codeSegmentTitle = { 3, 2, 0, codeSegmentText };
static inputField codeSegmentField = { { 21, 2, 35, HC_NAME_OF_SEGMENT, hintCodeSegment },
	codeSegmentName, 30, 0, 0, IF_CAPITALS, &codeSegmentTitle };
static caption codeGroupTitle = { 3, 4, 0, codeGroupText };
static inputField codeGroupField = { { 21, 4, 35, HC_NAME_OF_SEGMENT, hintCodeGroup },
	codeGroupName, 30, 0, 0, IF_CAPITALS, &codeGroupTitle };
static caption codeClassTitle = { 3, 6, 0, codeClassText };
static inputField codeClassField = { { 21, 6, 35, HC_NAME_OF_SEGMENT, hintCodeClass },
	codeClassName, 30, 0, 0, IF_CAPITALS, &codeClassTitle };
static caption dataSegmentTitle = { 3, 8, 0, dataSegmentText };
static inputField dataSegmentField = { { 21, 8, 35, HC_NAME_OF_SEGMENT, hintDataSegment },
	dataSegmentName, 30, 0, 0, IF_CAPITALS, &dataSegmentTitle };
static caption dataGroupTitle = { 3, 10, 0, dataGroupText };
static inputField dataGroupField = { { 21, 10, 35, HC_NAME_OF_SEGMENT, hintDataGroup },
	dataGroupName, 30, 0, 0, IF_CAPITALS, &dataGroupTitle };
static caption dataClassTitle = { 3, 12, 0, dataClassText };
static inputField dataClassField = { { 21, 12, 35, HC_NAME_OF_SEGMENT, hintDataClass },
	dataClassName, 30, 0, 0, IF_CAPITALS, &dataClassTitle };
static caption bssSegmentTitle = { 3, 14, 0, bssSegmentText };
static inputField bssSegmentField = { { 21, 14, 35, HC_NAME_OF_SEGMENT, hintBssSegment },
	bssSegmentName, 30, 0, 0, IF_CAPITALS, &bssSegmentTitle };
static caption bssGroupTitle = { 3, 16, 0, bssGroupText };
static inputField bssGroupField = { { 21, 16, 35, HC_NAME_OF_SEGMENT, hintBssGroup },
	bssGroupName, 30, 0, 0, IF_CAPITALS, &bssGroupTitle };
static caption bssClassTitle = { 3, 18, 0, bssClassText };
static inputField bssClassField = { { 21, 18, 35, HC_NAME_OF_SEGMENT, hintBssClass },
	bssClassName, 30, 0, 0, IF_CAPITALS, &bssClassTitle };
static button namesOk = { { 23, 20, 0, HC_OK, hintOk }, okText, pressedOk };
static button namesCancel = { { 35, 20, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button namesHelp = { { 47, 20, 0, HC_NAME_OF_SEGMENT, hintDialogHelp }, helpText, pressHelp };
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
	{ CK_BUTTON, &namesOk },
	{ CK_BUTTON, &namesCancel },
	{ CK_BUTTON, &namesHelp }
};

static char namesWindowTitle[] = " Segment Names ";
dialog namesDialog = { DIALOG_SHAPE(namesWindowTitle, 57, 21),
	&namesOk, 12, namesControls };
#else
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
static inputField codeGroupField = { { 16, 4, 16, HC_NAME_OF_SEGMENT, hintCodeGroup },
	codeGroupName, 30, 0, 0, IF_CAPITALS, &codeGroupTitle };
static caption codeClassTitle = { 3, 6, 0, codeClassText };
static inputField codeClassField = { { 16, 6, 16, HC_NAME_OF_SEGMENT, hintCodeClass },
	codeClassName, 30, 0, 0, IF_CAPITALS, &codeClassTitle };
static caption dataSegmentTitle = { 3, 8, 0, dataSegmentText };
static inputField dataSegmentField = { { 16, 8, 16, HC_NAME_OF_SEGMENT, hintDataSegment },
	dataSegmentName, 30, 0, 0, IF_CAPITALS, &dataSegmentTitle };
static caption dataGroupTitle = { 3, 10, 0, dataGroupText };
static inputField dataGroupField = { { 16, 10, 16, HC_NAME_OF_SEGMENT, hintDataGroup },
	dataGroupName, 30, 0, 0, IF_CAPITALS, &dataGroupTitle };
static caption dataClassTitle = { 3, 12, 0, dataClassText };
static inputField dataClassField = { { 16, 12, 16, HC_NAME_OF_SEGMENT, hintDataClass },
	dataClassName, 30, 0, 0, IF_CAPITALS, &dataClassTitle };
static caption bssSegmentTitle = { 34, 2, 0, bssSegmentText };
static inputField bssSegmentField = { { 51, 2, 16, HC_NAME_OF_SEGMENT, hintBssSegment },
	bssSegmentName, 30, 0, 0, IF_CAPITALS, &bssSegmentTitle };
static caption bssGroupTitle = { 34, 4, 0, bssGroupText };
static inputField bssGroupField = { { 51, 4, 16, HC_NAME_OF_SEGMENT, hintBssGroup },
	bssGroupName, 30, 0, 0, IF_CAPITALS, &bssGroupTitle };
static caption bssClassTitle = { 34, 6, 0, bssClassText };
static inputField bssClassField = { { 51, 6, 16, HC_NAME_OF_SEGMENT, hintBssClass },
	bssClassName, 30, 0, 0, IF_CAPITALS, &bssClassTitle };
static caption farDataSegmentTitle = { 34, 8, 0, farDataSegmentText };
static inputField farDataSegmentField = { { 51, 8, 16, HC_NAME_OF_SEGMENT, hintFarDataSegment },
	farSegmentName, 30, 0, 0, IF_CAPITALS, &farDataSegmentTitle };
static caption farDataGroupTitle = { 34, 10, 0, farDataGroupText };
static inputField farDataGroupField = { { 51, 10, 16, HC_NAME_OF_SEGMENT, hintFarDataGroup },
	farGroupName, 30, 0, 0, IF_CAPITALS, &farDataGroupTitle };
static caption farDataClassTitle = { 34, 12, 0, farDataClassText };
static inputField farDataClassField = { { 51, 12, 16, HC_NAME_OF_SEGMENT, hintFarDataClass },
	farClassName, 30, 0, 0, IF_CAPITALS, &farDataClassTitle };
static button namesOk = { { 34, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button namesCancel = { { 46, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button namesHelp = { { 58, 14, 0, HC_NAME_OF_SEGMENT, hintDialogHelp }, helpText, pressHelp };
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
#endif

/* ---- Options|Directories */
static char includeDirectoriesText[] = "~Include Directories                                  ";
static char libraryDirectoriesText[] = "~Library Directories                                  ";
static char outputDirectoryText[] = "~Output Directory                                     ";
static caption includeDirectoriesTitle = { 3, 2, 0, includeDirectoriesText };
static inputField includeDirectoriesField = { { 3, 3, 53, HC_INCLUDE_DIRECTORIES, hintIncludeDirectories },
	includeDirectories, 128, 0, 0, IF_CAPITALS, &includeDirectoriesTitle };
static caption libraryDirectoriesTitle = { 3, 5, 0, libraryDirectoriesText };
static inputField libraryDirectoriesField = { { 3, 6, 53, HC_LIBRARY_DIRECTORIES, hintLibraryDirectories },
	libraryDirectories, 128, 0, 0, IF_CAPITALS, &libraryDirectoriesTitle };
static caption outputDirectoryTitle = { 3, 8, 0, outputDirectoryText };
static inputField outputDirectoryField = { { 3, 9, 53, HC_OUTPUT_DIRECTORY, hintOutputDirectory },
	outputDirectory, 68, 0, 0, IF_CAPITALS, &outputDirectoryTitle };
static button directoriesOk = { { 23, 11, 0, HC_OK, hintOk }, okText, pressedOk };
static button directoriesCancel = { { 35, 11, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button directoriesHelp = { { 47, 11, 0, HC_DIRECTORIES_HELP, hintDialogHelp }, helpText, pressHelp };
static control directoriesControls[] = {
	{ CK_INPUT, &includeDirectoriesField },
	{ CK_INPUT, &libraryDirectoriesField },
	{ CK_INPUT, &outputDirectoryField },
	{ CK_BUTTON, &directoriesOk },
	{ CK_BUTTON, &directoriesCancel },
	{ CK_BUTTON, &directoriesHelp }
};

static char directoriesWindowTitle[] = " Directories ";
dialog directoriesDialog = { DIALOG_SHAPE(directoriesWindowTitle, 57, 12),
	&directoriesOk, 6, directoriesControls };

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

/* ---- File|Get info */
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
